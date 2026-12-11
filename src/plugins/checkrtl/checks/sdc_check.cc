// checkrtl rule `sdc`: the design against its constraint file.
//
// The constraint file given with `-sdc` is the source of truth: it says what
// the clocks of the design are, which of them are asynchronous to each
// other, and which signals are held constant.  The design is checked against
// it, and what does not match is an error of rule `sdc`:
//
//   no_object            a clock, a generated-clock source or a case-analysis
//                        signal of the file is not in the design.
//   unconstrained        a clock root of the design that no clock of the file
//                        is on: its flip-flops are not timed.
//   not_a_clock          a clock of the file is on a signal that clocks no
//                        flip-flop.
//   not_generated        a `create_generated_clock` whose target does not
//                        come from its `-source` in the design.
//   undeclared_crossing  signals go from one clock of the file to another,
//                        and no `set_clock_groups` declares the two
//                        asynchronous: the paths are timed as synchronous.
//                        One error per pair of clocks.  (`cdc` does not
//                        report those crossings: for the constraints, there
//                        is nothing to synchronize.)
//   clock_mux            two clocks of the file are combined in logic and
//                        clock flip-flops, with no generated clock on the
//                        output and no set_clock_groups between them.
//   same_clock           two clocks the file declares asynchronous are one
//                        clock in the design.
//   unknown_clock        `set_clock_groups` names a clock the file does not
//                        define.
//
// The clocks of the report take the names the constraints give them.
//
// A clock object is found by name: `[get_ports clk]` is the top-level port
// `clk`, `[get_pins u_pll/clk_o]` the signal `clk_o` of instance `u_pll`.

#include <algorithm>
#include <functional>
#include "../clock_elab.h"
#include "../constants.h"
#include "kernel/celltypes.h"
#include "kernel/consteval.h"
#include "kernel/ff.h"
#include "kernel/sigtools.h"

