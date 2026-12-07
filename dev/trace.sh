#!/bin/sh
# dev/trace.sh KERNEL [MAXSTEPS] < task-line : the line at every pass through :top, to dev/trace
export LC_ALL=C
d=$(cd "$(dirname "$0")" && pwd)
awk -v f="$d/trace" '{print} /^:top$/{print "w " f}' "$1" > "$d/k.traced"
: > "$d/trace"
${SED:-/usr/bin/sed} -f "$d/k.traced" | cut -c1-300 &
p=$!
n=0
while kill -0 $p 2>/dev/null; do
  n=$((n+1)); [ $n -gt ${2:-100} ] && { pkill -f "$d/k.traced"; echo "stopped"; break; }
  perl -e 'select(undef,undef,undef,0.1)'
done
