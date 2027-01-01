/*
 * Compile-time VHDL REAL arithmetic, as IEEE doubles (#2321).
 *
 * read_uhdm carries only bit vectors, so a VHDL REAL has no value in the
 * netlist and #2313 refuses every REAL the design would read as an integer.
 * Many REALs are only a step of an elaboration-time computation whose result
 * is an INTEGER or a BOOLEAN:
 *
 *   constant L : positive := integer(ieee.math_real.ceil(9.9));
 *   constant a3 : real := log2(a2);   constant a5 : natural := integer(ceil(a3));
 *   constant N : integer := integer(ceil(real(8) / (2 ** real(1))));
 *
 * This file evaluates such a tree exactly as a simulator does, in double
 * precision, and folds the integer / boolean at its outermost conversion or
 * comparison.  It is a separate path: nothing here imports an expression as
 * a bit vector, so a REAL never becomes an integer on the way.
 *
 * "Exactly" is kept strictly.  +, -, *, / and sqrt are correctly rounded in
 * IEEE 754, so every conforming simulator computes the same double; ceil,
 * floor, round, trunc and the integer conversions are exact; a literal is
 * read from its source text (Surelog's "REAL:%f" value keeps 6 decimals).
 * log2 of a value that is not a power of two and `**` that is not an exact
 * integer power are not specified bit for bit (nvc and GHDL disagree on
 * 10.0 ** 0.5): such a value is APPROXIMATE, and an approximate value is
 * only used where the result cannot depend on its last bits -- ceil / floor
 * / round / integer() of a value well away from the step, a comparison of
 * two values well apart.  Anything else is not evaluated, and the caller
 * keeps its #2313 refusal.
 */

#include "uhdm2rtlil.h"
#include <uhdm/uhdm.h>

#include <cmath>
#include <fstream>
#include <functional>
#include <map>
#include <cstdlib>
#include <limits>

YOSYS_NAMESPACE_BEGIN

using namespace UHDM;

namespace {

// An approximate value is trusted to this relative accuracy -- a few
// thousand ulps, far more than any libm error.
constexpr double kApproxTol = 1e-12;
constexpr double kExactIntLimit = 9007199254740992.0;  // 2^53

bool is_real_ts(const UHDM::typespec* ts) {
    return ts && (ts->UhdmType() == uhdmreal_typespec || ts->UhdmType() == uhdmshort_real_typespec);
}

const UHDM::typespec* ts_of(const UHDM::ref_typespec* rt) {
    return rt ? rt->Actual_typespec() : nullptr;
}

// A VHDL abstract literal: `9.9`, `1_000.5e-3`, `2#1.1#E3`, `16#F.8#`.
bool parse_vhdl_real_literal(std::string s, double& out) {
    s.erase(std::remove(s.begin(), s.end(), '_'), s.end());
    if (s.empty()) return false;
    for (auto& c : s) c = (char)std::tolower((unsigned char)c);
    size_t h = s.find_first_of("#:");
    if (h == std::string::npos) {
        // decimal: strtod rounds correctly
        if (s.find_first_not_of("0123456789.e+-") != std::string::npos) return false;
        char* end = nullptr;
        out = std::strtod(s.c_str(), &end);
        return end && *end == '\0' && std::isfinite(out);
    }
    char mark = s[h];
    size_t h2 = s.find(mark, h + 1);
    if (h2 == std::string::npos) return false;
    int base = std::atoi(s.substr(0, h).c_str());
    if (base < 2 || base > 16) return false;
    std::string digits = s.substr(h + 1, h2 - h - 1);
    long long ex = 0;
    std::string tail = s.substr(h2 + 1);
    if (!tail.empty()) {
        if (tail[0] != 'e') return false;
        char* end = nullptr;
        ex = std::strtoll(tail.c_str() + 1, &end, 10);
        if (!end || *end != '\0') return false;
    }
    // M * base^(ex - fraction digits), M an exact integer
    unsigned long long m = 0;
    long long frac = 0;
    bool dot = false;
    for (char c : digits) {
        if (c == '.') { if (dot) return false; dot = true; continue; }
        int d = (c >= '0' && c <= '9') ? c - '0' : (c >= 'a' && c <= 'f') ? c - 'a' + 10 : 99;
        if (d >= base) return false;
        if (m > (1ULL << 53) / (unsigned)base) return false;
        m = m * base + d;
        if (dot) frac++;
    }
    if (m >= (1ULL << 53)) return false;
    long long k = ex - frac;
    int pow2 = 0;
    for (int b = base; b > 1 && (b & 1) == 0; b >>= 1) pow2++;
    if ((1 << pow2) == base) {   // 2, 4, 8, 16: ldexp is exact
        out = std::ldexp((double)m, (int)(k * pow2));
        return std::isfinite(out);
    }
    if (k < 0) return false;     // 10#...# with a fraction: not exact here
    double v = (double)m;
    for (long long i = 0; i < k; i++) { v *= base; if (v >= kExactIntLimit) return false; }
    out = v;
    return true;
}

// The source text a constant spans, when it is a (signed) literal.
bool vhdl_real_source_literal(const UHDM::constant* c, double& out) {
    static std::map<std::string, std::vector<std::string>> files;
    if (c->VpiLineNo() != c->VpiEndLineNo() || c->VpiColumnNo() < 1 || c->VpiEndColumnNo() <= c->VpiColumnNo())
        return false;
    const std::string fn(c->VpiFile());
    auto it = files.find(fn);
    if (it == files.end()) {
        std::vector<std::string> lines;
        std::ifstream in(fn);
        for (std::string l; std::getline(in, l);) lines.push_back(l);
        it = files.emplace(fn, std::move(lines)).first;
    }
    const auto& lines = it->second;
    const size_t ln = c->VpiLineNo();
    if (ln < 1 || ln > lines.size()) return false;
    const std::string& line = lines[ln - 1];
    const size_t c0 = c->VpiColumnNo() - 1, n = c->VpiEndColumnNo() - c->VpiColumnNo();
    if (c0 + n > line.size()) return false;
    std::string t;
    for (char ch : line.substr(c0, n)) if (!std::isspace((unsigned char)ch)) t += ch;
    bool neg = false;
    if (!t.empty() && (t[0] == '-' || t[0] == '+')) { neg = t[0] == '-'; t = t.substr(1); }
    if (t.empty() || !std::isdigit((unsigned char)t[0])) return false;
    if (!parse_vhdl_real_literal(t, out)) return false;
    if (neg) out = -out;
    return true;
}


// The bounds of a REAL type or subtype (#5019): `subtype rs is real range 20.0
// downto 0.0` and `type ft is range -1.5 to 2.5` carry their range; a subtype
// with none (`subtype r2 is rs`) takes its alias's, and the predefined REAL,
// with no range of its own, is the whole double range, ascending (what GHDL
// and nvc give `real'right`).  False when a bound is not computed exactly.
static const UHDM::typespec* real_alias_of(const UHDM::typespec* ts) {
    auto rt = dynamic_cast<const UHDM::real_typespec*>(ts);
    return rt ? ts_of(rt->Typedef_alias()) : nullptr;
}

bool is_integral(double d) { return std::isfinite(d) && std::floor(d) == d; }

// |a - b| is too small for an approximate operand to decide.
bool too_close(double a, double b) {
    double scale = std::max({std::fabs(a), std::fabs(b), 1.0});
    return std::fabs(a - b) <= kApproxTol * scale;
}

}  // namespace

