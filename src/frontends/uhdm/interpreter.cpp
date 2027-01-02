#include <bitset>
#include <climits>
/*
 * Statement interpreter for UHDM initial blocks
 * 
 * This interpreter executes SystemVerilog statements at compile time
 * to handle complex initialization patterns like those in forgen01.v
 */

#include "uhdm2rtlil.h"
#include <uhdm/uhdm.h>
#include <uhdm/break_stmt.h>
#include <uhdm/continue_stmt.h>
#include <limits>

YOSYS_NAMESPACE_BEGIN

using namespace UHDM;

// Evaluate an expression to an integer value
// An operand that is one bit wide: a 1-bit constant (VHDL true / '1') or a
// relation / logical operation, whose value is a boolean.
static bool interp_one_bit_operand(const any* e) {
    if (auto c = any_cast<const constant*>(e)) return c->VpiSize() == 1;
    if (auto o = any_cast<const operation*>(e)) {
        switch (o->VpiOpType()) {
            case vpiEqOp: case vpiNeqOp: case vpiLtOp: case vpiLeOp:
            case vpiGtOp: case vpiGeOp: case vpiLogAndOp: case vpiLogOrOp:
            case vpiNotOp:
                return true;
            default:
                return false;
        }
    }
    return false;
}


// Two's complement: the low w bits of v, sign-extended when sgn (#2481).
static int64_t interp_bits(int64_t v, int w, bool sgn) {
    if (w <= 0 || w >= 64) return v;
    const uint64_t mask = (uint64_t(1) << w) - 1;
    uint64_t u = uint64_t(v) & mask;
    if (sgn && (u >> (w - 1)) & 1) u |= ~mask;
    return int64_t(u);
}

// The declared type of the object a VHDL reference names, or null.
static const typespec* interp_vhdl_object_ts(const ref_obj* ref) {
    const any* ag = ref->Actual_group();
    const ref_typespec* rt = nullptr;
    if (auto io = dynamic_cast<const io_decl*>(ag)) rt = io->Typespec();
    else if (auto ex = dynamic_cast<const expr*>(ag)) rt = ex->Typespec();
    return rt ? rt->Actual_typespec() : nullptr;
}

int UhdmImporter::interp_vhdl_bits_width(const any* e) {
    if (!e) return 0;
    if (auto c = any_cast<const constant*>(e)) return c->VpiSize() > 0 ? c->VpiSize() : 0;
    if (e->UhdmType() == uhdmref_obj) {
        auto ref = any_cast<const ref_obj*>(e);
        auto ts = interp_vhdl_object_ts(ref);
        if (!ts || ts->UhdmType() != uhdmlogic_typespec) return 0;
        int w = get_width(ref->Actual_group(), current_instance);
        return w > 0 ? w : 0;
    }
    if (auto o = any_cast<const operation*>(e)) {
        if (!o->Operands()) return 0;
        if (o->VpiOpType() == vpiConcatOp) {
            int w = 0;
            for (auto x : *o->Operands()) {
                int wx = interp_vhdl_bits_width(x);
                if (wx <= 0) return 0;
                w += wx;
            }
            return w;
        }
        if (o->VpiOpType() == vpiCastOp && o->Operands()->size() == 1) {
            // A conversion to an unconstrained vector keeps its operand's width.
            auto lt = o->Typespec() ? dynamic_cast<const logic_typespec*>(o->Typespec()->Actual_typespec()) : nullptr;
            if (!lt) return 0;
            if (lt->Ranges() && !lt->Ranges()->empty()) {
                int w = get_width_from_typespec(lt, current_instance);
                return w > 0 ? w : 0;
            }
            return interp_vhdl_bits_width((*o->Operands())[0]);
        }
    }
    return 0;
}

// A VHDL array operand of `+` / `-` (numeric_std, std_logic_arith): its
// width and sign, or false for an integer, a scalar or an unknown shape.  A
// bit-string literal is UNSIGNED; an integer literal is not an array.
bool UhdmImporter::interp_vhdl_vector_operand(const any* e, int& w, bool& sgn) {
    w = 0;
    sgn = false;
    if (!e) return false;
    if (auto c = any_cast<const constant*>(e)) {
        const int ct = c->VpiConstType();
        if (ct != vpiBinaryConst && ct != vpiHexConst && ct != vpiOctConst) return false;
        w = c->VpiSize() > 0 ? c->VpiSize() : 0;
        return w > 0;
    }
    if (e->UhdmType() == uhdmref_obj) {
        auto ts = interp_vhdl_object_ts(any_cast<const ref_obj*>(e));
        auto lt = dynamic_cast<const logic_typespec*>(ts);
        if (!lt || ((!lt->Ranges() || lt->Ranges()->empty()) && !lt->Elem_typespec())) return false;
        w = interp_vhdl_bits_width(e);
        sgn = is_typespec_signed(lt);
        return w > 0;
    }
    auto o = any_cast<const operation*>(e);
    if (!o || !o->Operands()) return false;
    const int ot = o->VpiOpType();
    if (ot == vpiConcatOp || ot == vpiCastOp) {
        w = interp_vhdl_bits_width(e);
        if (ot == vpiCastOp && o->Typespec()) sgn = is_typespec_signed(o->Typespec()->Actual_typespec());
        return w > 0;
    }
    if ((ot == vpiAddOp || ot == vpiSubOp) && o->Operands()->size() == 2)
        return interp_vhdl_arith_width(o, w, sgn);
    return false;
}

// The result of a VHDL array `+` / `-`: the widest array operand (an
// UNSIGNED beside a SIGNED counts one bit more, as std_logic_arith sizes
// it), SIGNED when one operand is.  False when no operand is an array (#2494).
bool UhdmImporter::interp_vhdl_arith_width(const operation* o, int& w, bool& sgn) {
    w = 0;
    sgn = false;
    int wu = 0, ws = 0;
    bool any_vec = false;
    for (auto x : *o->Operands()) {
        int wx = 0;
        bool sx = false;
        if (!interp_vhdl_vector_operand(x, wx, sx)) continue;
        any_vec = true;
        (sx ? ws : wu) = std::max(sx ? ws : wu, wx);
    }
    if (!any_vec) return false;
    sgn = ws > 0;
    w = sgn ? std::max(ws, wu > 0 ? wu + 1 : 0) : wu;
    return w > 0 && w < 64;
}

// The bit offset of element `idx` of the module signal `name` (a vector
// of at most 64 bits), or -1: `d(2)` of `d : std_logic_vector(3 downto 0)`
// is bit 2, of `(0 to 3)` bit 1.  Mapped as the interpreter's write-back
// maps an element write.
int UhdmImporter::interp_scalar_signal_bit(const std::string& name, int64_t idx) {
    if (interp_local_names_.count(name)) return -1;   // a process variable, not the signal
    RTLIL::Wire* wire = nullptr;
    std::string gen_scope = get_current_gen_scope();
    if (!gen_scope.empty())
        if (auto it = name_map.find(gen_scope + "." + name); it != name_map.end()) wire = it->second;
    if (!wire)
        if (auto it = name_map.find(name); it != name_map.end()) wire = it->second;
    if (!wire && module) wire = module->wire(RTLIL::escape_id(name));
    if (!wire || wire->width > 64 || module->memories.count(uid(RTLIL::escape_id(name)))) return -1;
    int64_t bit = wire->upto ? (wire->start_offset + wire->width - 1 - idx) : (idx - wire->start_offset);
    return bit >= 0 && bit < wire->width ? int(bit) : -1;
}

// The interpreter's variables as SigSpec values of their names, for an
// expression the interpreter hands to import_expression (a call, a slice): a
// VHDL bit-vector local at its own width, any other value as a 32-bit (or
// 64-bit) integer.
std::map<std::string, RTLIL::SigSpec> UhdmImporter::interp_var_values(
        const std::map<std::string, int64_t>& variables) {
    std::map<std::string, RTLIL::SigSpec> var_values;
    for (auto& [n, v] : variables) {
        if (auto vw = interp_vec_widths_.find(n); vw != interp_vec_widths_.end()) {
            var_values[n] = RTLIL::SigSpec(RTLIL::Const::from_string(
                std::bitset<64>((uint64_t)v).to_string()).extract(0, vw->second));
            continue;
        }
        const bool fits32 = v >= INT32_MIN && v <= INT32_MAX;
        var_values[n] = fits32 ? RTLIL::SigSpec(RTLIL::Const((int)v, 32))
                               : RTLIL::SigSpec(RTLIL::Const::from_string(
                                     std::bitset<64>((uint64_t)v).to_string()));
    }
    return var_values;
}

