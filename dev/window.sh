#!/bin/sh
# dev/window.sh [KERNEL.FAST.SED] > FILE: the fast kernel with the test of the
# window (frames enough, or the mark that the stack in the hold space is
# empty) written behind the label of every list of rules.  A line that comes
# to a list with fewer frames than :top would leave answers
# 'REJECT: window'; with FLAG=1 a line that comes with the flag of 't' up
# answers 'REJECT: flag'.  For the tests: a rule that goes straight on to its list
# must not take frames away without that test.  Development tool only.
export LC_ALL=C
SED=${SED:-/usr/bin/sed}
here=$(cd "$(dirname "$0")/.." && pwd)
k=${1:-$here/kernel.fast.sed}
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
$SED -n '/^#@@ low$/,/^#@@ /{/^#@@ /d;s/b split$/b wfail/;p;}' "$here/fast.parts" > "$t/low"
# (and the flag of 't' must be down there: a rule's 't' would jump for it)
[ -n "$FLAG" ] && echo 't ffail' >> "$t/low"
$SED -e "/^:K[pr][0-9a-f]*\$/r $t/low" -e "/^:O[pr]\$/r $t/low" "$k"
printf 'b\n:wfail\ns/.*/~REJECT: window/\nb end\n:ffail\ns/.*/~REJECT: flag/\nb end\n'