// The value of a VHDL constant / generic.  A generic of the instance being
// imported takes the instance's actual -- but an override is written in the
// PARENT's scope, where this evaluator cannot resolve names, so only a
// literal one is taken (`override_literal`).  Otherwise the declaration's.
const UHDM::any* UhdmImporter::vhdl_real_param_expr(const UHDM::parameter* p, bool& override_literal) {
    override_literal = false;
    if (!p) return nullptr;
    const std::string pn(p->VpiName());
    if (!p->VpiLocalParam())
        if (auto mi = dynamic_cast<const UHDM::instance*>(current_instance))
            if (mi->Param_assigns())
                for (auto pa : *mi->Param_assigns())
                    if (pa && pa->Lhs() && pa->Lhs()->VpiName() == pn && pa->Rhs()) {
                        if (pa->VpiOverriden()) override_literal = true;
                        return pa->Rhs();
                    }
    // the declaring scope: an instance, or a process / block (`begin`)
    if (auto sc = dynamic_cast<const UHDM::scope*>(p->VpiParent()))
        if (sc->Param_assigns())
            for (auto pa : *sc->Param_assigns())
                if (pa && pa->Lhs() == p && pa->Rhs()) return pa->Rhs();
    if (p->Expr()) return p->Expr();
    if (p->VpiParent() && p->VpiParent()->UhdmType() == uhdmparam_assign)
        return any_cast<const UHDM::param_assign*>(p->VpiParent())->Rhs();
    return nullptr;
}

// A literal: a REAL or INTEGER constant, possibly negated.
static bool vhdl_real_is_literal(const UHDM::any* e) {
    if (!e) return false;
    if (e->UhdmType() == uhdmconstant) return true;
    if (auto op = dynamic_cast<const UHDM::operation*>(e))
        if ((op->VpiOpType() == vpiMinusOp || op->VpiOpType() == vpiPlusOp ||
             // `real(reg'high)` in a generic map, the attribute folded to
             // its INTEGER value (tc917): the conversion of a literal.
             (op->VpiOpType() == vpiCastOp && op->Typespec() && op->Typespec()->Actual_typespec() &&
              op->Typespec()->Actual_typespec()->UhdmType() == uhdmreal_typespec)) &&
            op->Operands() && op->Operands()->size() == 1)
            return vhdl_real_is_literal((*op->Operands())[0]);
    return false;
}

