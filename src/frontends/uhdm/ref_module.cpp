/*
 * Module instance handling via ref_module
 */

#include "uhdm2rtlil.h"

YOSYS_NAMESPACE_BEGIN

// Whether the design defines an entity or module of the ref_module's name,
// in any library.
bool UhdmImporter::vhdl_ref_module_defined(const UHDM::ref_module* rm) {
    std::string dn(rm->VpiDefName());
    if (auto at = dn.find('@'); at != std::string::npos) dn = dn.substr(at + 1);
    auto lower = [](std::string x) { for (auto& c : x) c = (char)tolower((unsigned char)c); return x; };
    std::string ldn = lower(dn);
    if (uhdm_design && uhdm_design->AllModules())
        for (auto m : *uhdm_design->AllModules()) {
            if (!m) continue;
            std::string mn(m->VpiDefName());
            if (auto at = mn.find('@'); at != std::string::npos) mn = mn.substr(at + 1);
            if (lower(mn) == ldn) return true;
        }
    return false;
}

// A VHDL instance of a COMPONENT that nothing binds (`PLL_inst : EHXPLLL`, a
// vendor primitive whose library is not read: GhdlGna issue1926 ecp5pll,
// #2426).  Surelog leaves it a ref_module whose actual is a module_inst of
// the component, parented by the ref_module itself, with the generic map as
// its param_assigns.  It is kept as a cell of a blackbox module named after
// the component: ports from the ref_module's ports (direction, and the width
// of their type), parameters from the static generic values, and a warning
// naming it.  Without it the instance was dropped and its outputs had no
// driver.
void UhdmImporter::vhdl_blackbox_unbound_component(const UHDM::module_inst* parent, const UHDM::ref_module* rm) {
    if (!rm || !parent || !is_vhdl_source(rm)) return;
    auto ag = dynamic_cast<const UHDM::module_inst*>(rm->Actual_group());
    if (ag && ag->VpiParent() != rm) return;   // bound: imported through the hierarchy
    // An entity or module of the component's name, in any library, binds it
    // (default binding, `sv_top_vhdl_lib_map`'s mapped library): only an
    // instance whose name the design defines nowhere is unbound.
    if (vhdl_ref_module_defined(rm)) return;
    // No actual at all: an entity instantiation (`dut: entity work.rom01`,
    // or a component nobody declared) whose entity is not in the design.  A
    // bound instance has no actual either, but it is one of the parent's
    // elaborated children (in a generate scope, perhaps).
    if (!ag) {
        if (rm->Actual_group()) return;
        std::string in(rm->VpiName());
        bool child = false;
        std::function<void(const UHDM::VectorOfmodule_inst*, const UHDM::VectorOfgen_scope_array*, int)> look =
            [&](const UHDM::VectorOfmodule_inst* ms, const UHDM::VectorOfgen_scope_array* gas, int d) {
                if (child || d > 32) return;
                if (ms)
                    for (auto m : *ms)
                        if (m && std::string(m->VpiName()) == in) { child = true; return; }
                if (gas)
                    for (auto a : *gas)
                        if (a && a->Gen_scopes())
                            for (auto g : *a->Gen_scopes()) look(g->Modules(), g->Gen_scope_arrays(), d + 1);
            };
        look(parent->Modules(), parent->Gen_scope_arrays(), 0);
        if (child) return;
    }
    std::string comp(rm->VpiDefName());
    if (auto at = comp.find('@'); at != std::string::npos) comp = comp.substr(at + 1);
    if (comp.empty()) return;
    // The cell's name: the instance's path below the parent (`gen[0].u_prim`).
    std::string pfull(parent->VpiFullName()), afull(ag ? std::string(ag->VpiFullName()) : std::string());
    std::string cname = std::string(rm->VpiName());
    if (!pfull.empty() && afull.size() > pfull.size() + 1 && afull.compare(0, pfull.size() + 1, pfull + ".") == 0)
        cname = afull.substr(pfull.size() + 1);
    if (module->cell(RTLIL::escape_id(cname))) return;
    // A generate iteration's ports read its constants (`a(k)`): import them
    // in that gen_scope.
    const UHDM::scope* gs = nullptr;
    if (auto dot = cname.rfind('.'); dot != std::string::npos) {
        std::string want = pfull + "." + cname.substr(0, dot);
        std::function<void(const UHDM::VectorOfgen_scope_array*)> find = [&](const UHDM::VectorOfgen_scope_array* v) {
            if (!v || gs) return;
            for (auto a : *v) {
                if (!a || !a->Gen_scopes()) continue;
                for (auto g : *a->Gen_scopes()) {
                    if (gs) return;
                    if (std::string(g->VpiFullName()) == want) { gs = g; return; }
                    find(g->Gen_scope_arrays());
                }
            }
        };
        find(parent->Gen_scope_arrays());
    }
    const UHDM::scope* saved_scope = current_scope;
    if (gs) current_scope = gs;

    RTLIL::IdString type = uid(RTLIL::escape_id(comp));
    RTLIL::Module* bb = design->module(type);
    if (bb && !bb->get_bool_attribute(ID::blackbox)) {   // an entity of that name after all
        current_scope = saved_scope;
        return;
    }
    RTLIL::Cell* cell = module->addCell(uid(RTLIL::escape_id(cname)), type);
    add_src_attribute(cell->attributes, rm);
    bool new_bb = !bb, bb_ports_added = false;
    if (new_bb) {
        bb = design->addModule(type);
        bb->set_bool_attribute(ID::blackbox);
    }
    if (rm->Ports()) {
        int pidx = 0;
        for (auto port : *rm->Ports()) {
            pidx++;
            std::string pn(port->VpiName());
            // A positional port map with nothing to name the ports:
            // `$1`, `$2`, ... as for a Verilog blackbox.
            if (pn.empty()) pn = "$" + std::to_string(pidx);
            RTLIL::SigSpec actual;
            if (auto hc = dynamic_cast<const UHDM::expr*>(port->High_conn());
                hc && !(hc->UhdmType() == uhdmoperation &&
                        any_cast<const UHDM::operation*>(port->High_conn())->VpiOpType() == vpiNullOp))
                actual = import_expression(hc);
            int w = 0;
            if (port->Typespec() && port->Typespec()->Actual_typespec())
                w = get_width_from_typespec(port->Typespec()->Actual_typespec(), current_instance);
            if (w <= 0) w = actual.size();
            if (w <= 0) w = 1;
            RTLIL::IdString pid = uid(RTLIL::escape_id(pn));
            RTLIL::Wire* pw = bb->wire(pid);
            if (!pw) {
                // A component declared again with other ports (nvc
                // elab/mixed1's mod1, one per block) adds them.
                pw = bb->addWire(pid, w);
                int d = port->VpiDirection();
                pw->port_input = d == vpiInput || d == vpiInout;
                pw->port_output = d == vpiOutput || d == vpiInout;
                if (!pw->port_input && !pw->port_output) pw->port_input = pw->port_output = true;
                bb_ports_added = true;
            }
            if (!actual.empty()) {
                bool out = pw->port_output && !pw->port_input;
                if (actual.size() > pw->width) actual = actual.extract(0, pw->width);
                if (actual.size() < pw->width) {
                    // An output's bits with no actual drive nothing.
                    if (out) actual.append(RTLIL::SigSpec(module->addWire(NEW_ID, pw->width - actual.size())));
                    else actual.extend_u0(pw->width);
                }
                if (out && !actual.is_wire()) {
                    // An output actual that is not a signal (an index out of
                    // range, `s1(0)` of a (1 to 6) array, reads as x):
                    // those bits drive nothing.
                    RTLIL::SigSpec fixed;
                    for (auto& b : actual.bits())
                        fixed.append(b.wire ? RTLIL::SigSpec(b) : RTLIL::SigSpec(module->addWire(NEW_ID)));
                    actual = fixed;
                }
                cell->setPort(pid, actual);
            }
        }
    }
    if (bb_ports_added) bb->fixup_ports();
    // The generic map: static values only.
    std::vector<std::string> nonstatic;
    if (ag && ag->Param_assigns())
        for (auto pa : *ag->Param_assigns()) {
            auto lhs = pa->Lhs();
            auto rhs = dynamic_cast<const UHDM::expr*>(pa->Rhs());
            if (!lhs || !rhs) continue;
            std::string gn(lhs->VpiName());
            if (gn.empty()) continue;
            RTLIL::SigSpec v = rhs->UhdmType() == uhdmconstant ? import_expression(rhs) : RTLIL::SigSpec();
            if (v.empty() || !v.is_fully_const()) { nonstatic.push_back(gn); continue; }
            RTLIL::IdString gid = uid(RTLIL::escape_id(gn));
            bb->avail_parameters(gid);
            RTLIL::Const c = v.as_const();
            if (c.size() > 32 && v.extract(32, c.size() - 32).is_fully_zero()) c = RTLIL::Const(c.as_int(), 32);
            cell->setParam(gid, c);
        }
    // A generic the model gives no value at all (a generic map actual it
    // did not evaluate: ecp5pll's `CLKI_DIV => params.refclk_div`).
    if (ag && ag->Parameters())
        for (auto pa : *ag->Parameters()) {
            std::string gn(pa->VpiName());
            if (gn.empty() || cell->hasParam(uid(RTLIL::escape_id(gn)))) continue;
            if (std::find(nonstatic.begin(), nonstatic.end(), gn) == nonstatic.end()) nonstatic.push_back(gn);
        }
    current_scope = saved_scope;
    std::string f(rm->VpiFile());
    if (auto sl = f.rfind('/'); sl != std::string::npos) f = f.substr(sl + 1);
    std::string ns;
    for (auto& n : nonstatic) ns += (ns.empty() ? "" : ", ") + n;
    log_warning("%s:%d: instance '%s' of component '%s' is bound to no entity or module (Surelog: \"Cannot find a "
                "module definition\"); it is kept as a cell of the blackbox module '%s' (#2426)%s%s%s\n",
                f.c_str(), (int)rm->VpiLineNo(), cname.c_str(), comp.c_str(), comp.c_str(),
                ag ? "" : "; no declaration gives its ports a direction, so they are inout",
                ns.empty() ? "" : "; generics with no static value are left out: ", ns.c_str());
}

