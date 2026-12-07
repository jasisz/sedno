#!/bin/sh
# dev/trace.sh KERNEL < task-line : the line at every pass through :top, to dev/trace
export LC_ALL=C
d=$(cd "$(dirname "$0")" && pwd)
awk -v f="$d/trace" '{print} /^:top$/{print "w " f}' "$1" > "$d/k.traced"
: > "$d/trace"
${SED:-/usr/bin/sed} -f "$d/k.traced"