bool UhdmImporter::vhdl_real_param_value(const UHDM::parameter* p, VhdlRealValue& out, int depth) {
    if (vhdl_real_eval_stack_.count(p)) return false;   // a cycle
    bool lit = false;
    const UHDM::any* x = vhdl_real_param_expr(p, lit);
    if (!x || (lit && !vhdl_real_is_literal(x))) return false;
    vhdl_real_eval_stack_.insert(p);
    bool ok = vhdl_real_eval(x, out, depth + 1);
    vhdl_real_eval_stack_.erase(p);
    return ok;
}

bool UhdmImporter::vhdl_real_eval(const UHDM::any* e, VhdlRealValue& out, int depth) {
    if (!e || depth > 64) return false;
    out = VhdlRealValue();
    auto as_real = [](VhdlRealValue& v) -> bool {
        if (v.is_real) return true;
        if (std::fabs((double)v.i) > kExactIntLimit) return false;
        v.d = (double)v.i; v.is_real = true;
        return true;
    };
    switch (e->UhdmType()) {
        case uhdmconstant: {
            auto c = any_cast<const UHDM::constant*>(e);
            std::string v(c->VpiValue());
            if (c->VpiConstType() == vpiRealConst || v.rfind("REAL:", 0) == 0) {
                // The source text: "REAL:%f" keeps 6 decimals.  A literal of
                // the source spans its own text; a REAL Surelog folded
                // (`real(x) * r` over a port x became 0.000000) does not,
                // and is not a value to trust.
                std::string_view dec = c->VpiDecompile();
                if (c->VpiLineNo() == c->VpiEndLineNo() &&
                    (size_t)(c->VpiEndColumnNo() - c->VpiColumnNo()) == dec.size()) {
                    if (!parse_vhdl_real_literal(std::string(dec), out.d)) return false;
                } else if (vhdl_real_source_literal(c, out.d)) {
                    // Surelog folded `-2.5` to "-2.500000": the source text
                    // is still the literal.
                } else if (!is_vhdl_source(c) && parse_vhdl_real_literal(std::string(dec), out.d)) {
                    // A SystemVerilog real (an SV parameter overriding a VHDL
                    // generic): Surelog's value, kept to 6 decimals -- the
                    // reading SV reals always have.  Not exact.
                    out.approx = true;
                } else {
                    return false;
                }
                out.is_real = true;
                vhdl_real_saw_real_ = true;
                return true;
            }
            if (c->VpiSize() == -1) return false;
            if (v.rfind("INT:", 0) == 0 || v.rfind("UINT:", 0) == 0 || v.rfind("DEC:", 0) == 0) {
                std::string d = v.substr(v.find(':') + 1);
                d.erase(std::remove(d.begin(), d.end(), '_'), d.end());
                if (d.empty() || d.size() > 18) return false;
                char* end = nullptr;
                out.i = std::strtoll(d.c_str(), &end, 10);
                return end && *end == '\0';
            }
            return false;
        }
        case uhdmref_obj: {
            auto r = any_cast<const UHDM::ref_obj*>(e);
            auto p = dynamic_cast<const UHDM::parameter*>(r->Actual_group());
            if (!p) return false;
            if (is_real_ts(ts_of(p->Typespec()))) {
                if (!vhdl_real_param_value(p, out, depth) || !as_real(out)) return false;
                vhdl_real_saw_real_ = true;
                return true;
            }
            // An INTEGER constant / generic: its value as read_uhdm has it,
            // when importing it needs no real arithmetic.
            const UHDM::typespec* pts = ts_of(p->Typespec());
            if (!pts || pts->UhdmType() != uhdmint_typespec) return false;
            const int hits0 = vhdl_real_hits_;
            bool saved_fcf = force_const_fold;
            force_const_fold = true;
            vhdl_param_import_depth_++;
            RTLIL::SigSpec s = import_expression(any_cast<const UHDM::expr*>(e));
            vhdl_param_import_depth_--;
            force_const_fold = saved_fcf;
            if (vhdl_real_hits_ > hits0) { vhdl_real_hits_ = hits0; return false; }
            if (s.size() == 0 || s.size() > 64 || !s.is_fully_const() || !s.is_fully_def()) return false;
            // INTEGER is 32 bits, a 64-bit one (`2**36`) keeps all of them,
            // a narrower one is a natural range.
            RTLIL::Const k = s.as_const();
            unsigned long long u = 0;
            for (int bit = 0; bit < k.size(); bit++)
                if (k[bit] == RTLIL::State::S1) u |= 1ULL << bit;
            if (k.size() == 32) out.i = (long long)(int32_t)(uint32_t)u;
            else out.i = (long long)u;
            return true;
        }
        case uhdmoperation: {
            auto op = any_cast<const UHDM::operation*>(e);
            auto ops = op->Operands();
            const int t = op->VpiOpType();
            const size_t n = ops ? ops->size() : 0;
            VhdlRealValue a, b;
            if (t == vpiCastOp) {
                if (n != 1 || !vhdl_real_eval((*ops)[0], a, depth + 1)) return false;
                const UHDM::typespec* ts = ts_of(op->Typespec());
                if (is_real_ts(ts)) {
                    if (!as_real(a)) return false;
                    vhdl_real_saw_real_ = true;
                    out = a;
                    return true;
                }
                if (!ts || ts->UhdmType() != uhdmint_typespec) return false;
                if (!a.is_real) { out = a; return true; }
                // VHDL: to the nearest integer, a half away from zero.
                double fl = std::floor(a.d);
                if (!std::isfinite(a.d)) return false;
                if (a.approx && too_close(a.d - fl, 0.5)) return false;
                double rd = std::round(a.d);
                if (std::fabs(rd) > 2147483647.0) return false;   // out of INTEGER's range
                out.i = (long long)rd;
                return true;
            }
            if (n == 1 && (t == vpiMinusOp || t == vpiPlusOp || t == vpiAbsOp)) {
                if (!vhdl_real_eval((*ops)[0], a, depth + 1)) return false;
                out = a;
                if (t == vpiMinusOp) { if (a.is_real) out.d = -a.d; else out.i = -a.i; }
                if (t == vpiAbsOp) { if (a.is_real) out.d = std::fabs(a.d); else out.i = a.i < 0 ? -a.i : a.i; }
                return true;
            }
            if (n != 2) return false;
            if (!vhdl_real_eval((*ops)[0], a, depth + 1) || !vhdl_real_eval((*ops)[1], b, depth + 1))
                return false;
            const bool cmp = t == vpiEqOp || t == vpiNeqOp || t == vpiLtOp || t == vpiLeOp ||
                             t == vpiGtOp || t == vpiGeOp;
            if (cmp) {
                if (a.is_real || b.is_real) {
                    if (!as_real(a) || !as_real(b)) return false;
                    if ((a.approx || b.approx) && too_close(a.d, b.d)) return false;
                    double x = a.d, y = b.d;
                    out.i = t == vpiEqOp ? x == y : t == vpiNeqOp ? x != y : t == vpiLtOp ? x < y
                          : t == vpiLeOp ? x <= y : t == vpiGtOp ? x > y : x >= y;
                } else {
                    long long x = a.i, y = b.i;
                    out.i = t == vpiEqOp ? x == y : t == vpiNeqOp ? x != y : t == vpiLtOp ? x < y
                          : t == vpiLeOp ? x <= y : t == vpiGtOp ? x > y : x >= y;
                }
                out.is_bool = true;
                return true;
            }
            if (t == vpiPowerOp) {
                // predefined `**`: INTEGER ** INTEGER, REAL ** INTEGER
                if (b.is_real) return false;
                if (!a.is_real) {
                    if (b.i < 0 || b.i > 62) return false;
                    long long r = 1;
                    for (long long k = 0; k < b.i; k++) {
                        if (std::llabs(r) > (1LL << 62) / std::max(1LL, std::llabs(a.i))) return false;
                        r *= a.i;
                    }
                    out.i = r;
                    return true;
                }
                if (std::llabs(b.i) > 1024) return false;
                double r = 1.0;
                for (long long k = 0; k < std::llabs(b.i); k++) r *= a.d;
                if (b.i < 0) r = 1.0 / r;
                out.d = r;
                out.is_real = true;
                // exact when every product is: an integral base and result
                out.approx = a.approx || !(is_integral(a.d) && is_integral(r) && std::fabs(r) < kExactIntLimit);
                if (b.i < 0) out.approx = true;
                return std::isfinite(r);
            }
            if (a.is_real || b.is_real) {
                if (!as_real(a) || !as_real(b)) return false;
                double r;
                switch (t) {
                    case vpiAddOp: r = a.d + b.d; break;
                    case vpiSubOp: r = a.d - b.d; break;
                    case vpiMultOp: r = a.d * b.d; break;
                    case vpiDivOp: if (b.d == 0.0) return false; r = a.d / b.d; break;
                    default: return false;
                }
                if (!std::isfinite(r)) return false;
                out.d = r;
                out.is_real = true;
                out.approx = a.approx || b.approx;
                return true;
            }
            long long x = a.i, y = b.i, r;
            switch (t) {
                case vpiAddOp: if (__builtin_add_overflow(x, y, &r)) return false; break;
                case vpiSubOp: if (__builtin_sub_overflow(x, y, &r)) return false; break;
                case vpiMultOp: if (__builtin_mul_overflow(x, y, &r)) return false; break;
                case vpiDivOp: if (y == 0) return false; r = x / y; break;   // toward zero
                default: return false;
            }
            out.i = r;
            return true;
        }
        case uhdmattribute_name: {
            // 'left / 'right / 'high / 'low of a REAL type or subtype.
            auto an = any_cast<const UHDM::attribute_name*>(e);
            const std::string a(an->VpiName());
            if (a != "left" && a != "right" && a != "high" && a != "low") return false;
            if (an->Arguments() && !an->Arguments()->empty()) return false;
            auto prt = dynamic_cast<const UHDM::ref_typespec*>(an->Prefix());
            const UHDM::typespec* ts = ts_of(prt);
            if (!is_real_ts(ts)) return false;
            VhdlRealValue l, r;
            for (int hop = 0; ts && hop < 16; hop++, ts = real_alias_of(ts)) {
                auto rt = dynamic_cast<const UHDM::real_typespec*>(ts);
                if (!rt) return false;
                if (rt->Ranges() && !rt->Ranges()->empty()) {
                    if (rt->Ranges()->size() != 1) return false;
                    const UHDM::range* rg = (*rt->Ranges())[0];
                    if (!vhdl_real_eval(rg->Left_expr(), l, depth + 1) || !as_real(l)) return false;
                    if (!vhdl_real_eval(rg->Right_expr(), r, depth + 1) || !as_real(r)) return false;
                    break;
                }
                if (!real_alias_of(ts)) {
                    // the predefined REAL: no range, no alias
                    std::string n(ts->VpiName());
                    std::transform(n.begin(), n.end(), n.begin(), ::tolower);
                    if (n != "real") return false;
                    l.d = -std::numeric_limits<double>::max();
                    r.d = std::numeric_limits<double>::max();
                    l.is_real = r.is_real = true;
                    break;
                }
            }
            if (!l.is_real || !r.is_real) return false;
            const bool asc = l.d < r.d;   // as the integer attributes read it
            out.is_real = true;
            out.approx = l.approx || r.approx;
            out.d = a == "left" ? l.d : a == "right" ? r.d
                  : a == "high" ? (asc ? r.d : l.d) : (asc ? l.d : r.d);
            vhdl_real_saw_real_ = true;
            return true;
        }
        case uhdmfunc_call: {
            // ieee.math_real, by its declaration (a use clause or a selected
            // name `ieee.math_real.ceil` bind the same function).
            auto fc = any_cast<const UHDM::func_call*>(e);
            const UHDM::function* f = fc->Function();
            if (!f) return false;
            std::string full(f->VpiFullName());
            if (full.rfind("ieee@math_real.", 0) != 0) return false;
            std::string fn(f->VpiName());
            std::transform(fn.begin(), fn.end(), fn.begin(), ::tolower);
            auto args = fc->Tf_call_args();
            const size_t n = args ? args->size() : 0;
            std::vector<VhdlRealValue> av(n);
            for (size_t k = 0; k < n; k++)
                if (!vhdl_real_eval((*args)[k], av[k], depth + 1)) return false;
            vhdl_real_saw_real_ = true;
            out.is_real = true;
            if (n == 0) {
                if (fn == "realmax") { out.d = std::numeric_limits<double>::max(); return true; }
                if (fn == "realmin") { out.d = std::numeric_limits<double>::min(); return true; }
                return false;
            }
            if (n == 1) {
                VhdlRealValue x = av[0];
                if (!as_real(x)) return false;
                double d = x.d;
                if (fn == "ceil" || fn == "floor" || fn == "trunc" || fn == "round") {
                    if (x.approx) {
                        // the step: an integer, or a half for round
                        double step = (fn == "round") ? std::floor(d) + 0.5 : std::round(d);
                        if (too_close(d, step)) return false;
                    }
                    out.d = fn == "ceil" ? std::ceil(d) : fn == "floor" ? std::floor(d)
                          : fn == "trunc" ? std::trunc(d) : std::round(d);   // half away from 0
                    return true;
                }
                if (fn == "sign") { out.d = d > 0 ? 1.0 : d < 0 ? -1.0 : 0.0; out.approx = x.approx && too_close(d, 0); return !out.approx; }
                if (fn == "sqrt") {
                    if (d < 0) return false;
                    out.d = std::sqrt(d);
                    out.approx = x.approx;
                    return true;
                }
                if (fn == "log2") {
                    if (!(d > 0) || !std::isfinite(d)) return false;
                    int ex = 0;
                    double m = std::frexp(d, &ex);
                    out.d = std::log2(d);
                    out.approx = x.approx || m != 0.5;   // exact only for a power of two
                    return true;
                }
                return false;
            }
            if (n == 2 && fn == "**") {
                // "**"(REAL, REAL), "**"(INTEGER, REAL)
                VhdlRealValue x = av[0], y = av[1];
                if (!as_real(x) || !as_real(y)) return false;
                if (x.d == 0.0 && y.d <= 0.0) return false;   // an error in math_real
                if (x.d < 0.0) return false;
                double r = std::pow(x.d, y.d);
                if (!std::isfinite(r)) return false;
                out.d = r;
                out.approx = true;
                // An integral power of an integral base is exact.
                if (!x.approx && !y.approx && is_integral(x.d) && is_integral(y.d) && y.d >= 0 && y.d <= 1024) {
                    double p = 1.0;
                    bool exact = true;
                    for (int k = 0; k < (int)y.d && exact; k++) {
                        p *= x.d;
                        if (p >= kExactIntLimit) exact = false;
                    }
                    if (exact) { out.d = p; out.approx = false; }
                }
                return true;
            }
            return false;
        }
        default:
            return false;
    }
}

