// mcp_serve tools: checkrtl, checkrtl_rules.
#include "mcp.h"

#include <fstream>
#include <regex>
#include <sstream>

USING_YOSYS_NAMESPACE

namespace u2rmcp {

static void require_checkrtl(Server &S)
{
	if (!S.has_pass("checkrtl"))
		throw ToolError("the checkrtl command is not loaded: build checkrtl.so next to mcp.so, or start yosys with -m checkrtl.so");
}

// The key a finding is compared on between two revisions.
static std::string finding_key(const json &f)
{
	return f.value("rule", "") + "|" + f.value("kind", "") + "|" + f.value("module", "") + "|" + f.value("wire", "") +
	       f.value("range", "") + "|" + (f.value("wire", "").empty() ? f.value("object", "") : "");
}

// The unwaived findings of a report, keyed for a diff between revisions
// (reload): key -> a compact finding.
json checkrtl_index(Server &S, const json &rep)
{
	json keys = json::object();
	for (auto &f : rep["findings"]) {
		if (f.value("waived", false) || keys.size() >= 5000)
			continue;
		json k = {{"rule", f["rule"]}, {"module", f["module"]}};
		std::string w = f.value("wire", "");
		k["signal"] = !w.empty() ? (f.value("range", "").empty() ? w : f.value("range", "")) : f.value("object", "");
		if (!f.value("src", "").empty())
			k["src"] = S.resolve_src(f["src"]);
		k["text"] = f["text"];
		keys[finding_key(f)] = k;
	}
	return keys;
}

// Runs checkrtl with the arguments of a tool call; returns its JSON report.
json run_checkrtl(Server &S, const json &a)
{
	require_checkrtl(S);
	std::string report = S.tmpfile("checkrtl.json");
	remove(report.c_str());
	std::vector<std::string> cmd = {"checkrtl", "-json", report, "-max-violations", "1"};
	for (auto &r : arg_strs(a, "rules")) {
		cmd.push_back("-rule");
		cmd.push_back(r);
	}
	if (a.contains("waivers") && !a["waivers"].is_null()) {
		std::string path;
		if (a["waivers"].is_string())
			path = a["waivers"].get<std::string>();
		else {
			path = S.tmpfile("waivers.json");
			std::ofstream(path) << a["waivers"].dump();
		}
		cmd.push_back("-waivers");
		cmd.push_back(path);
	}
	if (arg_bool(a, "public", false))
		cmd.push_back("-public");
	for (auto &x : arg_strs(a, "args"))
		cmd.push_back(x);
	std::string module = arg_str(a, "module");
	if (!module.empty())
		cmd.push_back(name_of(S.find_module(module)));
	S.call(cmd);
	std::string text = read_file(report);
	if (text.empty())
		throw ToolError("checkrtl wrote no report");
	return json::parse(text);
}

static json tool_checkrtl(Server &S, const json &a)
{
	json rep = run_checkrtl(S, a);
	std::string rule_filter = arg_str(a, "rule");
	std::string module_filter = arg_str(a, "module_filter");
	bool include_waived = arg_bool(a, "include_waived", false);
	int max_pins = arg_int(a, "max_pins", 3);

	json findings = json::array();
	json keys = checkrtl_index(S, rep);
	for (auto &f : rep["findings"]) {
		if (!include_waived && f.value("waived", false))
			continue;
		if (!rule_filter.empty() && f.value("rule", "") != rule_filter)
			continue;
		if (!module_filter.empty() && !patmatch(module_filter.c_str(), f.value("module", "").c_str()))
			continue;
		json o = {{"rule", f["rule"]}, {"severity", f["severity"]}};
		if (!f.value("kind", "").empty())
			o["kind"] = f["kind"];
		o["module"] = f["module"];
		std::string wire = f.value("wire", "");
		if (!wire.empty())
			o["signal"] = f.value("range", "").empty() ? wire : f.value("range", "");  // "q [3:0]"
		else if (!f.value("object", "").empty())
			o["object"] = f["object"];
		if (!f.value("src", "").empty())
			o["src"] = S.resolve_src(f["src"]);
		if (!f.value("source_src", "").empty())
			o["source_src"] = S.resolve_src(f["source_src"]);
		if (!f.value("register_src", "").empty())
			o["register_src"] = S.resolve_src(f["register_src"]);
		o["text"] = f["text"];
		if (f.contains("pins") && !f["pins"].empty()) {
			json pins = json::array();
			for (auto &p : f["pins"])
				if ((int)pins.size() < max_pins)
					pins.push_back(p);
			o["pins"] = pins;
		}
		if (f.value("waived", false)) {
			o["waived"] = true;
			o["waiver"] = f["waiver"];
		}
		if (f.contains("attrs")) {
			for (auto &at : f["attrs"])
				if (at == "uhdm_src_lhs")
					o["assigned_in_source"] = true;
		}
		findings.push_back(o);
	}
	S.revisions[S.revision].checkrtl = keys;
	S.revisions[S.revision].checkrtl_args = a;

	json r;
	json rules = json::array();
	for (auto &x : rep["summary"]["rules"])
		if (x.value("violations", 0) || x.value("waived", 0))
			rules.push_back({{"rule", x["rule"]}, {"severity", x["severity"]}, {"violations", x["violations"]}, {"waived", x["waived"]}});
	r["summary"] = {{"violations", rep["summary"]["violations"]}, {"waived", rep["summary"]["waived"]},
			{"rules_run", (int)rep["rules"].size()}, {"by_rule", rules}};
	if (rep.contains("flip_flop_bits"))
		r["flip_flop_bits"] = rep["flip_flop_bits"];
	json p = page(findings, arg_int(a, "offset", 0), arg_int(a, "limit", 50), "findings");
	for (auto &it : p.items())
		r[it.key()] = it.value();
	return r;
}

static json tool_checkrtl_rules(Server &S, const json &)
{
	require_checkrtl(S);
	size_t m = S.mark();
	S.call("help checkrtl");
	std::istringstream is(S.log_since(m));
	std::string line;
	json rules = json::array(), groups = json::object();
	enum { BEFORE, RULES, OPTS } state = BEFORE;
	std::regex rule_re("^    (\\S+)\\s+(.*)$");
	std::regex group_re("^        (structure|clocks|dft)\\s+(.*)$");
	std::regex cont_re("^                   (\\S.*)$");
	std::string last_group;
	while (std::getline(is, line)) {
		if (state == BEFORE) {
			if (line == "Rules:")
				state = RULES;
			continue;
		}
		std::smatch mm;
		if (state == RULES) {
			if (line.empty()) {
				state = OPTS;
				continue;
			}
			if (std::regex_match(line, mm, rule_re))
				rules.push_back({{"rule", mm[1].str()}, {"description", mm[2].str()}});
			continue;
		}
		if (std::regex_match(line, mm, group_re)) {
			last_group = mm[1].str();
			for (auto &id : split_ws(mm[2].str()))
				groups[last_group].push_back(id);
			continue;
		}
		if (!last_group.empty() && std::regex_match(line, mm, cont_re)) {
			for (auto &id : split_ws(mm[1].str()))
				groups[last_group].push_back(id);
			continue;
		}
		if (!line.empty())
			last_group.clear();
	}
	if (rules.empty())
		throw ToolError("could not read the rules from 'help checkrtl'");
	return {{"rules", rules},
		{"groups", groups},
		{"usage", "checkrtl {rules: [ids or 'all' or a group]}; the default runs every rule not marked 'only with -rule'"}};
}

static ToolRegistrar reg_checkrtl({"checkrtl",
	"Run the checkrtl structural checker (drivers, loops, latches, clocks and resets, CDC, DFT, ...) on the live design "
	"and return its findings: rule, severity, module, signal, src (file:line), message. Paginated; the summary counts every "
	"finding.",
	schema({{"rules", {{"description", "Rule ids, a group (structure, clocks, dft) or 'all'; default: the default rules"}}},
		{"waivers", {{"description", "Waivers: a JSON file path, or an inline list of {rule, module, signal, reason, ...}"}}},
		{"module", {{"type", "string"}, {"description", "Check only this module"}}},
		{"public", {{"type", "boolean"}, {"description", "Only findings on public (named) signals"}}},
		{"args", {{"type", "array"}, {"items", {{"type", "string"}}}, {"description", "Extra checkrtl options, e.g. [\"-testmode\", \"scan_en\"]"}}},
		{"rule", {{"type", "string"}, {"description", "List only the findings of this rule"}}},
		{"module_filter", {{"type", "string"}, {"description", "List only the findings in modules matching this glob"}}},
		{"include_waived", {{"type", "boolean"}}},
		{"max_pins", {{"type", "integer"}}},
		{"offset", {{"type", "integer"}}},
		{"limit", {{"type", "integer"}, {"description", "Findings listed (default 50)"}}}}),
	tool_checkrtl});

static ToolRegistrar reg_checkrtl_rules({"checkrtl_rules", "The checkrtl rules with their descriptions, and the rule groups.", schema(json::object()),
	tool_checkrtl_rules, false});

}  // namespace u2rmcp
