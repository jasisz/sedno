#!/bin/sh
# dev/genxf.sh: the routine of fast.parts that opens a node where its token
# stands (label xi), with one rule for each count 00..99 of values a child
# keeps (written once, the same for every export; \xNN as in dev/t/*.src).
# Development tool.
L='\\(\\\\[^= ]*\\)\\{0,1\\}'
two() { printf '%02d' "$1"; }
cat <<'E1'
:xi
#@NODES@
/\x13[0-9]/{
s/.*/REJECT: unknown node/
b end
}
# (a page found jumps here)
:yd
E1
for g in '0-4' '5-9'; do
  echo "/\\x14[$g]/{"
  for u in 0 1 2 3 4 5 6 7 8 9; do
    case $g in 0-4) [ $u -lt 5 ] || continue ;; *) [ $u -ge 5 ] || continue ;; esac
    echo "/\\x14$u/{"
    printf '%s\n' "s/\\x13[^\\x14]*\\n$u=/\\x13/"
    echo "s/\\x15[^\\x14]*\\x14$u/\\x16/"
    echo 'b ye'
    echo '}'
  done
  echo '}'
done
cat <<'E2'
s/.*/REJECT: unknown node/
b end
:ye
/\x13pl|/b yp
/\x13=B[0-9][0-9]\x16/{
E2
t=0
while [ $t -lt 10 ]; do
  echo "/\\x13=B$t/{"
  u=0
  while [ $u -lt 10 ]; do
    k=$((t*10+u))
    if [ $k -eq 1 ]; then echo "/\\x13=B01/s/[[\$]:\\x13=B01\\x16$L=\\([^= ]*\\)[^ ]*/\\2/"
    elif [ $k -gt 1 ]; then echo "/\\x13=B$(two $k)/s/[[\$]:\\x13=B$(two $k)\\x16$L\\(=[^= ]*\\)\\{$((k-1))\\}=\\([^= ]*\\)[^ ]*/\\3/"; fi
    u=$((u+1))
  done
  echo '}'
  t=$((t+1))
done
cat <<'E3'
/\x13/{
s/.*/REJECT: a bound variable without a binder/
b end
}
b yk
}
/\x12[0-9]/{
E3
t=0
while [ $t -lt 10 ]; do
  echo "/\\x12$t/{"
  u=0
  while [ $u -lt 10 ]; do
    k=$((t*10+u))
    if [ $k -eq 0 ]; then echo "/\\x1200/s/\\x1200\\([^\\x16]*\\x16\\)$L/\\2\\1\\2/"
    elif [ $k -eq 1 ]; then echo "/\\x1201/s/\\x1201\\([^\\x16]*\\x16\\)$L/\\2=#\\1\\2/"
    else echo "/\\x12$(two $k)/s/\\x12$(two $k)\\([^\\x16]*\\x16\\)$L\\(\\(=[^= ]*\\)\\{$((k-1))\\}\\)/\\2=#\\x06\\3\\1\\2\\3/"; fi
    u=$((u+1))
  done
  echo '}'
  t=$((t+1))
done
cat <<'E4'
}
/\x11[0-9]/{
:yr
E4
t=0
while [ $t -lt 10 ]; do
  echo "/\\x11$t/{"
  u=0
  while [ $u -lt 10 ]; do
    k=$((t*10+u))
    echo "/\\x11$(two $k)/{"
    if [ $k -eq 0 ]; then echo "s/\\x1100\\([^\\x16]*\\x16\\)$L/\\2\\1\\2/"
    else echo "s/\\x11$(two $k)\\([^\\x16]*\\x16\\)\\($L\\(=[^= ]*\\)\\{$k\\}\\)/\\2\\1\\2/"; fi
    echo 't yr'
    echo 'b yf'
    echo '}'
    u=$((u+1))
  done
  echo '}'
  t=$((t+1))
done
cat <<'E5'
}
# the other values a child keeps, each by its place among the node's
/\x18/{
:yx
E5
t=0
while [ $t -lt 10 ]; do
  echo "/\\x18$t/{"
  u=0
  while [ $u -lt 10 ]; do
    k=$((t*10+u))
    if [ $k -gt 0 ]; then
    echo "/\\x18$(two $k)/{"
    if [ $k -eq 1 ]; then echo "s/\\x1801\\([^\\x16]*\\x16\\)$L\\(=[^= ]*\\)/\\3\\1\\2\\3/"
    else echo "s/\\x18$(two $k)\\([^\\x16]*\\x16\\)$L\\(\\(=[^= ]*\\)\\{$((k-1))\\}\\)\\(=[^= ]*\\)/\\5\\1\\2\\3\\5/"; fi
    echo 't yx'
    echo 'b yf'
    echo '}'
    fi
    u=$((u+1))
  done
  echo '}'
  t=$((t+1))
done
cat <<'E5'
# a child that is a bound variable (\x19 before its place, gennodes.sed) has
# its one value now: the value itself stands there and no closure of it,
# unless it is a variable still bound (#), which keeps the closure
/\x19/{
s/\[:[0-9]*\x06\{0,1\}\x19=\([^#= ][^= ]*\)/\1/g
:yy
s/\x19\(=#[^\x16]*\x16\)\(\\[^= ]*\)\{0,1\}/\2\1\2/
t yy
}
}
# the body of a binder: the bound variables among its values move up
/\x13[^\x16]*\x06/{
/\x06[^ ]*=#/{
:y4
s/\(\x06[^ ]*=\)#/\1%i/
t y4
:y5
s/\(\x06[^ ]*=\)%/\1#/
t y5
}
s/\x06//
}
:yf
/[\x11\x12\x18]/{
/[\x11\x12\x18][0-9]/s/.*/REJECT: a bound variable without a binder/
s/.*[\x11\x12\x18]{.*/REJECT: more than 99 values in a closure are not supported/
b end
}
s/[[$]:\x13=//
s/ ;\x16[^ ]* / /
:yk
t yl
:yl
/~wh|/b Kp7768
/~wD|/b Kp7744
/~ex|/{
s/~ex|/~=/
b topr
}
/~ty|/b Kp7479
/~ti|/b Kp7469
b top
# a leaf: without universe parameters it stands for itself; with them it
# goes through pu or ui, under the frame that asked
:yp
t yq
:yq
s/[[$]:\x13pl|\([^;']*\);\x16[^ ]* /\1/
t yk
s/~ex|[[$]:\x13pl|\([^;]*\);\x16\\\([^\\= ]*\)\\\([^= ]*\) ;/~ui|\2|\3|\1;/
t Kp7569
s/~ex|[[$]:\x13pl|\([^;]*\);\x16 ;/~pu|\1;/
t Kp7075
s/~\(w[hD]\)|\([(A ]*\)[[$]:\x13pl|\([^;]*\);\x16\\\([^\\= ]*\)\\\([^= ]*\) \([^;]*\);/~ui|\4|\5|\3;wx|\1|\2|\6;/
t Kp7569
s/~\(w[hD]\)|\([(A ]*\)[[$]:\x13pl|\([^;]*\);\x16 \([^;]*\);/~pu|\3;wx|\1|\2|\4;/
t Kp7075
s/~t\([iy]\)|[[$]:\x13pl|\([^;]*\);\x16\\\([^\\= ]*\)\\\([^= ]*\) ;/~ui|\3|\4|\2;tx|\1;/
t Kp7569
s/~t\([iy]\)|[[$]:\x13pl|\([^;]*\);\x16 ;/~pu|\2;tx|\1;/
t Kp7075
s/.*/REJECT: a leaf that cannot be opened/
b end
