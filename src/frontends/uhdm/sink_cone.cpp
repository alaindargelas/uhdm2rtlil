/*
 * The sink cone of a module: which wires feed what the design can observe.
 *
 * read_uhdm uses it at the end of the read (check_sim_only_writes): a value
 * the reader could not build -- simulation-only state (#2190, #2248, #2249)
 * or a compile-time evaluation that came out X (#2305) -- is an X
 * placeholder wire, and the read is refused when the placeholder is in the
 * backward cone of a sink.  Every port of a child instance is a sink there:
 * the read has not run `hierarchy`, so the child's port directions and its
 * paramod are not settled, and treating its ports as observed is the safe
 * approximation (CLAUDE.md, "DO NOT try to X-fill undriven nets inside
 * read_uhdm").  `through_instances` follows a child instead, for a pass run
 * after `hierarchy`.
 *
 * Wire granularity: a wire is in the cone when any of its bits feeds a sink
 * (conservative: a partly-fed wire counts whole).  A cell computes each of its
 * outputs from all of its inputs; a process action's target depends on its
 * own value and on the conditions of the switches it sits under (#2248).
 */

#include "uhdm2rtlil.h"

USING_YOSYS_NAMESPACE

YOSYS_NAMESPACE_BEGIN

static void sig_wires(const RTLIL::SigSpec& sig, pool<RTLIL::Wire*>& out) {
    for (auto& c : sig.chunks())
        if (c.wire) out.insert(c.wire);
}

void build_sink_cone_graph(RTLIL::Module* m, const SinkConeOptions& opt, SinkConeGraph& g) {
    auto sink = [&](const RTLIL::SigSpec& sig) { sig_wires(sig, g.sinks); };
    auto edge = [&](const pool<RTLIL::Wire*>& to, const pool<RTLIL::Wire*>& from) {
        for (auto t : to)
            for (auto f : from) g.feeds[t].insert(f);
    };
    RTLIL::Design* design = m->design;
    for (auto c : m->cells()) {
        pool<RTLIL::Wire*> in, out;
        const bool known = yosys_celltypes.cell_known(c->type);
        if (!known) {
            RTLIL::Module* def = (opt.through_instances && design) ? design->module(c->type) : nullptr;
            if (!opt.through_instances) {
                // A child instance: its ports reach the design.
                for (auto& [port, sig] : c->connections()) sink(sig);
                continue;
            }
            // Through the instance: each output (or inout) of the child is
            // computed from all of its inputs.  A child with no definition
            // here (a blackbox) has ports of unknown direction: every port
            // feeds every other one.
            for (auto& [port, sig] : c->connections()) {
                RTLIL::Wire* pw = def ? def->wire(port) : nullptr;
                const bool is_in = !pw || pw->port_input || !pw->port_output;
                const bool is_out = !pw || pw->port_output;
                if (is_in) sig_wires(sig, in);
                if (is_out) sig_wires(sig, out);
            }
            edge(out, in);
            continue;
        }
        for (auto& [port, sig] : c->connections()) {
            if (yosys_celltypes.cell_output(c->type, port)) sig_wires(sig, out);
            else sig_wires(sig, in);
        }
        // A report is no hardware.  An assertion is a sink only when asked
        // for: a testbench's `assert runner ...` over bookkeeping does not
        // make a simulation-only value a design read (#2253), but an
        // assertion over a compile-time fold that came out X checks nothing
        // (#2305).
        if (c->type == ID($print)) continue;
        if (c->type.in(ID($check), ID($assert), ID($assume), ID($cover), ID($live), ID($fair))) {
            if (opt.checks_are_sinks)
                for (auto w : in) g.sinks.insert(w);
            continue;
        }
        // Any other cell without an output ($memwr, ...) is a sink.
        if (out.empty()) for (auto w : in) g.sinks.insert(w);
        else edge(out, in);
    }
    for (auto& [l, r] : m->connections()) {
        pool<RTLIL::Wire*> lw, rw;
        sig_wires(l, lw);
        sig_wires(r, rw);
        edge(lw, rw);
    }
    // A process action's target depends on its own value and on the
    // conditions of the switches it sits under, not on everything the
    // process reads (#2248: `dbg <= r.all; z <= a;` in one process made the
    // allocator reach the output `z`).  A value threaded through a wire the
    // process also writes is followed through that wire's own actions.
    for (auto& [name, proc] : m->processes) {
        std::function<void(const RTLIL::CaseRule*, pool<RTLIL::Wire*>)> walk_case =
            [&](const RTLIL::CaseRule* cr, pool<RTLIL::Wire*> cond) {
                for (auto& cmp : cr->compare) sig_wires(cmp, cond);
                for (auto& [l, r] : cr->actions) {
                    pool<RTLIL::Wire*> lw, rw = cond;
                    sig_wires(l, lw);
                    sig_wires(r, rw);
                    edge(lw, rw);
                }
                for (auto sw : cr->switches) {
                    pool<RTLIL::Wire*> c2 = cond;
                    sig_wires(sw->signal, c2);
                    for (auto c : sw->cases) walk_case(c, c2);
                }
            };
        walk_case(&proc->root_case, {});
        for (auto sy : proc->syncs) {
            pool<RTLIL::Wire*> trig;
            sig_wires(sy->signal, trig);
            for (auto& [l, r] : sy->actions) {
                pool<RTLIL::Wire*> lw, rw = trig;
                sig_wires(l, lw);
                sig_wires(r, rw);
                edge(lw, rw);
            }
            for (auto& mw : sy->mem_write_actions) {
                pool<RTLIL::Wire*> rw = trig;
                sig_wires(mw.address, rw);
                sig_wires(mw.data, rw);
                sig_wires(mw.enable, rw);
                for (auto w : rw) g.sinks.insert(w);
            }
        }
    }
    for (auto w : m->wires())
        if (w->port_output) g.sinks.insert(w);
}

// The wires `seeds` are computed from, `seeds` included.
pool<RTLIL::Wire*> sink_cone_backward(const SinkConeGraph& g, const pool<RTLIL::Wire*>& seeds) {
    pool<RTLIL::Wire*> seen = seeds;
    std::vector<RTLIL::Wire*> todo(seeds.begin(), seeds.end());
    while (!todo.empty()) {
        RTLIL::Wire* w = todo.back();
        todo.pop_back();
        auto it = g.feeds.find(w);
        if (it == g.feeds.end()) continue;
        for (auto f : it->second)
            if (seen.insert(f).second) todo.push_back(f);
    }
    return seen;
}

YOSYS_NAMESPACE_END