int64_t UhdmImporter::evaluate_expression(const any* expr, 
                                         std::map<std::string, int64_t>& variables,
                                         std::map<std::string, std::vector<int64_t>>& arrays) {
    if (!expr) return 0;
    
    int expr_type = expr->UhdmType();
    if (interp_sv_initial_ && !interp_unheld_.empty() &&
        (expr_type == uhdmref_obj || expr_type == uhdmbit_select || expr_type == uhdmpart_select ||
         expr_type == uhdmindexed_part_select))
        interp_refuse_unheld_read(expr, std::string(expr->VpiName()));
    
    switch (expr_type) {
        case uhdmconstant: {
            const constant* c = any_cast<const constant*>(expr);
            // Unbased unsized fill constants ('0, '1, 'x, 'z) have vpiSize == -1.
            // '1 means "fill all bits with 1" — return -1LL (all-ones in two's
            // complement) so that RTLIL::Const((int32_t)value, wire->width) in
            // import_initial_interpreted produces the correct all-ones constant
            // (e.g. 4'b1111 for a 4-bit field) instead of zero-extending to 4'b0001.
            if (c->VpiSize() == -1) {
                std::string cval = std::string(c->VpiValue());
                if (cval == "BIN:1") return -1LL;   // '1 → all-ones
                if (cval == "BIN:0") return 0LL;    // '0 → all-zeros
                // 'x and 'z are undefined; treat as 0 for integer evaluation
            }
            RTLIL::SigSpec val = import_constant(c);
            // is_fully_const() holds for x / z bits too: `x := X"U000"` read
            // as 0, and `x + y = X"XXXX"` computed a wrong check (NvcRegress
            // synopsys2).  The interpreter's values are two-state.
            if (val.is_fully_const() && val.is_fully_def()) {
                if (val.size() > 64) interp_fallback(expr, stringf("a %d-bit constant", val.size()));
                return const_as_int64(val.as_const());
            }
            interp_fallback(expr, "a constant that is not two-state");
            return 0;
        }
        
        case uhdmref_obj: {
            const ref_obj* ref = any_cast<const ref_obj*>(expr);
            std::string name = std::string(ref->VpiName());

            auto it = variables.find(name);
            if (it != variables.end()) {
                if (interp_tainted_.count(name)) interp_taint_ = true;
                if (interp_undef_vars_.count(name))
                    interp_fallback(expr, "the initial value of variable '" + name + "'");
                if (auto wv = interp_wide_vars_.find(name); wv != interp_wide_vars_.end())
                    interp_fallback(expr, stringf("the %d-bit variable '%s'", wv->second, name.c_str()));
                // A VHDL SIGNED vector holds its bits: "11100" is -4, not 28
                // (#2481).  An integer already holds its value.
                if (is_vhdl_source(ref))
                    if (auto ts = interp_vhdl_object_ts(ref); ts && ts->UhdmType() == uhdmlogic_typespec &&
                                                              is_typespec_signed(ts))
                        if (int w = interp_vhdl_bits_width(ref); w > 0)
                            return interp_bits(it->second, w, true);
                return it->second;
            }

            // Fallback: try gen-scope hierarchical name (e.g., "gen.x" for bare "x")
            std::string gen_scope = get_current_gen_scope();
            if (!gen_scope.empty()) {
                std::string hier_name = gen_scope + "." + name;
                auto it2 = variables.find(hier_name);
                if (it2 != variables.end()) {
                    return it2->second;
                }
            }

            // A PARAMETER (`initial if (OPT_INITIAL) q = 0;`, `r = RESET_VALUE`):
            // the instance's own value first -- it lives in
            // module->parameter_default_values, and an override is not in the
            // UHDM parameter's VpiValue -- then the declaration's value.  Until
            // this a parameter read 0 here, so a parameter-guarded `if` took the
            // wrong arm and a parameter on the right-hand side initialised to 0.
            if (const any* actual = ref->Actual_group()) {
                if (actual->UhdmType() == uhdmparameter) {
                    RTLIL::IdString pid = uid(RTLIL::escape_id(name));
                    if (module && module->parameter_default_values.count(pid) &&
                        module->parameter_default_values.at(pid).size() > 0) {
                        return const_as_int64(module->parameter_default_values.at(pid));
                    }
                    auto param = any_cast<const parameter*>(actual);
                    if (param && !param->VpiValue().empty()) {
                        RTLIL::Const c = extract_const_from_value(std::string(param->VpiValue()));
                        if (c.size() > 0) return const_as_int64(c);
                    }
                } else if (actual->UhdmType() == uhdmenum_const) {
                    auto ec = any_cast<const enum_const*>(actual);
                    if (ec && !ec->VpiValue().empty()) {
                        RTLIL::Const c = extract_const_from_value(std::string(ec->VpiValue()));
                        if (c.size() > 0) return const_as_int64(c);
                    }
                }
            }

            {
                int64_t mv = 0;
                if (interp_module_value(name, -1, mv)) return mv;
            }
            interp_fallback(expr, "the value of '" + name + "'");
            return 0;
        }

        case uhdmhier_path: {
            const hier_path* hp = any_cast<const hier_path*>(expr);
            std::string name = std::string(hp->VpiName());

            auto it = variables.find(name);
            if (it != variables.end()) {
                return it->second;
            }

            log_warning("Unknown hier_path variable '%s' in expression\n", name.c_str());
            interp_fallback(expr, "the path '" + name + "'");
            return 0;
        }
        
        case uhdmoperation: {
            const operation* op = any_cast<const operation*>(expr);
            int op_type = op->VpiOpType();
            
            if (!op->Operands() || op->Operands()->empty()) {
                return 0;
            }
            
            const VectorOfany& operands = *op->Operands();
            
            switch (op_type) {
                // Unary and width-independent operators (#2383).  Without
                // them a VHDL `if not (b) then` in a run-once process read
                // as 0, and so did `-x`, `abs x`, `x mod y`.
                case vpiNotOp:
                    return evaluate_expression(operands[0], variables, arrays) ? 0 : 1;
                case vpiMinusOp:
                    return -evaluate_expression(operands[0], variables, arrays);
                case vpiPlusOp:
                    return evaluate_expression(operands[0], variables, arrays);
                case vpiAbsOp: {
                    int64_t a = evaluate_expression(operands[0], variables, arrays);
                    return a < 0 ? -a : a;
                }
                case vpiConditionOp: {
                    if (operands.size() < 3) break;
                    return evaluate_expression(operands[0], variables, arrays)
                               ? evaluate_expression(operands[1], variables, arrays)
                               : evaluate_expression(operands[2], variables, arrays);
                }
                case vpiVhdlModOp: {
                    // mod takes the sign of the divisor (rem is vpiModOp).
                    if (operands.size() < 2) break;
                    int64_t a = evaluate_expression(operands[0], variables, arrays);
                    int64_t b = evaluate_expression(operands[1], variables, arrays);
                    if (b == 0) { interp_fallback(expr, "a mod by zero"); return 0; }
                    int64_t m = a % b;
                    if (m != 0 && ((m < 0) != (b < 0))) m += b;
                    return m;
                }
                case vpiAddOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        // A VHDL array result wraps to its width (#2494).
                        int rw = 0;
                        bool rs = false;
                        if (is_vhdl_source(expr) && interp_vhdl_arith_width(op, rw, rs))
                            return interp_bits(a + b, rw, rs);
                        return a + b;
                    }
                    break;
                }
                
                case vpiSubOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        // A VHDL array result wraps to its width (#2494).
                        int rw = 0;
                        bool rs = false;
                        if (is_vhdl_source(expr) && interp_vhdl_arith_width(op, rw, rs))
                            return interp_bits(a - b, rw, rs);
                        return a - b;
                    }
                    break;
                }
                
                case vpiMultOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return a * b;
                    }
                    break;
                }
                
                case vpiDivOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        if (b != 0) {
                            return a / b;
                        }
                    }
                    break;
                }
                
                case vpiModOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        if (b != 0) {
                            return a % b;
                        }
                    }
                    break;
                }
                
                case vpiEqOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return (a == b) ? 1 : 0;
                    }
                    break;
                }
                
                case vpiNeqOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return (a != b) ? 1 : 0;
                    }
                    break;
                }
                
                case vpiLtOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return (a < b) ? 1 : 0;
                    }
                    break;
                }
                
                case vpiLeOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return (a <= b) ? 1 : 0;
                    }
                    break;
                }
                
                case vpiGtOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return (a > b) ? 1 : 0;
                    }
                    break;
                }
                
                case vpiGeOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return (a >= b) ? 1 : 0;
                    }
                    break;
                }
                
                case vpiLogAndOp: {
                    if (operands.size() >= 2) {
                        // Short-circuit: the right operand may not even be
                        // evaluable (an out-of-range index, a function that
                        // never returns in reasonable time).
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        if (!a) return 0;
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return (a && b) ? 1 : 0;
                    }
                    break;
                }
                
                case vpiLogOrOp: {
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        if (a) return 1;
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return (a || b) ? 1 : 0;
                    }
                    break;
                }
                
                case vpiBitNegOp: { // Bitwise negation (~)
                    if (operands.size() >= 1) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        // A ONE-BIT operand (VHDL `not TRUE`, `not '1'`, a
                        // relation): the negation is one bit too.  As ~1 it
                        // was -2, nonzero, so `if not (TRUE) then` ran its
                        // body in a run-once process (GHDL VESTs tc1265).
                        if (interp_one_bit_operand(operands[0])) return (~a) & 1;
                        return ~a;
                    }
                    break;
                }

                case vpiPowerOp: { // Arithmetic power (2 ** x)
                    if (operands.size() >= 2) {
                        int64_t base = evaluate_expression(operands[0], variables, arrays);
                        int64_t exp = evaluate_expression(operands[1], variables, arrays);
                        int64_t result = 1;
                        for (int64_t i = 0; i < exp; i++) {
                            result *= base;
                        }
                        return result;
                    }
                    break;
                }

                case vpiLShiftOp: { // Left shift
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return a << b;
                    }
                    break;
                }

                case vpiRShiftOp: { // Right shift
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return a >> b;
                    }
                    break;
                }

                case vpiBitAndOp: { // Bitwise AND
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        // 0 and x is 0 at any width.  VHDL's `and` on bit and
                        // boolean short-circuits (LRM 9.2.2), and the right
                        // operand may not be evaluable (NvcRegress issue338).
                        if (a == 0) return 0;
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return a & b;
                    }
                    break;
                }

                case vpiBitOrOp: { // Bitwise OR
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        // 1 or x is 1 when the left operand is one bit (VHDL's
                        // short-circuit `or` on bit and boolean).
                        if (a == 1 && interp_one_bit_operand(operands[0])) return 1;
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return a | b;
                    }
                    break;
                }

                case vpiBitXorOp: { // Bitwise XOR
                    if (operands.size() >= 2) {
                        int64_t a = evaluate_expression(operands[0], variables, arrays);
                        int64_t b = evaluate_expression(operands[1], variables, arrays);
                        return a ^ b;
                    }
                    break;
                }

                // `i++` / `++i` / `i--` / `--i`: the post forms yield the old
                // value, the pre forms the new one.  Only `i++` was handled, so
                // `for (foo = 1; foo < 10; ++foo)` never advanced and the block
                // was dropped at the iteration budget (Icarus ivtest program2).
                case vpiPostIncOp: case vpiPreIncOp:
                case vpiPostDecOp: case vpiPreDecOp: {
                    if (operands.size() >= 1) {
                        if (operands[0]->UhdmType() == uhdmref_obj) {
                            const ref_obj* ref = any_cast<const ref_obj*>(operands[0]);
                            std::string name = std::string(ref->VpiName());
                            // Resolve to gen-scope name if short name not found
                            if (variables.find(name) == variables.end()) {
                                std::string gen_scope = get_current_gen_scope();
                                if (!gen_scope.empty()) {
                                    std::string hier = gen_scope + "." + name;
                                    if (variables.find(hier) != variables.end())
                                        name = hier;
                                }
                            }
                            int64_t old_val = variables[name];
                            const bool inc = op_type == vpiPostIncOp || op_type == vpiPreIncOp;
                            const int64_t new_val = inc ? old_val + 1 : old_val - 1;
                            variables[name] = new_val;
                            return (op_type == vpiPostIncOp || op_type == vpiPostDecOp) ? old_val : new_val;
                        }
                    }
                    break;
                }
                
                // A VHDL `(others => '1')` / `(others => '0')` bit fill (a
                // process variable's initial value, #2247): all ones is -1,
                // truncated to the variable's width like a `'1` fill.  It
                // evaluated to 0, so the once-run process started from 0.
                case vpiAssignmentPatternOp: {
                    if (operands.size() == 1 && operands[0]->UhdmType() == uhdmtagged_pattern) {
                        auto tp = any_cast<const tagged_pattern*>(operands[0]);
                        auto c = dynamic_cast<const constant*>(tp->Pattern());
                        if (c && c->VpiSize() == 1)
                            return evaluate_expression(c, variables, arrays) ? -1 : 0;
                    }
                    int64_t folded = 0;
                    if (!interp_names_variable(expr, variables, arrays) && interp_fold_constant(expr, folded))
                        return folded;
                    warn_once(stringf("Unsupported operation type %d in expression evaluation\n", op_type));
                    interp_fallback(expr, stringf("operation %d", op_type));
                    break;
                }

                // VHDL `signed(x)` / `unsigned(x)` and `'0' & u` (#2481): the
                // operand's bits, read with the conversion's sign; the
                // operands' bits side by side, the left one on top.
                // std_logic_arith's UNSIGNED-vs-SIGNED relations arrive as
                // `signed({1'b0, u}) < s` since Surelog #4916.
                case vpiCastOp:
                case vpiConcatOp: {
                    if (!is_vhdl_source(expr)) goto interp_default_op;
                    const int w = interp_vhdl_bits_width(expr);
                    if (w <= 0 || w >= 64) goto interp_default_op;
                    if (op_type == vpiConcatOp) {
                        int64_t r = 0;
                        for (auto x : operands) {
                            const int wx = interp_vhdl_bits_width(x);
                            r = (r << wx) | interp_bits(evaluate_expression(x, variables, arrays), wx, false);
                        }
                        return r;
                    }
                    const bool sgn = op->Typespec() && is_typespec_signed(op->Typespec()->Actual_typespec());
                    return interp_bits(evaluate_expression(operands[0], variables, arrays), w, sgn);
                }

                default:
                interp_default_op: {
                    int64_t folded = 0;
                    if (!interp_names_variable(expr, variables, arrays) && interp_fold_constant(expr, folded))
                        return folded;
                    warn_once(stringf("Unsupported operation type %d in expression evaluation\n", op_type));
                    interp_fallback(expr, stringf("operation %d", op_type));
                    break;
                }
            }
            break;
        }
        
        case uhdmbit_select: {
            const bit_select* bs = any_cast<const bit_select*>(expr);
            std::string array_name = std::string(bs->VpiName());
            if (auto wv = interp_wide_vars_.find(array_name); wv != interp_wide_vars_.end())
                interp_fallback(expr, stringf("the %d-bit variable '%s'", wv->second, array_name.c_str()));
            if (interp_tainted_.count(array_name)) interp_taint_ = true;
            
            if (bs->VpiIndex()) {
                int64_t index = evaluate_expression(bs->VpiIndex(), variables, arrays);
                
                auto it = arrays.find(array_name);
                if (it != arrays.end()) {
                    if (index >= 0 && index < (int64_t)it->second.size()) {
                        return it->second[index];
                    }
                } else if (auto vit = variables.find(array_name); vit != variables.end()) {
                    // A bit of a signal the block wrote whole (#2496).
                    if (is_vhdl_source(bs))
                        if (int b = interp_scalar_signal_bit(array_name, index); b >= 0)
                            return (uint64_t(vit->second) >> b) & 1;
                } else if (!variables.count(array_name)) {
                    int64_t mv = 0;
                    if (interp_module_value(array_name, index, mv)) return mv;
                }
            }
            interp_fallback(expr, "the element select '" + array_name + "(...)'");
            break;
        }
        
        case uhdmfunc_call: {
            if (interp_reads_tainted(expr)) interp_taint_ = true;
            // Handle user function calls by evaluating via import_expression,
            // with the interpreter's variables as the values of their names:
            // without them `to_unsigned(count + x, 8)` read two unknown
            // signals and the call folded to nothing.
            std::map<std::string, RTLIL::SigSpec> var_values = interp_var_values(variables);
            // Everything here is a value: fold, never build cells.
            const bool saved_fcf = force_const_fold;
            force_const_fold = true;
            const int xf0 = feval_x_folds_;
            RTLIL::SigSpec result = import_expression(any_cast<const UHDM::expr*>(expr), &var_values);
            force_const_fold = saved_fcf;
            // A compile-time evaluation that gave up (#2305) hands back X
            // bits, a constant to this fold: read as 0, `not (to_hstring(v)
            // = "F8")` held and the run-once process drove its check FALSE
            // (GhdlSynthCob img03).  Its value is unknown.
            if (feval_x_folds_ > xf0) {
                interp_fallback(expr, "a call whose compile-time evaluation meets an operation read_uhdm "
                                      "does not model");
                return 0;
            }
            if (result.is_fully_const()) {
                // A SIGNED result (std_logic_arith SHR of a SIGNED, numeric_std
                // on SIGNED) is a value, as a SIGNED variable is (#2481).
                const RTLIL::Const rc = result.as_const();
                bool ret_signed = false;
                if (auto fc = any_cast<const func_call*>(expr); fc && fc->Function())
                    if (auto rv = fc->Function()->Return(); rv && rv->Typespec())
                        if (auto rts = rv->Typespec()->Actual_typespec(); rts && rts->UhdmType() == uhdmlogic_typespec)
                            ret_signed = is_typespec_signed(rts);
                if (is_vhdl_source(expr) && ret_signed && rc.size() > 0 && rc.size() < 64)
                    return interp_bits(const_as_int64(rc), rc.size(), true);
                return const_as_int64(rc);
            }
            log_warning("Function call in interpreter did not resolve to constant\n");
            interp_fallback(expr, "a call that does not fold to a constant");
            return 0;
        }

        case uhdmsys_func_call: {
            // Handle system function calls ($floor, $ceil, etc.)
            RTLIL::SigSpec result = import_expression(any_cast<const UHDM::expr*>(expr));
            if (result.size() > 0 && result.is_fully_const()) {
                return const_as_int64(result.as_const());
            }
            warn_once("System function call in interpreter did not resolve to constant\n");
            interp_fallback(expr, "a system call that does not fold to a constant");
            return 0;
        }

        case uhdmpart_select: {
            if (interp_reads_tainted(expr)) interp_taint_ = true;
            // Handle part selects like OUTPUT[15:8].  The base may be one of
            // the interpreter's own bit-vector variables (`x * a(8 to 15)`,
            // NvcRegress synopsys2): slice its value here, through its
            // declared range -- index i is bit r - i of an ascending range
            // and bit i - r of a descending one, r its right bound.  Read as
            // the module wire, the slice folded to nothing and refused the
            // whole process; handed to import_expression as a bare value, it
            // lost the declared range and `s(4 to 7)` of a `bit_vector(0 to
            // 7)` read the left half (GhdlVests tc1932).
            if (const any* ag = any_cast<const ref_obj*>(expr)->Actual_group()) {
                const std::string vn(ag->VpiName());
                auto vi = variables.find(vn);
                auto vw = interp_vec_widths_.find(vn);
                const auto* lts = dynamic_cast<const logic_typespec*>(
                    interp_vhdl_object_ts(any_cast<const ref_obj*>(expr)));
                auto ps = any_cast<const part_select*>(expr);
                if (vi != variables.end() && vw != interp_vec_widths_.end() && lts &&
                    lts->Ranges() && lts->Ranges()->size() == 1 &&
                    ps->Left_range() && ps->Right_range()) {
                    const range* r0 = (*lts->Ranges())[0];
                    const int64_t l = evaluate_expression(r0->Left_expr(), variables, arrays);
                    const int64_t r = evaluate_expression(r0->Right_expr(), variables, arrays);
                    const int64_t a = evaluate_expression(ps->Left_range(), variables, arrays);
                    const int64_t b = evaluate_expression(ps->Right_range(), variables, arrays);
                    const int n = vw->second;
                    auto bit = [&](int64_t i) { return l <= r ? r - i : i - r; };
                    const int64_t lo = std::min(bit(a), bit(b));
                    const int64_t w = std::abs(a - b) + 1;
                    if (!interp_fallback_.empty()) return 0;
                    if (std::abs(l - r) + 1 != n || lo < 0 || lo + w > n) {
                        interp_fallback(expr, "a slice out of its variable's range");
                        return 0;
                    }
                    const int64_t v = int64_t(uint64_t(vi->second) >> lo);
                    return interp_bits(v, int(w), is_typespec_signed(lts));
                }
            }
            RTLIL::SigSpec result = import_expression(any_cast<const UHDM::expr*>(expr));
            // An EMPTY result is "fully const" too: a slice whose base did
            // not resolve read as 0 and the run-once fold was silently wrong
            // (GhdlVests tc1086: `str(1 to 3)` of a process string variable).
            if (result.size() > 0 && result.is_fully_const() && result.is_fully_def()) {
                if (result.size() > 64) interp_fallback(expr, stringf("a %d-bit slice", result.size()));
                // A slice of a VHDL SIGNED is a SIGNED (`a = b(8 to 15)`:
                // X"f5" is -11, not 245), as a whole SIGNED variable is (#2481).
                if (is_vhdl_source(expr) && result.size() < 64)
                    if (auto ts = interp_vhdl_object_ts(any_cast<const ref_obj*>(expr));
                        ts && ts->UhdmType() == uhdmlogic_typespec && is_typespec_signed(ts))
                        return interp_bits(const_as_int64(result.as_const()), result.size(), true);
                return const_as_int64(result.as_const());
            }
            interp_fallback(expr, "a slice that does not fold to a two-state constant");
            return 0;
        }

        default:
            log_warning("Unsupported expression type %d\n", expr_type);
            interp_fallback(expr, stringf("an expression of kind %d", expr_type));
            break;
    }

    return 0;
}

