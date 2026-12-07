#!/bin/bash
export LC_ALL=C
SED=$1; echo "== $SED"
nl='\
'
for S in 1000 10000 100000; do
K=$(cat key$S); M=100000
pre="1{;y/\x01/\n/;h;d;}"
[ "$SED" = /usr/bin/sed ] && pre="1{;y/$(printf '\001')/\n/;h;d;}"
t() { perl -MTime::HiRes=time -e '$a=time; open(STDOUT,">/dev/null"); system(@ARGV); printf STDERR "%.6f\n", time-$a' $SED -n -e "$pre" -e "$1" tab$S 2>&1 | tail -1; }
b=$(t '#')
row() { x=$(t "$2"); y=$(t "$2"); perl -e 'printf "%-58s %9.2f us\n",$ARGV[0],1e6*((($ARGV[2]<$ARGV[3])?$ARGV[2]:$ARGV[3])-$ARGV[1])/$ARGV[4]' "$1 ($S)" $b $x $y $M; }
row "G only" "G"
row "G; s/\\n.*// cut the tail" "G;s/\\n.*//"
row "G; s/;.*/;/ cut after first frame" "G;s/;.*/;/"
row "G; s/^\\([^;]*;\\).*/\\1/" "G;s/^\\([^;]*;\\).*/\\1/"
row "G;h;s/\\n.*//;x;s/^[^\\n]*\\n//;x  full push" "G;h;s/\\n.*//;x;s/^[^\\n]*\\n//;x"
row "g; s/\\n.*//; x; s/^[^\\n]*\\n//; x;  pop front" "x;G;x;g;s/\\n.*//;x;s/^[^\\n]*\\n//;x"
row "static key: G;s/.*\\nKEY|\\([^\\n]*\\)\\n.*/\\1/" "G;s/.*\\n$K|\\([^\\n]*\\)\\n.*/\\1/"
row "static key: G;s/^.*\\nKEY|//;s/\\n.*//" "G;s/^.*\\n$K|//;s/\\n.*//"
row "static key, address only: G;/\\nKEY|/s/^/x/" "G;/\\n$K|/s/^/x/"
row "backref: G;s/^ti|\\(@[0-9]*\\) ;.*\\n\\1|\\([^\\n]*\\)\\n.*/\\2/" "G;s/^ti|\\(@[0-9]*\\) ;.*\\n\\1|\\([^\\n]*\\)\\n.*/\\2/"
row "backref, cut first: G;s/^ti|\\(@[0-9]*\\) ;.*\\n\\1|//;s/\\n.*//" "G;s/^ti|\\(@[0-9]*\\) ;.*\\n\\1|//;s/\\n.*//"
done
