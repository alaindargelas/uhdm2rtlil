/*
 * The uhdm2rtlil version: `yosys_plugin_version()` and the
 * `uhdm2rtlil_version` command, which prints one line,
 *     uhdm2rtlil v0.71.7
 * for a tool that wants to report the plugin's release (sv-tests' runner
 * banner).  `yosys -V` is the HOST's version and says nothing about the
 * plugin; yosys itself never calls yosys_plugin_version().
 */
#include "kernel/yosys.h"
#include "uhdm2rtlil_version.h"

extern "C" const char* yosys_plugin_version() { return UHDM2RTLIL_VERSION; }

YOSYS_NAMESPACE_BEGIN

struct Uhdm2RtlilVersionPass : public Pass {
    Uhdm2RtlilVersionPass() : Pass("uhdm2rtlil_version", "print the version of the uhdm2rtlil plugin") {}
    void help() override {
        log("\n");
        log("    uhdm2rtlil_version\n");
        log("\n");
        log("Print the version of the uhdm2rtlil plugin, one line:\n");
        log("    uhdm2rtlil v0.71.7\n");
        log("on a release commit, `uhdm2rtlil v0.71.6-204-g<hash>` after one.\n");
        log("\n");
    }
    void execute(std::vector<std::string> args, RTLIL::Design* design) override {
        extra_args(args, 1, design, false);
        log("uhdm2rtlil %s\n", UHDM2RTLIL_VERSION);
    }
} Uhdm2RtlilVersionPass;

YOSYS_NAMESPACE_END