// Does a VHDL expression tree hold a REAL: a real literal, a REAL constant, a
// conversion to REAL, a math_real call?
static bool vhdl_real_tree_rec(const UHDM::any* e, int d) {
    if (!e || d > 64) return false;
    switch (e->UhdmType()) {
        case uhdmconstant:
            return any_cast<const UHDM::constant*>(e)->VpiConstType() == vpiRealConst;
        case uhdmref_obj: {
            auto p = dynamic_cast<const UHDM::parameter*>(any_cast<const UHDM::ref_obj*>(e)->Actual_group());
            return p && is_real_ts(ts_of(p->Typespec()));
        }
        case uhdmattribute_name: {
            auto an = any_cast<const UHDM::attribute_name*>(e);
            return is_real_ts(ts_of(dynamic_cast<const UHDM::ref_typespec*>(an->Prefix())));
        }
        case uhdmfunc_call: {
            auto f = any_cast<const UHDM::func_call*>(e)->Function();
            return f && std::string_view(f->VpiFullName()).substr(0, 15) == "ieee@math_real.";
        }
        case uhdmoperation: {
            auto o = any_cast<const UHDM::operation*>(e);
            if (o->VpiOpType() == vpiCastOp && is_real_ts(ts_of(o->Typespec()))) return true;
            if (o->Operands())
                for (auto x : *o->Operands())
                    if (vhdl_real_tree_rec(x, d + 1)) return true;
            return false;
        }
        default:
            return false;
    }
}

