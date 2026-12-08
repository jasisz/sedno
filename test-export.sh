#!/bin/sh
# Sedno 2 tests on Lean exports, through sedno-export (the kernel run on the
# export's own term graph):
#   tests/export/*.ndjson   every declaration must be accepted
#   tests/bad/*.ndjson      a good export with one thing spoiled: something
#                           must be rejected (and nothing may get stuck)
# Each export is checked twice: as it is run, and with the memo of types at
# work from the first name on (MEMO=all; as it is run the memo waits for a
# declaration's 1000th name, which no small export reaches).
# SED chooses the engine, as in ./sedno.
export LC_ALL=C
cd "$(dirname "$0")" || exit 1
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
p=0; f=0
for x in tests/export/*.ndjson tests/bad/*.ndjson; do
  rm -rf "$d/w"
  ./sedno-export build "$x" "$d/w" && ./sedno-export pre "$d/w"
  for memo in no all; do
  MEMO=$memo ./sedno-export check "$d/w" 2 > /dev/null
  cat "$d/w/pre.out" "$d"/w/out.* > "$d/all"
  n=$(wc -l < "$d/all" | tr -d ' '); a=$(grep -c '^ACCEPT' "$d/all"); r=$(grep -c '^REJECT' "$d/all")
  t=$(( $(wc -l < "$d/w/pre.tasks") + $(wc -l < "$d/w/par.tasks") ))
  w=; [ $memo = all ] && w=' (memo everywhere)'
  case $x in
    tests/export/*) if [ "$a" -eq "$t" ] && [ "$t" -gt 0 ]; then echo "PASS  $x$w: $a accepted"; p=$((p+1))
                    else echo "FAIL  $x$w: $a of $t accepted: $(grep -v '^ACCEPT' "$d/all" | head -1 | cut -c1-120)"; f=$((f+1)); fi ;;
    *)              if [ -s "$d/w/bad.out" ]; then echo "PASS  $x$w: $(head -1 "$d/w/bad.out" | cut -c1-90)"; p=$((p+1))
                    elif [ "$r" -gt 0 ] && [ $((a+r)) -eq "$t" ]; then echo "PASS  $x$w: $(grep '^REJECT' "$d/all" | head -1 | cut -c1-90)"; p=$((p+1))
                    else echo "FAIL  $x$w: $a accepted, $r rejected of $t"; f=$((f+1)); fi ;;
  esac
  done
done
echo "$p passed, $f failed"
[ "$f" -eq 0 ]
