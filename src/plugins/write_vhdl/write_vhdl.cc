// write_vhdl -- write a flat GATE-LEVEL netlist as one VHDL entity.
//
// Yosys has no VHDL backend.  The VHDL co-simulation (test/nvc_cosim.py)
// needs the read_uhdm netlist of a VHDL design as VHDL, so that nvc can
// simulate it next to the original RTL in one testbench -- the VHDL
// counterpart of the Verilator co-simulation of SystemVerilog tests.
//
// The input is deliberately narrow, so that the output is obviously right:
// a flat module of Yosys's single-bit internal cells, as left by
//
//   synth -flatten; memory_map; opt; techmap; opt
//   dfflegalize -cell $_DFF_?_ 01 -cell $_DFF_???_ 01 -cell $_DFFSR_???_ 01
//               -cell $_DLATCH_?_ 01 -cell $_DLATCH_???_ 01
//
// Anything else (a sub-module instance, a word-level cell) is an error that
// names the cell, never a silent approximation.
//
// Every port becomes `std_logic_vector(W-1 downto 0)`, whatever its width;
// every net is one `std_logic` signal.  A flop's `init` attribute becomes the
// signal's initial value; an undriven net stays 'U'.

#include "kernel/yosys.h"
#include "kernel/sigtools.h"

USING_YOSYS_NAMESPACE
PRIVATE_NAMESPACE_BEGIN

// A VHDL basic identifier, or else an extended one (`\a.b[3]\`).
static std::string vhdl_id(const std::string &raw)
{
	std::string n = raw;
	if (!n.empty() && n[0] == '\\')
		n = n.substr(1);
	static const pool<std::string> reserved = {
		"abs", "access", "after", "alias", "all", "and", "architecture", "array", "assert",
		"attribute", "begin", "block", "body", "buffer", "bus", "case", "component",
		"configuration", "constant", "disconnect", "downto", "else", "elsif", "end", "entity",
		"exit", "file", "for", "function", "generate", "generic", "group", "guarded", "if",
		"impure", "in", "inertial", "inout", "is", "label", "library", "linkage", "literal",
		"loop", "map", "mod", "nand", "new", "next", "nor", "not", "null", "of", "on", "open",
		"or", "others", "out", "package", "port", "postponed", "procedure", "process", "pure",
		"range", "record", "register", "reject", "rem", "report", "return", "rol", "ror",
		"select", "severity", "signal", "shared", "sla", "sll", "sra", "srl", "subtype", "then",
		"to", "transport", "type", "unaffected", "units", "until", "use", "variable", "wait",
		"when", "while", "with", "xnor", "xor", "context", "force", "parameter", "release",
		"default", "sequence", "property", "protected", "vunit", "assume", "cover", "fairness",
		"restrict", "strong", "view", "private"};
	std::string lower = n;
	for (auto &c : lower)
		c = tolower((unsigned char)c);
	bool basic = !n.empty() && isalpha((unsigned char)n[0]) && n.back() != '_' &&
		     n.find("__") == std::string::npos && !reserved.count(lower);
	for (char c : n)
		if (!isalnum((unsigned char)c) && c != '_')
			basic = false;
	if (basic)
		return n;
	std::string e = "\\";
	for (char c : n) {
		if (c == '\\')
			e += "\\\\";
		else
			e += c;
	}
	return e + "\\";
}

static const char *state_lit(RTLIL::State s)
{
	switch (s) {
	case RTLIL::State::S0: return "'0'";
	case RTLIL::State::S1: return "'1'";
	case RTLIL::State::Sz: return "'Z'";
	default: return "'X'";
	}
}

struct VhdlWriter {
	RTLIL::Module *module;
	SigMap sigmap;
	dict<RTLIL::SigBit, int> net_index;  // canonical bit -> n<k>
	dict<RTLIL::SigBit, RTLIL::State> init;
	std::vector<std::string> body;
	std::string prefix = "n";   // net names: <prefix><k>, no port starts with it

	VhdlWriter(RTLIL::Module *m) : module(m), sigmap(m)
	{
		auto clashes = [&](const std::string &p) {
			for (auto id : m->ports) {
				std::string n = RTLIL::unescape_id(m->wire(id)->name.str());
				for (auto &c : n)
					c = tolower((unsigned char)c);
				if (n.rfind(p, 0) == 0)
					return true;
			}
			return false;
		};
		for (int k = 0; clashes(prefix); k++)
			prefix = stringf("gn%d_", k);
	}

