// mcp_serve tools: vcd_list, vcd_signal, vcd_values, vcd_changed -- waveform
// queries on a VCD, with the model and loader of tools/vcd_mcp.cpp (the
// indexed inspector of the co-sim probe flow), compiled in here.

// Every header vcd_mcp.cpp includes, first, so that its own includes inside
// the namespace below are no-ops.
#include <algorithm>
#include <cctype>
#include <cerrno>
#include <csignal>
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <regex>
#include <string>
#include <unordered_map>
#include <vector>

#include <fcntl.h>
#include <sys/mman.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <unistd.h>

namespace vcdmcp {
#define VCD_MCP_NO_MAIN
#include "../../../tools/vcd_mcp.cpp"
}  // namespace vcdmcp

#include "mcp.h"

#include <memory>

USING_YOSYS_NAMESPACE

namespace u2rmcp {

struct LoadedVcd {
	std::string path;
	time_t mtime = 0;
	off_t size = 0;
	std::unique_ptr<vcdmcp::Model> model;
};

// The last VCDs read, parsed once each.
static std::vector<LoadedVcd> &vcd_cache()
{
	static std::vector<LoadedVcd> cache;
	return cache;
}

static const vcdmcp::Model &get_vcd(const json &a)
{
	std::string path = arg_str(a, "vcd");
	if (path.empty())
		throw ToolError("give 'vcd', the path of a VCD file");
	struct stat st;
	if (stat(path.c_str(), &st) != 0)
		throw ToolError("cannot read " + path);
	auto &cache = vcd_cache();
	for (auto &l : cache)
		if (l.path == path && l.mtime == st.st_mtime && l.size == st.st_size)
			return *l.model;
	cache.erase(std::remove_if(cache.begin(), cache.end(), [&](const LoadedVcd &l) { return l.path == path; }), cache.end());
	if (cache.size() >= 2)
		cache.erase(cache.begin());
	LoadedVcd l;
	l.path = path;
	l.mtime = st.st_mtime;
	l.size = st.st_size;
	l.model.reset(new vcdmcp::Model);
	if (!vcdmcp::load_vcd(path.c_str(), *l.model, false))
		throw ToolError("cannot parse the VCD " + path);
	cache.push_back(std::move(l));
	return *cache.back().model;
}

// Names matching a pattern: a substring, or "re:<regex>".
static std::vector<std::pair<std::string, uint32_t>> matches(const vcdmcp::Model &m, const std::string &pat)
{
	std::vector<std::pair<std::string, uint32_t>> hits;
	for (auto &nv : m.names)
		if (pat.empty() || vcdmcp::pattern_match(pat, nv.first))
			hits.push_back(nv);
	std::sort(hits.begin(), hits.end());
	hits.erase(std::unique(hits.begin(), hits.end(), [](const auto &x, const auto &y) { return x.first == y.first; }), hits.end());
	return hits;
}

static uint64_t arg_time(const json &a, const char *key, uint64_t def)
{
	if (!a.contains(key) || a[key].is_null())
		return def;
	if (a[key].is_number_unsigned() || a[key].is_number_integer())
		return a[key].get<uint64_t>();
	throw ToolError(std::string("'") + key + "' must be a time in the VCD's units");
}

// The src of a VCD signal "top.u_a.g[0].u.q" in the loaded design: the path
// is walked down the instances (an instance name may itself hold dots: the
// longest name that matches is taken), the last part is a wire.
static std::string hier_src(Server &S, const std::string &path)
{
	if (S.revision == 0 || !S.design_valid)
		return "";
	RTLIL::Module *m = S.design->top_module();
	if (m == nullptr)
		return "";
	std::string top = name_of(m);
	if (path.compare(0, top.size() + 1, top + ".") != 0)
		return "";
	std::string rest = path.substr(top.size() + 1);
	while (!rest.empty()) {
		if (RTLIL::Wire *w = m->wire(RTLIL::escape_id(rest)))
			return S.resolve_src(w->get_src_attribute());
		RTLIL::Module *next = nullptr;
		size_t used = 0;
		for (size_t dot = rest.find('.'); dot != std::string::npos; dot = rest.find('.', dot + 1)) {
			RTLIL::Cell *c = m->cell(RTLIL::escape_id(rest.substr(0, dot)));
			RTLIL::Module *sub = c ? S.design->module(c->type.ref()) : nullptr;
			if (sub) {
				next = sub;
				used = dot + 1;
			}
		}
		if (next == nullptr)
			return "";
		m = next;
		rest = rest.substr(used);
	}
	return "";
}

static const char *TIME_NOTE = "times are in the VCD's own units (its $timescale is not applied)";

static json tool_vcd_list(Server &S, const json &a)
{
	const vcdmcp::Model &m = get_vcd(a);
	json items = json::array();
	for (auto &h : matches(m, arg_str(a, "pattern"))) {
		const vcdmcp::IdData &id = m.ids[h.second];
		items.push_back({{"name", h.first}, {"width", id.width}, {"kind", id.kind}, {"changes", (int)id.t.size()}});
	}
	json r = page(items, arg_int(a, "offset", 0), arg_int(a, "limit", 100), "signals");
	// Only the listed page is looked up in the design.
	for (auto &it : r["signals"]) {
		std::string src = hier_src(S, it["name"]);
		if (!src.empty())
			it["src"] = src;
	}
	return r;
}

static std::vector<std::pair<std::string, uint32_t>> resolve_signals(const vcdmcp::Model &m, const json &a, size_t max_per_pattern = 16)
{
	auto pats = arg_strs(a, "signals");
	if (pats.empty())
		throw ToolError("give 'signals': names or patterns (substring, or 're:<regex>')");
	std::vector<std::pair<std::string, uint32_t>> out;
	for (auto &p : pats) {
		auto hits = matches(m, p);
		// An exact name wins over the names it is a substring of.
		for (auto &h : hits)
			if (h.first == p) {
				hits = {h};
				break;
			}
		if (hits.empty())
			throw ToolError("no signal matches '" + p + "'");
		if (hits.size() > max_per_pattern)
			throw ToolError("'" + p + "' matches " + std::to_string(hits.size()) + " signals: refine it (vcd_list shows them)");
		out.insert(out.end(), hits.begin(), hits.end());
	}
	return out;
}

static json tool_vcd_signal(Server &, const json &a)
{
	const vcdmcp::Model &m = get_vcd(a);
	uint64_t from = arg_time(a, "from", 0), to = arg_time(a, "to", UINT64_MAX);
	struct Row {
		uint64_t t;
		size_t sig;
		const std::string *v;
	};
	auto sigs = resolve_signals(m, a);
	std::vector<Row> rows;
	json initial = json::object();
	for (size_t k = 0; k < sigs.size(); k++) {
		const vcdmcp::IdData &id = m.ids[sigs[k].second];
		size_t i = vcdmcp::lb_time(id.t, from);
		// The value at `from` itself.
		if (i > 0 && (i == id.t.size() || id.t[i] > from))
			initial[sigs[k].first] = id.v[i - 1];
		const std::string *last = nullptr;
		for (; i < id.t.size() && id.t[i] <= to; i++) {
			if (last && *last == id.v[i])
				continue;
			last = &id.v[i];
			rows.push_back({id.t[i], k, &id.v[i]});
		}
	}
	std::stable_sort(rows.begin(), rows.end(), [](const Row &x, const Row &y) { return x.t < y.t; });
	json changes = json::array();
	for (auto &r : rows)
		changes.push_back({{"t", r.t}, {"signal", sigs[r.sig].first}, {"value", *r.v}});
	json r = page(changes, arg_int(a, "offset", 0), arg_int(a, "limit", 200), "changes");
	if (!initial.empty())
		r["value_at_from"] = initial;
	r["time_units"] = TIME_NOTE;
	return r;
}

static json tool_vcd_values(Server &, const json &a)
{
	const vcdmcp::Model &m = get_vcd(a);
	if (!a.contains("at"))
		throw ToolError("give 'at', a time");
	uint64_t at = arg_time(a, "at", 0);
	json values = json::object();
	for (auto &s : resolve_signals(m, a, 64)) {
		const vcdmcp::IdData &id = m.ids[s.second];
		size_t i = std::upper_bound(id.t.begin(), id.t.end(), at) - id.t.begin();
		values[s.first] = i == 0 ? "x" : id.v[i - 1];
	}
	return {{"at", at}, {"values", values}, {"time_units", TIME_NOTE}};
}

static json tool_vcd_changed(Server &, const json &a)
{
	const vcdmcp::Model &m = get_vcd(a);
	uint64_t from = arg_time(a, "from", 0), to = arg_time(a, "to", UINT64_MAX);
	struct Hit {
		uint64_t first;
		long count;
		std::string name;
		int width;
	};
	std::vector<Hit> hits;
	pool<uint32_t> seen;
	for (auto &nv : matches(m, arg_str(a, "pattern"))) {
		if (seen.count(nv.second))
			continue;
		const vcdmcp::IdData &id = m.ids[nv.second];
		size_t i = vcdmcp::lb_time(id.t, from);
		long count = 0;
		uint64_t first = 0;
		const std::string *last = i > 0 ? &id.v[i - 1] : nullptr;
		for (; i < id.t.size() && id.t[i] <= to; i++) {
			if (last && *last == id.v[i])
				continue;
			if (count == 0)
				first = id.t[i];
			last = &id.v[i];
			count++;
		}
		if (count == 0)
			continue;
		seen.insert(nv.second);
		hits.push_back({first, count, nv.first, id.width});
	}
	std::sort(hits.begin(), hits.end(), [](const Hit &x, const Hit &y) { return x.first != y.first ? x.first < y.first : x.name < y.name; });
	json items = json::array();
	for (auto &h : hits)
		items.push_back({{"signal", h.name}, {"first_change", h.first}, {"changes", h.count}, {"width", h.width}});
	json r = page(items, arg_int(a, "offset", 0), arg_int(a, "limit", 100), "signals");
	r["time_units"] = TIME_NOTE;
	return r;
}

static json vcd_props(json extra)
{
	json p = {{"vcd", {{"type", "string"}, {"description", "Path of the VCD file"}}}};
	for (auto &it : extra.items())
		p[it.key()] = it.value();
	return p;
}

static const json SIGNALS = {{"type", "array"}, {"items", {{"type", "string"}}},
			     {"description", "Full hierarchical names, substrings or 're:<regex>'"}};

static ToolRegistrar reg_vcd_list({"vcd_list", "List the signals of a VCD whose hierarchical name contains a pattern (or matches re:<regex>). When the trace is of the "
	"loaded design (its top scope is the top module), each signal carries the src of its wire.",
	schema(vcd_props({{"pattern", {{"type", "string"}}}, {"offset", {{"type", "integer"}}}, {"limit", {{"type", "integer"}}}}), {"vcd"}),
	tool_vcd_list, false});

static ToolRegistrar reg_vcd_signal({"vcd_signal", "The value changes of some signals of a VCD in a time window, merged in time order.",
	schema(vcd_props({{"signals", SIGNALS}, {"from", {{"type", "integer"}}}, {"to", {{"type", "integer"}}}, {"offset", {{"type", "integer"}}},
			  {"limit", {{"type", "integer"}, {"description", "Default 200"}}}}),
	       {"vcd", "signals"}),
	tool_vcd_signal, false});

static ToolRegistrar reg_vcd_values({"vcd_values", "The values of some signals of a VCD at one time.",
	schema(vcd_props({{"signals", SIGNALS}, {"at", {{"type", "integer"}}}}), {"vcd", "signals", "at"}), tool_vcd_values, false});

static ToolRegistrar reg_vcd_changed({"vcd_changed",
	"The signals of a VCD that change in a time window, by time of their first change (which registers fire in this gap).",
	schema(vcd_props({{"pattern", {{"type", "string"}}}, {"from", {{"type", "integer"}}}, {"to", {{"type", "integer"}}}, {"offset", {{"type", "integer"}}},
			  {"limit", {{"type", "integer"}}}}),
	       {"vcd"}),
	tool_vcd_changed, false});

}  // namespace u2rmcp