bool vhdl_real_tree(const UHDM::any* e) { return is_vhdl_source(e) && vhdl_real_tree_rec(e, 0); }

// The INTEGER or BOOLEAN result of a VHDL expression that computes through
// REAL values (an integer() conversion, a comparison), folded exactly.
bool UhdmImporter::vhdl_real_fold(const UHDM::operation* op, RTLIL::SigSpec& result) {
    if (!op) return false;
    const int t = op->VpiOpType();
    const bool cmp = t == vpiEqOp || t == vpiNeqOp || t == vpiLtOp || t == vpiLeOp ||
                     t == vpiGtOp || t == vpiGeOp;
    if (t != vpiCastOp && !cmp) return false;
    if (t == vpiCastOp && is_real_ts(ts_of(op->Typespec()))) return false;
    // Cheap first: does the tree hold a REAL at all?
    if (!vhdl_real_tree(op)) return false;
    const bool saved_saw = vhdl_real_saw_real_;
    vhdl_real_saw_real_ = false;
    VhdlRealValue v;
    bool ok = vhdl_real_eval(op, v, 0);
    const bool saw = vhdl_real_saw_real_;
    vhdl_real_saw_real_ = saved_saw;
    if (!ok || !saw || v.is_real) return false;
    if (cmp) {
        result = RTLIL::SigSpec(v.i ? RTLIL::State::S1 : RTLIL::State::S0);
    } else {
        int w = get_width_from_typespec(ts_of(op->Typespec()), current_instance);
        if (w <= 0 || w > 64) w = 32;
        RTLIL::Const c((long long)v.i, w);
        c.flags |= RTLIL::CONST_FLAG_SIGNED;
        result = RTLIL::SigSpec(c);
    }
    uhdm_trace("UHDM: VHDL real arithmetic folded exactly at line %d: %lld (#2321)\n",
               (int)op->VpiLineNo(), (long long)v.i);
    return true;
}

