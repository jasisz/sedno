#!/bin/sh
# bench.sh SED: time of each primitive per line, in microseconds (minus the empty script on the same file)
export LC_ALL=C
SED=$1
t() { # t FILE SCRIPT -> seconds
  perl -MTime::HiRes=time -e '$a=time; open(STDOUT,">/dev/null"); system(@ARGV); printf STDERR "%.6f\n", time-$a' $SED -n -e "$2" "$1" 2>&1 | tail -1; }
row() { # row LABEL FILE LINES SCRIPT [BASESCRIPT]
  b=$(t "$2" "${5:-#}"); x=$(t "$2" "$4"); x2=$(t "$2" "$4")
  perl -e 'printf "%-44s %9.3f us\n", $ARGV[0], 1e6*((($ARGV[2]<$ARGV[3])?$ARGV[2]:$ARGV[3])-$ARGV[1])/$ARGV[4]' "$1" "$b" "$x" "$x2" "$3"; }
M=200000
echo "== $SED"
b=$(t short '#'); perl -e 'printf "%-44s %9.3f us\n","read a short line, empty script",1e6*$ARGV[0]/200000' $b
for S in 100 1000 10000; do
  P='1{s/\x01/\n/g;h;d;}'
  [ $S = 10000 ] && m=20000 || m=$M
  echo "-- size $S"
  row "x;x (hold $S)"                     hold$S $M "1{h;d;};x;x" "1{h;d;}"
  row "G (append hold $S to short)"       hold$S $M "1{h;d;};G" "1{h;d;}"
  row "g (copy hold $S)"                  hold$S $M "1{h;d;};g" "1{h;d;}"
  row "h (copy pattern $S to hold)"       long$S $m "h"
  row "H;x;s/\\n[^\\n]*\$//;x push+pop at end"  hold$S $M "1{h;d;};H;x;s/\\n[^\\n]*\$//;x" "1{h;d;}"
  row "/^zz/ address, no match (pattern $S)"  long$S $m "/^zz/p"
  row "s/^zz|a;// fails at byte 1"        long$S $m "s/^zz|a;//"
  row "s/^eq|\\([^|;]*\\)|x// fails at 30 B" long$S $m "s/^eq|\\([^|;]*\\)|x//"
  row "s/^eq|[^;]*;xx// fails at 1st frame end" long$S $m "s/^eq|[^;]*;xx//"
  row "s/^eq|[^;]*;// pops the first frame"  long$S $m "s/^eq|[^;]*;//"
  row "s/^\\(eq|[^;]*;\\)\\(.*\\)\$/\\2\\1/ rotate"  long$S $m "s/^\\(eq|[^;]*;\\)\\(.*\\)\$/\\2\\1/"
  row "s/^eq|/wh|/ rewrite the tag"       long$S $m "s/^eq|/wh|/"
  row "s/;\$/;q;/ append at end"          long$S $m "s/;\$/;q;/"
  row "s/\$/q;/ append at end, empty regex" long$S $m "s/\$/q;/"
  row "backref search over the line, no match" long$S $m "/^eq|(A (A Nat.add \\(@[0-9]*\\) .*Nat.add \\1 /p"
done