// #2383: a VHDL local of a run-once process.  More than 64 bits does not
// fit the interpreter, and with no initializer it starts at T'left, not 0
// (`variable k : integer range 1 to 10;` is 1); when T'left is not known,
// a read before the first write is a fallback.
void UhdmImporter::interp_declare_vhdl_local(const UHDM::variables* var, const std::string& name,
                                             std::map<std::string, int64_t>& variables) {
    interp_undef_vars_.erase(name);
    interp_tainted_.erase(name);
    if (!interp_fallback_on_ || !var) return;
    interp_local_names_.insert(name);
    const UHDM::ref_typespec* rt = var->Typespec();
    const UHDM::typespec* ts = rt ? rt->Actual_typespec() : nullptr;
    int w = ts ? get_width_from_typespec(ts, current_instance) : 0;
    // Only its VALUE is out of reach: its attributes ('length, 'left) fold
    // statically, so a read or a write of it is the fallback, not the
    // declaration.
    if (w > 64) interp_wide_vars_[name] = w;
    else interp_wide_vars_.erase(name);
    // A bit-vector local's width, for the values a call reads: at 32 bits
    // `shl(v, n) = x"4"` shifted v's 0101 into 10100 and compared false.
    // Integer locals keep the interpreter's 32-bit integer.
    if (w > 0 && w <= 64 && ts && ts->UhdmType() == UHDM::uhdmlogic_typespec) interp_vec_widths_[name] = w;
    else interp_vec_widths_.erase(name);
    if (!var->Expr()) {
        RTLIL::Const d = vhdl_default_value(ts, 0);
        if (d.size() > 0 && d.size() <= 64) variables[name] = const_as_int64(d);
        else interp_undef_vars_.insert(name);
    }
}

