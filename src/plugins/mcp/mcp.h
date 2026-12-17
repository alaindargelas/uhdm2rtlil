// mcp_serve: a Model Context Protocol server inside yosys.
//
// Shared declarations of the server core (mcp_serve.cc) and of the files that
// register tools (mcp_tools_*.cc).  See docs/mcp.md.
#pragma once

#include "kernel/yosys.h"
#include "kernel/sigtools.h"

#include <nlohmann/json.hpp>

#include <functional>
#include <map>
#include <stdexcept>
#include <string>
#include <vector>

namespace u2rmcp {

using json = nlohmann::ordered_json;
using namespace Yosys;

// A tool's own failure: reported as a tool result with isError, the server
// keeps running.
struct ToolError : std::runtime_error {
	using std::runtime_error::runtime_error;
};

// One saved state of the design: what `load` / `reload` / `run` produced.
struct Revision {
	int id = 0;
	std::string origin;     // "load", "reload", "run: <cmd>"
	std::string saved;      // `design -save` name, empty once pruned
	std::string top;        // the top module
	json summary;           // modules / ports / cells, for the reload diff
	json checkrtl;          // findings keys of the last checkrtl run, or null
	json checkrtl_args;     // the arguments of that run
};

struct Server {
	RTLIL::Design *design = nullptr;
	int revision = 0;            // 0: nothing loaded
	bool design_valid = false;   // false after a failed load
	bool load_failed = false;    // the last load did not complete
	bool allow_run = false;
	int keep_revisions = 4;
	size_t max_log = 4000;       // characters of log returned by a tool
	std::string workdir;         // scratch files of the server
	std::string plugin_dir;      // where the companion plugins are looked for
	json last_load;              // arguments of the last successful load
	std::map<std::string, std::vector<std::string>> src_files;  // basename -> absolute paths
	std::map<int, Revision> revisions;
	std::string log;             // yosys log of the current call
	std::string out;             // what the current call wrote to stdout (Surelog)
	int pushed = 0;              // `design -push-copy` depth opened by the current call

	// Run a yosys command on the live design; its log goes to `log`.
	void call(const std::vector<std::string> &args);
	void call(const std::string &cmd);
	// The log written by the commands run since `mark`.
	size_t mark() const { return log.size(); }
	std::string log_since(size_t m) const { return log.substr(std::min(m, log.size())); }

	// Work on a copy of the design (`design -push-copy`); `pop()` drops it.
	void push_copy();
	void pop();

	void require_design() const;
	RTLIL::Module *top_module() const;
	RTLIL::Module *find_module(const std::string &name) const;  // throws ToolError
	std::string tmpfile(const std::string &name) const;

	// "top.sv:10.13-10.15" -> "/abs/dir/top.sv:10.13-10.15" when the base
	// name is one of the loaded files.
	std::string resolve_src(const std::string &src) const;
	// The language of a source file: "sv", "vhdl" or "".
	static std::string lang_of_src(const std::string &src);
	std::string module_lang(RTLIL::Module *m) const;
	// A module's src, resolved: where it is defined (see module_src()).
	std::string module_src(RTLIL::Module *m) const;

	// Bumps the revision after the design changed, saves it.
	void new_revision(const std::string &origin);
	json summarize() const;      // modules / ports / cells of the live design
	bool has_pass(const std::string &name) const;
};

struct Tool {
	std::string name;
	std::string description;
	json schema;                 // inputSchema
	std::function<json(Server &, const json &)> fn;
	bool needs_design = true;
};

std::vector<Tool> &tool_registry();
struct ToolRegistrar {
	explicit ToolRegistrar(Tool t) { tool_registry().push_back(std::move(t)); }
};

// ---- helpers shared by the tool files ------------------------------------

std::string name_of(const RTLIL::Module *m);
std::string id_text(const RTLIL::Design *d, RTLIL::IdString id);  // unescaped
std::string sig_text(const RTLIL::SigSpec &sig);
std::string const_text(const RTLIL::Const &c);
bool has_attr(const RTLIL::AttrObject *obj, const RTLIL::Design *d, const std::string &name);
// "q[3:0]" style ranges for a set of bit offsets of one wire.
std::string bit_ranges(const RTLIL::Wire *w, std::vector<int> offsets);
std::vector<std::string> split_ws(const std::string &s);
std::string read_file(const std::string &path, size_t max = std::string::npos);

// Argument accessors: throw ToolError on a wrong type.
std::string arg_str(const json &a, const char *key, const std::string &def = "");
int arg_int(const json &a, const char *key, int def);
bool arg_bool(const json &a, const char *key, bool def);
std::vector<std::string> arg_strs(const json &a, const char *key);

// {"type": "object", "properties": {...}, "required": [...]}
json schema(json properties, std::vector<std::string> required = {});

// Page through `items`: {"total", "offset", "items", "truncated"}.
json page(const json &items, int offset, int limit, const char *key = "items");

// The WaveJSON of `sat -dump_json`: yosys writes signal names raw, so a
// flattened private name (`$flatten\u_cnt.$x`) holds a bare backslash that is
// not a JSON escape.  It writes no escapes of its own, so double them all.
inline json parse_sat_json(const std::string &text)
{
	std::string fixed;
	fixed.reserve(text.size() + 64);
	for (char ch : text) {
		if (ch == '\\')
			fixed += '\\';
		fixed += ch;
	}
	return json::parse(fixed);
}

}  // namespace u2rmcp
