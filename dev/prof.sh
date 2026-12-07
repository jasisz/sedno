#!/bin/sh
# dev/prof.sh KERNELF TASKFILE [EVERY]: where the time of one declaration goes.
# Records the work line and the hold space at every pass through :top, then
# replays every EVERYth step of each frame class alone (a kernel that stops at
# the second :top) and prints per class: steps, microseconds a step, seconds.
# Development tool only (GNU sed, awk, perl for the clock); no check uses it.
export LC_ALL=C
S=${SED:-/opt/homebrew/bin/gsed}
k=$1; task=$2; ev=${3:-5}
w=${TMPDIR:-/tmp}/sedno-prof.$$; mkdir -p "$w/c"
awk -v f="$w/pt" -v g="$w/ht" '{print} /^:top$/{print "w " f; print "x"; print "w " g; print "x"}' "$k" > "$w/kt"
$S -f "$w/kt" "$task" | cut -c1-60
paste -d '\n' "$w/ht" "$w/pt" | awk -v p="$w/c" -v ev="$ev" -v cf="$w/counts" '
  NR%2==1{h=$0; next}
  {i=index($0,"~"); k=substr($0,i+1,2); gsub(/[^a-zA-Z0-9=]/,"_",k); c[k]++
   if(c[k]%ev==0){print h > (p "/" k); print > (p "/" k)}}
  END{for(k in c) print k, c[k] > cf}'
awk 'NR==1{print "1~2{"; print "h"; print "d"; print "}"; print "b top"}
     /^:top0$/{print; print "/\036/{"; print "s/.*//"; print "b"; print "}"; print "s/$/\036/"; next} {print}' "$k" > "$w/kp"
t() { perl -MTime::HiRes=time -e '$a=time; open(STDOUT,">/dev/null"); system(@ARGV); printf STDERR "%.4f\n", time-$a' "$@" 2>&1; }
f=$(ls "$w/c" | head -1); head -2 "$w/c/$f" > "$w/one"
l=$(t $S -f "$w/kp" "$w/one"); l2=$(t $S -f "$w/kp" "$w/one")
for f in $(ls "$w/c"); do
  n=$(( $(wc -l < "$w/c/$f") / 2 )); [ "$n" -ge 20 ] || continue
  # small classes are replayed many times over, to rise above the load time
  r=$(( 3000 / n + 1 )); : > "$w/rep"; i=0
  while [ $i -lt $r ]; do cat "$w/c/$f" >> "$w/rep"; i=$((i+1)); done
  n=$(( n * r ))
  tt=$(t $S -f "$w/kp" "$w/rep")
  tot=$(awk -v k="$f" '$1==k{print $2}' "$w/counts")
  echo "$f $n $tt $tot $l $l2" | awk '{b=($5<$6)?$5:$6; us=($3-b)/$2*1e6; if(us<0)us=0; printf "%-4s %6d steps  %7.0f us/step  %6.2f s\n", $1, $4, us, us*$4/1e6}'
done | sort -k6 -rn
[ -n "$KEEP" ] && echo "kept: $w" || rm -rf "$w"
