// checkrtl rules `dftclk` and `dftrst`: clocks and asynchronous resets that a
// tester does not control.
//
// For scan test every flip-flop has to be clocked from a pin of the design,
// and its asynchronous set / reset held off from one, while the chains shift
// (Williams and Parker, "Design for testability: a survey", 1982; Abramovici,
// Breuer and Friedman, "Digital Systems Testing and Testable Design", 1990;
// Bushnell and Agrawal, "Essentials of Electronic Testing", 2000).  A clock
// or a reset is traced back to where it starts, the way the clock and reset
// domains are found, and reported when that is not one input of the design:
//
//  * `generated`: it is made by a register (a divided clock, a reset that is
//    the output of a flip-flop, a reset synchronizer).
//  * `gated`: it also depends on other signals (an enable ANDed into the
//    clock, a soft reset ORed into the reset), from inputs or registers.
//  * `constant` (clocks, with -testmode): test mode switches the clock off.
//  * `internal`: it starts somewhere that is not an input of the design: the
//    output of a cell the design has no description of, a net with no driver.
//
// Designs deal with these by a test mode: a multiplexer that puts the test
// clock in place of the divided one, a scan enable ORed into the clock gate,
// a test reset.  -testmode <port>[=0|1] gives the value of such a pin during
// test.  It is propagated as a constant before anything is traced, so a
// bypass that works makes the finding go away, and what is left is what test
// mode does not cover.
//
// Neither rule runs unless it is named with -rule or -testmode is given.
// One finding per cause (the registers or the signals the clock comes from),
// on the first flip-flop, with the number of flip-flop bits behind it.

#include "../clock_elab.h"