// #2383: whether an expression names a variable of the interpreter (whose
// value lives only in its maps, not in the netlist).
bool UhdmImporter::interp_names_variable(const UHDM::any* e, const std::map<std::string, int64_t>& variables,
                                         const std::map<std::string, std::vector<int64_t>>& arrays, int depth) {
    if (!e) return false;
    if (depth > 64) return true;
    std::string n;
    switch (e->UhdmType()) {
        case uhdmref_obj: case uhdmbit_select: case uhdmpart_select: case uhdmindexed_part_select:
        case uhdmhier_path: case uhdmvar_select:
            n = std::string(e->VpiName());
            if (variables.count(n) || arrays.count(n) || interp_wide_vars_.count(n) || interp_undef_vars_.count(n))
                return true;
            break;
        default:
            break;
    }
    if (auto op = dynamic_cast<const UHDM::operation*>(e); op && op->Operands())
        for (auto o : *op->Operands())
            if (interp_names_variable(o, variables, arrays, depth + 1)) return true;
    if (auto tp = dynamic_cast<const UHDM::tagged_pattern*>(e))
        return interp_names_variable(tp->Pattern(), variables, arrays, depth + 1);
    if (auto bs = dynamic_cast<const UHDM::bit_select*>(e))
        return interp_names_variable(bs->VpiIndex(), variables, arrays, depth + 1);
    if (auto ps = dynamic_cast<const UHDM::part_select*>(e))
        return interp_names_variable(ps->Left_range(), variables, arrays, depth + 1) ||
               interp_names_variable(ps->Right_range(), variables, arrays, depth + 1);
    if (dynamic_cast<const UHDM::func_call*>(e) || dynamic_cast<const UHDM::hier_path*>(e))
        return true;   // arguments / path elements not walked: assume it may
    return false;
}

// #2383: an expression the interpreter does not model but that names none of
// its variables (an aggregate of literals, a cast of a constant): the
// regular importer folds it.  Only a defined constant of at most 64 bits
// is a value here.
bool UhdmImporter::interp_fold_constant(const UHDM::any* e, int64_t& out) {
    auto ex = dynamic_cast<const UHDM::expr*>(e);
    if (!ex || !interp_fallback_on_) return false;
    const bool sf = force_const_fold;
    force_const_fold = true;
    RTLIL::SigSpec v = import_expression(ex);
    force_const_fold = sf;
    if (!v.size() || v.size() > 64 || !v.is_fully_const() || !v.is_fully_def()) return false;
    out = const_as_int64(v.as_const());
    return true;
}

// #2383: whether an expression names a variable holding an unknown value.
bool UhdmImporter::interp_reads_tainted(const UHDM::any* e, int depth) {
    if (!e || interp_tainted_.empty()) return false;
    if (depth > 64) return true;
    switch (e->UhdmType()) {
        case uhdmref_obj: case uhdmbit_select: case uhdmpart_select: case uhdmindexed_part_select:
        case uhdmhier_path: case uhdmvar_select:
            if (interp_tainted_.count(std::string(e->VpiName()))) return true;
            break;
        default:
            break;
    }
    if (auto op = dynamic_cast<const UHDM::operation*>(e); op && op->Operands())
        for (auto o : *op->Operands())
            if (interp_reads_tainted(o, depth + 1)) return true;
    if (auto tf = dynamic_cast<const UHDM::tf_call*>(e); tf && tf->Tf_call_args())
        for (auto o : *tf->Tf_call_args())
            if (interp_reads_tainted(o, depth + 1)) return true;
    if (auto bs = dynamic_cast<const UHDM::bit_select*>(e))
        return interp_reads_tainted(bs->VpiIndex(), depth + 1);
    if (auto ps = dynamic_cast<const UHDM::part_select*>(e))
        return interp_reads_tainted(ps->Left_range(), depth + 1) || interp_reads_tainted(ps->Right_range(), depth + 1);
    return false;
}

// Interpret a statement
// A `for`/loop control variable can be declared with any of the 2-state /
// 4-state integer types — `int` (int_var), `integer` (integer_var), `byte`,
// `shortint`, `longint`.  Code paths that only recognised `integer_var` missed
// `for (int i = ...)` (the most common form), so the loop var wasn't tracked /
// reset and the loop misbehaved on re-entry.
static inline bool is_integer_var_type(int t) {
    return t == UHDM::uhdmint_var || t == UHDM::uhdminteger_var ||
           t == UHDM::uhdmshort_int_var || t == UHDM::uhdmlong_int_var ||
           t == UHDM::uhdmbyte_var;
}

bool UhdmImporter::interp_module_value(const std::string& name, int64_t index,
                                       int64_t& out) {
    if (!module || name.empty()) return false;
    RTLIL::Wire* w = nullptr;
    std::string gen_scope = get_current_gen_scope();
    auto lookup = [&](const std::string& n) -> RTLIL::Wire* {
        if (!gen_scope.empty()) {
            auto it = name_map.find(gen_scope + "." + n);
            if (it != name_map.end()) return it->second;
        }
        auto it = name_map.find(n);
        if (it != name_map.end()) return it->second;
        return module->wire(uid(RTLIL::escape_id(n)));
    };
    int bit = -1;
    if (index >= 0) {
        // An element wire `\name[i]`, or bit i of a vector.
        w = lookup(name + "[" + std::to_string(index) + "]");
        if (!w) {
            w = lookup(name);
            if (!w) return false;
            bit = w->upto ? (w->start_offset + w->width - 1 - (int)index)
                          : ((int)index - w->start_offset);
            if (bit < 0 || bit >= w->width) return false;
        }
    } else {
        w = lookup(name);
    }
    if (!w || w->width > 64) return false;
    RTLIL::SigSpec sig = bit >= 0 ? RTLIL::SigSpec(w, bit, 1) : RTLIL::SigSpec(w);
    RTLIL::Const val;
    auto ia = w->attributes.find(ID::init);
    if (ia != w->attributes.end()) {
        RTLIL::Const c = ia->second;
        val = bit >= 0 ? c.extract(bit, 1) : c;
    } else {
        if (!interp_ce_) interp_ce_.reset(new ConstEval(module));
        interp_ce_->clear();
        if (!interp_ce_->eval(sig)) return false;
        val = sig.as_const();
    }
    if (!val.is_fully_def()) return false;
    bool sgn = bit < 0 && w->is_signed;
    out = sgn && val.size() > 0 && val.size() < 64 && val.back() == RTLIL::State::S1
          ? (int64_t)(val.as_int(true)) : (int64_t)val.as_int(false);
    if (val.size() > 32) {
        uint64_t u = 0;
        for (int i = val.size() - 1; i >= 0; i--) u = (u << 1) | (val[i] == RTLIL::State::S1);
        out = (int64_t)u;
    }
    return true;
}

namespace {
struct InterpLoopLabelScope {
    std::vector<std::string>& labels;
    InterpLoopLabelScope(std::vector<std::string>& l, std::string name) : labels(l) { labels.push_back(std::move(name)); }
    ~InterpLoopLabelScope() { labels.pop_back(); }
};
}  // namespace