// A VHDL REAL constant / generic whose value the evaluator computes: it has
// no bit-vector form, and the integer / boolean results computed from it
// are folded by vhdl_real_fold.  True when `p` is one.
bool UhdmImporter::vhdl_real_param_computable(const UHDM::any* param_obj) {
    auto p = dynamic_cast<const UHDM::parameter*>(param_obj);
    if (!p || !is_real_ts(ts_of(p->Typespec()))) return false;
    const bool saved_saw = vhdl_real_saw_real_;
    VhdlRealValue v;
    bool ok = vhdl_real_param_value(p, v, 0);
    vhdl_real_saw_real_ = saved_saw;
    return ok;
}

// ieee.fixed_pkg's to_sfixed / to_ufixed of a REAL the evaluator computes
// exactly (`to_sfixed(-0.000048, 0, -18)`, `to_sfixed(C, a)`): the constant
// the package body computes, bit for bit.  fixed_pkg is fixed_generic_pkg
// with fixed_round, fixed_saturate and 3 guard bits; another instance's
// defaults are not known here.  The body's bit loop subtracts powers of two
// (each step exact, Sterbenz), so it is the same loop in doubles here; then
// the two's complement of a negative value, then round_fixed (to nearest,
// ties to even on the guard bits) or a truncation.
bool UhdmImporter::vhdl_real_fixed_call(const UHDM::func_call* fc, RTLIL::SigSpec& result) {
    const UHDM::function* f = fc ? fc->Function() : nullptr;
    if (!f || !fc->Tf_call_args() || !f->Io_decls()) return false;
    std::string_view full = f->VpiFullName();
    if (full != "ieee@fixed_pkg.to_sfixed" && full != "ieee@fixed_pkg.to_ufixed") return false;
    const bool sgn = full == "ieee@fixed_pkg.to_sfixed";
    auto& args = *fc->Tf_call_args();
    auto& ios = *f->Io_decls();
    if (ios.empty() || args.empty() || args.size() > ios.size()) return false;
    // The REAL overload -- or the INTEGER one with a REAL actual: Surelog
    // binds `to_sfixed(-0.000048, 0, -18)` to `to_sfixed(arg : INTEGER,
    // ...)`; the literal's type selects the REAL one.
    const bool real_formal = is_real_ts(ts_of(ios[0]->Typespec()));
    const bool saved_saw = vhdl_real_saw_real_;
    VhdlRealValue av;
    bool ok = vhdl_real_eval(args[0], av, 0);
    vhdl_real_saw_real_ = saved_saw;
    if (!ok || av.approx || (!real_formal && !av.is_real)) return false;
    if (!av.is_real) { if (std::fabs((double)av.i) > kExactIntLimit) return false; av.d = (double)av.i; }
    const double arg = av.d;
    long long left = 0, right = 0;
    size_t k = 1;
    auto int_arg = [&](size_t j, long long& v) {
        VhdlRealValue x;
        const bool s0 = vhdl_real_saw_real_;
        bool good = j < args.size() && vhdl_real_eval(args[j], x, 0) && !x.is_real;
        vhdl_real_saw_real_ = s0;
        if (good) v = x.i;
        return good;
    };
    std::string f1(ios.size() > 1 ? ios[1]->VpiName() : "");
    std::transform(f1.begin(), f1.end(), f1.begin(), ::tolower);
    if (f1 == "size_res") {
        int l = 0, r = 0; bool s = false;
        if (args.size() < 2 || !vhdl_fixed_info(args[1], l, r, s) || s != sgn) return false;
        left = l; right = r; k = 2;
    } else if (f1 == "left_index") {
        if (!int_arg(1, left) || !int_arg(2, right)) return false;
        k = 3;
    } else {
        return false;
    }
    bool saturate = true, round = true;
    long long guard = 3;
    for (; k < args.size(); k++) {
        std::string fn(ios[k]->VpiName());
        std::transform(fn.begin(), fn.end(), fn.begin(), ::tolower);
        auto r = dynamic_cast<const UHDM::ref_obj*>(args[k]);
        std::string v(r ? r->VpiName() : "");
        std::transform(v.begin(), v.end(), v.begin(), ::tolower);
        // A default Surelog filled in names the package's generic: fixed_pkg's.
        if (v == "fixed_overflow_style" || v == "fixed_round_style" || v == "fixed_guard_bits") continue;
        if (fn == "guard_bits") { if (!int_arg(k, guard) || guard < 0 || guard > 64) return false; continue; }
        if (!r) return false;
        if (fn == "overflow_style" && (v == "fixed_saturate" || v == "fixed_wrap")) saturate = v == "fixed_saturate";
        else if (fn == "round_style" && (v == "fixed_round" || v == "fixed_truncate")) round = v == "fixed_round";
        else return false;
    }
    if (left < right || left - right > 4096 || left > 1000 || right < -1000) return false;   // NASF / NAUF: no value here
    const int W = (int)(left - right + 1);
    const long long xlo = right - guard;
    const long long xhi = sgn ? left + 1 : left;
    const int XW = (int)(xhi - xlo + 1);
    std::vector<bool> X(XW, false);   // X[i] is index xlo + i
    auto set_all = [&](std::vector<bool>& v, bool b) { std::fill(v.begin(), v.end(), b); };
    std::vector<bool> res(W, false);
    double presult;
    if (!sgn) {
        if (arg < 0.0) {
            // TO_UFIXED of a negative argument reports an error and returns 0
            return false;
        }
        presult = arg;
        if (presult >= std::ldexp(1.0, (int)(left + 1))) {
            if (saturate) { set_all(res, true); goto done; }
            presult = std::fmod(presult, std::ldexp(1.0, (int)(left + 1)));
        }
    } else {
        if (arg >= std::ldexp(1.0, (int)left) || arg < -std::ldexp(1.0, (int)left)) {
            if (saturate) {
                set_all(res, arg >= 0.0);
                res[W - 1] = arg < 0.0;   // 0111.. or 1000..
                goto done;
            }
            presult = std::fmod(std::fabs(arg), std::ldexp(1.0, (int)(left + 1)));
        } else {
            presult = std::fabs(arg);
        }
    }
    for (long long i = xhi; i >= xlo; i--) {
        double p = std::ldexp(1.0, (int)i);
        if (presult >= p) { X[i - xlo] = true; presult -= p; }
    }
    if (sgn && arg < 0.0) {   // -X, two's complement in XW bits
        bool carry = true;
        for (int i = 0; i < XW; i++) {
            bool b = !X[i];
            X[i] = b != carry;
            carry = b && carry;
        }
    }
    {
        // arg part: indices right..left, remainder: right-1 .. right-guard
        for (int i = 0; i < W; i++) res[i] = X[(right + i) - xlo];
        if (guard > 0 && round) {
            const int g = (int)guard;
            auto rem = [&](int j) { return (bool)X[j]; };   // j: 0 .. g-1 are the remainder bits
            bool rounds = false;
            if (g > 1) {
                if (rem(g - 1)) {
                    bool any = false;
                    for (int j = 0; j < g - 1; j++) any = any || rem(j);
                    rounds = res[0] || any;
                }
            } else {
                rounds = res[0] && rem(0);
            }
            if (rounds) {
                std::vector<bool> orig = res;
                bool carry = true;
                for (int i = 0; i < W; i++) {
                    bool b = res[i];
                    res[i] = b != carry;
                    carry = b && carry;
                }
                bool ovf;
                if (!sgn) {
                    ovf = carry;
                } else {
                    // arg'high /= new top bit, and the sum is not zero
                    bool any = orig[W - 1] != carry;   // the sign-extension bit of the sum
                    for (int i = 0; i < W; i++) any = any || res[i];
                    ovf = (orig[W - 1] != res[W - 1]) && any;
                }
                if (ovf && saturate) {
                    if (!sgn) set_all(res, true);
                    else { set_all(res, !orig[W - 1]); res[W - 1] = orig[W - 1]; }
                }
            }
        }
    }
done:
    {
        RTLIL::Const c(RTLIL::State::S0, W);
        for (int i = 0; i < W; i++) c.set(i, res[i] ? RTLIL::State::S1 : RTLIL::State::S0);
        result = RTLIL::SigSpec(c);
    }
    uhdm_trace("UHDM: %s of a REAL folded exactly at line %d (#2321)\n",
               sgn ? "to_sfixed" : "to_ufixed", (int)fc->VpiLineNo());
    return true;
}

