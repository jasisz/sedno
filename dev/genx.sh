#!/bin/sh
# dev/genx.sh: the rules of kernel.sed that deal a closure's values to the
# children of a node, one rule for each count 00..99 (written once, the same
# for every export; \xNN as in dev/t/*.src).  Development tool.
L='\\(\\\\[^=]*\\)\\{0,1\\}'
two() { printf '%02d' "$1"; }
echo '# a leaf: below'
echo '/^pl|/b xp'
echo '# a bound variable is its value, counted from the innermost'
echo '/^=B[0-9][0-9]\x16/{'
t=0
while [ $t -lt 10 ]; do
  echo "/^=B$t/{"
  u=0
  while [ $u -lt 10 ]; do
    k=$((t*10+u))
    if [ $k -eq 1 ]; then echo "/^=B01/s/^=B01\\x16$L\\(=[^=]*\\).*/\\2 ;/"
    elif [ $k -gt 1 ]; then echo "/^=B$(two $k)/s/^=B$(two $k)\\x16$L\\(=[^=]*\\)\\{$((k-1))\\}\\(=[^=]*\\).*/\\3 ;/"; fi
    u=$((u+1))
  done
  echo '}'
  t=$((t+1))
done
echo 's/^=B[0-9][0-9]\x16.*/REJECT: a bound variable without a binder/'
echo 'b xe'
echo '}'
echo '# the body of a binder: one more value, #, and the first values of the'
echo '# parent, as many as it uses less one; the bound variables among them move up'
echo '/\x12[0-9]/{'
t=0
while [ $t -lt 10 ]; do
  echo "/\\x12$t/{"
  u=0
  while [ $u -lt 10 ]; do
    k=$((t*10+u))
    if [ $k -eq 0 ]; then echo "/\\x1200/s/^\\([^\\x12]*\\)\\x1200\\(.*\\x16\\)$L/\\1\\3\\2\\3/"
    elif [ $k -eq 1 ]; then echo "/\\x1201/s/^\\([^\\x12]*\\)\\x1201\\(.*\\x16\\)$L/\\1\\3=#\\2\\3/"
    else echo "/\\x12$(two $k)/s/^\\([^\\x12]*\\)\\x12$(two $k)\\(.*\\x16\\)$L\\(\\(=[^=]*\\)\\{$((k-1))\\}\\)/\\1\\3=#\\x06\\4\\2\\3\\4/"; fi
    u=$((u+1))
  done
  echo '}'
  t=$((t+1))
done
cat <<'E2'
/\x12[0-9]/s/.*/REJECT: a bound variable without a binder/
/\x06/{
/\x06[^ ]*=#/{
:x4
s/\(\x06[^ ]*=\)#/\1%i/
t x4
:x5
s/\(\x06[^ ]*=\)%/\1#/
t x5
}
s/\x06//
}
}
# a child keeps the first values, as many as it uses
/\x11[0-9]/{
t xr
:xr
E2
t=0
while [ $t -lt 10 ]; do
  echo "/^[^\\x11]*\\x11$t/{"
  u=0
  while [ $u -lt 10 ]; do
    k=$((t*10+u))
    echo "/^[^\\x11]*\\x11$(two $k)/{"
    if [ $k -eq 0 ]; then echo "s/^\\([^\\x11]*\\)\\x1100\\(.*\\x16\\)$L/\\1\\3\\2\\3/"
    else echo "s/^\\([^\\x11]*\\)\\x11$(two $k)\\(.*\\x16\\)$L\\(\\(=[^=]*\\)\\{$k\\}\\)/\\1\\3\\4\\2\\3\\4/"; fi
    echo 't xr'
    echo 'b xf'
    echo '}'
    u=$((u+1))
  done
  echo '}'
  t=$((t+1))
done
echo ':xf'
echo '/\x11[0-9]/s/.*/REJECT: a bound variable without a binder/'
echo '}'
