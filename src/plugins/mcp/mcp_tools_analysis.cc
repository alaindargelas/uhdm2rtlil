// mcp_serve tools: undriven, multidriven, clocks_resets, stat, flops,
// memories, eval, sat_prove, sim, run.
#include "mcp.h"

#include "kernel/ff.h"
#include "kernel/mem.h"

#include <climits>
#include <fstream>
#include <sstream>

USING_YOSYS_NAMESPACE

namespace u2rmcp {

json run_checkrtl(Server &S, const json &a);  // mcp_tools_check.cc

static std::string src_of(Server &S, const RTLIL::AttrObject *o) { return S.resolve_src(o->get_src_attribute()); }

static void put_src(Server &S, json &j, const RTLIL::AttrObject *o, const char *key = "src")
{
	std::string s = src_of(S, o);
	if (!s.empty())
		j[key] = s;
}

// The modules a tool looks at: the one named, or after flatten the top, or
// every module.
static std::vector<RTLIL::Module *> target_modules(Server &S, const json &a, bool flattened)
{
	std::string name = arg_str(a, "module");
	if (!name.empty())
		return {S.find_module(name)};
	if (flattened)
		return {S.top_module()};
	std::vector<RTLIL::Module *> mods;
	for (auto m : S.design->modules())
		if (!m->get_blackbox_attribute())
			mods.push_back(m);
	return mods;
}

// ---- undriven / multidriven ---------------------------------------------------

// Drivers of every net bit of a module after proc.  The nets are the classes
// of wire-to-wire connections only, so that a constant assigned to a net is
// one of its drivers rather than the name of the whole class.
struct NetDrivers {
	RTLIL::Module *m;
	SigMap sm;
	dict<RTLIL::SigBit, std::vector<std::string>> drivers;
	pool<RTLIL::SigBit> used, unknown;
	pool<RTLIL::SigBit> assigned;  // nets with a uhdm_src_lhs wire
	dict<RTLIL::SigBit, RTLIL::Wire *> rep;

	NetDrivers(Server &S, RTLIL::Module *mod) : m(mod)
	{
		for (auto &conn : m->connections())
			for (int i = 0; i < GetSize(conn.first); i++)
				if (conn.first[i].wire && conn.second[i].wire)
					sm.add(conn.first[i], conn.second[i]);
		for (auto &conn : m->connections())
			for (int i = 0; i < GetSize(conn.first); i++)
				if (conn.first[i].wire && !conn.second[i].wire)
					drivers[sm(conn.first[i])].push_back("constant " + RTLIL::Const(conn.second[i].data).as_string());
		for (auto w : m->wires()) {
			bool lhs = has_attr(w, S.design, "uhdm_src_lhs");
			for (int i = 0; i < w->width; i++) {
				RTLIL::SigBit b = sm(RTLIL::SigBit(w, i));
				if (w->port_input)
					drivers[b].push_back(std::string(w->port_output ? "inout" : "input") + " port " + bit_ranges(w, {i}));
				if (w->port_output)
					used.insert(b);
				if (lhs)
					assigned.insert(b);
				auto it = rep.find(b);
				if (it == rep.end() || better(w, it->second))
					rep[b] = w;
			}
		}
		for (auto c : m->cells())
			for (auto &conn : c->connections()) {
				RTLIL::PortDir dir = c->port_dir(conn.first);
				for (int i = 0; i < GetSize(conn.second); i++) {
					RTLIL::SigBit b = sm(conn.second[i]);
					if (!b.wire)
						continue;
					if (dir == RTLIL::PD_OUTPUT || dir == RTLIL::PD_INOUT)
						drivers[b].push_back("cell " + c->name.unescape() + " (" + c->type.unescape() + ") port " +
								     id_text(S.design, conn.first) + (GetSize(conn.second) > 1 ? "[" + std::to_string(i) + "]" : ""));
					if (dir == RTLIL::PD_INPUT || dir == RTLIL::PD_INOUT)
						used.insert(b);
					if (dir == RTLIL::PD_UNKNOWN)
						unknown.insert(b);  // a black box: counted as both
				}
			}
	}

