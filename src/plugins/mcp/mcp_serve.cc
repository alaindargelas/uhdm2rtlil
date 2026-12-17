// mcp_serve: a Model Context Protocol (MCP) server that runs inside yosys and
// answers on the live RTLIL design.
//
//   yosys -m build/mcp.so -p mcp_serve
//
// JSON-RPC 2.0, one message per line on stdin / stdout (the MCP stdio
// transport).  Everything yosys or Surelog prints while a tool runs is
// captured -- stdout is redirected to a file for the whole session, so that
// the protocol stream carries nothing but protocol -- and summarized in the
// tool result.  The tools are in mcp_tools_*.cc; docs/mcp.md describes them.

#include "mcp.h"

#include <climits>

#include "kernel/log.h"

#include <dlfcn.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <set>
#include <sstream>

USING_YOSYS_NAMESPACE

namespace u2rmcp {

static const char *SERVER_VERSION = "0.1.0";
static const char *DEFAULT_PROTOCOL = "2025-06-18";

std::vector<Tool> &tool_registry()
{
	static std::vector<Tool> tools;
	return tools;
}

// ---- helpers ---------------------------------------------------------------

std::string name_of(const RTLIL::Module *m) { return m->name.unescape(); }

std::string id_text(const RTLIL::Design *d, RTLIL::IdString id) { return d->twines().unescaped_str(id); }

std::string const_text(const RTLIL::Const &c)
{
	if (c.flags & RTLIL::CONST_FLAG_STRING)
		return "\"" + c.decode_string() + "\"";
	if (c.is_fully_def() && c.size() <= 64) {
		bool sign = (c.flags & RTLIL::CONST_FLAG_SIGNED) && c.size() > 0 && c[c.size() - 1] == RTLIL::State::S1;
		return std::to_string(c.as_int(sign));
	}
	return std::to_string(c.size()) + "'b" + c.as_string();
}

std::string sig_text(const RTLIL::SigSpec &sig)
{
	std::vector<std::string> parts;
	for (auto &chunk : sig.chunks()) {
		if (chunk.wire == nullptr) {
			parts.push_back(const_text(RTLIL::Const(chunk.data)) + "");
			if (chunk.width > 0)
				parts.back() = std::to_string(chunk.width) + "'b" + RTLIL::Const(chunk.data).as_string();
			continue;
		}
		std::string n = chunk.wire->name.unescape();
		if (chunk.width == chunk.wire->width)
			parts.push_back(n);
		else {
			std::vector<int> offs;
			for (int i = 0; i < chunk.width; i++)
				offs.push_back(chunk.offset + i);
			parts.push_back(bit_ranges(chunk.wire, offs));
		}
	}
	if (parts.size() == 1)
		return parts[0];
	std::string s = "{";
	// SigSpec chunks are LSB first; Verilog concatenation is MSB first.
	for (size_t i = parts.size(); i-- > 0;)
		s += parts[i] + (i ? ", " : "");
	return s + "}";
}

std::string bit_ranges(const RTLIL::Wire *w, std::vector<int> offsets)
{
	std::sort(offsets.begin(), offsets.end());
	offsets.erase(std::unique(offsets.begin(), offsets.end()), offsets.end());
	std::string name = w->name.unescape();
	if ((int)offsets.size() == w->width && w->width == 1)
		return name;
	auto index = [&](int off) { return w->upto ? w->start_offset + w->width - 1 - off : w->start_offset + off; };
	std::vector<std::string> ranges;
	for (size_t i = 0; i < offsets.size();) {
		size_t j = i;
		while (j + 1 < offsets.size() && offsets[j + 1] == offsets[j] + 1)
			j++;
		int a = index(offsets[i]), b = index(offsets[j]);
		if (a == b)
			ranges.push_back(std::to_string(a));
		else
			ranges.push_back(std::to_string(std::max(a, b)) + ":" + std::to_string(std::min(a, b)));
		i = j + 1;
	}
	if ((int)offsets.size() == w->width && w->width > 1 && ranges.size() == 1)
		return name;
	std::string s;
	for (auto &r : ranges)
		s += (s.empty() ? "" : ", ") + name + "[" + r + "]";
	return ranges.size() > 1 ? "{" + s + "}" : s;
}

bool has_attr(const RTLIL::AttrObject *obj, const RTLIL::Design *d, const std::string &name)
{
	for (auto &a : obj->attributes)
		if (d->twines().unescaped_str(a.first) == name)
			return true;
	return false;
}

std::vector<std::string> split_ws(const std::string &s)
{
	std::vector<std::string> out;
	std::istringstream is(s);
	std::string t;
	while (is >> t)
		out.push_back(t);
	return out;
}

std::string read_file(const std::string &path, size_t max)
{
	std::ifstream f(path, std::ios::binary);
	if (!f)
		return "";
	std::string s((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
	if (s.size() > max)
		s = s.substr(s.size() - max);
	return s;
}

std::string arg_str(const json &a, const char *key, const std::string &def)
{
	if (!a.contains(key) || a[key].is_null())
		return def;
	if (!a[key].is_string())
		throw ToolError(std::string("argument '") + key + "' must be a string");
	return a[key].get<std::string>();
}

int arg_int(const json &a, const char *key, int def)
{
	if (!a.contains(key) || a[key].is_null())
		return def;
	if (!a[key].is_number_integer())
		throw ToolError(std::string("argument '") + key + "' must be an integer");
	return a[key].get<int>();
}

bool arg_bool(const json &a, const char *key, bool def)
{
	if (!a.contains(key) || a[key].is_null())
		return def;
	if (!a[key].is_boolean())
		throw ToolError(std::string("argument '") + key + "' must be a boolean");
	return a[key].get<bool>();
}

std::vector<std::string> arg_strs(const json &a, const char *key)
{
	std::vector<std::string> out;
	if (!a.contains(key) || a[key].is_null())
		return out;
	if (a[key].is_string()) {
		out.push_back(a[key].get<std::string>());
		return out;
	}
	if (!a[key].is_array())
		throw ToolError(std::string("argument '") + key + "' must be an array of strings");
	for (auto &v : a[key]) {
		if (!v.is_string())
			throw ToolError(std::string("argument '") + key + "' must be an array of strings");
		out.push_back(v.get<std::string>());
	}
	return out;
}

json schema(json properties, std::vector<std::string> required)
{
	json s = {{"type", "object"}, {"properties", properties}};
	if (!required.empty())
		s["required"] = required;
	return s;
}

json page(const json &items, int offset, int limit, const char *key)
{
	json out;
	int total = (int)items.size();
	offset = std::max(0, offset);
	limit = std::max(0, limit);
	json part = json::array();
	for (int i = offset; i < total && i < offset + limit; i++)
		part.push_back(items[i]);
	out["total"] = total;
	if (offset)
		out["offset"] = offset;
	out[key] = part;
	if (offset + limit < total)
		out["truncated"] = true;
	return out;
}

// ---- Server ----------------------------------------------------------------

void Server::call(const std::vector<std::string> &args) { Pass::call(design, args); }
void Server::call(const std::string &cmd) { Pass::call(design, cmd); }

void Server::push_copy()
{
	call("design -push-copy");
	pushed++;
}

void Server::pop()
{
	if (pushed > 0) {
		pushed--;
		call("design -pop");
	}
}

void Server::require_design() const
{
	if (load_failed)
		throw ToolError("the last load failed: call 'load' again");
	if (revision == 0)
		throw ToolError("no design loaded: call 'load' first");
	if (!design_valid)
		throw ToolError("the last load failed: call 'load' again");
}

RTLIL::Module *Server::top_module() const
{
	RTLIL::Module *top = design->top_module();
	if (top == nullptr)
		throw ToolError("the design has no top module (no 'top' attribute): pass 'module'");
	return top;
}

RTLIL::Module *Server::find_module(const std::string &name) const
{
	if (name.empty())
		return top_module();
	for (auto m : design->modules())
		if (m->name.unescape() == name || m->name.str() == name)
			return m;
	// A parameterized module may be asked for by its base name when there is
	// exactly one parameterization.
	RTLIL::Module *only = nullptr;
	int n = 0;
	for (auto m : design->modules()) {
		std::string s = m->name.str();
		if (s.rfind("$paramod\\" + name + "\\", 0) == 0) {
			only = m;
			n++;
		}
	}
	if (n == 1)
		return only;
	if (n > 1) {
		std::string list;
		for (auto m : design->modules())
			if (m->name.str().rfind("$paramod\\" + name + "\\", 0) == 0)
				list += (list.empty() ? "" : ", ") + name_of(m);
		throw ToolError("module '" + name + "' has several parameterizations, name one: " + list);
	}
	throw ToolError("no module '" + name + "'");
}

std::string Server::tmpfile(const std::string &name) const { return workdir + "/" + name; }

std::string Server::lang_of_src(const std::string &src)
{
	std::string file = src.substr(0, src.find(':'));
	size_t dot = file.rfind('.');
	if (dot == std::string::npos)
		return "";
	std::string ext = file.substr(dot + 1);
	for (auto &c : ext)
		c = tolower(c);
	if (ext == "vhd" || ext == "vhdl")
		return "vhdl";
	if (ext == "sv" || ext == "v" || ext == "svh" || ext == "vh")
		return "sv";
	return "";
}

std::string Server::module_lang(RTLIL::Module *m) const
{
	// The ports first: they are declared in the defining file, while the src
	// of a $paramod module is its instantiation site (issue #2177), which for
	// a VHDL entity instantiated from SystemVerilog is an SV file.
	for (auto id : m->ports) {
		RTLIL::Wire *w = m->wire(id);
		std::string lang = w ? lang_of_src(w->get_src_attribute()) : "";
		if (!lang.empty())
			return lang;
	}
	std::string lang = lang_of_src(m->get_src_attribute());
	if (!lang.empty())
		return lang;
	for (auto w : m->wires()) {
		lang = lang_of_src(w->get_src_attribute());
		if (!lang.empty())
			return lang;
	}
	return "";
}

std::string Server::module_src(RTLIL::Module *m) const
{
	// The src of a $paramod module is its instantiation site (issue #2177).
	// Its port declarations are in the defining file: report the first of
	// them there, which is the module / entity header.
	std::string src = m->get_src_attribute();
	if (m->name.str().rfind("$paramod", 0) == 0) {
		std::string best;
		int best_line = INT_MAX;
		for (auto id : m->ports) {
			RTLIL::Wire *w = m->wire(id);
			std::string ws = w ? w->get_src_attribute() : "";
			size_t colon = ws.find(':');
			if (colon == std::string::npos)
				continue;
			int line = atoi(ws.c_str() + colon + 1);
			if (line > 0 && line < best_line) {
				best_line = line;
				best = ws.substr(0, ws.find_first_of(".-|", colon));
			}
		}
		if (!best.empty())
			src = best;
	}
	return resolve_src(src);
}

std::string Server::resolve_src(const std::string &src) const
{
	if (src.empty())
		return src;
	// Several locations may be joined by '|': resolve each.
	std::string out;
	size_t start = 0;
	while (true) {
		size_t bar = src.find('|', start);
		std::string one = src.substr(start, bar == std::string::npos ? std::string::npos : bar - start);
		size_t colon = one.find(':');
		std::string file = one.substr(0, colon);
		if (!file.empty() && file[0] != '/') {
			auto it = src_files.find(file);
			if (it != src_files.end() && it->second.size() == 1)
				one = it->second[0] + (colon == std::string::npos ? "" : one.substr(colon));
		}
		out += (out.empty() ? "" : "|") + one;
		if (bar == std::string::npos)
			break;
		start = bar + 1;
	}
	return out;
}

bool Server::has_pass(const std::string &name) const { return pass_register.count(name) != 0; }

json Server::summarize() const
{
	json mods = json::object();
	for (auto m : design->modules()) {
		json ports = json::object();
		for (auto id : m->ports) {
			RTLIL::Wire *w = m->wire(id);
			if (w == nullptr)
				continue;
			ports[w->name.unescape()] = std::string(w->port_input && w->port_output ? "inout" : w->port_input ? "input" : "output") + " " +
						    std::to_string(w->width) + (w->is_signed ? " signed" : "");
		}
		std::map<std::string, int> by_type;
		for (auto c : m->cells())
			by_type[c->type.unescape()]++;
		json cells = json::object();
		for (auto &it : by_type)
			cells[it.first] = it.second;
		mods[name_of(m)] = {{"ports", ports}, {"cells", cells}, {"processes", (int)m->processes.size()}};
	}
	return mods;
}

void Server::new_revision(const std::string &origin)
{
	revision++;
	design_valid = true;
	Revision r;
	r.id = revision;
	r.origin = origin;
	r.summary = summarize();
	if (RTLIL::Module *t = design->top_module())
		r.top = name_of(t);
	r.saved = "mcp_rev" + std::to_string(revision);
	call({"design", "-save", r.saved});
	revisions[revision] = r;
	// Keep the last keep_revisions saved designs.
	for (auto &it : revisions)
		if (!it.second.saved.empty() && it.first <= revision - keep_revisions) {
			call({"design", "-delete", it.second.saved});
			it.second.saved.clear();
		}
}

// ---- Log digest --------------------------------------------------------------

static std::string tail_text(const std::string &s, size_t max)
{
	if (s.size() <= max)
		return s;
	size_t cut = s.size() - max;
	size_t nl = s.find('\n', cut);
	if (nl != std::string::npos && nl + 1 < s.size())
		cut = nl + 1;
	return "[... " + std::to_string(cut) + " characters cut ...]\n" + s.substr(cut);
}

// Errors and warnings of the yosys log and of Surelog's output.
static json log_digest(const std::string &ylog, const std::string &out, size_t max_items = 20)
{
	json errors = json::array(), warnings = json::array();
	int nwarn = 0, nerr = 0;
	std::set<std::string> seen;
	auto scan = [&](const std::string &text) {
		std::istringstream is(text);
		std::string line;
		while (std::getline(is, line)) {
			bool err = line.rfind("ERROR:", 0) == 0 || line.rfind("[ERR:", 0) == 0 || line.rfind("[FTL:", 0) == 0 ||
				   line.rfind("[SNT:", 0) == 0;
			bool warn = line.rfind("Warning:", 0) == 0 || line.rfind("[WRN:", 0) == 0;
			if (!err && !warn)
				continue;
			if (!seen.insert(line).second)
				continue;
			if (err) {
				nerr++;
				if (errors.size() < max_items)
					errors.push_back(line);
			} else {
				nwarn++;
				if (warnings.size() < max_items)
					warnings.push_back(line);
			}
		}
	};
	scan(out);
	scan(ylog);
	json d = json::object();
	if (nerr)
		d["errors"] = errors;
	if (nerr > (int)errors.size())
		d["error_count"] = nerr;
	if (nwarn) {
		d["warnings"] = warnings;
		d["warning_count"] = nwarn;
	}
	return d;
}

// ---- Core tools ----------------------------------------------------------------

static std::string abs_path(const std::string &p, const std::string &cwd)
{
	std::string full = (!p.empty() && p[0] == '/') ? p : cwd + "/" + p;
	char buf[PATH_MAX];
	if (realpath(full.c_str(), buf))
		return buf;
	return full;
}

static json module_brief(Server &S, RTLIL::Module *m)
{
	int insts = 0;
	for (auto c : m->cells())
		if (S.design->module(c->type.ref()) != nullptr)
			insts++;
	json j = {{"name", name_of(m)}};
	std::string lang = S.module_lang(m);
	if (!lang.empty())
		j["lang"] = lang;
	if (m->get_bool_attribute(ID::top))
		j["top"] = true;
	if (m->get_blackbox_attribute())
		j["blackbox"] = true;
	std::string src = S.module_src(m);
	if (!src.empty())
		j["src"] = src;
	j["ports"] = (int)m->ports.size();
	j["cells"] = (int)m->cells().size();
	j["instances"] = insts;
	if (!m->processes.empty())
		j["processes"] = (int)m->processes.size();
	if (!m->memories.empty())
		j["memories"] = (int)m->memories.size();
	return j;
}

json tool_load(Server &S, const json &a)
{
	std::string cwd = arg_str(a, "cwd");
	if (cwd.empty()) {
		char buf[PATH_MAX];
		cwd = getcwd(buf, sizeof buf) ? buf : ".";
	}
	std::vector<std::string> files = arg_strs(a, "files");
	std::string uhdm = arg_str(a, "uhdm");
	if (files.empty() && uhdm.empty())
		throw ToolError("give 'files' (SystemVerilog / VHDL sources) or 'uhdm' (a .uhdm file)");
	std::vector<std::string> missing;
	for (auto &f : files) {
		f = abs_path(f, cwd);
		if (access(f.c_str(), R_OK) != 0)
			missing.push_back(f);
	}
	if (!uhdm.empty()) {
		uhdm = abs_path(uhdm, cwd);
		if (access(uhdm.c_str(), R_OK) != 0)
			missing.push_back(uhdm);
	}
	if (!missing.empty())
		throw ToolError("cannot read: " + json(missing).dump());
	if (!S.has_pass("read_sv"))
		throw ToolError("the read_sv / read_uhdm commands are not loaded: start yosys with -m uhdm2rtlil.so");

	std::string top = arg_str(a, "top");
	S.design_valid = false;
	S.load_failed = true;
	S.call("design -reset");
	// One Surelog output directory for the session: its parse cache makes a
	// reload of the same sources faster.
	std::string outdir = S.tmpfile("surelog");
	if (!uhdm.empty()) {
		std::vector<std::string> cmd = {"read_uhdm"};
		if (arg_bool(a, "allow_undefined_modules", false))
			cmd.push_back("-allow-undefined-modules");
		cmd.push_back(uhdm);
		S.call(cmd);
	} else {
		std::vector<std::string> cmd = {"read_sv", "-o", outdir};
		if (!arg_bool(a, "synth", true))
			cmd.push_back("-nosynth");
		if (arg_bool(a, "allow_undefined_modules", false))
			cmd.push_back("-allow-undefined-modules");
		for (auto &d : arg_strs(a, "incdirs"))
			cmd.push_back("+incdir+" + abs_path(d, cwd));
		if (a.contains("defines") && a["defines"].is_object()) {
			for (auto &it : a["defines"].items())
				cmd.push_back("-D" + it.key() + (it.value().is_null() ? "" : "=" + (it.value().is_string() ? it.value().get<std::string>() : it.value().dump())));
		} else
			for (auto &d : arg_strs(a, "defines"))
				cmd.push_back("-D" + d);
		if (!top.empty()) {
			cmd.push_back("--top-module");
			cmd.push_back(top);
		}
		for (auto &x : arg_strs(a, "args"))
			cmd.push_back(x);
		for (auto &f : files)
			cmd.push_back(f);
		S.call(cmd);
	}
	if (top.empty())
		S.call("hierarchy -auto-top");
	else {
		std::vector<std::string> h = {"hierarchy"};
		if (arg_bool(a, "check", true))
			h.push_back("-check");
		h.push_back("-top");
		h.push_back(top);
		S.call(h);
	}

	S.src_files.clear();
	for (auto &f : files) {
		std::string base = f.substr(f.rfind('/') + 1);
		auto &v = S.src_files[base];
		if (std::find(v.begin(), v.end(), f) == v.end())
			v.push_back(f);
	}
	json saved = a;
	saved["cwd"] = cwd;
	S.last_load = saved;
	S.load_failed = false;
	S.new_revision("load");

	json r;
	RTLIL::Module *t = S.design->top_module();
	if (t)
		r["top"] = name_of(t);
	json mods = json::array();
	std::map<std::string, int> langs;
	for (auto m : S.design->modules()) {
		json b = module_brief(S, m);
		langs[b.value("lang", std::string("unknown"))]++;
		mods.push_back(b);
	}
	r["languages"] = langs;
	json p = page(mods, 0, arg_int(a, "limit", 50), "modules");
	for (auto &it : p.items())
		r[it.key()] = it.value();
	json d = log_digest(S.log, S.out);
	for (auto &it : d.items())
		r[it.key()] = it.value();
	return r;
}

static json tool_modules(Server &S, const json &a)
{
	std::string filter = arg_str(a, "filter", "*");
	json mods = json::array();
	for (auto m : S.design->modules())
		if (patmatch(filter.c_str(), name_of(m).c_str()))
			mods.push_back(module_brief(S, m));
	return page(mods, arg_int(a, "offset", 0), arg_int(a, "limit", 100), "modules");
}

static json tool_module(Server &S, const json &a)
{
	RTLIL::Module *m = S.find_module(arg_str(a, "name"));
	json r = module_brief(S, m);
	json params = json::object();
	for (auto &p : m->parameter_default_values)
		params[id_text(S.design, p.first)] = const_text(p.second);
	if (!params.empty())
		r["parameters"] = params;
	json ports = json::array();
	for (auto id : m->ports) {
		RTLIL::Wire *w = m->wire(id);
		if (w == nullptr)
			continue;
		json p = {{"name", w->name.unescape()},
			  {"dir", w->port_input && w->port_output ? "inout" : w->port_input ? "input" : "output"},
			  {"width", w->width}};
		if (w->is_signed)
			p["signed"] = true;
		std::string src = w->get_src_attribute();
		if (!src.empty())
			p["src"] = S.resolve_src(src);
		ports.push_back(p);
	}
	r["port_list"] = page(ports, arg_int(a, "port_offset", 0), arg_int(a, "port_limit", 100), "ports");
	std::map<std::string, int> by_type;
	json insts = json::array();
	for (auto c : m->cells()) {
		by_type[c->type.unescape()]++;
		if (S.design->module(c->type.ref()) == nullptr)
			continue;
		json i = {{"name", c->name.unescape()}, {"type", c->type.unescape()}};
		std::string src = c->get_src_attribute();
		if (!src.empty())
			i["src"] = S.resolve_src(src);
		insts.push_back(i);
	}
	r["cells_by_type"] = by_type;
	r["instance_list"] = page(insts, arg_int(a, "instance_offset", 0), arg_int(a, "instance_limit", 50), "instances");
	if (!m->memories.empty()) {
		json mems = json::array();
		for (auto &it : m->memories) {
			json j = {{"name", it.second->name.unescape()}, {"width", it.second->width}, {"size", it.second->size}};
			std::string src = it.second->get_src_attribute();
			if (!src.empty())
				j["src"] = S.resolve_src(src);
			mems.push_back(j);
		}
		r["memory_list"] = mems;
	}
	r["wires"] = (int)m->wires().size();
	return r;
}

static json hier_node(Server &S, RTLIL::Module *m, int depth, int &budget)
{
	json kids = json::array();
	if (depth <= 0)
		return kids;
	for (auto c : m->cells()) {
		RTLIL::Module *sub = S.design->module(c->type.ref());
		if (sub == nullptr)
			continue;
		if (budget-- <= 0)
			break;
		json n = {{"inst", c->name.unescape()}, {"module", name_of(sub)}};
		std::string lang = S.module_lang(sub);
		if (!lang.empty())
			n["lang"] = lang;
		std::string src = c->get_src_attribute();
		if (!src.empty())
			n["src"] = S.resolve_src(src);
		json k = hier_node(S, sub, depth - 1, budget);
		if (!k.empty())
			n["children"] = k;
		kids.push_back(n);
	}
	return kids;
}

static json tool_hierarchy(Server &S, const json &a)
{
	RTLIL::Module *top = S.find_module(arg_str(a, "module"));
	int budget = arg_int(a, "limit", 200);
	json r = {{"module", name_of(top)}};
	std::string lang = S.module_lang(top);
	if (!lang.empty())
		r["lang"] = lang;
	r["children"] = hier_node(S, top, arg_int(a, "depth", 4), budget);
	if (budget < 0)
		r["truncated"] = true;
	return r;
}

static json tool_revisions(Server &S, const json &)
{
	json list = json::array();
	for (auto &it : S.revisions) {
		json j = {{"revision", it.first}, {"origin", it.second.origin}, {"saved", !it.second.saved.empty()},
			  {"modules", (int)it.second.summary.size()}};
		if (!it.second.checkrtl.is_null())
			j["checkrtl_findings"] = (int)it.second.checkrtl.size();
		list.push_back(j);
	}
	return {{"revisions", list}};
}

static ToolRegistrar reg_load({"load",
	"Read a design with Surelog + the UHDM frontend (SystemVerilog, VHDL or both: the language is taken from each file's "
	"extension) and elaborate it (hierarchy -top). Replaces the current design and starts a new revision. Every src in "
	"the results is file:line.col with the file resolved to an absolute path.",
	schema({{"files", {{"type", "array"}, {"items", {{"type", "string"}}}, {"description", "Source files (.sv/.v/.vhd/.vhdl), in compilation order (VHDL packages first)"}}},
		{"top", {{"type", "string"}, {"description", "Top module / entity; default: hierarchy -auto-top"}}},
		{"defines", {{"description", "Macros: {\"NAME\": value} or [\"NAME=value\"]"}}},
		{"incdirs", {{"type", "array"}, {"items", {{"type", "string"}}}}},
		{"args", {{"type", "array"}, {"items", {{"type", "string"}}}, {"description", "Extra Surelog arguments, e.g. [\"-map\", \"libs.map\"] for VHDL libraries"}}},
		{"synth", {{"type", "boolean"}, {"description", "Surelog -synth (default true)"}}},
		{"uhdm", {{"type", "string"}, {"description", "Read this .uhdm file (read_uhdm) instead of sources"}}},
		{"cwd", {{"type", "string"}, {"description", "Directory relative paths are resolved against (default: the server's)"}}},
		{"check", {{"type", "boolean"}, {"description", "hierarchy -check (default true)"}}},
		{"allow_undefined_modules", {{"type", "boolean"}}},
		{"limit", {{"type", "integer"}, {"description", "Modules listed (default 50)"}}}}),
	tool_load, false});

static ToolRegistrar reg_modules({"modules", "List the modules of the design: language, src, ports, cells, instances.",
	schema({{"filter", {{"type", "string"}, {"description", "Glob on the module name (default *)"}}},
		{"offset", {{"type", "integer"}}}, {"limit", {{"type", "integer"}}}}),
	tool_modules});

static ToolRegistrar reg_module({"module",
	"One module: parameters, ports (direction, width, signed, src), cell counts by type, instances of other modules, memories.",
	schema({{"name", {{"type", "string"}, {"description", "Module name (default: the top)"}}},
		{"port_offset", {{"type", "integer"}}}, {"port_limit", {{"type", "integer"}}},
		{"instance_offset", {{"type", "integer"}}}, {"instance_limit", {{"type", "integer"}}}}),
	tool_module});

static ToolRegistrar reg_hierarchy({"hierarchy", "The instance tree under a module (default the top), with each instance's module, language and src.",
	schema({{"module", {{"type", "string"}}}, {"depth", {{"type", "integer"}, {"description", "Default 4"}}},
		{"limit", {{"type", "integer"}, {"description", "Instances listed (default 200)"}}}}),
	tool_hierarchy});

static ToolRegistrar reg_revisions({"revisions", "The revisions of this session: each load / reload / run makes one.", schema(json::object()),
	tool_revisions, false});

// ---- The protocol loop ---------------------------------------------------------

struct McpFatal {};
static void throw_on_fatal() { throw McpFatal(); }

struct BufSink : public LogSink {
	std::string *buf;
	explicit BufSink(std::string *b) : buf(b) {}
	void log(const LogMessage &msg) override { buf->append(msg.cached_msg); }
};

struct McpServePass : public Pass {
	McpServePass() : Pass("mcp_serve", "serve the design over the Model Context Protocol (stdio)") {}

	void help() override
	{
		log("\n");
		log("    mcp_serve [options]\n");
		log("\n");
		log("Run a Model Context Protocol server on stdin / stdout: JSON-RPC 2.0, one message\n");
		log("per line.  The tools read designs (read_sv / read_uhdm), run checkrtl, and query\n");
		log("the live design.  Returns when stdin closes.  See docs/mcp.md.\n");
		log("\n");
		log("    -allow-run\n");
		log("        Enable the 'run' tool, which runs any yosys command.\n");
		log("\n");
		log("    -workdir <dir>\n");
		log("        Scratch directory (Surelog output, JSON reports).  Default: a new\n");
		log("        directory under $TMPDIR (or /tmp).\n");
		log("\n");
		log("    -plugin-dir <dir>\n");
		log("        Where uhdm2rtlil.so, checkrtl.so and extract_clocks_resets.so are\n");
		log("        loaded from when their commands are missing.  Default: the directory\n");
		log("        of this plugin.\n");
		log("\n");
		log("    -keep-revisions <n>\n");
		log("        Saved designs kept for 'compare' (default 4).\n");
		log("\n");
		log("    -max-log <n>\n");
		log("        Characters of log returned on an error (default 4000).\n");
		log("\n");
	}

	Server S;
	FILE *proto = nullptr;
	bool own_workdir = false;
	std::string out_path;

	void send(const json &msg)
	{
		std::string s = msg.dump(-1, ' ', false, json::error_handler_t::replace);
		fwrite(s.data(), 1, s.size(), proto);
		fputc('\n', proto);
		fflush(proto);
	}

	void reply(const json &id, const json &result) { send({{"jsonrpc", "2.0"}, {"id", id}, {"result", result}}); }

	void reply_error(const json &id, int code, const std::string &message)
	{
		send({{"jsonrpc", "2.0"}, {"id", id}, {"error", {{"code", code}, {"message", message}}}});
	}

	void start_capture()
	{
		fflush(stdout);
		std::cout.flush();
		if (ftruncate(1, 0) != 0)
			log_warning("mcp_serve: cannot truncate the stdout capture\n");
		S.log.clear();
		S.out.clear();
	}

	void end_capture()
	{
		fflush(stdout);
		std::cout.flush();
		S.out = read_file(out_path, 1 << 20);
	}

	json tools_list()
	{
		json tools = json::array();
		for (auto &t : tool_registry()) {
			if (t.name == "run" && !S.allow_run)
				continue;
			tools.push_back({{"name", t.name}, {"description", t.description}, {"inputSchema", t.schema}});
		}
		return {{"tools", tools}};
	}

	json tool_result(const json &obj, bool is_error)
	{
		json r;
		r["content"] = json::array({{{"type", "text"}, {"text", obj.dump(-1, ' ', false, json::error_handler_t::replace)}}});
		r["structuredContent"] = obj;
		r["isError"] = is_error;
		return r;
	}

	json call_tool(const std::string &name, const json &args)
	{
		const Tool *tool = nullptr;
		for (auto &t : tool_registry())
			if (t.name == name)
				tool = &t;
		if (tool == nullptr || (name == "run" && !S.allow_run))
			return tool_result({{"error", "unknown tool '" + name + "'"}, {"revision", S.revision}}, true);

		start_capture();
		json result;
		std::string error;
		bool failed = false;
		{
			auto scope = logger().sink_scope();
			logger().clear();
			logger().add_sink<BufSink>(&S.log);
			auto throw_scope = logger().error_throw_scope();
			auto *old_atexit = log_error_atexit;
			log_error_atexit = throw_on_fatal;
			try {
				if (tool->needs_design)
					S.require_design();
				result = tool->fn(S, args.is_object() ? args : json::object());
			} catch (ToolError &e) {
				failed = true;
				error = e.what();
			} catch (log_cmd_error_exception &) {
				failed = true;
				error = "yosys command failed";
			} catch (McpFatal &) {
				failed = true;
				error = "yosys fatal error";
			} catch (json::exception &e) {
				failed = true;
				error = std::string("bad argument: ") + e.what();
			} catch (std::exception &e) {
				failed = true;
				error = e.what();
			}
			log_error_atexit = old_atexit;
			if (failed) {
				while (S.design->selection_stack.size() > 1)
					S.design->pop_selection();
				logger().reset_stack();
			}
			// Drop the copies a failed tool left pushed.
			while (S.pushed > 0) {
				try {
					S.pop();
				} catch (...) {
					S.pushed = 0;
				}
			}
		}
		end_capture();
		if (failed) {
			json e = {{"error", error}, {"revision", S.revision}};
			json d = log_digest(S.log, S.out);
			for (auto &it : d.items())
				e[it.key()] = it.value();
			if (!d.contains("errors"))
				e["log_tail"] = tail_text(S.out + S.log, S.max_log);
			return tool_result(e, true);
		}
		json r = {{"revision", S.revision}};
		for (auto &it : result.items())
			r[it.key()] = it.value();
		return tool_result(r, false);
	}

	void handle(const std::string &line)
	{
		json msg;
		try {
			msg = json::parse(line);
		} catch (json::exception &e) {
			reply_error(nullptr, -32700, std::string("parse error: ") + e.what());
			return;
		}
		if (msg.is_array()) {
			reply_error(nullptr, -32600, "batches are not supported");
			return;
		}
		if (!msg.is_object() || !msg.contains("method") || !msg["method"].is_string()) {
			if (msg.is_object() && msg.contains("id") && (msg.contains("result") || msg.contains("error")))
				return;  // a response to a request we never send
			reply_error(msg.is_object() && msg.contains("id") ? msg["id"] : json(nullptr), -32600, "invalid request");
			return;
		}
		std::string method = msg["method"];
		bool has_id = msg.contains("id");
		json id = has_id ? msg["id"] : json(nullptr);
		json params = msg.contains("params") ? msg["params"] : json::object();
		if (!has_id)
			return;  // notifications: initialized, cancelled, ...
		if (method == "initialize") {
			std::string version = DEFAULT_PROTOCOL;
			if (params.contains("protocolVersion") && params["protocolVersion"].is_string()) {
				std::string asked = params["protocolVersion"];
				for (const char *v : {"2024-11-05", "2025-03-26", "2025-06-18"})
					if (asked == v)
						version = asked;
			}
			reply(id, {{"protocolVersion", version},
				   {"capabilities", {{"tools", {{"listChanged", false}}}}},
				   {"serverInfo", {{"name", "uhdm2rtlil"}, {"version", SERVER_VERSION}}},
				   {"instructions",
				    "Netlist-side view of a SystemVerilog / VHDL / mixed design, as yosys RTLIL. Start with 'load'; then "
				    "navigate (modules, module, hierarchy, select, drivers, loads), check (checkrtl), analyze or simulate. "
				    "Every src is an absolute file:line.col; every result carries the design revision."}});
			return;
		}
		if (method == "ping") {
			reply(id, json::object());
			return;
		}
		if (method == "tools/list") {
			reply(id, tools_list());
			return;
		}
		if (method == "tools/call") {
			if (!params.contains("name") || !params["name"].is_string()) {
				reply_error(id, -32602, "tools/call needs a 'name'");
				return;
			}
			reply(id, call_tool(params["name"], params.contains("arguments") ? params["arguments"] : json::object()));
			return;
		}
		if (method == "resources/list") {
			reply(id, {{"resources", json::array()}});
			return;
		}
		if (method == "prompts/list") {
			reply(id, {{"prompts", json::array()}});
			return;
		}
		reply_error(id, -32601, "method not found: " + method);
	}

	std::string own_dir()
	{
		Dl_info info;
		if (dladdr((void *)&throw_on_fatal, &info) && info.dli_fname) {
			std::string p = info.dli_fname;
			size_t slash = p.rfind('/');
			if (slash != std::string::npos)
				return p.substr(0, slash);
		}
		return ".";
	}

	void load_companions()
	{
		for (auto &it : std::vector<std::pair<std::string, std::string>>{
			     {"read_sv", "uhdm2rtlil.so"}, {"checkrtl", "checkrtl.so"}, {"extract_clocks_resets", "extract_clocks_resets.so"}}) {
			if (S.has_pass(it.first))
				continue;
			std::string path = S.plugin_dir + "/" + it.second;
			if (access(path.c_str(), R_OK) != 0)
				continue;
			try {
				auto throw_scope = logger().error_throw_scope();
				load_plugin(path, {});
			} catch (...) {
			}
		}
	}

	void execute(std::vector<std::string> args, RTLIL::Design *design) override
	{
		size_t argidx;
		for (argidx = 1; argidx < args.size(); argidx++) {
			if (args[argidx] == "-allow-run") {
				S.allow_run = true;
				continue;
			}
			if (args[argidx] == "-workdir" && argidx + 1 < args.size()) {
				S.workdir = args[++argidx];
				continue;
			}
			if (args[argidx] == "-plugin-dir" && argidx + 1 < args.size()) {
				S.plugin_dir = args[++argidx];
				continue;
			}
			if (args[argidx] == "-keep-revisions" && argidx + 1 < args.size()) {
				S.keep_revisions = std::max(1, atoi(args[++argidx].c_str()));
				continue;
			}
			if (args[argidx] == "-max-log" && argidx + 1 < args.size()) {
				S.max_log = std::max(200, atoi(args[++argidx].c_str()));
				continue;
			}
			break;
		}
		extra_args(args, argidx, design, false);
		S.design = design;
		if (S.plugin_dir.empty())
			S.plugin_dir = own_dir();
		if (S.workdir.empty()) {
			const char *tmp = getenv("TMPDIR");
			std::string tmpl = std::string(tmp && *tmp ? tmp : "/tmp") + "/mcp_serve.XXXXXX";
			std::vector<char> buf(tmpl.begin(), tmpl.end());
			buf.push_back(0);
			if (mkdtemp(buf.data()) == nullptr)
				log_cmd_error("mcp_serve: cannot create a scratch directory from %s\n", tmpl);
			S.workdir = buf.data();
			own_workdir = true;
		} else
			mkdir(S.workdir.c_str(), 0755);
		load_companions();

		// The protocol owns the real stdout; everything else printed to
		// stdout goes to a capture file.
		fflush(stdout);
		std::cout.flush();
		int proto_fd = dup(1);
		proto = fdopen(proto_fd, "w");
		out_path = S.workdir + "/stdout.log";
		int cap = open(out_path.c_str(), O_RDWR | O_CREAT | O_TRUNC | O_APPEND, 0644);
		if (proto == nullptr || cap < 0)
			log_cmd_error("mcp_serve: cannot set up stdio\n");
		dup2(cap, 1);
		close(cap);

		std::string line;
		while (std::getline(std::cin, line)) {
			if (!line.empty() && line.back() == '\r')
				line.pop_back();
			if (line.find_first_not_of(" \t") == std::string::npos)
				continue;
			handle(line);
		}

		fflush(stdout);
		dup2(proto_fd, 1);
		fclose(proto);
		proto = nullptr;
		if (own_workdir)
			remove_directory(S.workdir);
	}
} McpServePass;

}  // namespace u2rmcp
