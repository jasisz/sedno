#!/bin/sh
# Sedno 2 tests on Lean exports, through sedno-export (the kernel run on the
# export's own term graph):
#   tests/export/*.ndjson   every declaration must be accepted
#   tests/export2/*.ndjson  the same (exports that only this path reads:
#                           names that convert.sed does not keep apart)
#   tests/bad/*.ndjson      a good export with one thing spoiled: something
#                           must be rejected (and nothing may get stuck)
#   tests/decline/*.ndjson  a good export that Sedno does not read: declined
#                           (a REJECT that says `not supported`; bin/arena-run
#                           then trusts no other REJECT of the export)
# Each export is checked twice: as it is run, and with the memo of types at
# work from the first name on (MEMO=all; as it is run the memo waits for a declaration to ask
# again for one of the last eight types it asked for, which few small ones do).
# And a third time with names of two digits (NAMEW=01): a declaration that
# needs more than 89 gets longer names on the way (the counter widens, and
# the order of the names stays the order of their digits):
# tests/export2/fin_eq_of_val_eq.ndjson has two such declarations, one of
# them abstracts a variable under named values of both lengths, and the
# spoiled proof of tests/bad/late_wrong_proof.ndjson is found past the 89th.
# tests/export2/skipped_variables.ndjson: closures hold only the variables a
# node uses, so a child takes values by their places; the tests
# tests/bad/skipped_variable_*.ndjson spoil one variable of it, and
# tests/bad/variable_*_unbound.ndjson ask for a place that has no value.
# tests/bad/closure_over_99_values.ndjson is a good export beyond a stated
# limit: it must be rejected, not get stuck.
# SED chooses the engine, as in ./sedno.
export LC_ALL=C
cd "$(dirname "$0")" || exit 1
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
p=0; f=0
for x in tests/export/*.ndjson tests/export2/*.ndjson tests/bad/*.ndjson tests/decline/*.ndjson; do
  rm -rf "$d/w"
  ./sedno-export build "$x" "$d/w" && ./sedno-export pre "$d/w"
  for memo in no all names; do
  if [ $memo = names ]; then NAMEW=01 ./sedno-export check "$d/w" 2 > /dev/null
  else MEMO=$memo ./sedno-export check "$d/w" 2 > /dev/null; fi
  cat "$d/w/pre.out" "$d"/w/out.* > "$d/all"
  n=$(wc -l < "$d/all" | tr -d ' '); a=$(grep -c '^ACCEPT' "$d/all"); r=$(grep -c '^REJECT' "$d/all")
  t=$(( $(wc -l < "$d/w/pre.tasks") + $(wc -l < "$d/w/par.tasks") ))
  w=; [ $memo = all ] && w=' (memo everywhere)'; [ $memo = names ] && w=' (names of two digits)'
  case $x in
    tests/export*) if [ "$a" -eq "$t" ] && [ "$t" -gt 0 ]; then echo "PASS  $x$w: $a accepted"; p=$((p+1))
                    else echo "FAIL  $x$w: $a of $t accepted: $(grep -v '^ACCEPT' "$d/all" | head -1 | cut -c1-120)"; f=$((f+1)); fi ;;
    tests/decline*) if grep -q '^REJECT: .*not supported' "$d/all"; then echo "PASS  $x$w: $(grep '^REJECT: .*not supported' "$d/all" | head -1 | cut -c1-90)"; p=$((p+1))
                    else echo "FAIL  $x$w: not declined: $(grep '^REJECT' "$d/all" | head -1 | cut -c1-120)"; f=$((f+1)); fi ;;
    *)              if [ -s "$d/w/bad.out" ]; then echo "PASS  $x$w: $(head -1 "$d/w/bad.out" | cut -c1-90)"; p=$((p+1))
                    elif [ "$r" -gt 0 ] && [ $((a+r)) -eq "$t" ]; then echo "PASS  $x$w: $(grep '^REJECT' "$d/all" | head -1 | cut -c1-90)"; p=$((p+1))
                    else echo "FAIL  $x$w: $a accepted, $r rejected of $t"; f=$((f+1)); fi ;;
  esac
  done
done
# Both constituents of this file are legal individually.
$SED -n -f convert.sed tests/bad/mixed_flags.ndjson > "$d/mixed.sk"
./bin/arena-run tests/bad/mixed_flags.ndjson 1 > "$d/mixed.out"
if [ "$?" -eq 1 ] && grep -q '^invalid mixed_inductive_formats$' "$d/mixed.sk" &&
   grep -q '^rejected: REJECT: mixed flagged and unflagged' "$d/mixed.out"; then
  echo "PASS  mixed inductive formats rejected by both readers"; p=$((p+1))
else
  echo "FAIL  mixed inductive formats"; f=$((f+1))
fi
# A lost name after a Unicode error must not turn rejection into decline.
./bin/arena-run tests/bad/unicode_name.ndjson 1 > "$d/unicode"
if [ "$?" -eq 1 ] && grep -q '^rejected: REJECT: a string that is not Unicode text' "$d/unicode"; then
  echo "PASS  invalid Unicode name rejected by arena-run"; p=$((p+1))
else
  echo "FAIL  invalid Unicode name: $(cat "$d/unicode")"; f=$((f+1))
fi
# the look-up of a variable, the short way for one entry left (kernel.fast.sed,
# :one): a key that differs from the entry in the second digit only must go
# to the comparison of the whole numbers, which rejects it
u=$(mktemp -d)
{ echo 'b one'; $SED -n '/^:one$/,/^b xv1$/p' kernel.fast.sed; printf ':vv1\n:xv1\ns/.*/WHOLE/\n:lkr\n'; } > "$u/one.sed"
for k in 1234:P~=GOOD\; 1134:WHOLE 2234:WHOLE; do
  got=$(printf '\002\0071234|GOOD}\nP~ex|-%s ;\n' "${k%%:*}" | $SED -n -e N -f "$u/one.sed" -e p)
  if [ "$got" = "${k#*:}" ]; then echo "PASS  look-up, entry 1234, key ${k%%:*}: $got"; p=$((p+1))
  else echo "FAIL  look-up, entry 1234, key ${k%%:*}: $got"; f=$((f+1)); fi
