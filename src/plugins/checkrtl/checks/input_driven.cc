// checkrtl rule `inputdriven`: a cell output that drives an input port of its
// own module.
//
// An input port is driven from outside the module.  A cell inside the module
// that also drives it -- an operator, a flip-flop, a latch, the output of an
// instance -- fights the parent's driver.  Flattening hides the collision: the
// port wire becomes an alias of the parent's net, the miter of a flat netlist
// compares two designs that both carry it, and only a simulator that keeps
// the hierarchy (Verilator's ASSIGNIN) sees it.  The rule is meant to run per
// module on the netlist after `proc` and before `flatten`: `proc_dlatch` turns
// a process that writes an input port into a `$dlatch` whose Q is the port
// (uhdm2rtlil #2591, NVDLA: latches drove input port `din`).
//
// It runs only when named (`checkrtl -rule inputdriven`).  Before `proc` the
// process writing the port is a driver `multidriven` already reports, next to
// the outside world.
//
// Not a finding:
//   * an inout port: the module may drive it;
//   * a tri-state driver: `$tribuf`, `$_TBUF_`, a `$mux` with an all-`z` arm,
//     which can let go of the net;
//   * a `connect` or a process: not a cell output (a process that writes the
//     port becomes a cell once `proc` has run).
//
// The unit is the net: a cell driving a wire that a `connect` joins to the
// input port drives the port.  Adjacent bits of one port with the same cells
// driving them through the same cell ports are one finding.

#include <algorithm>

#include "../check.h"

YOSYS_NAMESPACE_BEGIN
namespace checkrtl {

namespace {

bool all_z(const RTLIL::SigSpec &sig)
{
	if (sig.size() == 0)
		return false;
	for (auto bit : sig)
		if (bit.wire != nullptr || bit.data != RTLIL::State::Sz)
			return false;
	return true;
}

bool is_tristate(const RTLIL::Cell *cell)
{
	if (cell->type.in(ID($tribuf), ID($_TBUF_)))
		return true;
	return cell->type == ID($mux) && (all_z(cell->getPort(ID::A)) || all_z(cell->getPort(ID::B)));
}

// The cell outputs on the net of `bit`, one per (cell, port, offset), sorted.
std::vector<Pin> cell_drivers_of_net(const ModuleGraph &graph, BitId bit)
{
	std::vector<Pin> pins;
	for (BitId name : graph.net_bits(graph.net(bit)))
		for (auto &pin : graph.drivers(name)) {
			if (pin.role != PinRole::CellOutput)
				continue;
			const Node &node = graph.node(pin.node);
			if (node.kind != NodeKind::Cell || is_tristate(node.cell))
				continue;
			bool seen = false;
			for (auto &p : pins)
				seen = seen || (p.node == pin.node && p.port == pin.port && p.offset == pin.offset);
			if (!seen)
				pins.push_back(pin);
		}
	std::sort(pins.begin(), pins.end(), [](const Pin &a, const Pin &b) {
		if (a.node != b.node)
			return a.node < b.node;
		if (a.port != b.port)
			return a.port < b.port;
		return a.offset < b.offset;
	});
	return pins;
}

struct InputDrivenCheck : Check {
	std::vector<Rule> rules() const override
	{
		return {{"inputdriven", "a cell output drives an input port of its own module (run after proc, before flatten)"}};
	}

	void run(const CheckContext &context, const ModuleGraph &graph, Reporter &reporter) const override
	{
		if (!context.enabled.count("inputdriven"))
			return;
		for (auto wire : graph.wires()) {
			if (!wire->port_input || wire->port_output)
				continue; // not a port, an output, or an inout
			BitId base = graph.wire_base(wire);
			std::vector<std::vector<Pin>> drivers(wire->width);
			for (int i = 0; i < wire->width; i++)
				drivers[i] = cell_drivers_of_net(graph, base + i);
			auto same = [&](int a, int b) {
				if (drivers[a].size() != drivers[b].size())
					return false;
				for (size_t k = 0; k < drivers[a].size(); k++)
					if (drivers[a][k].node != drivers[b][k].node || drivers[a][k].port != drivers[b][k].port)
						return false;
				return true;
			};
			for (int lo = 0; lo < wire->width;) {
				int hi = lo;
				while (hi + 1 < wire->width && same(lo, hi + 1))
					hi++;
				const std::vector<Pin> &pins = drivers[lo];
				if (!pins.empty()) {
					int bits = hi - lo + 1;
					Finding f{"inputdriven", "inputdriven", graph.module(), wire, lo, hi, "", {}, "", 1, bits};
					std::string list;
					int limit = std::max(1, context.options.max_pins);
					for (size_t k = 0; k < pins.size(); k++) {
						std::string text = graph.describe(pins[k]);
						f.pins.push_back(text);
						if (int(k) < limit)
							list += (list.empty() ? "" : "; ") + text;
					}
					if (int(pins.size()) > limit)
						list += stringf(" (and %d more)", int(pins.size()) - limit);
					f.text = stringf("input port driven inside its module (%d bit%s): %s", bits, bits == 1 ? "" : "s",
							 list);
					reporter.report(std::move(f));
				}
				lo = hi + 1;
			}
		}
	}
};

} // namespace

std::unique_ptr<Check> make_input_driven_check() { return std::make_unique<InputDrivenCheck>(); }

} // namespace checkrtl
YOSYS_NAMESPACE_END
