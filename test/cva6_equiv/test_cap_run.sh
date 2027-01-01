#!/bin/bash
# Checks cap_run / cap_budget (cap_run.sh) on real processes: a kill at the
# memory cap is a budget outcome whatever it prints, and a real crash is not,
# even when it prints the same thing.  Run: test/cva6_equiv/test_cap_run.sh
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=cap_run.sh
. "$HERE/cap_run.sh"
export MEM_LIMIT_KB=1000000
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fails=0

# check NAME WANT(budget|crash) CMD...: CMD under cap_run, then cap_budget.
check() {
  local name="$1" want="$2" got
  shift 2
  cap_run "$tmp/peak" 60 "$@" > "$tmp/log" 2>&1
  local rc=$?
  if cap_budget "$rc" "$tmp/log" "$(cat "$tmp/peak")"; then got=budget; else got=crash; fi
  if [ "$got" = "$want" ]; then
    echo "ok   $name: $got (rc=$rc peak=$(cat "$tmp/peak") kB)"
  else
    echo "FAIL $name: $got, want $want (rc=$rc peak=$(cat "$tmp/peak") kB)"
    fails=$((fails + 1))
  fi
}

# Fills the capped address space, then dies as yosys does when an allocation
# fails where it cannot throw: the runtime's message, then SIGABRT.  The
# pause lets cap_run see the peak.
fill='
import os, sys, time
b = []
try:
    while True:
        b.append(bytearray(8 << 20))
except MemoryError:
    time.sleep(0.5)
    sys.stderr.write("%s\n" % MSG); sys.stderr.flush()
    os.abort()
'

check "abort at the cap, no message" budget \
  python3 -c "MSG=''; $fill"
check "abort at the cap, terminate without an active exception" budget \
  python3 -c "MSG='terminate called without an active exception'; $fill"
check "abort at the cap after a yosys ERROR" crash \
  python3 -c "MSG='ERROR: no such module'; $fill"
check "real abort, same message, far below the cap" crash \
  python3 -c "import os, sys, time; time.sleep(0.5); sys.stderr.write('terminate called without an active exception\n'); sys.stderr.flush(); os.abort()"
check "real SIGSEGV far below the cap" crash \
  python3 -c "import ctypes, time; time.sleep(0.5); ctypes.string_at(0)"
check "bad_alloc message, exit 1" budget \
  python3 -c "import sys; sys.stderr.write(\"terminate called after throwing an instance of 'std::bad_alloc'\n  what():  std::bad_alloc\n\"); sys.exit(1)"
check "SIGABRT in the SAT pass" budget \
  python3 -c "import os, sys; sys.stdout.write('5. Executing SAT pass (solving SAT problems in the current design).\n'); sys.stdout.flush(); os.abort()"
check "exit 0, not a budget outcome" crash python3 -c "pass"
# The timeout case, with a short budget.
cap_run "$tmp/peak" 1 sleep 100 > "$tmp/log" 2>&1
rc=$?
if [ "$rc" -eq 124 ] && ! cap_budget "$rc" "$tmp/log" "$(cat "$tmp/peak")"; then
  echo "ok   timeout: 124, left to the caller"
else
  echo "FAIL timeout: rc=$rc"; fails=$((fails + 1))
fi

[ "$fails" -eq 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
