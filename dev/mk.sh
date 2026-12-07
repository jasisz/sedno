#!/bin/sh
# dev/mk.sh NAME...: dev/t/NAME.src -> NAME.sed.  A source is the sed script
# with \xNN written for each control character (01..1f), so that it can be
# read and edited as text; this puts the bytes back.  Development tool:
# printf writes the rules, sed applies them.
export LC_ALL=C
cd "$(dirname "$0")/.." || exit 1
r=$(i=1; while [ $i -lt 32 ]; do
  [ $i -eq 10 ] || printf 's/\\\\\\\\x%02x/\\%03o/g\n' $i $i
  i=$((i+1)); done)
r=$(printf "$r")
for n; do
  ${SED:-/usr/bin/sed} "$r" "dev/t/$n.src" > "$n.sed"
done