// The label of a VHDL loop (`outer : loop`): its name, or for a for loop,
// which Surelog names only in its full name (`work@top.outer`), the last
// component -- unless an enclosing loop owns that label: an UNLABELLED loop
// nested in `outer` carries its parent's name.
std::string UhdmImporter::interp_loop_label(const any* loop) const {
    if (!loop || !is_vhdl_source(loop)) return std::string();
    std::string lbl(loop->VpiName());
    if (lbl.empty())
        if (auto sc = dynamic_cast<const UHDM::scope*>(loop)) {
            std::string fn(sc->VpiFullName());
            auto dot = fn.rfind('.');
            auto at = fn.find('@');
            if (dot != std::string::npos && at != std::string::npos && dot > at) lbl = fn.substr(dot + 1);
        }
    for (const auto& l : interp_loop_labels_)
        if (l == lbl) return std::string();
    return lbl;
}

// `exit L` / `next L` naming an ENCLOSING loop L (not the innermost one):
// unwind with break_flag up to L.  False for a plain or innermost-targeted
// escape, which the ordinary flags handle.
bool UhdmImporter::interp_labelled_escape(const any* stmt, bool& break_flag) {
    std::string_view lbl;
    if (auto c = dynamic_cast<const UHDM::continue_stmt*>(stmt)) lbl = c->VhpiLoopLabelNameP();
    else if (auto b = dynamic_cast<const UHDM::break_stmt*>(stmt)) lbl = b->VhpiLoopLabelNameP();
    if (lbl.empty() || interp_loop_labels_.empty() || interp_loop_labels_.back() == lbl) return false;
    bool found = false;
    for (const auto& l : interp_loop_labels_)
        if (l == lbl) found = true;
    if (!found) {
        // An escape to a loop not being interpreted: what it skips is not known.
        interp_budget_exceeded_ = true;
        return false;
    }
    interp_escape_label_ = std::string(lbl);
    interp_escape_exit_ = stmt->UhdmType() == uhdmbreak_stmt;
    break_flag = true;
    return true;
}

// After a loop body ran: true when the loop stops.  A labelled escape aimed
// further out leaves break_flag set, so the enclosing loops stop too until
// the one it names, which stops (exit) or goes on to its next iteration
// (next).
bool UhdmImporter::interp_loop_iteration_ends(bool& break_flag, bool& continue_flag) {
    if (break_flag) {
        if (interp_escape_label_.empty()) {
            break_flag = false;
            return true;
        }
        if (interp_loop_labels_.empty() || interp_loop_labels_.back() != interp_escape_label_) return true;
        interp_escape_label_.clear();
        break_flag = false;
        continue_flag = false;
        return interp_escape_exit_;
    }
    continue_flag = false;
    return false;
}