	std::string net(RTLIL::SigBit b)
	{
		b = sigmap(b);
		if (!b.wire)
			return state_lit(b.data);
		auto it = net_index.find(b);
		if (it == net_index.end()) {
			int k = GetSize(net_index);
			net_index[b] = k;
			return prefix + std::to_string(k);
		}
		return prefix + std::to_string(it->second);
	}

	std::string port_bit(RTLIL::Cell *c, RTLIL::IdString p)
	{
		RTLIL::SigSpec s = c->getPort(p);
		if (GetSize(s) != 1)
			log_error("write_vhdl: cell %s has a port of %d bits, not 1\n", c->name.str().c_str(),
				  GetSize(s));
		return net(s[0]);
	}

	// `'1'` when the control is active: posedge / active-high is '1'.
	static std::string active(char pol) { return pol == 'P' ? "'1'" : "'0'"; }

	bool gate(RTLIL::Cell *c)
	{
		std::string t = c->type.str();
		auto A = [&]() { return port_bit(c, ID::A); };
		auto B = [&]() { return port_bit(c, ID::B); };
		auto C = [&]() { return port_bit(c, ID::C); };
		auto D = [&]() { return port_bit(c, ID::D); };
		std::string y, e;
		if (t == "$_BUF_") e = A();
		else if (t == "$_NOT_") e = "not " + A();
		else if (t == "$_AND_") e = A() + " and " + B();
		else if (t == "$_NAND_") e = "not (" + A() + " and " + B() + ")";
		else if (t == "$_OR_") e = A() + " or " + B();
		else if (t == "$_NOR_") e = "not (" + A() + " or " + B() + ")";
		else if (t == "$_XOR_") e = A() + " xor " + B();
		else if (t == "$_XNOR_") e = "not (" + A() + " xor " + B() + ")";
		else if (t == "$_ANDNOT_") e = A() + " and not " + B();
		else if (t == "$_ORNOT_") e = A() + " or not " + B();
		else if (t == "$_AOI3_") e = "not ((" + A() + " and " + B() + ") or " + C() + ")";
		else if (t == "$_OAI3_") e = "not ((" + A() + " or " + B() + ") and " + C() + ")";
		else if (t == "$_AOI4_") e = "not ((" + A() + " and " + B() + ") or (" + C() + " and " + D() + "))";
		else if (t == "$_OAI4_") e = "not ((" + A() + " or " + B() + ") and (" + C() + " or " + D() + "))";
		else if (t == "$_MUX_" || t == "$_NMUX_") {
			// Y = S ? B : A.  An unknown select gives 'X' unless both
			// inputs agree, as the gate-level model does.
			std::string a = A(), b = B(), s = port_bit(c, ID::S);
			std::string m = "mux2(" + s + ", " + a + ", " + b + ")";
			e = t == "$_NMUX_" ? "not " + m : m;
		} else
			return false;
		body.push_back("  " + port_bit(c, ID::Y) + " <= " + e + ";");
		return true;
	}

