#!/bin/sh
# Run the Sedno test suite: each tests/*.sk is checked after prelude.sk, in a
# run of its own, bounded: low priority, 2 GB and 20 s each (the guard kills
# a run beyond that).  Prints PASS/FAIL per case.
cd "$(dirname "$0")" || exit 1
GUARD=${GUARD:-$HOME/PycharmProjects/kompost/bin/guard}
status=0
out=$(mktemp)
for t in tests/*.sk; do
  if [ -x "$GUARD" ]; then
    GUARD_GB=2 GUARD_SECS=20 nice -n 19 "$GUARD" ./sedno prelude.sk "$t" > "$out"
    rc=$?; [ $rc -eq 0 ] || status=1
    # a run the guard had to kill (a loop, too much memory) is a failure, not a gap
    [ $rc -eq 137 ] && echo "FAIL  $t: killed by the guard (20 s, 2 GB)" >> "$out"
  else
    nice -n 19 ./sedno prelude.sk "$t" > "$out" || status=1
  fi
  if grep "^REJECT" "$out"; then echo "prelude declaration rejected"; status=1; fi
  grep -E '^(PASS|FAIL)' "$out"
  p=$((${p:-0} + $(grep -c '^PASS' "$out"))); f=$((${f:-0} + $(grep -c '^FAIL' "$out")))
done
# Lean exports (tests/export/*.ndjson): converted by convert.sed, every
# declaration must be accepted
for x in tests/export/*.ndjson; do
  sk=$(mktemp)
  LC_ALL=C nice -n 19 sed -n -f convert.sed "$x" > "$sk"
  if [ -x "$GUARD" ]; then
    GUARD_GB=2 GUARD_SECS=20 nice -n 19 "$GUARD" ./sedno "$sk" > "$out" || status=1
  else
    nice -n 19 ./sedno "$sk" > "$out" || status=1
  fi
  rm -f "$sk"
  n=$(grep -c '^ACCEPT' "$out"); r=$(grep -c -v '^ACCEPT' "$out")
  if [ "$r" -eq 0 ] && [ "$n" -gt 0 ]; then echo "PASS  $x: $n accepted"; p=$((p + 1))
  else echo "FAIL  $x: $(grep -v '^ACCEPT' "$out" | head -1)"; f=$((f + 1)); status=1; fi
done
rm -f "$out"
echo "$p passed, $f failed"
exit $status
