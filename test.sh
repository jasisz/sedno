#!/bin/sh
# Run the Sedno test suite: prelude, then tests/cases.sk, PASS/FAIL per case.
# Bounded: low priority, 2 GB and 20 s (the guard kills the run beyond that).
cd "$(dirname "$0")" || exit 1
GUARD=${GUARD:-$HOME/PycharmProjects/kompost/bin/guard}
if [ -x "$GUARD" ]; then
  GUARD_GB=2 GUARD_SECS=20 nice -n 19 "$GUARD" ./sedno prelude.sk tests/cases.sk > test.out
else
  nice -n 19 ./sedno prelude.sk tests/cases.sk > test.out
fi
status=$?
if grep "^REJECT" test.out; then echo "prelude declaration rejected"; status=1; fi
grep -E '^(PASS|FAIL)' test.out
echo "$(grep -c '^PASS' test.out) passed, $(grep -c '^FAIL' test.out) failed"
rm -f test.out
exit $status