// A REAL value that reaches the bit-vector importer -- a REAL constant, a
// conversion to REAL of a value that is not a compile-time constant --
// was read as an integer: `real(x) > r` compared x with r's rounded bits.
// Inside a parameter's value (or a compile-time call) it is counted like a
// REAL call (#2313): the parameter is refused if the design reads it.
// Elsewhere it is a placeholder, and the read fails if the design reads
// what it computes.
RTLIL::SigSpec UhdmImporter::vhdl_real_unmodelled(const UHDM::any* src, const std::string& what) {
    if (feval_active_ || vhdl_param_import_depth_ > 0 || !module) {
        if (vhdl_real_hits_++ == 0 || vhdl_real_first_.empty()) vhdl_real_first_ = what;
        if (feval_active_) feval_unsupported_ = true;
        return RTLIL::SigSpec(RTLIL::State::Sx, 64);
    }
    return sim_only_placeholder(64, what, src, "#2313");
}

// A REAL constant whose value is the source's own literal (`1.5`, `-2.5`),
// not one Surelog computed and printed with 6 decimals.
bool vhdl_real_const_is_literal(const UHDM::any* a) {
    auto c = dynamic_cast<const UHDM::constant*>(a);
    if (!c) return false;
    if (!is_vhdl_source(c)) return true;   // a SystemVerilog value: as SV reads it
    std::string_view dec = c->VpiDecompile();
    if (c->VpiLineNo() == c->VpiEndLineNo() &&
        (size_t)(c->VpiEndColumnNo() - c->VpiColumnNo()) == dec.size())
        return true;
    double d = 0;
    return vhdl_real_source_literal(c, d);
}