// Import a module instance from ref_module
void UhdmImporter::import_ref_module(const ref_module* ref_mod) {
    if (!ref_mod) return;
    
    // Get instance name from ref_module
    std::string inst_name = std::string(ref_mod->VpiName());
    
    // Get module name from ref_module
    std::string base_module_name = std::string(ref_mod->VpiDefName());
    
    // Strip work@ prefix if present
    if (base_module_name.find("work@") == 0) {
        base_module_name = base_module_name.substr(5);
    }
    
    // Collect parameters from the ref_module
    std::map<std::string, RTLIL::Const> params;
    
    // Check if the ref_module has an actual_group that contains parameters
    if (ref_mod->Actual_group()) {
        if (mode_debug) {
            log("  Found actual_group, investigating for parameters\n");
            log("  Actual_group UhdmType: %d\n", ref_mod->Actual_group()->UhdmType());
            log("  Actual_group VpiType: %d\n", ref_mod->Actual_group()->VpiType());
        }
        
        // Try to cast to different UHDM types to find parameters
        // actual_group might contain param_assign objects
        try {
            if (ref_mod->Actual_group()) {
                // Check if it's a param_assign or contains param_assigns
                if (mode_debug) {
                    log("  Investigating actual_group for param_assigns...\n");
                }
            }
        } catch (...) {
            if (mode_debug)
                log("  Exception while investigating actual_group\n");
        }
    }
    
    // For now, create a debug log to see what's happening
    if (mode_debug) {
        log("  Instance: %s, Module: %s, Has Actual_group: %s\n", 
            inst_name.c_str(), base_module_name.c_str(), 
            ref_mod->Actual_group() ? "yes" : "no");
    }
    
    // Try to infer parameter values from connected signal widths
    // Store port connections for later processing
    std::vector<std::pair<std::string, const any*>> port_connections;
    
    // We'll generate the module name after inferring parameters
    std::string module_name = base_module_name;
    
    if (mode_debug)
        log("  Importing instance: %s of %s\n", inst_name.c_str(), module_name.c_str());

    // The hierarchy-traversal path may have already created a cell for this
    // instance from `module_inst::Modules()`.  Skip — adding a second cell
    // with the same name asserts in RTLIL's add hooks.
    if (module->cell(RTLIL::escape_id(inst_name))) {
        if (mode_debug)
            log("  Cell '%s' already exists, skipping ref_module import\n",
                inst_name.c_str());
        return;
    }

    RTLIL::Cell* cell = module->addCell(new_id(inst_name), RTLIL::escape_id(module_name));
    add_src_attribute(cell->attributes, ref_mod);
    // Mark as not-yet-elaborated so Yosys's hierarchy pass treats this the
    // same as the Verilog frontend's output (matches `module_not_derived`
    // attribute on cells whose target module hasn't been derived yet).
    cell->attributes[uid(RTLIL::escape_id("module_not_derived"))] = RTLIL::Const(1);
    
    // Import port connections from ref_module and infer parameter widths
    int inferred_width = 1; // default
    
    if (ref_mod->Ports()) {
        int positional_port_idx = 0;
        for (auto port : *ref_mod->Ports()) {
            positional_port_idx++;
            std::string port_name = std::string(port->VpiName());
            // Blackbox cells with positional args (e.g.
            // `unknown u(~i, w);` in yosys/tests/various/abc9.v) get
            // ports with no VpiName.  Use `$<index>` so each unnamed
            // port stays distinct and Yosys doesn't crash on empty
            // IdStrings during the design check.
            if (port_name.empty()) {
                port_name = "$" + std::to_string(positional_port_idx);
            }

            // Get the actual connection (high_conn)
            if (port->High_conn()) {
                // First, check if the target port is an interface port by looking at the module definition
                RTLIL::Module* target_module = design->module(RTLIL::escape_id(module_name));
                if (target_module) {
                    RTLIL::Wire* target_port = target_module->wire(RTLIL::escape_id(port_name));
                    if (target_port && target_port->attributes.count(uid(RTLIL::escape_id("interface_port")))) {
                        if (mode_debug)
                            uhdm_trace("    Skipping interface port connection: %s (marked as interface_port)\n", port_name.c_str());
                        continue;
                    }
                }
                
                // Also check if this is an interface port connection by type
                if (dynamic_cast<const UHDM::hier_path*>(port->High_conn())) {
                    // Interface ports don't get connected directly
                    // The individual signals within the interface are connected separately
                    if (mode_debug)
                        uhdm_trace("    Skipping interface port connection: %s (hier_path type)\n", port_name.c_str());
                    continue;
                }

                // An explicitly EMPTY named port connection (`.tcb_xen()`) is a
                // `vpiNullOp` operation: leave the port unconnected rather than
                // importing the null op (which warns "Unsupported operation
                // type: 36").  rp32 SoC r5p_mouse `.tcb_xen()` unused output.
                if (port->High_conn()->UhdmType() == uhdmoperation &&
                    any_cast<const UHDM::operation*>(port->High_conn())->VpiOpType() == vpiNullOp) {
                    if (mode_debug)
                        uhdm_trace("    Port %s has an empty connection (.%s()); leaving unconnected\n",
                            port_name.c_str(), port_name.c_str());
                    continue;
                }

                RTLIL::SigSpec actual_sig = import_expression(any_cast<const expr*>(port->High_conn()));
                cell->setPort(RTLIL::escape_id(port_name), actual_sig);
                
                // Infer width from the first port
                if (inferred_width == 1) {
                    inferred_width = actual_sig.size();
                }
                
                if (mode_debug)
                    uhdm_trace("    Connected port %s (width=%d)\n", port_name.c_str(), actual_sig.size());
            }
        }
    }
    
    // Store parameterization info for later processing 
    if (inferred_width > 1) {
        cell->setParam(RTLIL::escape_id("WIDTH"), RTLIL::Const(inferred_width, 32));
        if (mode_debug)
            uhdm_trace("    Set WIDTH parameter to %d (will create parameterized module later)\n", inferred_width);
    }
}

YOSYS_NAMESPACE_END