done
rm -rf "$u"
# two terms that differ only in the names of values with one text are one
# term (kernel.sed, sy): the attempt vanishes and leaves the !K behind it;
# any other difference, or a credit that runs out, removes the !K and
# leaves what stood behind it, the comparison by reduction
# Each sJ/sQ block strips the optional mark, rewrites, then branches.
# Keep all three lines so the next lookup runs at :top.
u=$(mktemp -d)
{ printf ':top\n'; $SED -n -e '/^s\/^\\(sy|/{p;n;p;}' -e '/^s\/^sy|/{p;n;p;}' -e '/^s\/^=.*;s[JQ]|/{p;n;p;n;p;}' -e '/^s\/^ex|\\(-\[0-9\]\*\\) ;/{p;n;p;}' kernel.sed; } > "$u/sy.sed"
n='{v -1|a }{v -2|a }{v -3|f -1 =-1 }{v -4|f -2 =-1 }{v -5|b }{v -6|g -5 -5 }{v -7|g -5 -6 }'
for k in 'f -3 x|f -4 x%!K|R;' 'f -3 x|f -3 y%R;' 'f -1 -3 |f -2 -4 %!K|R;' 'f -1 |f -5 %R;' 'f -3 |g -3 %R;' 'f -6 |f -7 %R;' 'f -1 -1 -1 -1 -1 |f -2 -2 -2 -2 -2 %!K|R;'; do
  got=$(printf 'sy|%s|%s|;!K|R;%s\n' "$(printf '%s' "${k%%|*}")" "${k%%\%*}" "$n" | $SED -f "$u/sy.sed")
  if [ "$got" = "${k#*%}$n" ]; then echo "PASS  one text but for names: ${k%%\%*} -> ${k#*%}"; p=$((p+1))
  else echo "FAIL  one text but for names: ${k%%\%*}: $(printf '%s' "$got" | cut -c1-120)"; f=$((f+1)); fi