YOSYS_NAMESPACE_BEGIN
namespace checkrtl {

using Elab = DesignCdc::Elab;

// Two clocks are asynchronous (or exclusive) when a `set_clock_groups` puts
// them in different groups, or lists one of them in its only group.
bool sdc_asynchronous(const checkrtl_sdc::Sdc &sdc, const std::string &a, const std::string &b)
{
	for (auto &command : sdc.groups) {
		int ga = -1, gb = -1;
		for (size_t g = 0; g < command.groups.size(); g++)
			for (auto &name : command.groups[g]) {
				if (name == a)
					ga = int(g);
				if (name == b)
					gb = int(g);
			}
		if (ga >= 0 && gb >= 0 && ga != gb)
			return true;
		if (command.groups.size() == 1 && (ga >= 0) != (gb >= 0))
			return true;
	}
	return false;
}

std::string sdc_asynchronous_command(const checkrtl_sdc::Sdc &sdc, const std::string &a, const std::string &b)
{
	for (auto &command : sdc.groups) {
		int ga = -1, gb = -1;
		for (size_t g = 0; g < command.groups.size(); g++)
			for (auto &name : command.groups[g]) {
				if (name == a)
					ga = int(g);
				if (name == b)
					gb = int(g);
			}
		if ((ga >= 0 && gb >= 0 && ga != gb) || (command.groups.size() == 1 && (ga >= 0) != (gb >= 0)))
			return stringf("set_clock_groups -%s (%s:%d)", command.relation.empty() ? "asynchronous" : command.relation, sdc.file,
				       command.line);
	}
	return "";
}

// The constraints cut every path from clock `from` to clock `to`
// (set_false_path, or set_max_delay -datapath_only, between clocks).
std::string sdc_clock_cut_command(const checkrtl_sdc::Sdc &sdc, const std::string &from, const std::string &to)
{
	auto in = [](const std::vector<std::string> &names, const std::string &name) {
		return names.empty() || std::find(names.begin(), names.end(), name) != names.end();
	};
	for (auto &cut : sdc.clock_cuts)
		if (in(cut.from, from) && in(cut.to, to))
			return stringf("%s (%s:%d)", cut.bounded ? "set_max_delay -datapath_only" : "set_false_path", sdc.file, cut.line);
	return "";
}

bool sdc_clock_cut(const checkrtl_sdc::Sdc &sdc, const std::string &from, const std::string &to)
{
	return !sdc_clock_cut_command(sdc, from, to).empty();
}

namespace {

struct Bound {
	const ModuleGraph *graph = nullptr;
	uint32_t ci = 0;
	std::vector<BitId> bits;
	std::string why;
};

// An object of the file, in the design.
Bound bind(Elab &e, const std::string &name)
{
	Bound b;
	std::string path;
	b.graph = find_design_object(*e.dc.sdc_design, name, b.bits, path, b.why);
	if (b.graph == nullptr)
		return b;
	for (uint32_t i = 0; i < e.ctx.size(); i++)
		if (e.dc.instances_[i].path == path && &e.dc.instances_[i].seq->graph() == b.graph) {
			b.ci = i;
			return b;
		}
	b.graph = nullptr;
	b.why = "its instance is not part of the elaborated design";
	return b;
}

// The names of register r of instance ci (its output signal, with the
// instance path), with `/` between the levels: `u_mux/s0_m`.
std::vector<std::string> register_names(const Elab &e, uint32_t ci, uint32_t r)
{
	const ModuleSeq *seq = e.dc.instances_[ci].seq;
	const ModuleGraph &g = seq->graph();
	std::string path = e.dc.instances_[ci].path;
	std::vector<std::string> names;
	for (BitId bit : g.net_bits(g.net(seq->regs()[r].q))) {
		RTLIL::SigBit sigbit = g.sigbit(bit);
		if (sigbit.wire == nullptr || !sigbit.wire->name.isPublic())
			continue;
		std::string name = (path.empty() ? "" : path + "/") + g.module()->twines().unescaped_str(sigbit.wire->name);
		for (auto &c : name)
			if (c == '.')
				c = '/';
		names.push_back(name);
	}
	return names;
}

bool has_true_attribute(const RTLIL::AttrObject *object, RTLIL::Module *module, const std::string &name)
{
	for (auto &attr : object->attributes)
		if (module->twines().unescaped_str(attr.first) == name && attr.second.as_bool())
			return true;
	return false;
}

// Register r of instance ci is a flop of a checkrtl model (checkrtl_models):
// the instance is one, or, after flatten, the register is inside the scope
// of one (its $scopeinfo cell carries the model's attribute).
bool in_checkrtl_model(const Elab &e, uint32_t ci, uint32_t r)
{
	RTLIL::Module *module = const_cast<RTLIL::Module *>(e.dc.instances_[ci].seq->graph().module());
	if (has_true_attribute(module, module, "checkrtl_model"))
		return true;
	std::vector<std::string> names = register_names(e, ci, r);
	std::string path = e.dc.instances_[ci].path;
	for (auto *cell : module->cells()) {
		if (cell->type.str() != "$scopeinfo" || !has_true_attribute(cell, module, "module_checkrtl_model"))
			continue;
		std::string scope = (path.empty() ? "" : path + "/") + module->twines().unescaped_str(cell->name) + "/";
		for (auto &c : scope)
			if (c == '.')
				c = '/';
		for (auto &name : names)
			if (name.compare(0, scope.size(), scope) == 0)
				return true;
	}
	return false;
}

} // namespace

// Finds the clocks of the file in the design, names the clock domains after
// them, and reports what does not match.
void sdc_bind(Elab &e)
{
	const checkrtl_sdc::Sdc *sdc = e.dc.sdc;
	if (sdc == nullptr || e.dc.sdc_design == nullptr)
		return;
	auto error = [&](const std::string &kind, const std::string &object, const std::string &text) {
		if (e.wants("sdc"))
			e.dc.sdc_errors.push_back({kind, object, text});
	};
	// The clock roots of the design, with the flip-flop bits behind each.
	std::map<uint32_t, size_t> root_bits;
	for (DomainId d = 0; d < e.dc.num_domains(); d++) {
		const DesignCdc::DomainInfo &info = e.dc.domain(d);
		for (uint32_t root : info.roots)
			root_bits[root] += info.bits + info.memories;
	}
	std::map<std::string, uint32_t> root_by_name;
	for (auto &it : root_bits)
		root_by_name[e.dc.root_names_[it.first]] = it.first;
	// The clock roots a signal carries.
	auto roots_of = [&](const Bound &b) {
		std::set<uint32_t> roots;
		for (BitId bit : b.bits) {
			for (uint32_t root : e.gtrace(b.ci, CombNode(b.graph->net(bit)), ModuleSeq::Trace::Clock).roots)
				if (root_bits.count(root))
					roots.insert(root);
			auto named = root_by_name.find(e.qualified(b.ci, Elab::bit_name(b.graph->sigbit(bit))));
			if (named != root_by_name.end())
				roots.insert(named->second);
		}
		return roots;
	};

	// What goes into a clock generator (a PLL): the clock on it is used,
	// although it clocks no flip-flop itself.
	std::set<uint32_t> generator_roots;
	for (uint32_t ci = 0; ci < e.ctx.size(); ci++)
		for (auto &it : e.dc.instances_[ci].seq->generator_outputs())
			for (CombNode input : it.second)
				for (uint32_t root : e.gtrace(ci, input, ModuleSeq::Trace::Clock).roots)
					generator_roots.insert(root);
	std::map<uint32_t, int> feeder_clock; // such a root -> clock of the file

	std::vector<int> unsourced; // generated clocks of the file with no -source
	std::set<int> on_mux;       // generated clocks of the file on the output of a clock mux
	std::map<int, std::set<uint32_t>> mux_clock_roots; // such a clock -> the roots under it
	std::map<uint32_t, int> root_clock; // root -> clock of the file (a master clock wins)
	std::set<std::set<uint32_t>> generated_on; // the roots under each generated clock of the file
	for (size_t c = 0; c < sdc->clocks.size(); c++) {
		const checkrtl_sdc::Clock &clock = sdc->clocks[c];
		std::string where = stringf("%s:%d", sdc->file, clock.line);
		std::set<uint32_t> source_roots;
		if (clock.generated) {
			// With no -source, it names a clock a clock generator derives
			// by itself (UG903, "Renaming Auto-derived Clocks"): checked
			// once the derived clocks are known.
			if (clock.source.name.empty()) {
				unsourced.push_back(int(c));
			} else {
				Bound source = bind(e, clock.source.name);
				if (source.graph == nullptr)
					error("no_object", clock.source.name,
					      stringf("the source `%s` of generated clock %s (%s) is not in the design: %s", clock.source.name,
						      clock.name, where, source.why));
				else
					source_roots = roots_of(source);
			}
		}
		for (auto &object : clock.objects) {
			Bound target = bind(e, object.name);
			if (target.graph == nullptr) {
				error("no_object", object.name,
				      stringf("clock %s (%s) is on `%s`, which is not in the design: %s", clock.name, where, object.name, target.why));
				continue;
			}
			std::set<uint32_t> roots = roots_of(target);
			if (clock.generated)
				generated_on.insert(roots);
			// On the output of a clock multiplexer: it is that output's
			// clock, not the clock of each input (an input that is a
			// derived clock keeps its own, below).
			if (clock.generated && roots.size() > 1) {
				on_mux.insert(int(c));
				mux_clock_roots[int(c)] = roots;
			}
			if (roots.empty()) {
				bool feeds = false;
				for (BitId bit : target.bits)
					for (uint32_t root : e.gtrace(target.ci, CombNode(target.graph->net(bit)), ModuleSeq::Trace::Clock).roots)
						if (generator_roots.count(root)) {
							feeds = true;
							auto slot = feeder_clock.find(root);
							if (slot == feeder_clock.end() || (sdc->clocks[slot->second].generated && !clock.generated))
								feeder_clock[root] = int(c);
						}
				if (feeds)
					continue;
				if (!target.bits.empty())
					e.add_finding("sdc", "not_a_clock", target.ci, target.bits[0],
						      stringf("clock %s of the constraints (%s) is on this signal, which clocks no flip-flop of the design",
							      clock.name, where),
						      {"clock " + clock.name});
				continue;
			}
			if (clock.generated && !source_roots.empty()) {
				bool derived = false;
				for (uint32_t root : roots)
					derived = derived || source_roots.count(root);
				if (!derived && !target.bits.empty())
					e.add_finding("sdc", "not_generated", target.ci, target.bits[0],
						      stringf("generated clock %s of the constraints (%s) is declared with source `%s`, but in the design "
							      "this signal comes from %s",
							      clock.name, where, clock.source.name, e.dc.root_names_[*roots.begin()]),
						      {"clock " + clock.name});
			}
			for (uint32_t root : roots) {
				auto slot = root_clock.find(root);
				if (slot == root_clock.end() || (sdc->clocks[slot->second].generated && !clock.generated))
					root_clock[root] = int(c);
			}
		}
	}
	// A clock output of a clock generator whose input has a clock of the
	// file: a clock the timing tool derives by itself, which no constraint
	// file declares.  It is a clock of the constraints, under its own name.
	// A generator fed by such a clock (a PLL after a PLL, the usual
	// cascade) derives its own outputs in turn, so this goes on until
	// nothing changes.  A generated clock of the file with no -source on
	// such an output is that derived clock, renamed: it takes the place in
	// the family of the clock at the generator's input.
	auto family = [&](int c) { return e.dc.sdc->clocks[c].derived_from >= 0 ? e.dc.sdc->clocks[c].derived_from : c; };
	auto unresolved = [&](int c) {
		const checkrtl_sdc::Clock &clock = e.dc.sdc->clocks[c];
		return clock.generated && clock.source.name.empty() && clock.derived_from < 0;
	};
	std::set<uint32_t> candidates;
	for (auto &it : root_bits)
		candidates.insert(it.first);
	for (uint32_t root : generator_roots)
		candidates.insert(root);
	for (bool changed = true; changed;) {
		changed = false;
		for (uint32_t root : candidates) {
			auto here = root_clock.find(root);
			bool renamed = here != root_clock.end() && unresolved(here->second);
			if (here != root_clock.end() && !renamed && !on_mux.count(here->second))
				continue;
			auto site = e.dc.root_sites_[root];
			const ModuleSeq *seq = e.dc.instances_[site.first].seq;
			const std::vector<CombNode> *inputs = seq->generator_inputs(CombNode(seq->graph().net(site.second)));
			if (inputs == nullptr)
				continue;
			int from = -1;
			for (CombNode input : *inputs)
				for (uint32_t r : e.gtrace(site.first, input, ModuleSeq::Trace::Clock).roots) {
					auto declared = root_clock.find(r);
					if (declared == root_clock.end()) {
						declared = feeder_clock.find(r);
						if (declared == feeder_clock.end())
							continue;
					}
					if (from < 0 && !unresolved(declared->second))
						from = declared->second;
				}
			if (from < 0)
				continue;
			changed = true;
			if (renamed) {
				e.dc.sdc->clocks[here->second].derived_from = family(from);
				continue;
			}
			if (here != root_clock.end())
				root_clock.erase(here); // the mux output's clock: the input has its own
			checkrtl_sdc::Clock clock;
			clock.name = e.dc.root_names_[root];
			clock.generated = true;
			clock.source.name = e.dc.sdc->clocks[from].name;
			clock.derived_from = family(from);
			root_clock[root] = int(e.dc.sdc->clocks.size());
			e.dc.sdc->clocks.push_back(clock);
		}
	}
	for (int c : unsourced)
		if (unresolved(c))
			error("no_object", e.dc.sdc->clocks[c].name,
			      stringf("generated clock %s (%s:%d) has no -source, and is not on an output of a clock generator whose input "
				      "has a clock of the constraints",
				      e.dc.sdc->clocks[c].name, sdc->file, e.dc.sdc->clocks[c].line));
	// `get_clocks -of_objects x`: the clocks the file defines on `x`, or
	// the clock of the design signal behind it (a derived clock has no
	// definition to look at).
	auto clocks_of = [&](std::vector<std::string> &names, int line) {
		std::vector<std::string> resolved;
		for (auto &name : names) {
			if (name.empty() || name[0] != checkrtl_sdc::kClocksOf) {
				resolved.push_back(name);
				continue;
			}
			const std::string object = name.substr(1);
			std::vector<std::string> found;
			for (auto &clock : sdc->clocks)
				for (auto &on : clock.objects)
					if (on.name == object)
						found.push_back(clock.name);
			if (found.empty()) {
				Bound b = bind(e, object);
				if (b.graph == nullptr) {
					error("no_object", object,
					      stringf("`get_clocks -of_objects %s` (%s:%d): `%s` is not in the design: %s", object, sdc->file, line,
						      object, b.why));
					continue;
				}
				for (uint32_t root : roots_of(b)) {
					auto clock = root_clock.find(root);
					if (clock != root_clock.end())
						found.push_back(sdc->clocks[clock->second].name);
				}
			}
			if (found.empty())
				error("unknown_clock", object,
				      stringf("`get_clocks -of_objects %s` (%s:%d): the constraints have no clock on `%s`", object, sdc->file, line,
					      object));
			for (auto &clock : found)
				if (std::find(resolved.begin(), resolved.end(), clock) == resolved.end())
					resolved.push_back(clock);
		}
		names = resolved;
	};
	for (auto &command : e.dc.sdc->groups)
		for (auto &group : command.groups)
			clocks_of(group, command.line);
	for (auto &cut : e.dc.sdc->clock_cuts) {
		bool had_from = !cut.from.empty(), had_to = !cut.to.empty();
		clocks_of(cut.from, cut.line);
		clocks_of(cut.to, cut.line);
		// An end that names no clock cuts nothing (an empty side would be
		// every clock).
		if ((had_from && cut.from.empty()) || (had_to && cut.to.empty()))
			cut.from = cut.to = {std::string(1, checkrtl_sdc::kClocksOf)};
	}

	// A signal that reaches clock pins only together with a clock of the
	// file is the select of a clock multiplexer or the enable of a clock
	// gate, not a clock the file forgot.  And two clocks of the file that
	// reach the same clock pins meet in logic: the constraints have to say
	// what the clock behind is (create_generated_clock on the output) and
	// that the two are never active together (set_clock_groups).
	std::set<uint32_t> alone, with_declared;
	std::set<std::pair<int, int>> muxed;
	for (DomainId d = 0; d < e.dc.num_domains(); d++) {
		const DesignCdc::DomainInfo &info = e.dc.domain(d);
		std::vector<int> declared;
		for (uint32_t root : info.roots) {
			auto clock = root_clock.find(root);
			if (clock != root_clock.end() && std::find(declared.begin(), declared.end(), clock->second) == declared.end())
				declared.push_back(clock->second);
		}
		for (uint32_t root : info.roots)
			(declared.empty() ? alone : with_declared).insert(root);
		if (declared.size() < 2 || info.bits + info.memories == 0)
			continue;
		if (generated_on.count(std::set<uint32_t>(info.roots.begin(), info.roots.end())))
			continue;
		for (size_t a = 0; a < declared.size(); a++)
			for (size_t b = a + 1; b < declared.size(); b++) {
				const checkrtl_sdc::Clock &ca = sdc->clocks[declared[a]], &cb = sdc->clocks[declared[b]];
				// One of them generated from the other is one clock twice.
				if ((ca.generated && !cb.generated) || (cb.generated && !ca.generated))
					continue;
				if (sdc_asynchronous(*sdc, ca.name, cb.name) || !muxed.insert({std::min(declared[a], declared[b]), std::max(declared[a], declared[b])}).second)
					continue;
				// On the select or the enable, when there is one.
				uint32_t at = info.roots[0];
				for (uint32_t root : info.roots)
					if (!root_clock.count(root)) {
						at = root;
						break;
					}
				auto site = e.dc.root_sites_[at];
				e.add_finding("sdc", "clock_mux", site.first, site.second,
					      stringf("clocks %s and %s of the constraints are combined in logic (a clock multiplexer) and clock %d "
						      "flip-flop bit%s (domain %s); the constraints have no create_generated_clock on the output and "
						      "no set_clock_groups that declares the two exclusive",
						      ca.name, cb.name, int(info.bits), info.bits == 1 ? "" : "s", e.dc.domain_name(d)),
					      {"clock " + ca.name, "clock " + cb.name});
			}
	}
	for (auto &it : root_bits) {
		if (root_clock.count(it.first) || it.second == 0)
			continue;
		if (with_declared.count(it.first) && !alone.count(it.first))
			continue;
		auto site = e.dc.root_sites_[it.first];
		e.add_finding("sdc", "unconstrained", site.first, site.second,
			      stringf("clock %s of the design (%d flip-flop bit%s and memory ports) is not a clock of %s", e.dc.root_names_[it.first],
				      int(it.second), it.second == 1 ? "" : "s", sdc->file),
			      {"clock " + e.dc.root_names_[it.first]});
	}
	// set_clock_groups: every name is a clock of the file.
	std::set<std::string> names;
	for (auto &clock : sdc->clocks)
		names.insert(clock.name);
	for (auto &command : sdc->groups)
		for (auto &group : command.groups)
			for (auto &name : group)
				if (!names.count(name))
					error("unknown_clock", name,
					      stringf("set_clock_groups (%s:%d) names clock `%s`, which the constraints do not define", sdc->file,
						      command.line, name));

	for (auto &cut : sdc->clock_cuts)
		for (auto *side : {&cut.from, &cut.to})
			for (auto &name : *side)
				if (!names.count(name))
					error("unknown_clock", name,
					      stringf("a path cut between clocks (%s:%d) names clock `%s`, which the constraints do not define",
						      sdc->file, cut.line, name));

	// A domain is a clock of the file when it has one root and a clock is
	// on it.  (A clock mux keeps its set of roots.)
	e.sdc_domain_clock.assign(e.dc.num_domains(), -1);
	e.dc.sdc_domain_names.assign(e.dc.num_domains(), "");
	for (DomainId d = 0; d < e.dc.num_domains(); d++) {
		const std::vector<uint32_t> &roots = e.dc.domain(d).roots;
		if (roots.size() != 1)
			continue;
		auto clock = root_clock.find(roots[0]);
		if (clock == root_clock.end())
			continue;
		e.sdc_domain_clock[d] = clock->second;
		e.dc.sdc_domain_names[d] = sdc->clocks[clock->second].name;
	}
	// The family of a domain: the first clock of the file its clocks are
	// all derived from.  A multiplexer of two outputs of one PLL is in the
	// family of the PLL's input, synchronous to both outputs (#1964).
	e.sdc_domain_family.assign(e.dc.num_domains(), -1);
	for (DomainId d = 0; d < e.dc.num_domains(); d++) {
		int common = -1;
		for (uint32_t root : e.dc.domain(d).roots) {
			auto clock = root_clock.find(root);
			int f = clock == root_clock.end() ? -1 : family(clock->second);
			if (f < 0 || (common >= 0 && f != common)) {
				common = -1;
				break;
			}
			common = f;
		}
		e.sdc_domain_family[d] = common;
	}
	// Every clock of the file on a domain: the clock of each of its roots,
	// and a generated clock the file puts on a mux output over exactly
	// these roots.  An exception may name either (issue #2012).
	e.sdc_domain_clocks.assign(e.dc.num_domains(), {});
	for (DomainId d = 0; d < e.dc.num_domains(); d++) {
		const std::vector<uint32_t> &roots = e.dc.domain(d).roots;
		std::vector<int> &list = e.sdc_domain_clocks[d];
		auto add = [&](int c) {
			if (std::find(list.begin(), list.end(), c) == list.end())
				list.push_back(c);
		};
		for (uint32_t root : roots) {
			auto clock = root_clock.find(root);
			if (clock != root_clock.end())
				add(clock->second);
		}
		std::set<uint32_t> mine(roots.begin(), roots.end());
		for (auto &it : mux_clock_roots)
			if (it.second == mine)
				add(it.first);
	}
	e.sdc_bound = !root_clock.empty();

	// The registers the file cuts the paths to.  A register is named as a
	// place and route tool names it (`u_a/sync_reg[0]`, the cell, or
	// `u_a/sync_reg[0]/D`, its data pin), with or without the `_reg` a
	// synthesis tool adds to the name of the signal, and `*` for any text.
	// The registers a set_bus_skew names are matched the same way: the skew
	// between their bits stays bounded (so does a set_max_delay
	// -datapath_only), which a clock group or a false path takes away.
	if (!sdc->cuts.empty() || !sdc->bus_skews.empty() || !sdc->multicycles.empty()) {
		std::function<bool(const char *, const char *)> glob = [&](const char *pattern, const char *text) {
			for (; *pattern != 0; pattern++, text++) {
				if (*pattern == '*') {
					for (const char *rest = text;; rest++) {
						if (glob(pattern + 1, rest))
							return true;
						if (*rest == 0)
							return false;
					}
				}
				if (*text == 0 || *pattern != *text)
					return false;
			}
			return *text == 0;
		};
		auto slashes = [](std::string name) {
			for (auto &c : name)
				if (c == '.')
					c = '/';
			return name;
		};
		// Register r of instance ci is inside the instance a pin pattern names.
		auto reg_in_scope = [&](uint32_t ci, uint32_t r, const std::string &cell) {
			std::string scope = cell + "/*";
			for (auto &name : register_names(e, ci, r))
				if (glob(scope.c_str(), name.c_str()))
					return true;
			return false;
		};
		struct Pattern {
			std::string whole, cell; // as written, and without a last `/PIN`
			std::string name;        // as the file names it
			int line = 0;
			bool cut = false;     // a path cut ends there
			bool bounded = false; // the skew there stays bounded
			bool found = false;
			bool pin = false;    // `get_pins`: an input pin, whose net may be its driver's output
			int mcp = -1;        // an end of this multicycle path
			bool mcp_to = false; // its -to end, else its -from
			std::string command(const std::string &file) const
			{
				return stringf("%s -to %s (%s:%d)", bounded ? "set_max_delay -datapath_only" : "set_false_path", name, file, line);
			}
		};
		std::vector<Pattern> patterns;
		auto add_pattern = [&](const checkrtl_sdc::Object &object, int line, bool cut, bool bounded) {
			Pattern pattern;
			pattern.name = object.name;
			pattern.whole = slashes(object.name);
			size_t pin = pattern.whole.rfind('/');
			pattern.cell = pin == std::string::npos ? "" : pattern.whole.substr(0, pin);
			pattern.line = line;
			pattern.pin = object.kind == checkrtl_sdc::Object::Pin;
			pattern.cut = cut;
			pattern.bounded = bounded;
			patterns.push_back(pattern);
		};
		for (auto &cut : sdc->cuts)
			for (auto &object : cut.to)
				add_pattern(object, cut.line, true, cut.bounded);
		for (auto &skew : sdc->bus_skews)
			for (auto *side : {&skew.from, &skew.to})
				for (auto &object : *side)
					if (object.kind != checkrtl_sdc::Object::Clock && object.kind != checkrtl_sdc::Object::Port)
						add_pattern(object, skew.line, false, true);
		for (size_t m = 0; m < sdc->multicycles.size(); m++)
			for (bool to : {false, true})
				for (auto &object : to ? sdc->multicycles[m].to : sdc->multicycles[m].from)
					if (object.kind != checkrtl_sdc::Object::Clock && object.kind != checkrtl_sdc::Object::Port) {
						add_pattern(object, sdc->multicycles[m].line, false, false);
						patterns.back().mcp = int(m);
						patterns.back().mcp_to = to;
					}
		// The registers each end of a multicycle path names.
		auto mcp_end = [&](const Pattern &pattern, uint32_t ci, uint32_t r) {
			if (pattern.cut)
				e.sdc_cut_ends[pattern.command(sdc->file)].push_back({ci, r});
			if (pattern.mcp >= 0)
				(pattern.mcp_to ? e.sdc_mcp_regs[pattern.mcp].second : e.sdc_mcp_regs[pattern.mcp].first).push_back({ci, r});
		};
		for (uint32_t ci = 0; ci < e.ctx.size(); ci++) {
			const ModuleSeq *seq = e.dc.instances_[ci].seq;
			const ModuleGraph &g = seq->graph();
			std::string path = slashes(e.dc.instances_[ci].path);
			for (uint32_t r = 0; r < seq->regs().size(); r++) {
				const ModuleSeq::Reg &reg = seq->regs()[r];
				for (BitId bit : g.net_bits(g.net(reg.q))) {
					RTLIL::SigBit sigbit = g.sigbit(bit);
					if (sigbit.wire == nullptr || !sigbit.wire->name.isPublic())
						continue;
					std::string wire = (path.empty() ? "" : path + "/") + slashes(g.module()->twines().unescaped_str(sigbit.wire->name));
					std::string index = sigbit.wire->width == 1 ? "" : stringf("[%d]", sigbit.wire->start_offset + sigbit.offset);
					std::string names[2] = {wire + index, wire + "_reg" + index};
					for (auto &pattern : patterns)
						for (auto &name : names) {
							bool whole = glob(pattern.whole.c_str(), name.c_str());
							// The pin of an instance (`u_mux/S`) whose net, after
							// flatten, is the output of the register that drives
							// it: the path through the pin ends at the flops that
							// capture it, not at its driver (issue #1990).  Left
							// to the pin search below.  (A pin is no register:
							// neither spelling of the net names it.)
							if (whole && pattern.pin && !pattern.cell.empty())
								continue;
							if (whole || (!pattern.cell.empty() && glob(pattern.cell.c_str(), name.c_str()))) {
								pattern.found = true;
								if (pattern.cut)
									e.sdc_cut.emplace(std::make_pair(ci, uint32_t(g.net(reg.q))), pattern.command(sdc->file));
								if (pattern.bounded)
									e.sdc_bounded.insert({ci, uint32_t(g.net(reg.q))});
								mcp_end(pattern, ci, r);
							}
						}
				}
			}
		}
		// A cut that ends on the pin of an instance whose net is no
		// register output (after flatten, `u_mux/S` driven by an inverter,
		// or the register that drives it, issue #1990):
		// the paths through the pin end at the registers it reaches
		// through logic, the first flops of the instance (issue #1965).
		bool pins_left = false;
		for (auto &pattern : patterns)
			pins_left = pins_left || (!pattern.found && !pattern.cell.empty());
		for (uint32_t ci = 0; pins_left && ci < e.ctx.size(); ci++) {
			const ModuleSeq *seq = e.dc.instances_[ci].seq;
			const ModuleGraph &g = seq->graph();
			const CombGraph &cg = seq->comb();
			std::string path = slashes(e.dc.instances_[ci].path);
			for (RTLIL::Wire *wire : g.wires()) {
				if (!wire->name.isPublic())
					continue;
				std::string base = (path.empty() ? "" : path + "/") + slashes(g.module()->twines().unescaped_str(wire->name));
				for (int k = 0; k < wire->width; k++) {
					std::string name = base + (wire->width == 1 ? "" : stringf("[%d]", wire->start_offset + k));
					for (auto &pattern : patterns) {
						if (pattern.found || pattern.cell.empty() || !glob(pattern.whole.c_str(), name.c_str()))
							continue;
						CombNode start = CombNode(g.net(g.wire_base(wire) + k));
						std::vector<CombNode> todo = {start};
						std::set<CombNode> seen = {start};
						std::vector<uint32_t> reached, inside;
						while (!todo.empty() && seen.size() < 4096) {
							CombNode n = todo.back();
							todo.pop_back();
							if (const std::vector<uint32_t> *regs = seq->regs_capturing(n))
								for (uint32_t r : *regs) {
									reached.push_back(r);
									if (reg_in_scope(ci, r, pattern.cell))
										inside.push_back(r);
								}
							for (auto &arc : cg.out(n))
								if (!arc.async && seen.insert(arc.to).second)
									todo.push_back(arc.to);
						}
						// The net of the pin may go on to other loads (the
						// register that drives it, read elsewhere): the pin
						// is that of the instance, so its flops are the ends.
						for (uint32_t r : inside.empty() ? reached : inside) {
							uint32_t q = uint32_t(g.net(seq->regs()[r].q));
							pattern.found = true;
							if (pattern.cut)
								e.sdc_cut.emplace(std::make_pair(ci, q), pattern.command(sdc->file));
							if (pattern.bounded)
								e.sdc_bounded.insert({ci, q});
							mcp_end(pattern, ci, r);
						}
					}
				}
			}
		}
		for (auto &pattern : patterns)
			if (!pattern.found)
				error("no_object", pattern.name,
				      pattern.mcp >= 0 ? stringf("the end `%s` of a multicycle path (%s:%d) is not a register of the design",
								 pattern.name, sdc->file, pattern.line)
				      : pattern.cut ? stringf("the end `%s` of a path the constraints cut (%s:%d) is not a register of the design",
							    pattern.name, sdc->file, pattern.line)
						  : stringf("`%s`, named by set_bus_skew (%s:%d), is not a register of the design", pattern.name,
							    sdc->file, pattern.line));
	}

	// Two clocks declared asynchronous that are one clock in the design.
	std::map<int, std::vector<uint32_t>> clock_roots;
	for (auto &it : root_clock)
		clock_roots[it.second].push_back(it.first);
	for (size_t a = 0; a < sdc->clocks.size(); a++)
		for (size_t b = a + 1; b < sdc->clocks.size(); b++) {
			if (!sdc_asynchronous(*sdc, sdc->clocks[a].name, sdc->clocks[b].name))
				continue;
			// (root_clock keeps one clock per root: compare the objects)
			// A generated clock is the clock that comes from its -source:
			// on the output of a clock multiplexer, where each input has
			// its own generated clock (-add), each of them is one input
			// of the multiplexer and not the other.
			// With -master_clock it is that clock alone, of those on its
			// source: a clock forwarded from one of the generated clocks of
			// a multiplexer is not the other input.
			std::function<std::set<uint32_t>(const checkrtl_sdc::Clock &, int)> design_roots = [&](const checkrtl_sdc::Clock &clock,
													       int depth) -> std::set<uint32_t> {
				std::set<uint32_t> roots;
				for (auto &object : clock.objects) {
					Bound t = bind(e, object.name);
					if (t.graph != nullptr)
						for (uint32_t r : roots_of(t))
							roots.insert(r);
				}
				if (!clock.generated)
					return roots;
				if (!clock.source.name.empty()) {
					Bound from = bind(e, clock.source.name);
					std::set<uint32_t> through;
					if (from.graph != nullptr)
						for (uint32_t r : roots_of(from))
							if (roots.count(r))
								through.insert(r);
					if (!through.empty())
						roots = through;
				}
				if (!clock.master.empty() && depth < 16)
					for (auto &master : sdc->clocks)
						if (master.name == clock.master && &master != &clock) {
							std::set<uint32_t> through;
							for (uint32_t r : design_roots(master, depth + 1))
								if (roots.count(r))
									through.insert(r);
							if (!through.empty())
								roots = through;
							break;
						}
				return roots;
			};
			std::set<uint32_t> ra = design_roots(sdc->clocks[a], 0), rb = design_roots(sdc->clocks[b], 0);
			for (uint32_t r : ra)
				if (rb.count(r)) {
					auto site = e.dc.root_sites_[r];
					e.add_finding("sdc", "same_clock", site.first, site.second,
						      stringf("clocks %s and %s are declared asynchronous by the constraints, but both are this clock "
							      "in the design",
							      sdc->clocks[a].name, sdc->clocks[b].name),
						      {"clock " + sdc->clocks[a].name, "clock " + sdc->clocks[b].name});
					break;
				}
		}
}

// The timing exceptions themselves (issue #1952).  A wrong exception
// switches the timing check off exactly where a real failure hides, and no
// tool complains:
//
//   unbounded_skew      a multi-bit Gray pointer of an asynchronous FIFO
//                       crosses between two clocks that a set_clock_groups or
//                       a set_false_path cuts, and nothing bounds the skew
//                       between its bits (set_bus_skew, or set_max_delay
//                       -datapath_only): the cut removed the bound the Gray
//                       code relies on.
//   coexisting_clocks   set_clock_groups -physically_exclusive between two
//                       clocks on different nets that each clock flip-flops of
//                       their own: they run at the same time, so the paths
//                       between them are left untimed by mistake (they are
//                       at most -asynchronous).
//   unsynchronized_cut  a set_clock_groups, a set_false_path or a set_max_delay
//                       -datapath_only leaves a crossing with no synchronizer
//                       untimed (rule cdc reports the crossing itself).  One
//                       per exception, on the first crossing it covers.  Not
//                       for a crossing from static registers only (reset-only,
//                       or marked (* checkrtl_static *)): the exception is
//                       right there.
//   broad_cut           a set_false_path / set_max_delay -datapath_only -to
//                       registers ends on registers that capture nothing from
//                       another clock: synchronous paths left untimed.
//   mcp_hold            a set_multicycle_path -setup N with no -hold N-1 on the
//                       same ends, or another -hold value.
//   mcp_no_enable       a set_multicycle_path -setup N over registers none of
//                       which has a load enable: a new value every clock.
//   mcp_period          the enables are there, and the one that can be
//                       simulated from reset (a phase counter of its own)
//                       comes more often than every N clocks.
//   no_path             a set_false_path / set_max_delay between clocks that
//                       exchange no signal, either way: it matches nothing
//                       (a renamed clock, a stale constraint).
namespace {

// How often the load enable of the flip-flop that drives `q` comes, from
// reset: the fewest clocks between two cycles it is on.  The enable must be
// computed by a small machine of its own (a phase counter): every
// flip-flop in its cone, through logic, is followed, and the cone must
// reach no input, no instance and no flip-flop with no known start value
// (reset, or init).  The machine is then simulated from that value.  0 when
// this cannot be told (no enable, an open cone, the enable on less than
// twice), with `why`.
int enable_period(RTLIL::Module *module, RTLIL::SigBit q, int limit, std::string &enable, std::string &why)
{
	SigMap sigmap(module);
	CellTypes comb;
	comb.setup_internals();
	comb.setup_stdcells();
	dict<RTLIL::SigBit, RTLIL::Cell *> driver;
	for (auto cell : module->cells())
		for (auto &conn : cell->connections())
			if (cell->output(conn.first))
				for (auto bit : sigmap(conn.second))
					if (bit.wire != nullptr)
						driver[bit] = cell;
	auto ff_of = [&](RTLIL::SigBit bit) -> RTLIL::Cell * {
		auto it = driver.find(sigmap(bit));
		return it != driver.end() && it->second->is_builtin_ff() ? it->second : nullptr;
	};
	RTLIL::Cell *end = ff_of(q);
	if (end == nullptr) {
		why = "its register is no flip-flop cell";
		return 0;
	}
	FfData end_ff(nullptr, end);
	if (!end_ff.has_ce || !end_ff.has_clk) {
		why = "its register has no enable pin (run opt_dff)";
		return 0;
	}
	RTLIL::SigBit en = sigmap(end_ff.sig_ce[0]);
	enable = log_signal(end_ff.sig_ce);
	// The cone of the enable.
	std::vector<RTLIL::Cell *> ffs;
	pool<RTLIL::Cell *> seen_cells;
	pool<RTLIL::SigBit> seen_bits;
	std::vector<RTLIL::SigBit> todo;
	auto visit = [&](const RTLIL::SigSpec &sig) {
		for (auto bit : sigmap(sig))
			if (bit.wire != nullptr && seen_bits.insert(bit).second)
				todo.push_back(bit);
	};
	visit(en);
	while (!todo.empty()) {
		if (seen_cells.size() > 4096 || ffs.size() > 64) {
			why = "its cone is too large";
			return 0;
		}
		RTLIL::SigBit bit = todo.back();
		todo.pop_back();
		auto it = driver.find(bit);
		if (it == driver.end()) {
			why = stringf("it depends on %s, which no logic of the module drives", log_signal(bit));
			return 0;
		}
		RTLIL::Cell *cell = it->second;
		if (!seen_cells.insert(cell).second)
			continue;
		if (cell->is_builtin_ff()) {
			FfData ff(nullptr, cell);
			if (!ff.has_clk || ff.has_aload || ff.has_sr) {
				why = stringf("it depends on %s, which is no plain flip-flop", module->twines().unescaped_str(cell->name));
				return 0;
			}
			ffs.push_back(cell);
			visit(ff.sig_d);
			if (ff.has_ce)
				visit(ff.sig_ce);
			continue;
		}
		if (!comb.cell_known(cell->type)) {
			why = stringf("it depends on %s, a cell that is not simple logic", module->twines().unescaped_str(cell->name));
			return 0;
		}
		for (auto &conn : cell->connections())
			if (cell->input(conn.first))
				visit(conn.second);
	}
	// The start: the reset value, else the initial value.
	std::vector<FfData> data;
	std::vector<RTLIL::Const> state;
	for (RTLIL::Cell *cell : ffs) {
		FfData ff(nullptr, cell);
		RTLIL::Const start = ff.has_arst ? ff.val_arst : ff.has_srst ? ff.val_srst : ff.val_init;
		if (!start.is_fully_def()) {
			why = stringf("%s has no known start value", log_signal(ff.sig_q));
			return 0;
		}
		data.push_back(ff);
		state.push_back(start);
	}
	ConstEval ce(module);
	int last = -1, period = 0, on = 0;
	for (int cycle = 0; cycle < limit; cycle++) {
		ce.clear();
		for (size_t i = 0; i < data.size(); i++)
			ce.set(data[i].sig_q, state[i]);
		auto value = [&](RTLIL::SigSpec sig, RTLIL::Const &out) {
			if (!ce.eval(sig) || !sig.is_fully_def())
				return false;
			out = sig.as_const();
			return true;
		};
		RTLIL::Const enabled;
		if (!value(end_ff.sig_ce, enabled)) {
			why = "it does not evaluate to a constant from reset";
			return 0;
		}
		if (enabled.as_bool() == end_ff.pol_ce) {
			if (last >= 0 && (period == 0 || cycle - last < period))
				period = cycle - last;
			last = cycle;
			on++;
		}
		std::vector<RTLIL::Const> next = state;
		for (size_t i = 0; i < data.size(); i++) {
			RTLIL::Const d, ce_value;
			if (data[i].has_ce) {
				if (!value(data[i].sig_ce, ce_value)) {
					why = "it does not evaluate to a constant from reset";
					return 0;
				}
				if (ce_value.as_bool() != data[i].pol_ce)
					continue;
			}
			if (!value(data[i].sig_d, d)) {
				why = "it does not evaluate to a constant from reset";
				return 0;
			}
			next[i] = d;
		}
		state = next;
	}
	if (on < 2) {
		why = "it is on less than twice from reset";
		return 0;
	}
	return period;
}

void sdc_exceptions(Elab &e)
{
	checkrtl_sdc::Sdc *sdc = e.dc.sdc;
	if (sdc == nullptr || !e.sdc_bound || !e.wants("sdc"))
		return;
	std::map<std::string, int> clock_index;
	for (size_t c = 0; c < sdc->clocks.size(); c++)
		clock_index[sdc->clocks[c].name] = int(c);
	auto in = [](const std::vector<std::string> &names, const std::string &name) {
		return names.empty() || std::find(names.begin(), names.end(), name) != names.end();
	};
	auto where = [&](int line) { return stringf("%s:%d", sdc->file, line); };
	// The exception that leaves the paths from clock `a` to clock `b`
	// untimed with no bound, or "".
	auto unbounded_cut = [&](const std::string &a, const std::string &b) -> std::string {
		for (auto &command : sdc->groups) {
			if (command.relation.empty())
				continue;
			int ga = -1, gb = -1;
			for (size_t g = 0; g < command.groups.size(); g++)
				for (auto &name : command.groups[g]) {
					if (name == a)
						ga = int(g);
					if (name == b)
						gb = int(g);
				}
			if ((ga >= 0 && gb >= 0 && ga != gb) || (command.groups.size() == 1 && (ga >= 0) != (gb >= 0)))
				return stringf("set_clock_groups -%s (%s)", command.relation, where(command.line));
		}
		for (auto &cut : sdc->clock_cuts)
			if (!cut.bounded && in(cut.from, a) && in(cut.to, b))
				return stringf("set_false_path (%s)", where(cut.line));
		return "";
	};
	// A bound on what goes from clock `a` to clock `b`.
	auto bounded_clocks = [&](const std::string &a, const std::string &b) {
		for (auto &cut : sdc->clock_cuts)
			if (cut.bounded && in(cut.from, a) && in(cut.to, b))
				return true;
		auto names = [](const std::vector<checkrtl_sdc::Object> &objects, bool &any_clock) {
			std::vector<std::string> out;
			for (auto &object : objects)
				if (object.kind == checkrtl_sdc::Object::Clock) {
					out.push_back(object.name);
					any_clock = true;
				}
			return out;
		};
		for (auto &skew : sdc->bus_skews) {
			bool from_clock = false, to_clock = false;
			std::vector<std::string> from = names(skew.from, from_clock), to = names(skew.to, to_clock);
			if ((from_clock || to_clock) && (skew.from.empty() || from_clock) && (skew.to.empty() || to_clock) && in(from, a) &&
			    in(to, b))
				return true;
		}
		return false;
	};

	// --- unbounded_skew: the Gray pointers of the asynchronous FIFOs.
	// The registers a bound names, with the clock domain each is in.
	std::vector<std::pair<uint32_t, DomainId>> bounded_regs;
	for (auto &it : e.sdc_bounded) {
		const ModuleSeq *seq = e.dc.instances_[it.first].seq;
		for (uint32_t r = 0; r < seq->regs().size(); r++)
			if (uint32_t(seq->graph().net(seq->regs()[r].q)) == it.second)
				bounded_regs.push_back({it.first, e.ctx[it.first].reg_domain[Elab::CLOCK][r]});
	}
	auto under = [&](uint32_t inner, uint32_t outer) {
		const std::string &o = e.dc.instances_[outer].path, &i = e.dc.instances_[inner].path;
		return o.empty() || i == o || (i.size() > o.size() && i.compare(0, o.size(), o) == 0 && i[o.size()] == '.');
	};
	for (auto &it : e.fifos) {
		const Elab::Fifo &f = it.second;
		if (!f.known)
			continue;
		uint32_t ci = it.first;
		const ModuleSeq *seq = e.dc.instances_[ci].seq;
		const ModuleGraph &g = seq->graph();
		// One pointer is the bits of one register signal going into one clock.
		std::map<std::pair<RTLIL::Wire *, DomainId>, std::vector<const Elab::FifoSide *>> pointers;
		for (auto &p : f.pointers) {
			RTLIL::Wire *wire = g.sigbit(seq->regs()[p.reg].q).wire;
			if (wire != nullptr && wire->width > 1)
				pointers[{wire, p.to}].push_back(&p);
		}
		for (auto &pointer : pointers) {
			const Elab::FifoSide &p = *pointer.second.front();
			if (p.from >= e.sdc_domain_clock.size() || p.to >= e.sdc_domain_clock.size())
				continue;
			int cf = e.sdc_domain_clock[p.from], ct = e.sdc_domain_clock[p.to];
			if (cf < 0 || ct < 0 || cf == ct)
				continue;
			const std::string &a = sdc->clocks[cf].name, &b = sdc->clocks[ct].name;
			std::string cut = unbounded_cut(a, b);
			if (cut.empty() || bounded_clocks(a, b))
				continue;
			bool bounded = false;
			for (const Elab::FifoSide *side : pointer.second)
				bounded = bounded || e.sdc_bounded.count({ci, uint32_t(g.net(seq->regs()[side->reg].q))});
			for (auto &reg : bounded_regs)
				bounded = bounded || (reg.second == p.to && under(reg.first, ci));
			if (bounded)
				continue;
			e.add_finding("sdc", "unbounded_skew", ci, seq->regs()[p.reg].q,
				      stringf("the %d-bit Gray pointer %s of an asynchronous FIFO crosses from clock %s into clock %s, and %s "
					      "cuts those paths with no bound on the skew between its bits (set_bus_skew, or set_max_delay "
					      "-datapath_only): more than one bit can change in one capture",
					      pointer.first.first->width, e.qualified(ci, g.module()->twines().unescaped_str(pointer.first.first->name)), a, b, cut),
				      {"from clock " + a, "to clock " + b});
		}
	}

	// --- unsynchronized_cut: an exception over a crossing with no
	// synchronizer.  Rule cdc reports the crossing; this names the
	// constraint that keeps timing from seeing it.  One per exception.
	// A crossing whose cdc finding was taken back (rule cleared) or, with
	// -all, kept as `qualified` is one rule cdc accepts: not counted.
	auto accepted = [&](const Elab::SdcUnsafeCrossing &c) {
		if (c.finding >= e.dc.findings_.size())
			return false;
		const DesignFinding &f = e.dc.findings_[c.finding];
		if (f.instance != c.ci || f.dest != c.bit)
			return false;
		return f.rule.empty() || (f.rule == "cdc" && f.kind == "qualified");
	};
	for (auto &it : e.sdc_unsafe) {
		std::vector<const Elab::SdcUnsafeCrossing *> left;
		for (auto &c : it.second.crossings)
			if (!accepted(c))
				left.push_back(&c);
		if (left.empty())
			continue;
		const Elab::SdcUnsafeCrossing &u = *left.front();
		size_t n = left.size();
		const std::string &a = sdc->clocks[u.from].name, &b = sdc->clocks[u.to].name;
		e.add_finding("sdc", "unsynchronized_cut", u.ci, u.bit,
			      stringf("%s leaves %d signal%s from clock %s into clock %s untimed, and %s no synchronizer: a false path "
				      "or an asynchronous clock group is valid only over synchronized crossings; this is the first of them",
				      it.first, int(n), n == 1 ? "" : "s", a, b, n == 1 ? "it has" : "they have"),
			      {"from clock " + a, "to clock " + b});
	}

	// --- broad_cut: a path cut to registers that capture nothing from
	// another clock.  `set_false_path -to <registers>` is for the first
	// flops of synchronizers; on a register that only captures its own
	// clock it leaves synchronous paths untimed -- the exception matches
	// more than it is meant to (a `*` too wide, a stale name).  A register
	// with an asynchronous reset or set is left alone: the cut may be for
	// that (a reset synchronizer), which is not data.
	if (e.sdc_crossings_seen)
		for (auto &it : e.sdc_cut_ends) {
			std::set<std::pair<uint32_t, uint32_t>> regs(it.second.begin(), it.second.end());
			size_t synchronous = 0;
			const std::pair<uint32_t, uint32_t> *first = nullptr;
			for (auto &reg : regs) {
				const ModuleSeq *seq = e.dc.instances_[reg.first].seq;
				const ModuleSeq::Reg &r = seq->regs()[reg.second];
				if (!r.async.empty() || e.ctx[reg.first].reg_domain[Elab::CLOCK][reg.second] == kNoDomain)
					continue;
				if (e.sdc_crossing_ends.count({reg.first, uint32_t(seq->graph().net(r.q))}))
					continue;
				// The first flop of a synchronizer in a model of a
				// primitive (the select of BUFGMUX_CTRL): it stands for the
				// primitive's own guarantee, which takes the pin at any
				// time.  A cut to that pin is right (UG472), issue #1990.
				std::string why;
				if (in_checkrtl_model(e, reg.first, reg.second) && e.has_second_stage(reg.first, Elab::CLOCK, reg.second, why))
					continue;
				if (synchronous++ == 0)
					first = &reg;
			}
			if (first == nullptr)
				continue;
			const ModuleSeq *seq = e.dc.instances_[first->first].seq;
			e.add_finding("sdc", "broad_cut", first->first, seq->regs()[first->second].q,
				      stringf("%s ends on %d register%s of %d that capture%s nothing from another clock: their synchronous "
					      "paths are left untimed (a pattern wider than meant, or a stale name); this is the first of them",
					      it.first, int(synchronous), synchronous == 1 ? "" : "s", int(regs.size()), synchronous == 1 ? "s" : ""),
				      {});
		}

	// --- multicycle paths.  `-setup N` lets a path take N clock periods:
	// valid only if its launching register changes at most every N clocks or
	// its capturing register loads only every N clocks.  What the checker
	// can see is the load enable that makes either possible; with none on
	// any end, every cycle is a new value and the exception is wrong
	// (mcp_no_enable).  Whether the enable really comes every N clocks is
	// not proven here.  And `-setup N` moves the hold check to edge N-1
	// unless a `-hold N-1` on the same ends brings it back (mcp_hold).
	auto ends = [](const checkrtl_sdc::Multicycle &m) {
		std::string key;
		for (auto *side : {&m.from, &m.to}) {
			std::vector<std::string> names;
			for (auto &object : *side)
				names.push_back(object.name);
			std::sort(names.begin(), names.end());
			for (auto &name : names)
				key += name + " ";
			key += "|";
		}
		return key;
	};
	for (size_t m = 0; m < sdc->multicycles.size(); m++) {
		const checkrtl_sdc::Multicycle &mcp = sdc->multicycles[m];
		if (mcp.hold || mcp.n < 2)
			continue;
		std::string key = ends(mcp);
		int hold = -1, hold_line = 0;
		for (auto &other : sdc->multicycles)
			if (other.hold && ends(other) == key) {
				hold = other.n;
				hold_line = other.line;
			}
		if (hold != mcp.n - 1)
			e.dc.sdc_errors.push_back(
			  {"mcp_hold", stringf("set_multicycle_path -setup %d (%s)", mcp.n, where(mcp.line)),
			   hold < 0 ? stringf("set_multicycle_path -setup %d (%s) has no -hold %d on the same ends: the hold check moves "
					      "with the setup edge, to edge %d, and requires the data to stay stable %d clock%s after it "
					      "is launched (a hold the tool meets only with needless delay)",
					      mcp.n, where(mcp.line), mcp.n - 1, mcp.n - 1, mcp.n - 1, mcp.n - 1 == 1 ? "" : "s")
				    : stringf("set_multicycle_path -setup %d (%s) goes with -hold %d (%s), not -hold %d: the hold check is "
					      "not on the launch edge",
					      mcp.n, where(mcp.line), hold, where(hold_line), mcp.n - 1)});
		auto found = e.sdc_mcp_regs.find(int(m));
		if (found == e.sdc_mcp_regs.end() || mcp.through)
			continue;
		const auto &from = found->second.first, &to = found->second.second;
		if (from.empty() && to.empty())
			continue;
		auto enabled = [&](const std::vector<std::pair<uint32_t, uint32_t>> &regs) {
			for (auto &it : regs) {
				const ModuleSeq *seq = e.dc.instances_[it.first].seq;
				bool holds = false;
				if (!e.load_conditions(seq, seq->regs()[it.second], {}, holds).empty() && holds)
					return true;
			}
			return false;
		};
		if (enabled(from) || enabled(to)) {
			// The enable is there: how often it comes, when that can be
			// computed.  One end whose enable comes at least every N
			// clocks makes the path right.
			int shortest = 0;
			std::string shortest_enable;
			std::pair<uint32_t, uint32_t> at;
			bool proven = false;
			for (auto *side : {&to, &from})
				for (auto &it : *side) {
					const ModuleSeq *seq = e.dc.instances_[it.first].seq;
					std::string enable, why;
					int period = enable_period(seq->graph().module(), seq->graph().sigbit(seq->regs()[it.second].q),
								   std::max(64, 16 * mcp.n), enable, why);
					if (period >= mcp.n)
						proven = true;
					else if (period > 0 && (shortest == 0 || period < shortest)) {
						shortest = period;
						shortest_enable = enable;
						at = it;
					}
				}
			if (!proven && shortest > 0) {
				const ModuleSeq *seq = e.dc.instances_[at.first].seq;
				e.add_finding("sdc", "mcp_period", at.first, seq->regs()[at.second].q,
					      stringf("set_multicycle_path -setup %d (%s) gives these paths %d clock periods, but the enable of "
						      "this register (%s), simulated from reset, comes every %d clock%s: the data changes before "
						      "the %d periods are over",
						      mcp.n, where(mcp.line), mcp.n, shortest_enable, shortest, shortest == 1 ? "" : "s", mcp.n),
					      {});
			}
			continue;
		}
		const auto &first = !to.empty() ? to.front() : from.front();
		const ModuleSeq *seq = e.dc.instances_[first.first].seq;
		e.add_finding("sdc", "mcp_no_enable", first.first, seq->regs()[first.second].q,
			      stringf("set_multicycle_path -setup %d (%s) gives these paths %d clock periods, but no register at its ends has "
				      "a load enable: the launching registers change every clock and the capturing ones load every clock, so a "
				      "new value arrives each cycle",
				      mcp.n, where(mcp.line), mcp.n),
			      {});
	}

	// --- coexisting_clocks: physically exclusive clocks that both run.
	// The clock domains each clock of the file is the one clock of.
	std::map<int, std::set<uint32_t>> roots_of_clock;
	for (DomainId d = 0; d < e.sdc_domain_clock.size(); d++)
		if (e.sdc_domain_clock[d] >= 0)
			for (uint32_t root : e.dc.domain(d).roots)
				roots_of_clock[e.sdc_domain_clock[d]].insert(root);
	for (auto &command : sdc->groups) {
		if (command.relation != "physically_exclusive" || command.groups.size() < 2)
			continue;
		std::set<std::pair<std::string, std::string>> reported;
		for (size_t ga = 0; ga < command.groups.size(); ga++)
			for (size_t gb = ga + 1; gb < command.groups.size(); gb++)
				for (auto &a : command.groups[ga])
					for (auto &b : command.groups[gb]) {
						auto ia = clock_index.find(a), ib = clock_index.find(b);
						if (ia == clock_index.end() || ib == clock_index.end())
							continue;
						auto ra = roots_of_clock.find(ia->second), rb = roots_of_clock.find(ib->second);
						if (ra == roots_of_clock.end() || rb == roots_of_clock.end() || ra->second == rb->second)
							continue;
						if (!reported.insert({a, b}).second)
							continue;
						e.dc.sdc_errors.push_back(
						  {"coexisting_clocks", a + " " + b,
						   stringf("set_clock_groups -physically_exclusive (%s) puts clocks %s and %s in different groups, but they "
							   "are on different signals that each clock flip-flops of their own: both run at once, and "
							   "the paths between them are not timed (-asynchronous, with the crossings synchronized, "
							   "is what describes two such clocks)",
							   where(command.line), a, b)});
					}
	}

	// --- no_path: a clock cut between clocks that exchange nothing.  A cut
	// written both ways (the usual habit) is not reported for the way no
	// signal goes, as long as signals go the other way.
	if (e.sdc_crossings_seen)
		for (size_t k = 0; k < sdc->clock_cuts.size(); k++) {
			const checkrtl_sdc::ClockCut &cut = sdc->clock_cuts[k];
			bool crossed = false;
			for (auto &a : cut.from)
				for (auto &b : cut.to) {
					auto ia = clock_index.find(a), ib = clock_index.find(b);
					if (ia != clock_index.end() && ib != clock_index.end())
						crossed = crossed || e.sdc_crossed.count({ia->second, ib->second}) ||
							  e.sdc_crossed.count({ib->second, ia->second});
				}
			if (crossed)
				continue;
			// Only between clocks of the design, on two sides that name
			// clocks and share none: a virtual clock (no object) is for the
			// paths through the ports, which are not crossings, and a cut
			// within one clock covers paths of that clock.
			bool known = !cut.from.empty() && !cut.to.empty();
			for (auto *side : {&cut.from, &cut.to})
				for (auto &name : *side) {
					auto c = clock_index.find(name);
					known = known && c != clock_index.end() && roots_of_clock.count(c->second);
				}
			for (auto &name : cut.from)
				known = known && std::find(cut.to.begin(), cut.to.end(), name) == cut.to.end();
			if (!known)
				continue;
			auto list = [](const std::vector<std::string> &names) {
				if (names.empty())
					return std::string("any clock");
				std::string out;
				for (auto &name : names)
					out += (out.empty() ? "" : ", ") + name;
				return out;
			};
			e.dc.sdc_errors.push_back(
			  {"no_path", list(cut.from) + " -> " + list(cut.to),
			   stringf("%s from %s to %s (%s): no signal of the design goes between these clocks, either way: it matches "
				   "nothing (a renamed clock, a stale constraint)",
				   cut.bounded ? "set_max_delay -datapath_only" : "set_false_path", list(cut.from), list(cut.to),
				   where(cut.line))});
		}
}

} // namespace

// After the crossings are known: the pairs of clocks that exchange signals
// and that the constraints time as synchronous.
void sdc_finish(Elab &e)
{
	const checkrtl_sdc::Sdc *sdc = e.dc.sdc;
	if (sdc == nullptr)
		return;
	for (auto &it : e.sdc_pairs) {
		const std::string &from = sdc->clocks[it.first.first].name, &to = sdc->clocks[it.first.second].name;
		const Elab::SdcPair &pair = it.second;
		e.add_finding("sdc", "undeclared_crossing", pair.ci, pair.bit,
			      stringf("%d signal%s of clock %s %s captured in clock %s (%d with no synchronizer), and the constraints do not "
				      "declare the two clocks asynchronous (set_clock_groups): these paths are timed as synchronous; this is the "
				      "first of them",
				      int(pair.crossings), pair.crossings == 1 ? "" : "s", from, pair.crossings == 1 ? "is" : "are", to,
				      int(pair.unsynchronized)),
			      {"from clock " + from, "to clock " + to});
	}
	sdc_exceptions(e);
}

} // namespace checkrtl
YOSYS_NAMESPACE_END
