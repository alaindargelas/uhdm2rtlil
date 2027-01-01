# Sourced by run_cva6_equiv.sh (and test_cap_run.sh): yosys under the memory
# cap, and the test that tells a cap kill from a crash.
#
# Under MEM_LIMIT_KB the address space is capped, and yosys dies when an
# allocation fails.  How it dies depends on where the allocation fails:
# `std::bad_alloc` with its `what():`, or an abort with no message at all,
# or "terminate called without an active exception" when the failure lands
# in code that cannot throw (std_nbdcache and wt_dcache abort so, before the
# SAT pass, at 7.8 of 8 GB).  None of them is a crash of the frontend: each is
# the budget running out.  What tells them apart from a real abort (an
# assertion, a SIGSEGV) is the address space the process had reached, so
# cap_run samples its VmPeak.

# cap_run PEAKFILE TIMEOUT CMD...: CMD under `timeout`, its address space
# capped at MEM_LIMIT_KB and its cores off.  Writes to PEAKFILE the highest
# VmPeak (kB) seen of the processes `timeout` starts.  Returns timeout's
# status: CMD's own, 124 on the timeout, 128+N on signal N.
cap_run() {
  local peakfile="$1" tmo="$2"
  shift 2
  (
    ulimit -Sv "$MEM_LIMIT_KB"
    ulimit -c 0
    timeout -k 10 "$tmo" "$@" &
    t=$!
    peak=0
    while kill -0 "$t" 2>/dev/null; do
      for c in $(pgrep -P "$t" 2>/dev/null); do
        v=$(awk '/^VmPeak:/ {print $2}' "/proc/$c/status" 2>/dev/null)
        [ -n "$v" ] && [ "$v" -gt "$peak" ] && peak=$v
      done
      sleep 0.1
    done
    wait "$t"
    rc=$?
    echo "$peak" > "$peakfile"
    exit "$rc"
  )
}

# cap_budget RC LOG PEAK: whether a run that exited RC, with log LOG and a
# VmPeak of PEAK kB under MEM_LIMIT_KB, ran out of the memory budget (status
# 0) rather than crashed or failed (status 1).
#   * the C++ runtime says so (bad_alloc / out of memory), any exit but 0/124;
#   * or it died of a signal (SIGABRT, or the SIGSEGV of a failed allocation
#     that was not checked) with no yosys ERROR, having reached 90% of the
#     cap: a real crash dies far below it;
#   * or it aborted (SIGABRT) in the SAT pass with no yosys ERROR: the abort
#     can land before `what(): std::bad_alloc` is flushed (CI reported
#     cva6_icache as "yosys CRASHED" while a local run of the same miter
#     printed the bad_alloc), and one large request that fails leaves VmPeak
#     below the cap.
# CAP_RULE names the rule that held: message, peak or sat.
cap_budget() {
  local rc="$1" log="$2" peak="${3:-0}"
  CAP_RULE=
  [ -n "${MEM_LIMIT_KB:-}" ] || return 1
  if [ "$rc" -eq 0 ] || [ "$rc" -eq 124 ]; then return 1; fi
  if grep -qiE "bad_alloc|out of memory|failed to allocate" "$log"; then
    CAP_RULE=message; return 0
  fi
  [ "$rc" -gt 128 ] || return 1
  grep -q "^ERROR:" "$log" && return 1
  if [ "$peak" -ge $(( MEM_LIMIT_KB * 9 / 10 )) ]; then
    CAP_RULE=peak; return 0
  fi
  if [ "$rc" -eq 134 ] && grep -q "Executing SAT pass" "$log"; then
    CAP_RULE=sat; return 0
  fi
  return 1
}