YOSYS_NAMESPACE_BEGIN
namespace checkrtl {

void dft_run(DesignCdc::Elab &e)
{
	using Elab = DesignCdc::Elab;
	struct Cause {
		uint32_t instance;
		BitId bit;
		size_t bits = 0;
		std::string kind, names;
	};
	// By rule: clock, reset.  Keyed by kind and names.
	std::map<std::string, Cause> causes[2];
	static const char *const rules[2] = {"dftclk", "dftrst"};

	auto is_design_input = [&](uint32_t root) {
		auto &site = e.dc.root_sites_[root];
		if (e.dc.instances_[site.first].parent >= 0)
			return false;
		RTLIL::SigBit bit = e.dc.instances_[site.first].seq->graph().sigbit(site.second);
		return bit.wire != nullptr && bit.wire->port_input;
	};
	auto join = [&](std::vector<uint32_t> ids) {
		std::set<std::string> names;
		for (uint32_t id : ids)
			names.insert(e.dc.root_names_[id]);
		std::string text;
		int listed = 0;
		for (auto &name : names) {
			if (listed == 4) {
				text += stringf(" and %d more", int(names.size()) - listed);
				break;
			}
			text += (text.empty() ? "" : ", ") + name;
			listed++;
		}
		return text;
	};

	for (uint32_t ci = 0; ci < e.ctx.size(); ci++) {
		const ModuleSeq *seq = e.dc.instances_[ci].seq;
		// (net, which) -> key into causes, empty when the net is fine.
		std::map<std::pair<CombNode, int>, std::string> memo;
		auto classify = [&](CombNode net, int which, BitId q) -> std::string {
			auto key = std::make_pair(net, which);
			auto it = memo.find(key);
			if (it != memo.end())
				return it->second;
			const Elab::GTrace &trace = e.gtrace(ci, net, which == 0 ? ModuleSeq::Trace::Clock : ModuleSeq::Trace::Reset);
			Cause cause{ci, q, 0, "", ""};
			std::vector<uint32_t> outside;
			for (uint32_t root : trace.roots)
				if (!is_design_input(root) && std::find(trace.dividers.begin(), trace.dividers.end(), root) == trace.dividers.end())
					outside.push_back(root);
			// A reset is traced through the registers that make it, to
			// the reset of those: look for them here.
			std::set<std::string> made_by;
			if (which == 1) {
				const CombGraph &cg = seq->comb();
				std::set<CombNode> seen = {net};
				std::vector<CombNode> stack = {net};
				while (!stack.empty() && seen.size() < 1024) {
					CombNode n = stack.back();
					stack.pop_back();
					if (cg.is_net(n) && seq->regs_driving(n) != nullptr) {
						BitId bit = seq->regs()[(*seq->regs_driving(n))[0]].q;
						made_by.insert(e.dc.root_names_[e.named_root(ci, bit)]);
						continue;
					}
					for (auto &arc : cg.in(n))
						if (!arc.async && seen.insert(arc.to).second)
							stack.push_back(arc.to);
				}
			}
			if (!made_by.empty()) {
				cause.kind = "generated";
				for (auto &name : made_by)
					cause.names += (cause.names.empty() ? "" : ", ") + name;
			} else if (which == 0 && e.dc.testmode && trace.roots.empty() && trace.dividers.empty()) {
				cause.kind = "constant";
				cause.names = e.dc.root_names_[e.named_root(ci, q)];
			} else if (!trace.dividers.empty()) {
				cause.kind = trace.has_direct_root ? "gated" : "generated";
				cause.names = join(trace.dividers);
			} else if (!outside.empty()) {
				cause.kind = "internal";
				cause.names = join(outside);
			} else if (trace.roots.size() > 1) {
				cause.kind = "gated";
				cause.names = join(trace.roots);
			}
			std::string id;
			if (!cause.kind.empty()) {
				id = cause.kind + ":" + cause.names;
				if (cause.kind == "gated" && !trace.dividers.empty())
					id += ":reg";
				causes[which].emplace(id, cause);
			}
			return memo[key] = id;
		};
		for (auto &reg : seq->regs()) {
			if (reg.clock != Elab::none && e.wants("dftclk")) {
				std::string id = classify(reg.clock, 0, reg.q);
				if (!id.empty())
					causes[0][id].bits++;
			}
			if (e.wants("dftrst"))
				for (CombNode control : reg.async)
					if (control != Elab::none) {
						std::string id = classify(control, 1, reg.q);
						if (!id.empty())
							causes[1][id].bits++;
					}
		}
	}

	for (int which = 0; which < 2; which++)
		for (auto &it : causes[which]) {
			const Cause &c = it.second;
			bool by_register = it.first.size() > 4 && it.first.compare(it.first.size() - 4, 4, ":reg") == 0;
			const char *what = which == 0 ? "clocked by a clock" : "asynchronously reset by a signal";
			std::string how;
			if (c.kind == "generated")
				how = stringf("made by the register%s %s", c.names.find(',') == std::string::npos ? "" : "s", c.names);
			else if (c.kind == "constant")
				how = "that is constant in test mode";
			else if (c.kind == "internal")
				how = stringf("that starts at %s, which is not an input of the design", c.names);
			else if (by_register)
				how = stringf("that also depends on the register%s %s", c.names.find(',') == std::string::npos ? "" : "s", c.names);
			else
				how = stringf("that depends on several signals (%s)", c.names);
			std::string fix = which == 0 ? "a tester cannot clock them from a pin, so they cannot go in a scan chain"
						     : "a tester cannot hold it off from a pin, so it can reset them while a scan chain shifts";
			e.add_finding(rules[which], c.kind, c.instance, c.bit,
				      stringf("%d flip-flop bit%s %s %s: %s; this is the first of them. Give it a bypass in test mode, and name the "
					      "test mode pin with -testmode",
					      int(c.bits), c.bits == 1 ? " is" : "s are", what, how, fix),
				      {(which == 0 ? "clock from " : "reset from ") + c.names});
		}
}

} // namespace checkrtl
YOSYS_NAMESPACE_END