done
got=$(printf 'sy|ab|f -1 -3 -5 |f -2 -4 -5 |;!K|R;%s\n' "$n" | $SED -f "$u/sy.sed")
if [ "$got" = "R;$n" ]; then echo "PASS  one text but for names: three pairs of values on a credit of two end the attempt"; p=$((p+1))
else echo "FAIL  one text but for names, credit: $(printf '%s' "$got" | cut -c1-120)"; f=$((f+1)); fi
rm -rf "$u"
# the gc of named values (kernel.fast.sed, :ggc): a value mentioned by the
# line, by the stack, by a variable's type or by a value that stays is kept;
# the others go, and with them the memo's types that mention a value (the
# memo's other types stay); nothing else changes but the number at which
# the next gc falls ({g N}: the counter, the mentions this gc read, a
# hundred, cut to hundreds; a sum longer than the counter is written x,
# which no counter equals)
u=$(mktemp -d)
{ printf '1{\nN\nh\nd\n}\nb ggc\n'; $SED -n '/^:ggc$/,/^b nl$/p' kernel.fast.sed; printf ':top\n:nl\nG\n'; } > "$u/gc.sed"
for k in '{U }@1000~%{U }{g 1100}@1000~' '{U :u:v}{g 0800}{O 000000012}{Q}{M}@8997~%{U :u:v}{g 9100}{O 000000012}{Q}{M}@8997~' '{U }{g 90}{m [:5=@01 }@95~%{U }{g x}{m [:5=@01 }@95~' '{U }{g x}{M}@99000~%{U }{g 99100}{M}@99000~'; do
  want=$(printf '%sex|-0007 ;\nwh|[:5=-0003=@0001 ;\n\002\016{x @0001|-0002 }{v -0002|a }{v -0003|[:1=-0005 }{v -0005|c }\016{v -0007|d }{T [:8=@0001 |Nat }' "${k#*%}")
  got=$(printf 'wh|[:5=-0003=@0001 ;\n\002\016{x @0001|-0002 }{v -0002|a }{v -0003|[:1=-0005 }{v -0004|b }{v -0005|c }\016{v -0006|[:2=-0005 }{v -0007|d }{T [:9=@0001 |-0008 }{T [:8=@0001 |Nat }{v -0008|e }{v -0009|[:3=-0007=-0003 }\n%sex|-0007 ;\n' "${k%%\%*}" | $SED -n -f "$u/gc.sed" -e p)
  if [ "$got" = "$want" ]; then echo "PASS  gc of named values: 4 of 8 kept, 1 of 2 of the memo, the next at $(printf '%s' "${k#*%}" | $SED 's/.*{g \([0-9x]*\)}.*/\1/')"; p=$((p+1))
  else echo "FAIL  gc of named values: $(printf '%s' "$got" | tr '\n' ' ' | cut -c1-150)"; f=$((f+1)); fi
done
# (a line without its counter cannot come to the gc; if one did, the gc
# would leave everything as it was)
want=$(printf '{U }ex|-0007 ;\nwh|;\n\002{v -0002|a }{v -0007|d }')
got=$(printf 'wh|;\n\002{v -0002|a }{v -0007|d }\n{U }{g 0100}ex|-0007 ;\n' | $SED -n -f "$u/gc.sed" -e p)
if [ "$got" = "$want" ]; then echo "PASS  gc of named values: a line it cannot read is left alone"; p=$((p+1))
else echo "FAIL  gc of named values, a line it cannot read: $(printf '%s' "$got" | tr '\n' ' ' | cut -c1-150)"; f=$((f+1)); fi
rm -rf "$u"
# the output directory given by a relative path: build must leave the same
# files as with its whole path (an export of more than a thousand nodes: the
# shares of lbr.sed read their lists from inside the directory of the runs)
x=tests/export2/uint8_deceq_proof.ndjson; here=$(pwd)
rm -rf "$d/w" "$d/rel"
./sedno-export build "$x" "$d/w"
( cd "$d" && "$here/sedno-export" build "$here/$x" rel )
if [ -s "$d/rel/nodes.lbr" ] && diff -r "$d/w" "$d/rel" > /dev/null; then echo "PASS  $x: build in a relative directory, the same files"; p=$((p+1))
else echo "FAIL  $x: build in a relative directory: $(diff -rq "$d/w" "$d/rel" 2>&1 | head -2 | tr '\n' ' ' | cut -c1-150)"; f=$((f+1)); fi
# a sed that stands still (sedno-export, worker): a sed that takes the line
# of one declaration and gives no verdict, as one that waits for a line
# that will not come.  Every sed of check does so until one has been
# started again (stood.N is there): the line is given to a new one, which
# answers, and every declaration is accepted; when every sed does so the
# line gets TIMEOUT, the others their verdicts.  (The sed here is $SED with
# one rule in front of the kernel; STILL=2: two seconds without any work.
# Where neither /proc nor ps tells the time a process has used, no sed is
# taken to stand still, and there is nothing to test.)
x=tests/export/nat_le_refl.ndjson; u=$(mktemp -d); S=${SED:-/usr/bin/sed}
rm -rf "$d/w"
./sedno-export build "$x" "$d/w" && ./sedno-export pre "$d/w"
./sedno-export check "$d/w" 2 > /dev/null
t=$(wc -l < "$d/w/par.tasks" | tr -d ' ')
n=$($S -n '$s/.*~decl|[a-z]*|\([^|]*\)|.*/\1/p' "$d/w/par.tasks" | $S 's/\./\\./g')
cat > "$u/sed" <<'E'
#!/bin/sh
case "$1 $2 $3" in
  '-u -f '*/kernelf)
    if [ -n "$STAND_ALWAYS" ] || ! cat "${3%/kernelf}"/stood.* > /dev/null 2>&1; then
      exec "$STAND_SED" -u -e "/~decl|[a-z]*|$STAND_NAME|/d" -f "$3"; fi ;;