	bool storage(RTLIL::Cell *c)
	{
		std::string t = c->type.str();
		std::string q;
		if (t.size() == 8 && t.rfind("$_DFF_", 0) == 0) {  // $_DFF_P_
			std::string clk = port_bit(c, ID::C);
			q = port_bit(c, ID::Q);
			body.push_back(stringf("  process (%s) begin", clk.c_str()));
			body.push_back(stringf("    if %s(%s) then %s <= %s; end if;",
					       t[6] == 'P' ? "rising_edge" : "falling_edge", clk.c_str(), q.c_str(),
					       port_bit(c, ID::D).c_str()));
			body.push_back("  end process;");
		} else if (t.size() == 10 && t.rfind("$_DFF_", 0) == 0) {  // $_DFF_PN0_
			std::string clk = port_bit(c, ID::C), r = port_bit(c, ID::R);
			q = port_bit(c, ID::Q);
			body.push_back(stringf("  process (%s, %s) begin", clk.c_str(), r.c_str()));
			body.push_back(stringf("    if %s = %s then %s <= '%c';", r.c_str(), active(t[7]).c_str(),
					       q.c_str(), t[8]));
			body.push_back(stringf("    elsif %s(%s) then %s <= %s; end if;",
					       t[6] == 'P' ? "rising_edge" : "falling_edge", clk.c_str(), q.c_str(),
					       port_bit(c, ID::D).c_str()));
			body.push_back("  end process;");
		} else if (t.rfind("$_DFFSR_", 0) == 0 && t.size() == 12) {  // $_DFFSR_PNN_
			std::string clk = port_bit(c, ID::C), s = port_bit(c, ID::S), r = port_bit(c, ID::R);
			q = port_bit(c, ID::Q);
			body.push_back(stringf("  process (%s, %s, %s) begin", clk.c_str(), s.c_str(), r.c_str()));
			// Reset wins over set, as in Yosys's simulation models.
			body.push_back(stringf("    if %s = %s then %s <= '0';", r.c_str(), active(t[10]).c_str(), q.c_str()));
			body.push_back(stringf("    elsif %s = %s then %s <= '1';", s.c_str(), active(t[9]).c_str(), q.c_str()));
			body.push_back(stringf("    elsif %s(%s) then %s <= %s; end if;",
					       t[8] == 'P' ? "rising_edge" : "falling_edge", clk.c_str(), q.c_str(),
					       port_bit(c, ID::D).c_str()));
			body.push_back("  end process;");
		} else if (t.size() == 11 && t.rfind("$_DLATCH_", 0) == 0) {  // $_DLATCH_P_
			std::string en = port_bit(c, ID::E), d = port_bit(c, ID::D);
			q = port_bit(c, ID::Q);
			body.push_back(stringf("  process (%s, %s) begin", en.c_str(), d.c_str()));
			body.push_back(stringf("    if %s = %s then %s <= %s; end if;", en.c_str(),
					       active(t[9]).c_str(), q.c_str(), d.c_str()));
			body.push_back("  end process;");
		} else if (t.size() == 13 && t.rfind("$_DLATCH_", 0) == 0) {  // $_DLATCH_PN0_
			std::string en = port_bit(c, ID::E), r = port_bit(c, ID::R), d = port_bit(c, ID::D);
			q = port_bit(c, ID::Q);
			body.push_back(stringf("  process (%s, %s, %s) begin", en.c_str(), r.c_str(), d.c_str()));
			body.push_back(stringf("    if %s = %s then %s <= '%c';", r.c_str(), active(t[10]).c_str(),
					       q.c_str(), t[11]));
			body.push_back(stringf("    elsif %s = %s then %s <= %s; end if;", en.c_str(),
					       active(t[9]).c_str(), q.c_str(), d.c_str()));
			body.push_back("  end process;");
		} else
			return false;
		return true;
	}