	static bool better(RTLIL::Wire *a, RTLIL::Wire *b)
	{
		if (a->name.isPublic() != b->name.isPublic())
			return a->name.isPublic();
		if ((a->port_id != 0) != (b->port_id != 0))
			return a->port_id != 0;
		return a->name.str().size() < b->name.str().size();
	}
};

struct NetGroup {
	RTLIL::Wire *wire;
	std::vector<int> offsets;
	bool assigned = false;
	std::vector<std::string> drivers;
};

static json net_group_json(Server &S, RTLIL::Module *m, NetGroup &g)
{
	json j = {{"module", name_of(m)}, {"signal", bit_ranges(g.wire, g.offsets)}, {"bits", (int)g.offsets.size()}};
	put_src(S, j, g.wire);
	return j;
}

static json tool_undriven(Server &S, const json &a)
{
	bool flatten = arg_bool(a, "flatten", true);
	std::string only = arg_str(a, "class");
	S.push_copy();
	S.call("proc");
	if (flatten)
		S.call("flatten");
	S.call("opt_clean");
	json nets = json::array();
	int dropped = 0, never = 0;
	for (auto m : target_modules(S, a, flatten)) {
		NetDrivers nd(S, m);
		std::map<RTLIL::Wire *, NetGroup> groups;
		std::vector<RTLIL::Wire *> order;
		for (auto b : nd.used) {
			if (nd.drivers.count(b) || nd.unknown.count(b))
				continue;
			RTLIL::Wire *w = nd.rep.count(b) ? nd.rep.at(b) : b.wire;
			// The representative's own bit of this net.
			int off = b.offset;
			if (w != b.wire)
				for (int i = 0; i < w->width; i++)
					if (nd.sm(RTLIL::SigBit(w, i)) == b) {
						off = i;
						break;
					}
			auto &g = groups[w];
			if (g.wire == nullptr) {
				g.wire = w;
				order.push_back(w);
			}
			g.offsets.push_back(off);
			g.assigned = g.assigned || nd.assigned.count(b);
		}
		std::sort(order.begin(), order.end(), [](RTLIL::Wire *x, RTLIL::Wire *y) { return x->name.str() < y->name.str(); });
		for (auto w : order) {
			auto &g = groups[w];
			std::string cls = g.assigned ? "dropped_driver" : "never_assigned";
			(g.assigned ? dropped : never)++;
			if (!only.empty() && only != cls)
				continue;
			json j = net_group_json(S, m, g);
			j["class"] = cls;
			nets.push_back(j);
		}
	}
	json r = {{"dropped_driver", dropped}, {"never_assigned", never}};
	r["classes"] = "dropped_driver: the source assigns the net (uhdm_src_lhs) but the netlist has no driver -- a reader "
		       "defect to report; never_assigned: no assignment in the source, the RTL leaves it undriven";
	json p = page(nets, arg_int(a, "offset", 0), arg_int(a, "limit", 50), "nets");
	for (auto &it : p.items())
		r[it.key()] = it.value();
	r["after"] = std::string("proc") + (flatten ? "; flatten" : "") + "; opt_clean (on a copy)";
	S.pop();
	return r;
}

static json tool_multidriven(Server &S, const json &a)
{
	bool flatten = arg_bool(a, "flatten", true);
	S.push_copy();
	S.call("proc");
	if (flatten)
		S.call("flatten");
	S.call("opt_clean");
	json nets = json::array();
	for (auto m : target_modules(S, a, flatten)) {
		NetDrivers nd(S, m);
		std::map<RTLIL::Wire *, NetGroup> groups;
		std::vector<RTLIL::Wire *> order;
		for (auto &it : nd.drivers) {
			if (it.second.size() < 2)
				continue;
			RTLIL::Wire *w = nd.rep.count(it.first) ? nd.rep.at(it.first) : it.first.wire;
			int off = it.first.offset;
			if (w != it.first.wire)
				for (int i = 0; i < w->width; i++)
					if (nd.sm(RTLIL::SigBit(w, i)) == it.first) {
						off = i;
						break;
					}
			auto &g = groups[w];
			if (g.wire == nullptr) {
				g.wire = w;
				order.push_back(w);
			}
			g.offsets.push_back(off);
			for (auto &d : it.second)
				if (g.drivers.size() < 6 && std::find(g.drivers.begin(), g.drivers.end(), d) == g.drivers.end())
					g.drivers.push_back(d);
		}
		std::sort(order.begin(), order.end(), [](RTLIL::Wire *x, RTLIL::Wire *y) { return x->name.str() < y->name.str(); });
		for (auto w : order) {
			json j = net_group_json(S, m, groups[w]);
			j["drivers"] = groups[w].drivers;
			nets.push_back(j);
		}
	}
	json r = page(nets, arg_int(a, "offset", 0), arg_int(a, "limit", 50), "nets");
	r["after"] = std::string("proc") + (flatten ? "; flatten" : "") + "; opt_clean (on a copy)";
	S.pop();
	return r;
}

// ---- clocks and resets ----------------------------------------------------------

// The src of a signal named by a path from the top ("clk", "u_a.clk").
static std::string signal_src(Server &S, const std::string &name)
{
	RTLIL::Module *top = S.design->top_module();
	if (top == nullptr)
		return "";
	RTLIL::SigSpec sig;
	if (RTLIL::SigSpec::parse(sig, top, name) && !sig.empty() && sig[0].wire)
		return src_of(S, sig[0].wire);
	return "";
}

static json tool_clocks_resets(Server &S, const json &a)
{
	json r;
	json ports = json::object();
	if (S.has_pass("extract_clocks_resets")) {
		// The top-level clock and reset inputs, found on the flip-flops.
		S.push_copy();
		S.call("proc");
		S.call("flatten");
		S.call("opt_clean");  // the flip-flops then name the top ports, not their aliases
		std::string f = S.tmpfile("clocks_resets.txt");
		remove(f.c_str());
		S.call({"extract_clocks_resets", "-o", f});
		S.pop();
		std::istringstream is(read_file(f));
		std::string line;
		json clocks = json::array(), resets = json::array();
		while (std::getline(is, line)) {
			auto t = split_ws(line);
			if (t.size() >= 2 && t[0] == "CLOCK") {
				json j = {{"name", t[1]}};
				std::string src = signal_src(S, t[1]);
				if (!src.empty())
					j["src"] = src;
				clocks.push_back(j);
			} else if (t.size() >= 3 && t[0] == "RESET") {
				json j = {{"name", t[1]}, {"active", t[2] == "1" ? "high" : "low"}};
				std::string src = signal_src(S, t[1]);
				if (!src.empty())
					j["src"] = src;
				resets.push_back(j);
			}
		}
		ports = {{"clocks", clocks}, {"resets", resets}};
	}
	r["top_ports"] = ports;
	if (S.has_pass("checkrtl")) {
		// The clock and reset domains, traced to their roots by checkrtl.
		json args = json::object();
		args["rules"] = json::array({"clkedge"});
		json rep = run_checkrtl(S, args);
		json clocks = json::array(), resets = json::array();
		for (auto &c : rep.value("clocks", json::array())) {
			json j = c;
			std::string src = signal_src(S, c.value("name", ""));
			if (!src.empty())
				j["src"] = src;
			clocks.push_back(j);
		}
		for (auto &c : rep.value("resets", json::array())) {
			json j = c;
			std::string src = signal_src(S, c.value("name", ""));
			if (!src.empty())
				j["src"] = src;
			resets.push_back(j);
		}
		r["domains"] = {{"flip_flop_bits", rep.value("flip_flop_bits", 0)}, {"clocks", clocks},
				{"unknown_clock_bits", rep.value("unknown_clock_bits", 0)}, {"resets", resets},
				{"no_reset_bits", rep.value("no_reset_bits", 0)}};
	}
	if (!r.contains("domains") && ports.empty())
		throw ToolError("neither checkrtl nor extract_clocks_resets is loaded");
	return r;
}

// ---- stat ---------------------------------------------------------------------

static json tool_stat(Server &S, const json &a)
{
	bool synth = arg_bool(a, "synth", false);
	std::string top = arg_str(a, "module");
	RTLIL::Module *m = S.find_module(top);
	std::string topname = m->name.str(), shown_top = name_of(m);
	m = nullptr;  // not valid after the copy is dropped
	S.push_copy();
	if (synth) {
		std::vector<std::string> cmd = {"synth", "-top", topname};
		if (arg_bool(a, "flatten", false))
			cmd.push_back("-flatten");
		S.call(cmd);
	}
	std::string f = S.tmpfile("stat.json");
	remove(f.c_str());
	S.call({"tee", "-q", "-o", f, "stat", "-json", "-top", topname});
	S.pop();
	std::string text = read_file(f);
	size_t brace = text.find('{');
	if (brace == std::string::npos)
		throw ToolError("stat wrote no JSON");
	json st = json::parse(text.substr(brace));
	json r;
	r["top"] = shown_top;
	if (synth)
		r["after"] = std::string("synth -top") + (arg_bool(a, "flatten", false) ? " -flatten" : "") + " (on a copy)";
	auto brief = [](const json &x) {
		json j;
		for (const char *k : {"num_cells", "num_wires", "num_wire_bits", "num_ports", "num_memories", "num_memory_bits", "num_processes",
				      "num_submodules", "estimated_num_transistors"})
			if (x.contains(k))
				j[std::string(k).substr(4)] = x[k];
		if (x.contains("num_cells_by_type"))
			j["cells_by_type"] = x["num_cells_by_type"];
		return j;
	};
	if (st.contains("design"))
		r["design"] = brief(st["design"]);
	json mods = json::array();
	for (auto &it : st["modules"].items()) {
		json j = brief(it.value());
		j["name"] = RTLIL::unescape_id(it.key());
		mods.push_back(j);
	}
	json p = page(mods, arg_int(a, "offset", 0), arg_int(a, "limit", 20), "modules");
	for (auto &it : p.items())
		r[it.key()] = it.value();
	return r;
}

// ---- flops / memories --------------------------------------------------------------

static json tool_flops(Server &S, const json &a)
{
	bool flatten = arg_bool(a, "flatten", false);
	S.push_copy();
	S.call("proc");
	if (flatten)
		S.call("flatten");
	json items = json::array();
	int bits = 0;
	for (auto m : target_modules(S, a, flatten)) {
		for (auto c : m->cells()) {
			if (!c->is_builtin_ff())
				continue;
			FfData ff(nullptr, c);
			bits += ff.width;
			json j = {{"module", name_of(m)}, {"q", sig_text(ff.sig_q)}, {"width", ff.width}, {"type", c->type.unescape()}};
			if (ff.has_clk)
				j["clock"] = std::string(ff.pol_clk ? "posedge " : "negedge ") + sig_text(ff.sig_clk);
			else if (ff.has_aload)
				j["latch_enable"] = std::string(ff.pol_aload ? "high " : "low ") + sig_text(ff.sig_aload);
			if (ff.has_arst)
				j["async_reset"] = {{"signal", sig_text(ff.sig_arst)}, {"active", ff.pol_arst ? "high" : "low"}, {"value", const_text(ff.val_arst)}};
			if (ff.has_srst)
				j["sync_reset"] = {{"signal", sig_text(ff.sig_srst)}, {"active", ff.pol_srst ? "high" : "low"}, {"value", const_text(ff.val_srst)}};
			if (ff.has_sr)
				j["set_reset"] = {{"set", sig_text(ff.sig_set)}, {"clr", sig_text(ff.sig_clr)}};
			if (ff.has_ce)
				j["enable"] = std::string(ff.pol_ce ? "" : "!") + sig_text(ff.sig_ce);
			if (ff.val_init.is_fully_def())
				j["init"] = const_text(ff.val_init);
			put_src(S, j, c);
			items.push_back(j);
		}
	}
	json r = page(items, arg_int(a, "offset", 0), arg_int(a, "limit", 50), "flops");
	r["bits"] = bits;
	r["after"] = std::string("proc") + (flatten ? "; flatten" : "") + " (on a copy)";
	S.pop();
	return r;
}

static json tool_memories(Server &S, const json &a)
{
	bool flatten = arg_bool(a, "flatten", false);
	S.push_copy();
	S.call("proc");
	if (flatten)
		S.call("flatten");
	json items = json::array();
	for (auto m : target_modules(S, a, flatten)) {
		for (auto &mem : Mem::get_all_memories(m)) {
			json j = {{"module", name_of(m)}, {"name", id_text(S.design, mem.memid)}, {"width", mem.width}, {"size", mem.size}};
			if (mem.start_offset)
				j["offset"] = mem.start_offset;
			json rd = json::array(), wr = json::array();
			for (auto &p : mem.rd_ports) {
				json q = {{"addr", sig_text(p.addr)}, {"data", sig_text(p.data)}};
				q["clock"] = p.clk_enable ? std::string(p.clk_polarity ? "posedge " : "negedge ") + sig_text(p.clk) : "async";
				rd.push_back(q);
			}
			for (auto &p : mem.wr_ports) {
				json q = {{"addr", sig_text(p.addr)}, {"data", sig_text(p.data)}};
				q["clock"] = p.clk_enable ? std::string(p.clk_polarity ? "posedge " : "negedge ") + sig_text(p.clk) : "async";
				wr.push_back(q);
			}
			j["read_ports"] = rd;
			j["write_ports"] = wr;
			if (!mem.inits.empty())
				j["initialized"] = true;
			put_src(S, j, &mem);
			items.push_back(j);
		}
	}
	json r = page(items, arg_int(a, "offset", 0), arg_int(a, "limit", 50), "memories");
	r["after"] = std::string("proc") + (flatten ? "; flatten" : "") + " (on a copy)";
	S.pop();
	return r;
}

// ---- eval / sat_prove -------------------------------------------------------------

// "sig" -> value pairs, from {"sig": value} or [["sig", value]].
static std::vector<std::pair<std::string, std::string>> sig_values(const json &a, const char *key)
{
	std::vector<std::pair<std::string, std::string>> out;
	if (!a.contains(key) || a[key].is_null())
		return out;
	auto value = [](const json &v) { return v.is_string() ? v.get<std::string>() : v.dump(); };
	if (a[key].is_object()) {
		for (auto &it : a[key].items())
			out.push_back({it.key(), value(it.value())});
		return out;
	}
	if (a[key].is_array()) {
		for (auto &p : a[key]) {
			if (!p.is_array() || p.size() != 2 || !p[0].is_string())
				throw ToolError(std::string("'") + key + "' must be {\"signal\": value} or [[\"signal\", value], ...]");
			out.push_back({p[0].get<std::string>(), value(p[1])});
		}
		return out;
	}
	throw ToolError(std::string("'") + key + "' must be {\"signal\": value} or [[\"signal\", value], ...]");
}

// Prepares a copy of the design for sat: one flat module, no processes, no
// memories, synchronous flip-flops only.
static RTLIL::Module *sat_prepare(Server &S, const json &a)
{
	RTLIL::Module *m = S.find_module(arg_str(a, "module"));
	std::string name = m->name.str();
	S.push_copy();
	S.call({"hierarchy", "-top", name});
	S.call("proc");
	S.call("flatten");
	S.call("memory_collect");
	S.call("memory_map");
	S.call(arg_bool(a, "clk2fflogic", false) ? "clk2fflogic" : "async2sync");
	S.call("dffunmap");
	S.call("chformal -lower");
	S.call("delete t:$print");
	S.call("opt_clean");
	return S.design->module(name);
}

// The values of a WaveJSON dump (sat -dump_json): signal -> one value per
// step, steps 1..`steps`.  A multi-bit signal's wave holds '=' for a new value
// (taken from "data"), a 1-bit signal's the bit itself; '.' repeats, '4' is a
// step with no value (the leading step 0 of a sequential problem).
static json wave_values(const std::string &path, const std::set<std::string> &keep, int steps)
{
	json out = json::object();
	std::string text = read_file(path);
	if (text.empty())
		return out;
	json w = json::parse(text);
	for (auto &s : w["signal"]) {
		std::string name = s.value("name", "");
		if (!keep.empty() && !keep.count(name))
			continue;
		std::string wave = s.value("wave", "");
		bool multi = s.contains("data");
		json data = s.value("data", json::array());
		json values = json::array();
		size_t di = 0;
		json last = nullptr;
		for (char ch : wave) {
			if (ch == '.') {
				values.push_back(last);
				continue;
			}
			std::string v;
			if (multi) {
				v = di < data.size() ? data[di].get<std::string>() : "";
				di++;
			} else if (ch != '4')
				v = std::string(1, ch);
			if (ch == '4' || v.empty())
				last = nullptr;
			else if (v.find_first_not_of("01") == std::string::npos)
				last = std::to_string(v.size()) + "'b" + v;
			else
				last = std::to_string(v.size()) + "'b" + v;  // with x bits
			values.push_back(last);
		}
		while ((int)values.size() > steps)
			values.erase(values.begin());
		out[name] = values;
	}
	return out;
}

static std::vector<std::string> sat_common(Server &S, const json &a, std::set<std::string> &show)
{
	std::vector<std::string> cmd = {"sat"};
	int seq = std::max(1, arg_int(a, "seq", 1));
	if (!arg_bool(a, "tempinduct", false)) {
		cmd.push_back("-seq");
		cmd.push_back(std::to_string(seq));
	}
	for (auto &sv : sig_values(a, "set")) {
		cmd.push_back("-set");
		cmd.push_back(sv.first);
		cmd.push_back(sv.second);
	}
	for (auto &sv : sig_values(a, "set_at")) {
		// "3:sig" -> -set-at 3 sig value
		size_t colon = sv.first.find(':');
		if (colon == std::string::npos)
			throw ToolError("set_at keys are \"<step>:<signal>\"");
		cmd.push_back("-set-at");
		cmd.push_back(sv.first.substr(0, colon));
		cmd.push_back(sv.first.substr(colon + 1));
		cmd.push_back(sv.second);
	}
	if (arg_bool(a, "set_init_zero", true))
		cmd.push_back("-set-init-zero");
	for (auto &s : arg_strs(a, "show")) {
		cmd.push_back("-show");
		cmd.push_back(s);
		show.insert(s);
	}
	cmd.push_back("-timeout");
	cmd.push_back(std::to_string(std::max(1, arg_int(a, "timeout", 30))));
	cmd.push_back("-dump_json");
	cmd.push_back(S.tmpfile("sat.json"));
	remove(S.tmpfile("sat.json").c_str());
	return cmd;
}

static json tool_eval(Server &S, const json &a)
{
	if (arg_bool(a, "tempinduct", false))
		throw ToolError("eval does not take tempinduct");
	sat_prepare(S, a);
	std::set<std::string> show;
	auto cmd = sat_common(S, a, show);
	if (show.empty())
		throw ToolError("give 'show': the signals to evaluate");
	size_t m = S.mark();
	S.call(cmd);
	std::string log = S.log_since(m);
	json r;
	if (log.find("TIMEOUT") != std::string::npos)
		r["result"] = "timeout";
	else if (log.find("SAT solving finished - no model found") != std::string::npos)
		r["result"] = "unsatisfiable";
	else if (log.find("SAT solving finished - model found") != std::string::npos) {
		r["result"] = "sat";
		r["values"] = wave_values(S.tmpfile("sat.json"), show, std::max(1, arg_int(a, "seq", 1)));
	} else
		r["result"] = "unknown";
	r["steps"] = std::max(1, arg_int(a, "seq", 1));
	r["after"] = "proc; flatten; memory_map; async2sync; dffunmap (on a copy)";
	S.pop();
	return r;
}

static json tool_sat_prove(Server &S, const json &a)
{
	sat_prepare(S, a);
	std::set<std::string> show;
	auto cmd = sat_common(S, a, show);
	auto prove = sig_values(a, "prove");
	bool asserts = arg_bool(a, "prove_asserts", false);
	if (prove.empty() && !asserts)
		throw ToolError("give 'prove' ({\"signal\": value}) or prove_asserts: true");
	for (auto &sv : prove) {
		cmd.push_back("-prove");
		cmd.push_back(sv.first);
		cmd.push_back(sv.second);
		show.insert(sv.first);
	}
	if (asserts)
		cmd.push_back("-prove-asserts");
	bool tempinduct = arg_bool(a, "tempinduct", false);
	if (tempinduct) {
		cmd.push_back("-tempinduct");
		cmd.push_back("-maxsteps");
		cmd.push_back(std::to_string(std::max(1, arg_int(a, "seq", 20))));
	} else if (arg_int(a, "prove_skip", 0) > 0) {
		cmd.push_back("-prove-skip");
		cmd.push_back(std::to_string(arg_int(a, "prove_skip", 0)));
	}
	std::vector<std::string> asked = arg_strs(a, "show");
	std::set<std::string> shown(asked.begin(), asked.end());
	for (auto &s : show) {
		if (shown.count(s))
			continue;
		cmd.push_back("-show");
		cmd.push_back(s);
	}
	size_t m = S.mark();
	S.call(cmd);
	std::string log = S.log_since(m);
	json r;
	if (log.find("TIMEOUT") != std::string::npos)
		r["result"] = "timeout";
	else if (log.find("Induction step proven: SUCCESS") != std::string::npos ||
		 log.find("no model found: SUCCESS") != std::string::npos)
		r["result"] = "proven";
	else if (log.find("proved base case for") != std::string::npos)
		r["result"] = "proven_bounded";
	else if (log.find("model found: FAIL") != std::string::npos || log.find("model found for base case: FAIL") != std::string::npos) {
		r["result"] = "failed";
		r["counterexample"] = wave_values(S.tmpfile("sat.json"), show, tempinduct ? INT_MAX : std::max(1, arg_int(a, "seq", 1)));
	} else if (log.find("proof failed") != std::string::npos)
		r["result"] = "inconclusive";
	else
		r["result"] = "unknown";
	r["meaning"] = tempinduct ? "proven: holds in every reachable state (induction); inconclusive: induction did not converge "
				    "within 'seq' steps"
				  : "proven: holds at every one of the 'seq' steps (after prove_skip) from the initial state";
	r["after"] = "proc; flatten; memory_map; async2sync; dffunmap (on a copy)";
	S.pop();
	return r;
}

// ---- sim ------------------------------------------------------------------------

static json tool_sim(Server &S, const json &a)
{
	RTLIL::Module *m = S.find_module(arg_str(a, "module"));
	std::string name = m->name.str();
	std::string vcd = arg_str(a, "vcd");
	if (vcd.empty())
		vcd = S.tmpfile("sim_rev" + std::to_string(S.revision) + ".vcd");
	S.push_copy();
	S.call({"hierarchy", "-top", name});
	S.call("proc");
	S.call("flatten");
	S.call("memory_collect");
	S.call("delete t:$print t:$check t:$assert");
	// Inputs held at a constant: no longer ports, driven by the value.
	RTLIL::Module *top = S.design->module(name);
	json held = json::object();
	for (auto &sv : sig_values(a, "set")) {
		RTLIL::Wire *w = top->wire(RTLIL::escape_id(sv.first));
		if (w == nullptr || !w->port_input)
			throw ToolError("'" + sv.first + "' is not an input of " + name_of(top));
		RTLIL::SigSpec value;
		if (!RTLIL::SigSpec::parse(value, nullptr, sv.second) || !value.is_fully_const())
			throw ToolError("bad value '" + sv.second + "' for " + sv.first + " (an integer or a Verilog constant: 4'b1010)");
		value.extend_u0(w->width);
		w->port_input = false;
		top->connect(w, value);
		held[sv.first] = sv.second;
	}
	top->fixup_ports();
	S.call("opt_clean");
	std::vector<std::string> cmd = {"sim"};
	std::string clock = arg_str(a, "clock");
	if (!clock.empty()) {
		cmd.push_back("-clock");
		cmd.push_back(clock);
	}
	std::string reset = arg_str(a, "reset");
	if (!reset.empty()) {
		cmd.push_back(arg_bool(a, "reset_active_low", false) ? "-resetn" : "-reset");
		cmd.push_back(reset);
		cmd.push_back("-rstlen");
		cmd.push_back(std::to_string(arg_int(a, "reset_cycles", 2)));
	}
	if (arg_bool(a, "zinit", true))
		cmd.push_back("-zinit");
	cmd.push_back("-n");
	cmd.push_back(std::to_string(std::max(1, arg_int(a, "cycles", 20))));
	cmd.push_back("-vcd");
	cmd.push_back(vcd);
	S.call(cmd);
	S.pop();
	json r = {{"vcd", vcd}, {"cycles", std::max(1, arg_int(a, "cycles", 20))}};
	if (!held.empty())
		r["held"] = held;
	r["note"] = "inputs other than the clock, the reset and 'set' are x; read the trace with vcd_list / vcd_signal / vcd_values";
	return r;
}

// ---- run ---------------------------------------------------------------------------

static std::string fingerprint(RTLIL::Design *d)
{
	size_t cells = 0, wires = 0, procs = 0, conns = 0, mods = 0;
	for (auto m : d->modules()) {
		mods++;
		cells += m->cells().size();
		wires += m->wires().size();
		procs += m->processes.size();
		conns += m->connections().size();
	}
	return stringf("%zu/%zu/%zu/%zu/%zu", mods, cells, wires, procs, conns);
}

static json tool_run(Server &S, const json &a)
{
	std::string cmd = arg_str(a, "command");
	if (cmd.empty())
		throw ToolError("give 'command'");
	std::string before = fingerprint(S.design);
	size_t m = S.mark();
	S.call(cmd);
	std::string log = S.log_since(m);
	json r;
	if (log.size() > S.max_log)
		log = "[... " + std::to_string(log.size() - S.max_log) + " characters cut ...]\n" + log.substr(log.size() - S.max_log);
	r["log"] = log;
	if (fingerprint(S.design) != before || arg_bool(a, "new_revision", false)) {
		S.new_revision("run: " + cmd);
		r["new_revision"] = true;
	}
	return r;
}

// ---- registration -------------------------------------------------------------------

static json flat_schema(const char *what)
{
	return schema({{"flatten", {{"type", "boolean"}, {"description", what}}},
		       {"module", {{"type", "string"}, {"description", "Only this module (without flatten)"}}},
		       {"offset", {{"type", "integer"}}},
		       {"limit", {{"type", "integer"}}}});
}

static ToolRegistrar reg_undriven({"undriven",
	"Nets that are read and have no driver, after proc (and flatten, by default) on a copy. Each is classed by the "
	"uhdm_src_lhs attribute: dropped_driver (the source assigns it: a reader defect) or never_assigned (the RTL never "
	"assigns it). With src.",
	[] {
		json s = flat_schema("Flatten first (default true): hierarchical names, ports of instances resolved");
		s["properties"]["class"] = {{"type", "string"}, {"enum", {"dropped_driver", "never_assigned"}}, {"description", "List only this class"}};
		return s;
	}(),
	tool_undriven});

static ToolRegistrar reg_multidriven({"multidriven", "Nets with more than one driver, after proc (and flatten, by default) on a copy; with the drivers and src.",
	flat_schema("Flatten first (default true)"), tool_multidriven});

static ToolRegistrar reg_clocks_resets({"clocks_resets",
	"The clocks and resets: the top-level clock / reset inputs (extract_clocks_resets) and the clock and reset domains "
	"traced by checkrtl, with flip-flop counts and src.",
	schema(json::object()), tool_clocks_resets});

static ToolRegistrar reg_stat({"stat", "Cell and wire counts (yosys stat) of a module and its hierarchy; optionally after synth, on a copy.",
	schema({{"module", {{"type", "string"}, {"description", "Top of the count (default: the top)"}}},
		{"synth", {{"type", "boolean"}, {"description", "Run 'synth -top' on a copy first (default false)"}}},
		{"flatten", {{"type", "boolean"}, {"description", "With synth: synth -flatten"}}},
		{"offset", {{"type", "integer"}}}, {"limit", {{"type", "integer"}}}}),
	tool_stat});

static ToolRegistrar reg_flops({"flops", "The flip-flops and latches after proc (on a copy): Q, width, clock edge, resets, enable, init, src.",
	flat_schema("Flatten first (default false)"), tool_flops});

static ToolRegistrar reg_memories({"memories", "The memories after proc (on a copy): width, size, read / write ports with their clocks, src.",
	flat_schema("Flatten first (default false)"), tool_memories});

static json sat_props(bool prove)
{
	json p = {{"module", {{"type", "string"}, {"description", "Module (default: the top); flattened on a copy"}}},
		  {"set", {{"description", "Constraints on every step: {\"en\": 1, \"d\": \"4'b1010\"}"}}},
		  {"set_at", {{"description", "Constraints on one step: {\"2:en\": 0}"}}},
		  {"seq", {{"type", "integer"}, {"description", prove ? "Steps (default 1; the induction depth with tempinduct, default 20)" : "Steps (default 1)"}}},
		  {"set_init_zero", {{"type", "boolean"}, {"description", "Registers start at 0 (default true); false: free initial state"}}},
		  {"show", {{"type", "array"}, {"items", {{"type", "string"}}}, {"description", "Signals whose values are returned"}}},
		  {"clk2fflogic", {{"type", "boolean"}, {"description", "Model asynchronous resets exactly (clk2fflogic) instead of async2sync"}}},
		  {"timeout", {{"type", "integer"}, {"description", "Seconds (default 30)"}}}};
	if (prove) {
		p["prove"] = {{"description", "What must hold: {\"ovf\": 0}, [[\"q\", \"d\"]]"}};
		p["prove_asserts"] = {{"type", "boolean"}, {"description", "Prove the design's assertions"}};
		p["prove_skip"] = {{"type", "integer"}, {"description", "Do not check the first N steps"}};
		p["tempinduct"] = {{"type", "boolean"}, {"description", "Prove for every reachable state by temporal induction"}};
	}
	return p;
}

static ToolRegistrar reg_eval({"eval",
	"Find values of signals under constraints (yosys sat, on a flattened copy): set inputs, run 'seq' steps, read 'show'. "
	"Values are given per step.",
	schema(sat_props(false), {"show"}), tool_eval});

static ToolRegistrar reg_sat_prove({"sat_prove",
	"Prove that signals have values (yosys sat -prove, on a flattened copy), for 'seq' steps from reset or for every "
	"reachable state (tempinduct). Returns proven / proven_bounded / failed (with a counterexample per step) / "
	"inconclusive / timeout.",
	schema(sat_props(true)), tool_sat_prove});

static ToolRegistrar reg_sim({"sim",
	"Simulate the design (yosys sim, on a flattened copy) for some clock cycles and write a VCD, to read with the vcd_* tools.",
	schema({{"module", {{"type", "string"}}},
		{"clock", {{"type", "string"}, {"description", "Clock input"}}},
		{"reset", {{"type", "string"}, {"description", "Reset input, held active for reset_cycles"}}},
		{"reset_active_low", {{"type", "boolean"}}},
		{"reset_cycles", {{"type", "integer"}, {"description", "Default 2"}}},
		{"cycles", {{"type", "integer"}, {"description", "Default 20"}}},
		{"zinit", {{"type", "boolean"}, {"description", "Registers start at 0 (default true)"}}},
		{"set", {{"description", "Inputs held at a value for the whole run: {\"en\": 1, \"d\": \"4'd5\"}"}}},
		{"vcd", {{"type", "string"}, {"description", "Output file (default: in the server's work directory)"}}}}),
	tool_sim});

static ToolRegistrar reg_run({"run",
	"Run any yosys command on the live design and return its log. Enabled by mcp_serve -allow-run. A command that "
	"changes the design starts a new revision.",
	schema({{"command", {{"type", "string"}}}, {"new_revision", {{"type", "boolean"}, {"description", "Start a new revision even if nothing seems changed"}}}},
	       {"command"}),
	tool_run});

}  // namespace u2rmcp
