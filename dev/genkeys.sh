#!/bin/sh
# dev/genkeys.sh: the rules of raw.sed that put the keys of a record's
# objects in order (label ko; written once, between the lines #@KEYS and
# #@keys of raw.sed).  Development tool.
# The walk tags every { } and , of an object with its depth (1..7), strings
# and arrays are passed over; then each known key is its place in the order
# (two digits), neighbours out of order change places, and all is put back.
export LC_ALL=C
keys='all app arg axiom binderInfo body bvar cidx const ctor ctors def exporter fn forallE format githash hasEta hasLargeElim hasProjections hints i idx ie il imax in induct inductive isImpredicative isK isRec isReflexive isUnsafe k kind lam lean letE levelParams max meta name natVal nfields nondep num numFields numIndices numMinors numMotives numNested numParams opaque param pre proj quot recs regular rhs rules safety sort str strVal struct succ thm type typeName types us value version'
b() { printf "\\$1"; }
A=$(b 001); B=$(b 002)
set -- 004 005 006 007 010 013 014; O=; for x; do O="$O$(b $x)"; done
set -- 021 022 023 024 025 026 027; C=; for x; do C="$C$(b $x)"; done
set -- 031 032 033 034 035 036 037; E=; for x; do E="$E$(b $x)"; done
nth() { printf '%s' "$1" | cut -c$2; }
echo ':ko'
printf '%s\n' "s/^/$A/"
printf '%s\n' "s/\$/$B/"
echo ':kw'
printf '%s\n' "s/$A\\([^]\"{}[,$B]\\{1,\\}\\)/\\1$A/"
echo 't kw'
printf '%s\n' "s/$A\\(\"[^\"\\\\]*\\(\\\\.[^\"\\\\]*\\)*\"\\)/\\1$A/"
echo 't kw'
printf '%s\n' "s/$A\\[\\(.*\\)\$/[$A\\1a/"
echo 't kw'
printf '%s\n' "s/$A\\]\\(.*\\)a\$/]$A\\1/"
echo 't kw'
printf '%s\n' "s/$A,\\(.*a\\)\$/,$A\\1/"
echo 't kw'
d=1
while [ $d -le 7 ]; do
  o=$(nth "$O" $d); c=$(nth "$C" $d); e=$(nth "$E" $d)
  printf '%s\n' "/${B}a*\\(oa*\\)\\{$((d-1))\\}\$/s/$A{\\(.*\\)\$/$o$A\\1o/"
  echo 't kw'
  printf '%s\n' "/${B}a*\\(oa*\\)\\{$((d-1))\\}o\$/{"
  printf '%s\n' "s/$A}\\(.*\\)o\$/$e$A\\1/"
  echo 't kw'
  printf '%s\n' "s/$A,/$c$A/"
  echo 't kw'
  echo '}'
  d=$((d+1))
done
printf '%s\n' "s/$A$B\$//"
# the keys as their places
n=10
for k in $keys; do printf '%s\n' "s/\\([$O$C]\\)\"$k\":/\\1$n/g"; n=$((n+1)); done
echo ':ks'
d=1
while [ $d -le 7 ]; do
  o=$(nth "$O" $d); c=$(nth "$C" $d); e=$(nth "$E" $d)
  t=1
  while [ $t -le 8 ]; do
    printf '%s\n' "s/\\([$o$c]\\)\\([$((t+1))-9][0-9][^$c$e]*\\)$c\\($t[0-9][^$c$e]*\\)/\\1\\3$c\\2/"
    echo 't ks'
    t=$((t+1))
  done
  u=0
  while [ $u -le 8 ]; do
    printf '%s\n' "s/\\([$o$c]\\)\\(\\([0-9]\\)[$((u+1))-9][^$c$e]*\\)$c\\(\\3$u[^$c$e]*\\)/\\1\\4$c\\2/"
    echo 't ks'
    u=$((u+1))
  done
  d=$((d+1))
done
n=10
for k in $keys; do printf '%s\n' "s/\\([$O$C]\\)$n/\\1\"$k\":/g"; n=$((n+1)); done
printf '%s\n' "y/$O$C$E/{{{{{{{,,,,,,,}}}}}}}/"