	void write(std::ostream &f, const std::string &entity)
	{
		for (auto w : module->wires()) {
			auto it = w->attributes.find(ID::init);
			if (it == w->attributes.end())
				continue;
			for (int i = 0; i < w->width && i < GetSize(it->second); i++)
				if (it->second[i] == RTLIL::State::S0 || it->second[i] == RTLIL::State::S1)
					init[sigmap(RTLIL::SigBit(w, i))] = it->second[i];
		}
		std::vector<RTLIL::Wire *> ports;
		for (auto id : module->ports)
			ports.push_back(module->wire(id));

		for (auto c : module->cells()) {
			if (c->type.str() == "$scopeinfo")   // hierarchy bookkeeping of flatten: no logic
				continue;
			if (c->type.str().rfind("$_", 0) != 0)
				log_error("write_vhdl: %s is a %s, not a single-bit internal gate or flop "
					  "(flatten and techmap first)\n", c->name.str().c_str(), c->type.str().c_str());
			if (!gate(c) && !storage(c))
				log_error("write_vhdl: cell %s of type %s is not supported (legalize flops with "
					  "dfflegalize first)\n", c->name.str().c_str(), c->type.str().c_str());
		}
		std::vector<std::string> conn;
		for (auto w : ports) {
			std::string pn = vhdl_id(w->name.str());
			for (int i = 0; i < w->width; i++) {
				RTLIL::SigBit b(w, i);
				if (w->port_input)
					conn.push_back(stringf("  %s <= %s(%d);", net(b).c_str(), pn.c_str(), i));
				else
					conn.push_back(stringf("  %s(%d) <= %s;", pn.c_str(), i, net(b).c_str()));
			}
		}
		// An input that the netlist ties straight to another input (or a
		// constant) would make one net two drivers: refuse it.
		pool<RTLIL::SigBit> in_seen;
		for (auto w : ports)
			if (w->port_input)
				for (int i = 0; i < w->width; i++) {
					RTLIL::SigBit b = sigmap(RTLIL::SigBit(w, i));
					if (!b.wire || !in_seen.insert(b).second)
						log_error("write_vhdl: input %s[%d] is merged with another driver\n",
							  w->name.str().c_str(), i);
				}

		f << "-- Generated by write_vhdl (uhdm2rtlil): gate-level netlist of " << entity << "\n";
		f << "library ieee;\nuse ieee.std_logic_1164.all;\n\n";
		f << "entity " << vhdl_id(entity) << " is\n";
		if (!ports.empty()) {
			f << "  port (\n";
			for (size_t k = 0; k < ports.size(); k++) {
				RTLIL::Wire *w = ports[k];
				const char *dir = w->port_input && w->port_output ? "inout" : w->port_input ? "in" : "out";
				f << stringf("    %s : %s std_logic_vector(%d downto 0)%s\n", vhdl_id(w->name.str()).c_str(),
					     dir, w->width - 1, k + 1 < ports.size() ? ";" : "");
			}
			f << "  );\n";
		}
		f << "end entity;\n\n";
		f << "architecture gate of " << vhdl_id(entity) << " is\n";
		f << "  function mux2(s, a, b : std_logic) return std_logic is\n";
		f << "  begin\n";
		f << "    if s = '1' then return b; elsif s = '0' then return a;\n";
		f << "    elsif a = b then return a; else return 'X'; end if;\n";
		f << "  end function;\n";
		std::vector<std::pair<int, RTLIL::SigBit>> nets;
		for (auto &kv : net_index)
			nets.push_back({kv.second, kv.first});
		std::sort(nets.begin(), nets.end(),
			  [](const std::pair<int, RTLIL::SigBit> &a, const std::pair<int, RTLIL::SigBit> &b) {
				  return a.first < b.first;
			  });
		for (auto &n : nets) {
			auto it = init.find(n.second);
			f << stringf("  signal %s%d : std_logic%s;\n", prefix.c_str(), n.first,
				     it == init.end() ? "" : (std::string(" := ") + state_lit(it->second)).c_str());
		}
		f << "begin\n";
		for (auto &l : conn)
			f << l << "\n";
		for (auto &l : body)
			f << l << "\n";
		f << "end architecture;\n";
	}
};

struct WriteVhdlPass : public Pass {
	WriteVhdlPass() : Pass("write_vhdl", "write a flat gate-level netlist as VHDL") {}

	void help() override
	{
		log("\n");
		log("    write_vhdl [-top <module>] [-entity <name>] <file>\n");
		log("\n");
		log("Write the top module (or <module>) as one VHDL entity.  It must be flat and\n");
		log("made of Yosys's single-bit internal gates and legalized flops / latches.\n");
		log("Every port is a std_logic_vector(W-1 downto 0).\n");
		log("\n");
		log("    -entity <name>\n");
		log("        name the entity <name> (default: the module's name)\n");
		log("\n");
	}

	void execute(std::vector<std::string> args, RTLIL::Design *design) override
	{
		std::string top, entity;
		size_t argidx;
		for (argidx = 1; argidx < args.size(); argidx++) {
			if (args[argidx] == "-top" && argidx + 1 < args.size()) {
				top = args[++argidx];
				continue;
			}
			if (args[argidx] == "-entity" && argidx + 1 < args.size()) {
				entity = args[++argidx];
				continue;
			}
			break;
		}
		if (argidx + 1 != args.size())
			log_cmd_error("write_vhdl: expected one output file\n");
		std::string filename = args[argidx];

		RTLIL::Module *m = nullptr;
		if (!top.empty())
			m = design->module(RTLIL::escape_id(top));
		else
			m = design->top_module();
		if (!m)
			log_cmd_error("write_vhdl: no top module (use -top)\n");
		if (entity.empty())
			entity = RTLIL::unescape_id(m->name.str());
		if (!m->processes.empty() || !m->memories.empty())
			log_cmd_error("write_vhdl: %s still has processes or memories (run proc / memory_map)\n",
				      m->name.str().c_str());

		std::ofstream f(filename);
		if (!f)
			log_cmd_error("write_vhdl: cannot open %s\n", filename.c_str());
		log_header(design, "Executing WRITE_VHDL (%s -> %s).\n", m->name.str().c_str(), filename.c_str());
		VhdlWriter w(m);
		w.write(f, entity);
	}
} WriteVhdlPass;

PRIVATE_NAMESPACE_END
