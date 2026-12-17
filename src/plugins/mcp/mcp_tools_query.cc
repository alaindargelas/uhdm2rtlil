// mcp_serve tools: select, drivers, loads.
#include "mcp.h"

#include <functional>

USING_YOSYS_NAMESPACE

namespace u2rmcp {

static json object_entry(Server &S, RTLIL::Module *m, const std::string &kind, const std::string &name, const std::string &src)
{
	json j = {{"module", name_of(m)}, {"kind", kind}, {"name", name}};
	if (!src.empty())
		j["src"] = S.resolve_src(src);
	return j;
}

static json tool_select(Server &S, const json &a)
{
	std::string expr = arg_str(a, "expr");
	if (expr.empty())
		throw ToolError("give 'expr', a yosys selection (e.g. 'top/w:q*', 't:$dff', 'top/w:y %ci*')");
	bool expand = arg_bool(a, "expand", false);
	bool proc = arg_bool(a, "proc", false);
	if (proc) {
		S.push_copy();
		S.call("proc");
	}
	RTLIL::Selection sel = eval_select_args(split_ws(expr), S.design);
	json items = json::array();
	for (auto m : S.design->modules()) {
		if (!sel.selected_module(m->name))
			continue;
		bool whole = sel.selected_whole_module(m->name);
		if (whole && !expand) {
			json j = {{"module", name_of(m)}, {"kind", "module"}, {"name", name_of(m)}};
			std::string src = m->get_src_attribute();
			if (!src.empty())
				j["src"] = S.resolve_src(src);
			items.push_back(j);
			continue;
		}
		for (auto w : m->wires())
			if (whole || sel.selected_member(m->name, w->name)) {
				json j = object_entry(S, m, "wire", w->name.unescape(), w->get_src_attribute());
				j["width"] = w->width;
				if (w->port_input || w->port_output)
					j["port"] = w->port_input && w->port_output ? "inout" : w->port_input ? "input" : "output";
				items.push_back(j);
			}
		for (auto c : m->cells())
			if (whole || sel.selected_member(m->name, c->name)) {
				json j = object_entry(S, m, "cell", c->name.unescape(), c->get_src_attribute());
				j["type"] = c->type.unescape();
				items.push_back(j);
			}
		for (auto &it : m->processes)
			if (whole || sel.selected_member(m->name, it.second->name))
				items.push_back(object_entry(S, m, "process", it.second->name.unescape(), it.second->get_src_attribute()));
		for (auto &it : m->memories)
			if (whole || sel.selected_member(m->name, it.second->name))
				items.push_back(object_entry(S, m, "memory", it.second->name.unescape(), it.second->get_src_attribute()));
	}
	json r = page(items, arg_int(a, "offset", 0), arg_int(a, "limit", 100), "objects");
	r["expr"] = expr;
	if (proc) {
		r["after"] = "proc (on a copy)";
		S.pop();
	}
	return r;
}

// ---- drivers / loads -----------------------------------------------------------

// Walks the actions and switches of a process.
static void walk_case(const RTLIL::CaseRule *cs, const std::function<void(const RTLIL::SigSpec &, bool)> &fn)
{
	for (auto &act : cs->actions) {
		fn(act.first, true);
		fn(act.second, false);
	}
	for (auto sw : cs->switches) {
		fn(sw->signal, false);
		for (auto c : sw->cases) {
			for (auto &cmp : c->compare)
				fn(cmp, false);
			walk_case(c, fn);
		}
	}
}

static void walk_process(const RTLIL::Process *p, const std::function<void(const RTLIL::SigSpec &, bool)> &fn)
{
	walk_case(&p->root_case, fn);
	for (auto sync : p->syncs) {
		fn(sync->signal, false);
		for (auto &act : sync->actions) {
			fn(act.first, true);
			fn(act.second, false);
		}
		for (auto &mw : sync->mem_write_actions) {
			fn(mw.address, false);
			fn(mw.data, false);
			fn(mw.enable, false);
		}
	}
}

static json drivers_or_loads(Server &S, const json &a, bool want_drivers)
{
	std::string signal = arg_str(a, "signal");
	if (signal.empty())
		throw ToolError("give 'signal': a wire, a bit or a slice of it (q, q[3], q[7:4])");
	bool proc = arg_bool(a, "proc", false);
	std::string module_name = arg_str(a, "module");
	int limit = arg_int(a, "limit", 50);
	if (proc) {
		S.push_copy();
		S.call("proc");
	}
	RTLIL::Module *m = S.find_module(module_name);
	RTLIL::SigSpec sig;
	if (!RTLIL::SigSpec::parse(sig, m, signal) || sig.empty())
		throw ToolError("no signal '" + signal + "' in module " + name_of(m));
	SigMap sm(m);
	// Canonical bit -> index in the asked signal.
	dict<RTLIL::SigBit, std::vector<int>> want;
	RTLIL::SigSpec mapped = sm(sig);
	for (int i = 0; i < GetSize(mapped); i++)
		want[mapped[i]].push_back(i);

	json items = json::array();
	auto matched = [&](const RTLIL::SigSpec &s) {
		std::vector<int> idx;
		for (auto bit : sm(s)) {
			auto it = want.find(bit);
			if (it != want.end())
				idx.insert(idx.end(), it->second.begin(), it->second.end());
		}
		return idx;
	};
	// The bits of the asked signal, written like the signal.
	auto bits_of = [&](std::vector<int> idx) {
		std::sort(idx.begin(), idx.end());
		idx.erase(std::unique(idx.begin(), idx.end()), idx.end());
		if ((int)idx.size() == GetSize(sig))
			return sig_text(sig);
		RTLIL::SigSpec part;
		for (int i : idx)
			part.append(sig[i]);
		return sig_text(part);
	};

	for (auto c : m->cells()) {
		for (auto &conn : c->connections()) {
			RTLIL::PortDir dir = c->port_dir(conn.first);
			bool out = dir == RTLIL::PD_OUTPUT || dir == RTLIL::PD_INOUT;
			bool in = dir == RTLIL::PD_INPUT || dir == RTLIL::PD_INOUT;
			bool unknown = dir == RTLIL::PD_UNKNOWN;
			if (!(want_drivers ? out || unknown : in || unknown))
				continue;
			auto idx = matched(conn.second);
			if (idx.empty())
				continue;
			json j = {{"kind", "cell"}, {"name", c->name.unescape()}, {"type", c->type.unescape()},
				  {"port", id_text(S.design, conn.first)}, {"bits", bits_of(idx)}};
			if (unknown)
				j["direction"] = "unknown";
			std::string src = c->get_src_attribute();
			if (!src.empty())
				j["src"] = S.resolve_src(src);
			items.push_back(j);
		}
	}
	for (auto &it : m->processes) {
		std::vector<int> idx;
		walk_process(it.second, [&](const RTLIL::SigSpec &s, bool lhs) {
			if (lhs == want_drivers) {
				auto i = matched(s);
				idx.insert(idx.end(), i.begin(), i.end());
			}
		});
		if (idx.empty())
			continue;
		json j = {{"kind", "process"}, {"name", it.second->name.unescape()}, {"bits", bits_of(idx)}};
		std::string src = it.second->get_src_attribute();
		if (!src.empty())
			j["src"] = S.resolve_src(src);
		items.push_back(j);
	}
	for (auto id : m->ports) {
		RTLIL::Wire *w = m->wire(id);
		if (w == nullptr || !(want_drivers ? w->port_input : w->port_output))
			continue;
		auto idx = matched(RTLIL::SigSpec(w));
		if (idx.empty())
			continue;
		json j = {{"kind", "port"}, {"name", w->name.unescape()}, {"direction", w->port_input && w->port_output ? "inout" : w->port_input ? "input" : "output"},
			  {"bits", bits_of(idx)}};
		std::string src = w->get_src_attribute();
		if (!src.empty())
			j["src"] = S.resolve_src(src);
		items.push_back(j);
	}
	if (want_drivers) {
		std::vector<int> idx;
		for (int i = 0; i < GetSize(mapped); i++)
			if (!mapped[i].wire)
				idx.push_back(i);
		if (!idx.empty()) {
			RTLIL::SigSpec value;
			for (int i : idx)
				value.append(mapped[i]);
			items.push_back({{"kind", "constant"}, {"bits", bits_of(idx)}, {"value", sig_text(value)}});
		}
	}

	json r;
	r["module"] = name_of(m);
	r["signal"] = sig_text(sig);
	RTLIL::Wire *sig_wire = nullptr;
	for (auto &chunk : sig.chunks())
		if (chunk.wire && (sig_wire == nullptr || sig_wire == chunk.wire))
			sig_wire = chunk.wire;
		else
			sig_wire = nullptr;
	if (sig_wire) {
		RTLIL::Wire *w = sig_wire;
		std::string src = w->get_src_attribute();
		if (!src.empty())
			r["src"] = S.resolve_src(src);
		if (has_attr(w, S.design, "uhdm_src_lhs"))
			r["assigned_in_source"] = true;
	}
	// The other names of the same net (assignments and port connections).
	json aliases = json::array();
	for (auto w : m->wires()) {
		if (aliases.size() >= 10)
			break;
		bool any = false;
		for (auto bit : sm(RTLIL::SigSpec(w)))
			if (want.count(bit)) {
				any = true;
				break;
			}
		if (any && (!sig.is_wire() || sig.as_wire() != w) && w->name.isPublic())
			aliases.push_back(w->name.unescape());
	}
	if (!aliases.empty())
		r["aliases"] = aliases;
	json p = page(items, arg_int(a, "offset", 0), limit, want_drivers ? "drivers" : "loads");
	for (auto &it : p.items())
		r[it.key()] = it.value();
	if (proc)
		r["after"] = "proc (on a copy)";
	if (proc)
		S.pop();
	return r;
}

static json tool_drivers(Server &S, const json &a) { return drivers_or_loads(S, a, true); }
static json tool_loads(Server &S, const json &a) { return drivers_or_loads(S, a, false); }

static json signal_schema()
{
	return schema({{"signal", {{"type", "string"}, {"description", "A wire, a bit or a slice: q, q[3], q[7:4]"}}},
		       {"module", {{"type", "string"}, {"description", "Module (default: the top)"}}},
		       {"proc", {{"type", "boolean"}, {"description", "Run 'proc' on a copy first: registers become $dff cells (default false: processes)"}}},
		       {"offset", {{"type", "integer"}}},
		       {"limit", {{"type", "integer"}}}},
		      {"signal"});
}

static ToolRegistrar reg_select({"select",
	"Evaluate a yosys selection expression on the live design and list the objects (module, kind, name, src). "
	"Examples: 'top/w:q*', 'top/t:$dff', 'top/w:y %ci*' (fan-in cone), 'top/w:a %co*' (fan-out cone), 'a:uhdm_src_lhs'.",
	schema({{"expr", {{"type", "string"}}},
		{"expand", {{"type", "boolean"}, {"description", "List the members of wholly selected modules (default false)"}}},
		{"proc", {{"type", "boolean"}, {"description", "Run 'proc' on a copy first, so that cones (%ci / %co) go through the logic of always blocks / processes (default false)"}}},
		{"offset", {{"type", "integer"}}},
		{"limit", {{"type", "integer"}, {"description", "Default 100"}}}},
	       {"expr"}),
	tool_select});

static ToolRegistrar reg_drivers({"drivers",
	"What drives a signal in its module: cells (with output port), processes, input ports, constants; and the other "
	"names of the net. Each with src.",
	signal_schema(), tool_drivers});

static ToolRegistrar reg_loads({"loads", "What reads a signal in its module: cells (with input port), processes, output ports. Each with src.",
	signal_schema(), tool_loads});

}  // namespace u2rmcp
