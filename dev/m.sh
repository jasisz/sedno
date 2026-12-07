#!/bin/sh
# dev/m.sh DIR: time of the two reference declarations on DIR/kernelf (GNU and
# BSD sed), and the passes through :top of each (dev tool).
export LC_ALL=C
cd "$(dirname "$0")/.." || exit 1
d=$1
g="nice -n 19 $HOME/PycharmProjects/kompost/bin/guard"
export GUARD_GB=4 GUARD_SECS=120
t() { perl -MTime::HiRes=time -e '$a=time; open(STDOUT,">/dev/null"); $r=system(@ARGV); printf STDERR "%.2f%s\n", time-$a, $r?" KILLED":""' "$@" 2>&1; }
for n in Lean.ParserDescr.ctorElim:4480 Pow.noConfusion:716; do
  name=${n%:*}; ops=${n#*:}
  grep "~decl|[a-z]*|$name|" "$d/par.tasks" > "$d/m.task"
  v=$(/opt/homebrew/bin/gsed -f "$d/kernelf" "$d/m.task" | cut -c1-6)
  awk '{print} /^:top$/{print "s/^/P/w /dev/stderr"; print "s/^P//"}' "$d/kernelf" > "$d/m.kt"
  p=$(/opt/homebrew/bin/gsed -f "$d/m.kt" "$d/m.task" 2>&1 >/dev/null | wc -l | tr -d ' ')
  a=$(t $g /opt/homebrew/bin/gsed -f "$d/kernelf" "$d/m.task"); a2=$(t $g /opt/homebrew/bin/gsed -f "$d/kernelf" "$d/m.task")
  b=$(t $g /usr/bin/sed -f "$d/kernelf" "$d/m.task")
  echo "$name $v ops $ops passes $p GNU $a $a2 BSD $b" | awk '{m=($8<$9)?$8:$9; printf "%s %s: %d passes (%.1f/op), GNU %.2f s (%.0f us/op), BSD %s s (%.0f us/op)\n",$1,$2,$6,$6/$4,m,m/$4*1e6,$11,$11/$4*1e6}'
done
