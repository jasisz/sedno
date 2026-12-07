#!/bin/bash
# bench2.sh SED: lines through pipes and a self-fed FIFO; literal-key search; rule-chain cost
export LC_ALL=C
SED=$1
tm() { perl -MTime::HiRes=time -e '$a=time; system("bash","-c",$ARGV[0]); printf "%.3f us\n", 1e6*(time-$a)/$ARGV[1]' "$1" "$2"; }
echo "== $SED"
printf '%-52s' "file -> sed -n (buffered), per short line"; tm "$SED -n '#' short" 200000
printf '%-52s' "cat | sed -u -n, per short line"; tm "cat short | $SED -u -n '#'" 200000
printf '%-52s' "cat | sed -u p | cat >/dev/null"; tm "cat short | $SED -u p | cat > /dev/null" 200000
rm -f ff; mkfifo ff
printf '%-52s' "self-fed FIFO, one line round trip (-u)"; tm "exec 3<>ff; echo 'wh|(A (A Nat.add @0000001 Nat.zero ;' >&3; $SED -u -n -e p -e 50000q <&3 >&3" 50000
printf '%-52s' "self-fed FIFO, w /dev/stdout"; tm "exec 3<>ff; echo 'wh|(A (A Nat.add @0000001 Nat.zero ;' >&3; $SED -u -n -e 'w /dev/stdout' -e 50000q <&3 >&3" 50000
# r of a small file: its text comes back on the FIFO as the next line
echo '{x @0000001|Nat }' > slot
printf '%-52s' "self-fed FIFO, r slot (read a file-register)"; tm "exec 3<>ff; echo go >&3; $SED -u -n -e 'r slot' -e 50000q <&3 >&3" 50000
rm -f ff
# 40 failing rules then one that matches, on a short line
s=''; for t in aa ab ac ad ae af ag ah ai aj ak al am an ao ap aq ar as at ba bb bc bd be bf bg bh bi bj bk bl bm bn bo bp bq br bs bt; do s="$s -e s/^$t|\\([^|;]*\\)|\\([^|;]*\\);/x/"; done
printf '%-52s' "40 failing anchored rules, short line"; tm "$SED -n $s short" 200000
printf '%-52s' "40 failing anchored rules, 1000 B line"; tm "$SED -n $s long1000" 200000
printf '%-52s' "40 failing anchored rules, 10000 B line"; tm "$SED -n $s long10000" 20000
printf '%-52s' "(file read alone, 1000 B line)"; tm "$SED -n '#' long1000" 200000
printf '%-52s' "(file read alone, 10000 B line)"; tm "$SED -n '#' long10000" 20000
for S in 1000 10000; do [ $S = 10000 ] && m=20000 || m=200000
printf '%-52s' "literal key found at the end, groups, $S B"; tm "$SED -n 's/^\\(eq|[^;]*;\\)\\(.*\\)\\(@0000004 +1 ;\\)\$/\\3/' long$S" $m
printf '%-52s' "literal key, address only, $S B"; tm "$SED -n '/@9999999 /p' long$S" $m
printf '%-52s' "t-loop: 10 x (s/^e/f/;s/^f/e/) on $S B"; tm "$SED -n 's/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/;s/^e/f/;s/^f/e/' long$S" $m
done
printf '%-52s' "t-loop: 20 x 1-byte rewrite on short"; tm "$SED -n 's/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/;s/^w/f/;s/^f/w/' short" 200000