// A REAL constant / generic read as a bit vector that is NOT a literal: its
// value is computed (#2321).  A literal one keeps the reading it always had.
bool UhdmImporter::vhdl_real_param_is_computed(const UHDM::any* a) {
    auto p = dynamic_cast<const UHDM::parameter*>(a);
    if (!p || !vhdl_real_typed_param(p)) return false;
    bool lit = false;
    const UHDM::any* x = vhdl_real_param_expr(p, lit);
    if (!x) return true;
    if (auto op = dynamic_cast<const UHDM::operation*>(x);
        op && (op->VpiOpType() == vpiMinusOp || op->VpiOpType() == vpiPlusOp) &&
        op->Operands() && op->Operands()->size() == 1)
        x = (*op->Operands())[0];
    return !vhdl_real_const_is_literal(x);
}

bool vhdl_real_typed_param(const UHDM::any* a) {
    auto p = dynamic_cast<const UHDM::parameter*>(a);
    return p && is_vhdl_source(p) && is_real_ts(ts_of(p->Typespec()));
}

bool vhdl_real_cast(const UHDM::operation* op) {
    return op && op->VpiOpType() == vpiCastOp && is_real_ts(ts_of(op->Typespec())) && is_vhdl_source(op);
}

YOSYS_NAMESPACE_END