esac
exec "$STAND_SED" "$@"
E
chmod +x "$u/sed"
if [ -r "/proc/$$/stat" ] || [ -n "$(ps -o time= -p $$ 2>/dev/null)" ]; then
for k in once always; do
  a=; [ $k = always ] && a=1
  STAND_ALWAYS=$a STAND_NAME=$n STAND_SED=$S SED="$u/sed" STILL=2 LIMIT=60 ./sedno-export check "$d/w" 2 > /dev/null
  cat "$d"/w/out.* > "$d/all"
  v=$(wc -l < "$d/all" | tr -d ' '); a=$(grep -c '^ACCEPT' "$d/all"); o=$(grep -c '^TIMEOUT: the sed stood still' "$d/all"); s=$(cat "$d"/w/stood.* 2>/dev/null | wc -l | tr -d ' ')
  if [ $k = once ]; then want="$t $t 0 1"; else want="$t $((t-1)) 1 1"; fi
  if [ "$t" -gt 1 ] && [ "$v $a $o $s" = "$want" ]; then echo "PASS  $x: a sed that stands still ($k): $a of $v accepted, $s started again"; p=$((p+1))
  else echo "FAIL  $x: a sed that stands still ($k): $v verdicts, $a accepted, $o TIMEOUT, $s started again (of $t)"; f=$((f+1)); fi
done
fi
rm -rf "$u"
# under dash, /bin/sh on Debian and Ubuntu (where the Arena runs): its echo
# reads backslashes that bash leaves alone (\100 is @), so build and pre
# must leave the same files under dash as under bash (both named: where
# /bin/sh is dash, the shebang alone would compare dash with itself)
if command -v dash > /dev/null 2>&1 && command -v bash > /dev/null 2>&1; then
  x=tests/export2/uint8_deceq_proof.ndjson
  rm -rf "$d/w" "$d/dash"
  bash ./sedno-export build "$x" "$d/w" > /dev/null 2>&1 && bash ./sedno-export pre "$d/w" 2 > /dev/null 2>&1
  dash ./sedno-export build "$x" "$d/dash" > /dev/null 2>&1 && dash ./sedno-export pre "$d/dash" 2 > /dev/null 2>&1
  if [ -s "$d/dash/pre.out" ] && diff -r -x pre.done -x pre.rounds "$d/w" "$d/dash" > /dev/null &&
     [ "$(sort "$d/w/pre.done" | cksum)" = "$(sort "$d/dash/pre.done" | cksum)" ]; then
    echo "PASS  $x: build and pre under dash, the same files"; p=$((p+1))
  else echo "FAIL  $x: build and pre under dash: $(diff -rq -x pre.done -x pre.rounds "$d/w" "$d/dash" 2>&1 | head -2 | tr '\n' ' ' | cut -c1-150)"; f=$((f+1)); fi
fi
echo "$p passed, $f failed"
[ "$f" -eq 0 ]
