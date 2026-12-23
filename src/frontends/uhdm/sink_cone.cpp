/*
 * The sink cone of a module: which wires feed what the design can observe.
 *
 * One analysis, two users:
 *
 *  - read_uhdm, at the end of the read (check_sim_only_writes): a value the
 *    reader could not build -- simulation-only state (#2190, #2248, #2249) or
 *    a compile-time evaluation that came out X (#2305) -- is an X placeholder
 *    wire.  The read is refused when the placeholder is in the backward cone
 *    of a sink.  Every port of a child instance is a sink there: the read
 *    has not run `hierarchy`, so the child's port directions and its paramod
 *    are not settled, and treating its ports as observed is the safe
 *    approximation (CLAUDE.md, "DO NOT try to X-fill undriven nets inside
 *    read_uhdm").
 *
 *  - the uhdm_poison pass (#2294), run by the user AFTER the read (after
 *    `hierarchy` and `proc`): under `read_uhdm -simonly-poison` a refused
 *    simulation-only value is a poison cell instead of a refusal, and
 *    the pass follows it through the hierarchy to the top's output ports.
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

// The wires computed from `seeds`, `seeds` included.
static pool<RTLIL::Wire*> sink_cone_forward(const dict<RTLIL::Wire*, pool<RTLIL::Wire*>>& fanout,
                                            const pool<RTLIL::Wire*>& seeds) {
    pool<RTLIL::Wire*> seen = seeds;
    std::vector<RTLIL::Wire*> todo(seeds.begin(), seeds.end());
    while (!todo.empty()) {
        RTLIL::Wire* w = todo.back();
        todo.pop_back();
        auto it = fanout.find(w);
        if (it == fanout.end()) continue;
        for (auto t : it->second)
            if (seen.insert(t).second) todo.push_back(t);
    }
    return seen;
}

// uhdm_poison (#2294): resolve the poison cells `read_uhdm -simonly-poison`
// leaves where a simulation-only value is read: instances of a blackbox
// `uhdm_poison_w<width>` carrying a `uhdm_poison` attribute that names the
// construct and its issue.
struct UhdmPoisonPass : public Pass {
    UhdmPoisonPass() : Pass("uhdm_poison", "report the outputs a simulation-only value reaches (read_uhdm -simonly-poison)") {}

    void help() override {
        log("\n");
        log("    uhdm_poison [-require-outputs <name>[,<name>...]]\n");
        log("\n");
        log("Under `read_uhdm -simonly-poison`, a simulation-only value the design reads\n");
        log("(a run-time 'image or to_string, `now`, an access-type allocator, ...) is\n");
        log("not a read error: it is the output of a poison cell (an instance of the\n");
        log("blackbox uhdm_poison_w<width>).  Run this pass\n");
        log("after `hierarchy` and `proc`.  It follows each poison cell through the\n");
        log("hierarchy to the output ports of the top module(s), warns for each output it\n");
        log("reaches (naming the construct and its issue), then replaces the cells by an\n");
        log("undefined (x) driver.\n");
        log("\n");
        log("The pass fails if the value reaches a REQUIRED output: those listed with\n");
        log("-require-outputs (here or on read_uhdm; this pass's list wins), or every\n");
        log("output of the top when no list is given.\n");
        log("\n");
        log("Until this pass runs the poison cells stay in the netlist, and the\n");
        log("passes that need a model of every cell (sat, abc, ...) refuse them: an\n");
        log("output computed from a simulation-only value is never silently X.\n");
        log("\n");
    }

    void execute(std::vector<std::string> args, RTLIL::Design* design) override {
        log_header(design, "Executing UHDM_POISON pass.\n");
        bool have_list = false;
        pool<std::string> required;
        auto add_list = [&](const std::string& s) {
            have_list = true;
            std::string cur;
            for (char ch : s + ",") {
                if (ch == ',' || ch == ' ') {
                    if (!cur.empty()) required.insert(RTLIL::unescape_id(cur));
                    cur.clear();
                } else
                    cur += ch;
            }
        };
        size_t argidx = 1;
        for (; argidx < args.size(); argidx++) {
            if (args[argidx] == "-require-outputs" && argidx + 1 < args.size()) {
                add_list(args[++argidx]);
                continue;
            }
            break;
        }
        extra_args(args, argidx, design, false);

        // The poison cells, and the list read_uhdm recorded on them.
        std::vector<std::pair<RTLIL::Module*, RTLIL::Cell*>> cells;
        for (auto m : design->modules())
            for (auto c : m->cells())
                if (c->has_attribute(design->twines().add("\\uhdm_poison"))) {
                    cells.push_back({m, c});
                    if (!have_list && c->has_attribute(design->twines().add("\\uhdm_require_outputs"))) {
                        add_list(c->get_string_attribute(design->twines().add("\\uhdm_require_outputs")));
                        have_list = true;
                    }
                }
        if (cells.empty()) {
            log("No poison cells.\n");
            return;
        }

        // Per module: the wires each wire feeds, through child instances.
        dict<RTLIL::Module*, dict<RTLIL::Wire*, pool<RTLIL::Wire*>>> fanout;
        SinkConeOptions opt;
        opt.through_instances = true;
        for (auto m : design->modules()) {
            if (m->get_blackbox_attribute()) continue;
            SinkConeGraph g;
            build_sink_cone_graph(m, opt, g);
            auto& fo = fanout[m];
            for (auto& [t, fs] : g.feeds)
                for (auto f : fs) fo[f].insert(t);
        }
        // The top modules: marked `top` (hierarchy), else the uninstantiated ones.
        pool<RTLIL::IdString> instantiated;
        for (auto m : design->modules())
            for (auto c : m->cells()) instantiated.insert(c->type);
        std::vector<RTLIL::Module*> tops;
        for (auto m : design->modules())
            if (m->get_bool_attribute(ID::top)) tops.push_back(m);
        if (tops.empty())
            for (auto m : design->modules())
                if (!instantiated.count(m->name) && !m->get_blackbox_attribute()) tops.push_back(m);
        // A required name that is no output of a top is a typo, not a pass.
        for (auto& rn : required) {
            bool found = false;
            for (auto t : tops)
                if (RTLIL::Wire* w = t->wire(design->twines().add(RTLIL::escape_id(rn))); w && w->port_output)
                    found = true;
            if (!found) log_error("uhdm_poison: -require-outputs names '%s', which is no output of the top\n", rn.c_str());
        }

        // Each construct (its description, its source) on its own: which top
        // outputs it reaches.  A child output it reaches poisons that port of
        // every instance of the child, up to the tops.
        std::map<std::string, std::vector<std::pair<RTLIL::Module*, RTLIL::Cell*>>> by_construct;
        for (auto& mc : cells) {
            RTLIL::Cell* c = mc.second;
            std::string what = c->get_string_attribute(design->twines().add("\\uhdm_poison"));
            std::string src = c->get_src_attribute();
            by_construct[src.empty() ? what : src + ": " + what].push_back(mc);
        }
        std::vector<std::string> failures;
        for (auto& [what, srcs] : by_construct) {
            dict<RTLIL::Module*, pool<RTLIL::Wire*>> reached;
            std::vector<std::pair<RTLIL::Module*, pool<RTLIL::Wire*>>> todo;
            for (auto& [m, c] : srcs) {
                pool<RTLIL::Wire*> s;
                sig_wires(c->getPort(ID::Y), s);
                todo.push_back({m, s});
            }
            while (!todo.empty()) {
                auto [m, seeds] = todo.back();
                todo.pop_back();
                pool<RTLIL::Wire*> fresh;
                for (auto w : seeds)
                    if (!reached[m].count(w)) fresh.insert(w);
                if (fresh.empty()) continue;
                pool<RTLIL::Wire*> cone = sink_cone_forward(fanout[m], fresh);
                pool<RTLIL::Wire*> new_outs;
                for (auto w : cone)
                    if (reached[m].insert(w).second && w->port_output) new_outs.insert(w);
                if (new_outs.empty()) continue;
                for (auto pm : design->modules())
                    for (auto pc : pm->cells()) {
                        if (pc->type != m->name) continue;
                        pool<RTLIL::Wire*> s;
                        for (auto w : new_outs)
                            if (pc->hasPort(w->name)) sig_wires(pc->getPort(w->name), s);
                        if (!s.empty()) todo.push_back({pm, s});
                    }
            }
            for (auto t : tops) {
                for (auto pid : t->ports) {
                    RTLIL::Wire* pw = t->wire(pid);
                    if (!pw || !pw->port_output || !reached[t].count(pw)) continue;
                    std::string pn = RTLIL::unescape_id(pw->name);
                    log_warning("%s is simulation-only state: output '%s' of '%s' reads it and is undefined (x)\n",
                                what.c_str(), pn.c_str(), log_id(t->name));
                    if (!have_list || required.count(pn))
                        failures.push_back(stringf("output '%s' of '%s' reads %s", pn.c_str(), log_id(t->name),
                                                   what.c_str()));
                }
            }
        }
        if (!failures.empty()) {
            std::string msg;
            for (auto& f : failures) msg += "  " + f + "\n";
            log_error("a required output reads simulation-only state (#2294):\n%s", msg.c_str());
        }
        // The value is undefined: an x driver from here on.
        pool<RTLIL::IdString> bbs;
        for (auto& [m, c] : cells) {
            RTLIL::SigSpec y = c->getPort(ID::Y);
            bbs.insert(c->type);
            m->remove(c);
            m->connect(y, RTLIL::SigSpec(RTLIL::State::Sx, y.size()));
        }
        for (auto bb : bbs) {
            bool used = false;
            for (auto m : design->modules())
                for (auto c : m->cells()) used |= c->type == bb;
            if (!used && design->module(bb)) design->remove(design->module(bb));
        }
        log("Replaced %zu poison cell(s) by x.\n", cells.size());
    }
} UhdmPoisonPass;

YOSYS_NAMESPACE_END
