// mcp_serve tools: reload, compare -- revisions of the design after source
// edits, and their equivalence.
#include "mcp.h"

#include <climits>
#include <set>
#include <sstream>

USING_YOSYS_NAMESPACE

namespace u2rmcp {

json tool_load(Server &S, const json &a);     // mcp_serve.cc
json run_checkrtl(Server &S, const json &a);    // mcp_tools_check.cc
json checkrtl_index(Server &S, const json &rep);  // mcp_tools_check.cc
json wave_values(const std::string &path, const std::set<std::string> &keep, int steps);  // mcp_tools_analysis.cc

// What changed between two summaries (Server::summarize()).
static json summary_diff(const json &before, const json &after, int limit)
{
	json added = json::array(), removed = json::array(), changed = json::array();
	for (auto &it : after.items())
		if (!before.contains(it.key()))
			added.push_back(it.key());
	for (auto &it : before.items())
		if (!after.contains(it.key()))
			removed.push_back(it.key());
	for (auto &it : after.items()) {
		if (!before.contains(it.key()))
			continue;
		const json &b = before[it.key()], &a = it.value();
		json c = json::object();
		json pa = json::object(), pr = json::object(), pc = json::object();
		for (auto &p : a["ports"].items()) {
			if (!b["ports"].contains(p.key()))
				pa[p.key()] = p.value();
			else if (b["ports"][p.key()] != p.value())
				pc[p.key()] = {{"before", b["ports"][p.key()]}, {"after", p.value()}};
		}
		for (auto &p : b["ports"].items())
			if (!a["ports"].contains(p.key()))
				pr[p.key()] = p.value();
		if (!pa.empty())
			c["ports_added"] = pa;
		if (!pr.empty())
			c["ports_removed"] = pr;
		if (!pc.empty())
			c["ports_changed"] = pc;
		json cells = json::object();
		std::set<std::string> types;
		for (auto &t : a["cells"].items())
			types.insert(t.key());
		for (auto &t : b["cells"].items())
			types.insert(t.key());
		for (auto &t : types) {
			int x = b["cells"].value(t, 0), y = a["cells"].value(t, 0);
			if (x != y)
				cells[t] = std::to_string(x) + " -> " + std::to_string(y);
		}
		if (!cells.empty())
			c["cells"] = cells;
		if (b.value("processes", 0) != a.value("processes", 0))
			c["processes"] = std::to_string(b.value("processes", 0)) + " -> " + std::to_string(a.value("processes", 0));
		if (!c.empty()) {
			c["module"] = it.key();
			changed.push_back(c);
		}
	}
	json d = json::object();
	if (!added.empty())
		d["modules_added"] = added;
	if (!removed.empty())
		d["modules_removed"] = removed;
	if (!changed.empty()) {
		json p = page(changed, 0, limit, "modules_changed");
		d["modules_changed"] = p["modules_changed"];
		if (p.contains("truncated"))
			d["modules_changed_total"] = p["total"];
	}
	return d;
}

static json tool_reload(Server &S, const json &a)
{
	if (S.last_load.is_null())
		throw ToolError("nothing was loaded yet: call 'load'");
	int before_rev = S.revision;
	json before = S.revisions.count(before_rev) ? S.revisions[before_rev].summary : json::object();
	json before_check = S.revisions.count(before_rev) ? S.revisions[before_rev].checkrtl : json();
	json check_args = S.revisions.count(before_rev) ? S.revisions[before_rev].checkrtl_args : json();
	// The last load's arguments, with the ones given here on top.
	json args = S.last_load;
	for (auto &it : a.items())
		if (it.key() != "checkrtl" && it.key() != "limit")
			args[it.key()] = it.value();
	json loaded = tool_load(S, args);
	S.revisions[S.revision].origin = "reload";
	int limit = arg_int(a, "limit", 20);

	json r;
	r["previous_revision"] = before_rev;
	for (const char *k : {"top", "languages", "errors", "warnings", "warning_count"})
		if (loaded.contains(k))
			r[k] = loaded[k];
	json diff = summary_diff(before, S.revisions[S.revision].summary, limit);
	// The language and src of each changed or added module, from the design
	// now loaded.
	auto annotate = [&](json &m) {
		std::string name = m.is_string() ? m.get<std::string>() : m.value("module", "");
		RTLIL::Module *mod = S.design->module(RTLIL::escape_id(name));
		if (!mod)
			return;
		json o = m.is_string() ? json{{"module", name}} : m;
		o["lang"] = S.module_lang(mod);
		std::string src = S.module_src(mod);
		if (!src.empty())
			o["src"] = src;
		m = o;
	};
	if (diff.contains("modules_changed"))
		for (auto &m : diff["modules_changed"])
			annotate(m);
	if (diff.contains("modules_added"))
		for (auto &m : diff["modules_added"])
			annotate(m);
	r["diff"] = diff.empty() ? json("no change in modules, ports or cell counts") : diff;

	// checkrtl again, with the arguments of its last run, when it ran on the
	// previous revision.
	bool recheck = arg_bool(a, "checkrtl", !before_check.is_null());
	if (recheck && S.has_pass("checkrtl")) {
		json cargs = check_args.is_null() ? json::object() : check_args;
		json now = checkrtl_index(S, run_checkrtl(S, cargs));
		S.revisions[S.revision].checkrtl = now;
		S.revisions[S.revision].checkrtl_args = cargs;
		json added = json::array(), fixed = json::array();
		for (auto &it : now.items())
			if (before_check.is_null() || !before_check.contains(it.key()))
				added.push_back(it.value());
		if (!before_check.is_null())
			for (auto &it : before_check.items())
				if (!now.contains(it.key()))
					fixed.push_back(it.value());
		json c = {{"violations", (int)now.size()}};
		if (!before_check.is_null())
			c["previous_violations"] = (int)before_check.size();
		json pa = page(added, 0, limit, "new");
		json pf = page(fixed, 0, limit, "gone");
		c["new"] = pa["new"];
		c["gone"] = pf["gone"];
		if (pa.contains("truncated") || pf.contains("truncated"))
			c["truncated"] = true;
		r["checkrtl"] = c;
	}
	return r;
}

// ---- compare ----------------------------------------------------------------------

static void prepare_side(Server &S, const std::string &saved, const std::string &top, const std::string &as)
{
	S.call({"design", "-load", saved});
	S.call({"hierarchy", "-top", top});
	S.call("proc");
	S.call("flatten");
	S.call("memory_collect");
	S.call("memory_map");
	S.call("async2sync");
	S.call("dffunmap");
	S.call("delete t:$print t:$check t:$assert t:$assume t:$cover");
	S.call("opt_clean");
	// An undriven net is x on both sides: with -ignore_gold_x a bit the
	// earlier revision leaves undriven does not count, and two independent
	// free variables do not make a spurious difference.
	S.call("setundef -undriven -undef");
	S.call({"rename", "-top", as});
	S.call({"design", "-stash", "mcp_cmp_" + as});
}

static json tool_compare(Server &S, const json &a)
{
	int rev_b = arg_int(a, "rev_b", S.revision);
	int rev_a = arg_int(a, "rev_a", -1);
	if (rev_a < 0) {
		for (auto &it : S.revisions)
			if (it.first < rev_b && !it.second.saved.empty())
				rev_a = it.first;
		if (rev_a < 0)
			throw ToolError("no earlier saved revision to compare with: give rev_a (see 'revisions')");
	}
	for (int r : {rev_a, rev_b})
		if (!S.revisions.count(r) || S.revisions[r].saved.empty())
			throw ToolError("revision " + std::to_string(r) + " is not saved (the last " + std::to_string(S.keep_revisions) +
					" are kept; see 'revisions')");
	std::string method = arg_str(a, "method", "sat");
	if (method != "sat" && method != "equiv")
		throw ToolError("method is 'sat' (a miter, bounded or by induction) or 'equiv' (equiv_make / equiv_induct)");
	int seq = std::max(1, arg_int(a, "seq", 10));
	int timeout = std::max(1, arg_int(a, "timeout", 60));

	// The module compared: the top of each revision, or the one named.
	auto top_of = [&](int rev) {
		std::string name = arg_str(a, "module");
		const json &sum = S.revisions[rev].summary;
		if (!name.empty()) {
			if (!sum.contains(name))
				throw ToolError("revision " + std::to_string(rev) + " has no module '" + name + "'");
			return name;
		}
		return S.revisions[rev].top;
	};
	std::string top_a = top_of(rev_a), top_b = top_of(rev_b);
	if (top_a.empty() || top_b.empty())
		throw ToolError("a revision has no top module: give 'module'");
	json pa = S.revisions[rev_a].summary[top_a]["ports"], pb = S.revisions[rev_b].summary[top_b]["ports"];
	json r = {{"rev_a", rev_a}, {"rev_b", rev_b}, {"module_a", top_a}, {"module_b", top_b}, {"method", method}};
	if (pa != pb) {
		json d = summary_diff(json{{"m", S.revisions[rev_a].summary[top_a]}}, json{{"m", S.revisions[rev_b].summary[top_b]}}, 1);
		r["result"] = "ports_differ";
		json c = d.contains("modules_changed") ? d["modules_changed"][0] : json::object();
		c.erase("module");
		c.erase("cells");
		c.erase("processes");
		r["ports"] = c;
		return r;
	}

	S.call("design -push");
	S.pushed++;
	prepare_side(S, S.revisions[rev_a].saved, RTLIL::escape_id(top_a), "gold");
	prepare_side(S, S.revisions[rev_b].saved, RTLIL::escape_id(top_b), "gate");
	S.call({"design", "-copy-from", "mcp_cmp_gold", "-as", "gold", "gold"});
	S.call({"design", "-copy-from", "mcp_cmp_gate", "-as", "gate", "gate"});
	size_t mark = S.mark();
	std::string verdict;
	json details = json::object();
	if (method == "sat") {
		S.call("miter -equiv -flatten -make_assert -make_outputs -ignore_gold_x gold gate miter");
		S.call("hierarchy -top miter");
		// -enable_undef: without it sat does not model x, and the
		// -ignore_gold_x masks of the miter hide every difference.
		std::vector<std::string> cmd = {"sat", "-prove-asserts", "-enable_undef", "-set-def-inputs", "-set-init-zero", "-show-ports", "-timeout", std::to_string(timeout),
						"-dump_json", S.tmpfile("compare.json")};
		remove(S.tmpfile("compare.json").c_str());
		bool induct = arg_bool(a, "tempinduct", false);
		if (induct) {
			cmd.push_back("-tempinduct");
			cmd.push_back("-maxsteps");
			cmd.push_back(std::to_string(seq));
		} else {
			cmd.push_back("-seq");
			cmd.push_back(std::to_string(seq));
		}
		cmd.push_back("miter");
		S.call(cmd);
		std::string log = S.log_since(mark);
		if (log.find("TIMEOUT") != std::string::npos)
			verdict = "timeout";
		else if (log.find("Induction step proven: SUCCESS") != std::string::npos)
			verdict = "equivalent";
		else if (log.find("no model found: SUCCESS") != std::string::npos || log.find("proved base case for") != std::string::npos)
			verdict = "equivalent_bounded";
		else if (log.find("model found: FAIL") != std::string::npos || log.find("model found for base case: FAIL") != std::string::npos)
			verdict = "different";
		else if (log.find("proof failed") != std::string::npos)
			verdict = "inconclusive";
		else
			verdict = "unknown";
		if (verdict == "different") {
			// The outputs that differ and the inputs, up to the first step
			// where one differs.
			json w = wave_values(S.tmpfile("compare.json"), {}, INT_MAX);
			for (auto &it : w.items())  // step 0 of a sequential problem has no value
				if (!it.value().empty() && it.value()[0].is_null())
					it.value().erase(0);
			int first = INT_MAX;
			json outs = json::object(), ins = json::object();
			for (auto &it : w.items()) {
				if (it.key().rfind("gold_", 0) != 0 || !w.contains("gate_" + it.key().substr(5)))
					continue;
				const json &ga = it.value(), &gb = w["gate_" + it.key().substr(5)];
				for (size_t i = 0; i < ga.size() && i < gb.size(); i++)
					if (!ga[i].is_null() && !gb[i].is_null() && ga[i] != gb[i] &&
					    ga[i].get<std::string>().find('x') == std::string::npos) {
						first = std::min(first, (int)i);
						outs[it.key().substr(5)] = {{"rev_a", ga}, {"rev_b", gb}};
						break;
					}
			}
			for (auto &it : w.items())
				if (it.key().rfind("in_", 0) == 0)
					ins[it.key().substr(3)] = it.value();
			if (first != INT_MAX) {
				auto cut = [&](json &v) {
					while ((int)v.size() > first + 1)
						v.erase(v.size() - 1);
				};
				for (auto &it : outs.items()) {
					cut(it.value()["rev_a"]);
					cut(it.value()["rev_b"]);
				}
				for (auto &it : ins.items())
					cut(it.value());
				details["first_difference_step"] = first + 1;
			}
			details["differing_outputs"] = outs;
			details["inputs"] = ins;
		}
		r["meaning"] = "equivalent: the outputs agree in every reachable state (tempinduct); equivalent_bounded: they agree "
			       "for 'seq' cycles from all-zero registers; different: they differ, see differing_outputs and inputs (one "
			       "value per cycle); inconclusive: the induction did not close in 'seq' steps; bits x in rev_a are not compared";
	} else {
		S.call("equiv_make gold gate equiv");
		S.call("hierarchy -top equiv");
		S.call({"equiv_simple", "-seq", std::to_string(seq)});
		S.call({"equiv_induct", "-seq", std::to_string(seq)});
		size_t m2 = S.mark();
		S.call("equiv_status");
		std::string log = S.log_since(m2);
		// "Of those cells N are proven and M are unproven."
		int unproven = -1;
		size_t q = log.find("Of those cells ");
		if (q != std::string::npos) {
			std::string line = log.substr(q, log.find('\n', q) - q);
			details["status"] = line;
			size_t and_pos = line.find(" and ");
			if (and_pos != std::string::npos)
				unproven = atoi(line.c_str() + and_pos + 5);
		}
		if (log.find("Equivalence successfully proven") != std::string::npos)
			unproven = 0;
		verdict = unproven == 0 ? "equivalent" : unproven > 0 ? "not_proven" : "unknown";
		if (unproven > 0) {
			json cells = json::array();
			std::istringstream is(log);
			std::string line;
			while (std::getline(is, line) && cells.size() < 20)
				if (line.find("Unproven $equiv") != std::string::npos)
					cells.push_back(line.substr(line.find_first_not_of(' ')));
			details["unproven"] = cells;
		}
		r["meaning"] = "equivalent: every paired signal proven equal (equiv_induct); not_proven: some are not, "
			       "which is not a proof that they differ";
	}
	S.call("design -delete mcp_cmp_gold");
	S.call("design -delete mcp_cmp_gate");
	S.pop();
	r["result"] = verdict;
	// The src of a differing output, in the revision now loaded.
	if (details.contains("differing_outputs") && rev_b == S.revision)
		if (RTLIL::Module *m = S.design->module(RTLIL::escape_id(top_b)))
			for (auto &it : details["differing_outputs"].items())
				if (RTLIL::Wire *w = m->wire(RTLIL::escape_id(it.key()))) {
					std::string src = w->get_src_attribute();
					if (!src.empty())
						it.value()["src"] = S.resolve_src(src);
				}
	for (auto &it : details.items())
		r[it.key()] = it.value();
	return r;
}

static ToolRegistrar reg_reload({"reload",
	"Read the design again after the sources changed (the arguments of the last load, with any given here on top), and "
	"report what changed from the previous revision: modules, ports, cell counts, and the checkrtl findings that are new "
	"or gone when checkrtl ran on the previous revision.",
	schema({{"files", {{"type", "array"}, {"items", {{"type", "string"}}}, {"description", "Replace the file list"}}},
		{"top", {{"type", "string"}}},
		{"defines", {{"description", "As for load"}}},
		{"args", {{"type", "array"}, {"items", {{"type", "string"}}}}},
		{"checkrtl", {{"type", "boolean"}, {"description", "Run checkrtl again and diff (default: if it ran on the previous revision)"}}},
		{"limit", {{"type", "integer"}, {"description", "Items listed per part of the diff (default 20)"}}}}),
	tool_reload, false});

static ToolRegistrar reg_compare({"compare",
	"Check two revisions for equivalence (default: the previous saved one and the current). method 'sat': a miter of "
	"the two flattened tops, bounded to 'seq' cycles from all-zero registers or by induction; a difference comes with "
	"the outputs that differ and the inputs. method 'equiv': equiv_make / equiv_induct.",
	schema({{"rev_a", {{"type", "integer"}}},
		{"rev_b", {{"type", "integer"}}},
		{"module", {{"type", "string"}, {"description", "Compare this module instead of the tops"}}},
		{"method", {{"type", "string"}, {"enum", {"sat", "equiv"}}}},
		{"seq", {{"type", "integer"}, {"description", "Cycles (sat), induction depth (sat tempinduct, equiv); default 10"}}},
		{"tempinduct", {{"type", "boolean"}, {"description", "sat: prove by temporal induction"}}},
		{"timeout", {{"type", "integer"}, {"description", "Seconds (default 60)"}}}}),
	tool_compare});

}  // namespace u2rmcp