void UhdmImporter::interpret_statement(const any* stmt,
                                      std::map<std::string, int64_t>& variables,
                                      std::map<std::string, std::vector<int64_t>>& arrays,
                                      bool& break_flag, bool& continue_flag) {
    if (!stmt) return;
    // Statement budget per initial block (see interp_budget_exceeded_):
    // once spent, every further statement is a no-op so the enclosing loops
    // unwind quickly, and import_initial discards the whole block.
    if (interp_budget_exceeded_) return;
    if (++interp_steps_ > kInterpStepBudget) {
        interp_budget_exceeded_ = true;
        return;
    }

    int stmt_type = stmt->UhdmType();
    
    switch (stmt_type) {
        case uhdmassignment: {
            const assignment* assign = any_cast<const assignment*>(stmt);

            if (assign->Lhs() && assign->Rhs()) {
                // #2383: whether THIS value is unknown (a fallback in the
                // right-hand side or the index, or a read of an unknown).
                const bool saved_taint = interp_taint_;
                interp_taint_ = false;
                int64_t rhs_value = evaluate_expression(assign->Rhs(), variables, arrays);

                // Resolve LHS variable name
                std::string lhs_name;
                bool is_array = false;
                int64_t array_index = 0;
                int lhs_type = assign->Lhs()->UhdmType();

                if (lhs_type == uhdmref_obj) {
                    const ref_obj* ref = any_cast<const ref_obj*>(assign->Lhs());
                    lhs_name = std::string(ref->VpiName());
                } else if (lhs_type == uhdmref_var) {
                    const ref_var* ref = any_cast<const ref_var*>(assign->Lhs());
                    lhs_name = std::string(ref->VpiName());
                } else if (is_integer_var_type(lhs_type)) {
                    // For-loop variable declarations (e.g. `for (int x = ...)`
                    // or `integer`/`byte`/`shortint`/`longint`).
                    lhs_name = std::string(any_cast<const UHDM::variables*>(assign->Lhs())->VpiName());
                } else if ((lhs_type == uhdmlogic_var || lhs_type == uhdmbit_var) &&
                           !is_vhdl_source(assign)) {
                    // A block-local's declaration initializer (`logic [3:0]
                    // k = 4'd2;`): Surelog hands it over as an assignment
                    // at the head of the block whose LHS is the variable
                    // itself.  It was dropped, so the variable read 0
                    // (#2538).  The interpreter's values are 64-bit.
                    auto lv = any_cast<const UHDM::variables*>(assign->Lhs());
                    const int w = get_width(lv, current_instance);
                    if (w > 64)
                        log_error("%s: the %d-bit variable '%s' is initialized in an initial block the "
                                  "interpreter runs; its values are at most 64 bits (#2538)\n",
                                  get_src_attribute(assign).c_str(), w, std::string(lv->VpiName()).c_str());
                    lhs_name = std::string(lv->VpiName());
                } else if (lhs_type == uhdmhier_path) {
                    // Hierarchical path (e.g., gen.x)
                    const hier_path* hp = any_cast<const hier_path*>(assign->Lhs());
                    lhs_name = std::string(hp->VpiName());
                } else if (lhs_type == uhdmbit_select) {
                    const bit_select* bs = any_cast<const bit_select*>(assign->Lhs());
                    lhs_name = std::string(bs->VpiName());
                    is_array = true;
                    if (bs->VpiIndex()) {
                        array_index = evaluate_expression(bs->VpiIndex(), variables, arrays);
                    }
                }

                if (lhs_name.empty()) {
                    // The write is dropped: whatever it targets is unknown.
                    // In a SystemVerilog initial block the values are the
                    // drivers: a write it cannot hold is refused when
                    // something reads its target -- later in the block, or
                    // the design (check_sim_only_writes) -- and is only a
                    // warning otherwise (#2538).
                    if (interp_sv_initial_) {
                        const std::string tn(assign->Lhs()->VpiName());
                        const std::string kind = UHDM::UhdmName(assign->Lhs()->UhdmType());
                        const std::string at = get_src_attribute(assign);
                        if (tn.empty())
                            log_error("%s: an initial block writes a value through an assignment target "
                                      "(UHDM type %s) the interpreter cannot resolve (#2538)\n",
                                      at.c_str(), kind.c_str());
                        log_warning("%s: an initial block writes '%s', an assignment target (UHDM type %s) the "
                                    "interpreter cannot hold; nothing may read it (#2538)\n",
                                    at.c_str(), tn.c_str(), kind.c_str());
                        interp_unheld_[tn] = {at, kind};
                        variables.erase(tn);
                    }
                    interp_fallback(assign->Lhs(), stringf("an assignment target of kind %d", lhs_type));
                    interp_commit();
                }
                if (auto wv = interp_wide_vars_.find(lhs_name); wv != interp_wide_vars_.end())
                    interp_fallback(assign->Lhs(), stringf("the %d-bit variable '%s'", wv->second, lhs_name.c_str()));
                if (is_array && interp_tainted_.count(lhs_name)) interp_taint_ = true;
                if (!lhs_name.empty() && interp_fallback_on_) {
                    const int aop = assign->VpiOpType();
                    if (aop != 82 && aop != 0 && interp_tainted_.count(lhs_name)) interp_taint_ = true;
                    // An array stays unknown once one element is; a scalar
                    // takes the new value's state.
                    if (interp_taint_) interp_tainted_.insert(lhs_name);
                    else if (!is_array) interp_tainted_.erase(lhs_name);
                }
                interp_taint_ = saved_taint;
                if (!is_array) interp_undef_vars_.erase(lhs_name);
                if (interp_sv_initial_ && !lhs_name.empty() && interp_unheld_.count(lhs_name)) {
                    // A whole new value makes the target known again; an
                    // element write or a compound one reads what was lost.
                    const int aop = assign->VpiOpType();
                    if (is_array || (aop != 82 && aop != 0))
                        interp_refuse_unheld_read(assign->Lhs(), lhs_name);
                    interp_unheld_.erase(lhs_name);
                }
                if (!lhs_name.empty()) {
                    // Handle compound assignments (+=, -=, *=, etc.)
                    // vpiOpType 82 = simple assignment, 0 = unset
                    int op_type = assign->VpiOpType();
                    if (op_type != 82 && op_type != 0) {
                        // Read current LHS value
                        int64_t current_val = 0;
                        if (is_array) {
                            auto ait = arrays.find(lhs_name);
                            if (ait != arrays.end() && array_index >= 0 &&
                                array_index < (int64_t)ait->second.size()) {
                                current_val = ait->second[array_index];
                            }
                        } else {
                            auto vit = variables.find(lhs_name);
                            if (vit != variables.end()) {
                                current_val = vit->second;
                            } else {
                                // Try gen-scope fallback for bare name
                                std::string gen_scope = get_current_gen_scope();
                                if (!gen_scope.empty()) {
                                    std::string hier = gen_scope + "." + lhs_name;
                                    auto vit2 = variables.find(hier);
                                    if (vit2 != variables.end()) {
                                        current_val = vit2->second;
                                        lhs_name = hier; // Use the resolved name
                                    }
                                }
                            }
                        }

                        // Apply the compound operation
                        switch (op_type) {
                            case vpiAddOp: rhs_value = current_val + rhs_value; break;
                            case vpiSubOp: rhs_value = current_val - rhs_value; break;
                            case vpiMultOp: rhs_value = current_val * rhs_value; break;
                            case vpiDivOp: if (rhs_value != 0) rhs_value = current_val / rhs_value; break;
                            case vpiModOp: if (rhs_value != 0) rhs_value = current_val % rhs_value; break;
                            case vpiLShiftOp:
                            case vpiArithLShiftOp: rhs_value = current_val << rhs_value; break;
                            case vpiRShiftOp: rhs_value = current_val >> rhs_value; break;
                            // `>>>=` arithmetic right shift: int64_t `>>` is
                            // already sign-preserving (compound_assignments k/l).
                            case vpiArithRShiftOp: rhs_value = current_val >> rhs_value; break;
                            case vpiBitAndOp: rhs_value = current_val & rhs_value; break;
                            case vpiBitOrOp: rhs_value = current_val | rhs_value; break;
                            case vpiBitXorOp: rhs_value = current_val ^ rhs_value; break;
                            default:
                                log_warning("Unsupported compound assignment op %d\n", op_type);
                                break;
                        }
                    } else if (!is_array) {
                        // For simple assignment, resolve bare name to gen-scope if needed
                        if (variables.find(lhs_name) == variables.end()) {
                            std::string gen_scope = get_current_gen_scope();
                            if (!gen_scope.empty()) {
                                std::string hier = gen_scope + "." + lhs_name;
                                if (variables.find(hier) != variables.end()) {
                                    lhs_name = hier;
                                }
                            }
                        }
                    }

                    // An element write to a signal whose WHOLE value the
                    // block already wrote (`d <= "0000"; d(2) <= '1';`) is a
                    // bit of that value: kept in `arrays` it was dropped by
                    // the write-back, which trusts the whole value (#2496).
                    int scalar_bit = -1;
                    if (is_array && !arrays.count(lhs_name) && variables.count(lhs_name) &&
                        is_vhdl_source(assign))
                        scalar_bit = interp_scalar_signal_bit(lhs_name, array_index);
                    // Write the value
                    if (scalar_bit >= 0) {
                        uint64_t v = uint64_t(variables[lhs_name]);
                        v = (v & ~(uint64_t(1) << scalar_bit)) | (uint64_t(rhs_value & 1) << scalar_bit);
                        variables[lhs_name] = int64_t(v);
                        if (mode_debug)
                            uhdm_trace("        Assign: %s bit %d = %lld\n", lhs_name.c_str(), scalar_bit,
                                       (long long)(rhs_value & 1));
                    } else if (is_array && (array_index < 0 || array_index > (1LL << 24))) {
                        // A negative element index (an unhandled $urandom_range
                        // evaluates to -1) wrote BEFORE the vector -- the
                        // (size_t) cast made it look in range -- and corrupted
                        // the heap (ivtest br_gh661a, `free(): invalid
                        // pointer`).  An out-of-range write is ignored (LRM
                        // 7.4.6).  A huge index would resize the vector to
                        // gigabytes, so it is skipped the same way.
                        if (mode_debug)
                            uhdm_trace("        Skip out-of-range write %s[%lld]\n",
                                lhs_name.c_str(), (long long)array_index);
                    } else if (is_array) {
                        if (arrays[lhs_name].size() <= (size_t)array_index) {
                            arrays[lhs_name].resize(array_index + 1, 0);
                        }
                        arrays[lhs_name][array_index] = rhs_value;
                        interp_written_elems_[lhs_name].insert(array_index);
                        if (mode_debug) {
                            uhdm_trace("        Assign: %s[%lld] = %lld\n",
                                lhs_name.c_str(), (long long)array_index, (long long)rhs_value);
                        }
                    } else {
                        // A VHDL bit-vector local holds its bits: `v5 := u0 - s0`
                        // (std_logic_arith's STD_LOGIC_VECTOR overload) is
                        // "11111", not -1; a SIGNED read sign-extends them
                        // again (#2494).
                        if (auto vw = interp_vec_widths_.find(lhs_name);
                            vw != interp_vec_widths_.end() && vw->second < 64)
                            rhs_value = interp_bits(rhs_value, vw->second, false);
                        variables[lhs_name] = rhs_value;
                        if (mode_debug) {
                            uhdm_trace("        Assign: %s = %lld\n", lhs_name.c_str(), (long long)rhs_value);
                        }
                    }
                }
            }
            break;
        }
        
        case uhdmbegin: {
            const begin* begin_block = any_cast<const begin*>(stmt);
            // Save and initialize block-local variables for proper scoping
            std::map<std::string, std::pair<bool, int64_t>> saved_vars;
            if (begin_block->Variables()) {
                for (auto var : *begin_block->Variables()) {
                    std::string name = std::string(var->VpiName());
                    if (variables.count(name))
                        saved_vars[name] = {true, variables[name]};
                    else
                        saved_vars[name] = {false, 0};
                    // The declaration's initializer (`variable n : natural :=
                    // 3;`, `int k = 5;`), evaluated in declaration order so a
                    // later one can read an earlier one.  It was dropped, so
                    // every block-local started at 0.
                    variables[name] = var->Expr()
                        ? evaluate_expression(var->Expr(), variables, arrays) : 0;
                    interp_declare_vhdl_local(var, name, variables);
                }
            }
            if (begin_block->Stmts()) {
                for (auto sub_stmt : *begin_block->Stmts()) {
                    interpret_statement(sub_stmt, variables, arrays, break_flag, continue_flag);
                    if (break_flag || continue_flag) break;
                }
            }
            // Restore scoping.  A block-local whose write was not held
            // leaves with its scope: nothing outside reads it (#2538).
            for (auto& [name, saved] : saved_vars) {
                if (saved.first)
                    variables[name] = saved.second;
                else
                    variables.erase(name);
                interp_unheld_.erase(name);
            }
            break;
        }
        
        case uhdmnamed_begin: {
            const named_begin* named_block = any_cast<const named_begin*>(stmt);
            std::string block_name = std::string(named_block->VpiName());
            // Save and initialize block-local variables for proper scoping
            std::map<std::string, std::pair<bool, int64_t>> saved_vars;
            // Create module-level wires for each block-local variable using
            // the hierarchical name `\<block>.<var>` so a later
            // `out = blk.x` (vpiHierPath) can resolve to it and the
            // post-interpreter init-action emission can find a real wire to
            // drive.  Without this, `\blk.x` doesn't exist and the value
            // `x = 1` set inside the block is dropped on block exit
            // (yosys/tests/simple/matching_end_labels.sv).
            if (named_block->Variables()) {
                for (auto var : *named_block->Variables()) {
                    std::string name = std::string(var->VpiName());
                    if (variables.count(name))
                        saved_vars[name] = {true, variables[name]};
                    else
                        saved_vars[name] = {false, 0};
                    // The declaration's initializer (`variable n : natural :=
                    // 3;`, `int k = 5;`), evaluated in declaration order so a
                    // later one can read an earlier one.  It was dropped, so
                    // every block-local started at 0.
                    variables[name] = var->Expr()
                        ? evaluate_expression(var->Expr(), variables, arrays) : 0;
                    interp_declare_vhdl_local(var, name, variables);
                    if (!block_name.empty()) {
                        std::string hier_name = block_name + "." + name;
                        if (!module->wire(RTLIL::escape_id(hier_name))) {
                            int w = get_width(var, current_instance);
                            if (w <= 0) w = 1;
                            module->addWire(RTLIL::escape_id(hier_name), w);
                        }
                    }
                }
            }
            if (named_block->Stmts()) {
                for (auto sub_stmt : *named_block->Stmts()) {
                    interpret_statement(sub_stmt, variables, arrays, break_flag, continue_flag);
                    if (break_flag || continue_flag) break;
                }
            }
            // Record the final block-local value under the hierarchical
            // name BEFORE restoring scoping, so subsequent `blk.x` reads
            // resolve via the `variables[block.x]` entry and the wire
            // gets a driver in import_initial_interpreted.  Mask the
            // value to the variable's declared width so a write like
            // `x = 2` to `reg x` (1 bit) stores 0, not 2.
            if (!block_name.empty() && named_block->Variables()) {
                for (auto var : *named_block->Variables()) {
                    std::string name = std::string(var->VpiName());
                    // `blk.x` is readable from outside the block: an x the
                    // interpreter could not hold is refused if the design
                    // reads that wire (#2538).
                    if (auto u = interp_unheld_.find(name); u != interp_unheld_.end() && module) {
                        if (RTLIL::Wire* hw = module->wire(RTLIL::escape_id(block_name + "." + name)))
                            sim_only_values_.push_back({module, hw->name.str(),
                                stringf("an initial block's write to '%s.%s' is an assignment target (UHDM "
                                        "type %s) the interpreter cannot hold", block_name.c_str(),
                                        name.c_str(), u->second.second.c_str()),
                                u->second.first, "#2538", true});
                        continue;
                    }
                    if (variables.count(name)) {
                        int w = get_width(var, current_instance);
                        int64_t v = variables[name];
                        if (w > 0 && w < 64) {
                            int64_t mask = (1LL << w) - 1;
                            v &= mask;
                        }
                        variables[block_name + "." + name] = v;
                    }
                }
            }
            // Restore scoping.  A block-local whose write was not held
            // leaves with its scope: nothing outside reads it (#2538).
            for (auto& [name, saved] : saved_vars) {
                if (saved.first)
                    variables[name] = saved.second;
                else
                    variables.erase(name);
                interp_unheld_.erase(name);
            }
            break;
        }
        
        case uhdmif_stmt: {
            const if_stmt* if_s = any_cast<const if_stmt*>(stmt);
            if (if_s->VpiCondition()) {
                int64_t cond_value = interp_cond(if_s->VpiCondition(), variables, arrays);
                if (cond_value != 0) {
                    if (if_s->VpiStmt()) {
                        interpret_statement(if_s->VpiStmt(), variables, arrays, break_flag, continue_flag);
                    }
                }
            }
            break;
        }
        
        case uhdmcase_stmt: {
            // A VHDL `case` (#2437 follow-up, GhdlVests tc1507): the first
            // item whose choice matches the selector runs, `others` when none
            // does.  A choice is a value, or a range `4 to 100` (a vpiInsideOp
            // over a two-operand vpiListOp, as for `case ... inside`).  Not
            // run, the case fell to the combinational lowering, which unrolled
            // a 1000-iteration loop over it symbolically (8 GB).  VHDL only:
            // a SystemVerilog casez / casex matches by wildcard bits ...
            const case_stmt* cs = any_cast<const case_stmt*>(stmt);
            // ... and an ordinary `case`: a matching `case?` compares with
            // '-' don't-care bits.
            if (!is_vhdl_source(cs) || !cs->VpiCondition() || cs->VpiCaseType() == vpiCaseMatching) {
                if (interp_fallback_on_) {
                    interp_fallback(stmt, stringf("a statement of kind %d", stmt_type));
                    interp_commit();
                }
                break;
            }
            int64_t sel = interp_cond(cs->VpiCondition(), variables, arrays);
            const case_item* def_item = nullptr;
            const case_item* hit = nullptr;
            if (cs->Case_items())
                for (auto item : *cs->Case_items()) {
                    auto ci = dynamic_cast<const case_item*>(item);
                    if (!ci) continue;
                    if (!ci->VpiExprs() || ci->VpiExprs()->empty()) { def_item = ci; continue; }
                    for (auto le : *ci->VpiExprs()) {
                        bool m = false;
                        auto iop = dynamic_cast<const operation*>(le);
                        if (iop && iop->VpiOpType() == vpiInsideOp && iop->Operands()) {
                            for (auto mem : *iop->Operands()) {
                                auto lop = dynamic_cast<const operation*>(mem);
                                if (!lop || lop->VpiOpType() != vpiListOp || !lop->Operands()) continue;
                                auto& mo = *lop->Operands();
                                if (mo.size() == 1) m = m || interp_cond(mo[0], variables, arrays) == sel;
                                else if (mo.size() == 2) {
                                    int64_t lo = interp_cond(mo[0], variables, arrays);
                                    int64_t hi = interp_cond(mo[1], variables, arrays);
                                    if (lo > hi) std::swap(lo, hi);
                                    m = m || (sel >= lo && sel <= hi);
                                }
                            }
                        } else {
                            m = interp_cond(le, variables, arrays) == sel;
                        }
                        if (m) { hit = ci; break; }
                    }
                    if (hit) break;
                }
            if (!hit) hit = def_item;
            if (hit && hit->Stmt())
                interpret_statement(hit->Stmt(), variables, arrays, break_flag, continue_flag);
            break;
        }

        case uhdmif_else: {
            const if_else* if_else_s = any_cast<const if_else*>(stmt);
            if (if_else_s->VpiCondition()) {
                int64_t cond_value = interp_cond(if_else_s->VpiCondition(), variables, arrays);
                if (cond_value != 0) {
                    if (if_else_s->VpiStmt()) {
                        interpret_statement(if_else_s->VpiStmt(), variables, arrays, break_flag, continue_flag);
                    }
                } else {
                    if (if_else_s->VpiElseStmt()) {
                        interpret_statement(if_else_s->VpiElseStmt(), variables, arrays, break_flag, continue_flag);
                    }
                }
            }
            break;
        }
        
        case uhdmfor_stmt: {
            const for_stmt* for_s = any_cast<const for_stmt*>(stmt);

            // Detect for-loop variable declarations (integer_var in ForInitStmt LHS)
            // These shadow outer variables and must be removed after the loop
            std::vector<std::string> loop_var_names;
            auto detect_loop_vars = [&](const any* init) {
                if (init && init->UhdmType() == uhdmassignment) {
                    const assignment* a = any_cast<const assignment*>(init);
                    if (a->Lhs() && is_integer_var_type(a->Lhs()->UhdmType())) {
                        loop_var_names.push_back(
                            std::string(any_cast<const UHDM::variables*>(a->Lhs())->VpiName()));
                    }
                }
            };
            if (for_s->VpiForInitStmt()) {
                detect_loop_vars(for_s->VpiForInitStmt());
            }
            if (for_s->VpiForInitStmts()) {
                for (auto init_stmt : *for_s->VpiForInitStmts()) {
                    detect_loop_vars(init_stmt);
                }
            }

            // Save any existing values that will be shadowed
            std::map<std::string, std::pair<bool, int64_t>> saved_loop_vars;
            for (auto& vname : loop_var_names) {
                auto it = variables.find(vname);
                if (it != variables.end())
                    saved_loop_vars[vname] = {true, it->second};
                else
                    saved_loop_vars[vname] = {false, 0};
            }

            // Execute init statement(s)
            if (for_s->VpiForInitStmt()) {
                interpret_statement(for_s->VpiForInitStmt(), variables, arrays, break_flag, continue_flag);
            }
            if (for_s->VpiForInitStmts()) {
                for (auto init_stmt : *for_s->VpiForInitStmts()) {
                    interpret_statement(init_stmt, variables, arrays, break_flag, continue_flag);
                }
            }

            // A VHDL for loop's range is evaluated ONCE, on entry (LRM
            // 10.10): `for i in 1 to n loop n := 3; ...` still runs n's
            // entry value times.  Surelog lowers it to `for (i = 1; i <= n;
            // i++)`, whose condition SystemVerilog re-reads every iteration,
            // so for a VHDL loop every variable the condition reads, except
            // the loop variable the increment steps, is read at its entry
            // value.
            std::map<std::string, int64_t> range_snapshot;
            if (for_s->VpiCondition() && is_vhdl_source(for_s)) {
                std::set<std::string> stepped;
                auto note_stepped = [&](const any* inc) {
                    if (auto a = any_cast<const assignment*>(inc))
                        if (a->Lhs()) stepped.insert(std::string(a->Lhs()->VpiName()));
                };
                if (for_s->VpiForIncStmt()) note_stepped(for_s->VpiForIncStmt());
                if (for_s->VpiForIncStmts())
                    for (auto inc : *for_s->VpiForIncStmts()) note_stepped(inc);
                std::function<void(const any*)> walk = [&](const any* e) {
                    if (!e) return;
                    if (auto r = any_cast<const ref_obj*>(e)) {
                        std::string n(r->VpiName());
                        if (!stepped.count(n) && variables.count(n))
                            range_snapshot[n] = variables[n];
                    } else if (auto o = any_cast<const operation*>(e)) {
                        if (o->Operands())
                            for (auto x : *o->Operands()) walk(x);
                    }
                };
                if (!stepped.empty()) walk(for_s->VpiCondition());
            }
            auto loop_condition = [&]() -> int64_t {
                std::map<std::string, int64_t> current;
                for (auto& [n, v] : range_snapshot) {
                    current[n] = variables[n];
                    variables[n] = v;
                }
                int64_t c = interp_cond(for_s->VpiCondition(), variables, arrays);
                for (auto& [n, v] : current) variables[n] = v;
                return c;
            };

            // Execute loop
            int iteration_count = 0;
            InterpLoopLabelScope label_scope(interp_loop_labels_, interp_loop_label(stmt));
            const int MAX_ITERATIONS = 100000; // Safety limit

            while (iteration_count < MAX_ITERATIONS) {
                // Check condition
                if (for_s->VpiCondition()) {
                    int64_t cond_value = loop_condition();
                    if (cond_value == 0) {
                        break;
                    }
                }

                // Execute body
                if (for_s->VpiStmt()) {
                    interpret_statement(for_s->VpiStmt(), variables, arrays, break_flag, continue_flag);
                }

                if (interp_loop_iteration_ends(break_flag, continue_flag)) break;

                // Execute increment statement(s)
                if (for_s->VpiForIncStmt()) {
                    interpret_statement(for_s->VpiForIncStmt(), variables, arrays, break_flag, continue_flag);
                }
                if (for_s->VpiForIncStmts()) {
                    for (auto inc_stmt : *for_s->VpiForIncStmts()) {
                        interpret_statement(inc_stmt, variables, arrays, break_flag, continue_flag);
                    }
                }

                iteration_count++;
            }

            // A loop stopped by the cap has NOT finished: its variables hold
            // a partial result (a 9M-iteration `acc = acc + 1` read 100001).
            // Abandon the block rather than emit it (interp_budget_exceeded_).
            if (iteration_count >= MAX_ITERATIONS) {
                log_warning("For loop exceeded maximum iterations (%d)\n", MAX_ITERATIONS);
                interp_budget_exceeded_ = true;
            }

            // Remove for-loop declared variables so bare name reverts to
            // gen-scope hierarchical lookup (variable shadowing ends)
            for (auto& vname : loop_var_names) {
                auto& saved = saved_loop_vars[vname];
                if (saved.first)
                    variables[vname] = saved.second;
                else
                    variables.erase(vname);
            }
            break;
        }
        
        case uhdmoperation: {
            // Handle operations that are statements (like i++)
            evaluate_expression(stmt, variables, arrays);
            break;
        }

        case uhdmbreak_stmt: {
            // `break` — stop the innermost loop.  Enclosing loop/begin handlers
            // check this flag after each statement and clear it.  VHDL's
            // `exit when c` carries its condition on the statement.
            auto bs = any_cast<const UHDM::break_stmt*>(stmt);
            if (!bs->Condition() || interp_cond(bs->Condition(), variables, arrays) != 0)
                if (!interp_labelled_escape(stmt, break_flag)) break_flag = true;
            break;
        }

        case uhdmcontinue_stmt: {
            // `continue` — skip to the next iteration of the innermost loop
            // (VHDL `next when c`: only when c holds).
            auto cs = any_cast<const UHDM::continue_stmt*>(stmt);
            if (!cs->Condition() || interp_cond(cs->Condition(), variables, arrays) != 0)
                if (!interp_labelled_escape(stmt, break_flag)) continue_flag = true;
            break;
        }

        case uhdmrepeat: {
            // `repeat (N) body` — execute body N times (N evaluated once).
            const UHDM::repeat* rep = any_cast<const UHDM::repeat*>(stmt);
            InterpLoopLabelScope label_scope(interp_loop_labels_, interp_loop_label(stmt));
            int64_t count = 0;
            if (rep->VpiCondition())
                count = interp_cond(rep->VpiCondition(), variables, arrays);
            const int64_t MAX_ITERATIONS = 100000;
            if (count > MAX_ITERATIONS) interp_budget_exceeded_ = true;
            for (int64_t i = 0; i < count && i < MAX_ITERATIONS; i++) {
                if (rep->VpiStmt())
                    interpret_statement(rep->VpiStmt(), variables, arrays, break_flag, continue_flag);
                if (interp_loop_iteration_ends(break_flag, continue_flag)) break;
            }
            break;
        }

        case uhdmwhile_stmt: {
            // `while (cond) body`
            const while_stmt* ws = any_cast<const while_stmt*>(stmt);
            InterpLoopLabelScope label_scope(interp_loop_labels_, interp_loop_label(stmt));
            int iter = 0;
            const int MAX_ITERATIONS = 100000;
            while (true) {
                if (iter++ >= MAX_ITERATIONS) { interp_budget_exceeded_ = true; break; }
                if (!ws->VpiCondition()) break;
                if (interp_cond(ws->VpiCondition(), variables, arrays) == 0) break;
                if (ws->VpiStmt())
                    interpret_statement(ws->VpiStmt(), variables, arrays, break_flag, continue_flag);
                if (interp_loop_iteration_ends(break_flag, continue_flag)) break;
            }
            break;
        }

        case uhdmforever_stmt: {
            // `forever body` in an initial block: it terminates only through a
            // `break` (sv-elab regress.sv r34, `if (i == 4) break; q[i] = 1;
            // i = i + 1;`).  It was not interpreted at all, so the block
            // produced no init and `q` stayed undriven.  Bounded like
            // `while`: a loop that never breaks stops at MAX_ITERATIONS.
            const UHDM::forever_stmt* fs = any_cast<const UHDM::forever_stmt*>(stmt);
            InterpLoopLabelScope label_scope(interp_loop_labels_, interp_loop_label(stmt));
            int iter = 0;
            const int MAX_ITERATIONS = 100000;
            while (fs->VpiStmt()) {
                if (iter++ >= MAX_ITERATIONS) { interp_budget_exceeded_ = true; break; }
                interpret_statement(fs->VpiStmt(), variables, arrays, break_flag, continue_flag);
                if (interp_loop_iteration_ends(break_flag, continue_flag)) break;
            }
            break;
        }

        case uhdmdo_while: {
            // `do body while (cond)` — body runs at least once.
            const UHDM::do_while* dw = any_cast<const UHDM::do_while*>(stmt);
            InterpLoopLabelScope label_scope(interp_loop_labels_, interp_loop_label(stmt));
            int iter = 0;
            const int MAX_ITERATIONS = 100000;
            do {
                if (dw->VpiStmt())
                    interpret_statement(dw->VpiStmt(), variables, arrays, break_flag, continue_flag);
                if (interp_loop_iteration_ends(break_flag, continue_flag)) break;
                if (!dw->VpiCondition()) break;
                if (interp_cond(dw->VpiCondition(), variables, arrays) == 0) break;
                if (iter++ >= MAX_ITERATIONS) { interp_budget_exceeded_ = true; break; }
            } while (true);
            break;
        }

        // A VHDL call of a procedure declared in a PACKAGE (whose body can
        // name only its formals and the package's constants): the body runs
        // in a frame of its own, each formal bound to its actual's value --
        // Surelog hands the arguments over in formal order, a default
        // already filled in -- and each `out` / `inout` formal is copied back
        // to its actual.  INTEGER formals only, whose actuals are plain
        // variables; any other shape is a fallback, as the call was before
        // (`P1(r => x)` with `r := p / 3`, GhdlVests tc163).
        case uhdmtask_call: {
            auto tc = any_cast<const task_call*>(stmt);
            auto tk = tc->Task();
            auto pk = tk ? dynamic_cast<const UHDM::package*>(tk->VpiParent()) : nullptr;
            const VectorOfany* args = tc->Tf_call_args();
            // The body must be PLAIN: no local declaration (a local's
            // initializer is not run here -- NvcRegress issue122's `variable
            // bar : natural := nested_function`) and no call (a generic
            // package instance's `plus (l, val)` folded wrong, genpack14):
            // assignments and control flow over operators, names and
            // constants only.
            std::set<std::string> formal_names;
            if (tk && tk->Io_decls())
                for (auto io : *tk->Io_decls()) formal_names.insert(std::string(io->VpiName()));
            std::function<bool(const any*, int)> plain = [&](const any* n, int d) -> bool {
                if (!n) return true;
                if (d > 64) return false;
                if (auto sc = dynamic_cast<const UHDM::scope*>(n); sc && sc->Variables() && !sc->Variables()->empty())
                    return false;
                switch (n->UhdmType()) {
                    case uhdmconstant: case uhdmnull_stmt:
                        return true;
                    // A name must be a FORMAL: anything else (a generic of a
                    // package instance, genpack14's `val`) is not in the
                    // frame and would read 0.
                    case uhdmref_obj:
                        return formal_names.count(std::string(n->VpiName())) > 0;
                    case uhdmoperation: {
                        auto o = any_cast<const operation*>(n);
                        if (o->Operands())
                            for (auto x : *o->Operands()) if (!plain(x, d + 1)) return false;
                        return true;
                    }
                    case uhdmassignment: {
                        auto a = any_cast<const assignment*>(n);
                        return a->Lhs() && a->Lhs()->UhdmType() == uhdmref_obj && plain(a->Lhs(), d + 1) &&
                               plain(a->Rhs(), d + 1);
                    }
                    case uhdmbegin: case uhdmnamed_begin: {
                        const VectorOfany* st = n->UhdmType() == uhdmbegin ? any_cast<const begin*>(n)->Stmts()
                                                                          : any_cast<const named_begin*>(n)->Stmts();
                        if (st) for (auto x : *st) if (!plain(x, d + 1)) return false;
                        return true;
                    }
                    case uhdmif_stmt: {
                        auto f = any_cast<const if_stmt*>(n);
                        return plain(f->VpiCondition(), d + 1) && plain(f->VpiStmt(), d + 1);
                    }
                    case uhdmif_else: {
                        auto f = any_cast<const if_else*>(n);
                        return plain(f->VpiCondition(), d + 1) && plain(f->VpiStmt(), d + 1) &&
                               plain(f->VpiElseStmt(), d + 1);
                    }
                    default:
                        return false;
                }
            };
            bool ok = is_vhdl_source(stmt) && pk && tk->Stmt() && tk->Io_decls() && args &&
                      args->size() == tk->Io_decls()->size() &&
                      !(tk->Variables() && !tk->Variables()->empty()) && plain(tk->Stmt(), 0);
            std::map<std::string, int64_t> frame;
            std::vector<std::pair<std::string, std::string>> copy_back;   // formal, actual
            for (size_t i = 0; ok && i < tk->Io_decls()->size(); i++) {
                auto io = (*tk->Io_decls())[i];
                const UHDM::typespec* ts = io->Typespec() ? io->Typespec()->Actual_typespec() : nullptr;
                if (!ts || (ts->UhdmType() != uhdmint_typespec && ts->UhdmType() != uhdminteger_typespec)) {
                    ok = false;
                    break;
                }
                const std::string fn(io->VpiName());
                const int dir = io->VpiDirection();
                auto a = (*args)[i];
                if (dir == vpiOutput || dir == vpiInout) {
                    auto r = dynamic_cast<const ref_obj*>(a);
                    if (!r || r->UhdmType() != uhdmref_obj || !variables.count(std::string(r->VpiName()))) {
                        ok = false;
                        break;
                    }
                    copy_back.push_back({fn, std::string(r->VpiName())});
                }
                if (dir != vpiOutput)
                    frame[fn] = evaluate_expression(any_cast<const expr*>(a), variables, arrays);
            }
            if (!ok) {
                if (interp_fallback_on_) {
                    // Only a call that can WRITE something here (an out /
                    // inout formal): std.env's `finish` writes nothing.
                    bool writes = false;
                    if (tk && tk->Io_decls())
                        for (auto io : *tk->Io_decls())
                            if (io->VpiDirection() == vpiOutput || io->VpiDirection() == vpiInout) writes = true;
                    if (writes && !interp_fallback_proc_call_) interp_fallback_proc_call_ = stmt;
                    interp_fallback(stmt, stringf("a statement of kind %d", stmt_type));
                    interp_commit();
                }
                break;
            }
            std::map<std::string, std::vector<int64_t>> frame_arrays;
            bool bf = false, cf = false;
            interpret_statement(tk->Stmt(), frame, frame_arrays, bf, cf);
            for (auto& [fn, an] : copy_back)
                if (frame.count(fn)) variables[an] = frame[fn];
            break;
        }

        default:
            if (mode_debug) {
                uhdm_trace("        Unsupported statement type %d\n", stmt_type);
            }
            // #2383: a statement that is skipped may write something (a
            // case, a procedure call): what it writes is unknown.  An
            // assertion or a report writes nothing.
            if (interp_fallback_on_ && stmt_type != uhdmimmediate_assert && stmt_type != uhdmsys_func_call &&
                stmt_type != uhdmsys_task_call && stmt_type != uhdmnull_stmt) {
                interp_fallback(stmt, stringf("a statement of kind %d", stmt_type));
                interp_commit();
            }
            break;
    }
}

YOSYS_NAMESPACE_END