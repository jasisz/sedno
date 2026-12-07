#!/bin/sh
# dev/run.sh STEPS FILE DIR [JOBS]: sedno-export steps under the guard, timed
cd "$(dirname "$0")/.." || exit 1
g="nice -n 19 $HOME/PycharmProjects/kompost/bin/guard"
export GUARD_GB=${GUARD_GB:-5} GUARD_SECS=${GUARD_SECS:-1800}
for s in $1; do
  a=$(date +%s)
  case $s in
    build) $g ./sedno-export build "$2" "$3" 2>&1 | tail -1 ;;
    pre)   $g ./sedno-export pre "$3" "${4:-6}" 2>&1 | tail -1; echo "pre: $(grep -c '^ACCEPT' "$3/pre.out") of $(wc -l < "$3/pre.tasks") accepted" ;;
    check) $g ./sedno-export check "$3" "${4:-6}" 2>&1 | tail -1; echo "check: $(cat "$3"/out.[0-9]* | grep -c '^ACCEPT') accepted, $(cat "$3"/out.[0-9]* | grep -c '^REJECT') rejected, $(cat "$3"/out.[0-9]* | grep -c '^TIMEOUT') timed out, of $(wc -l < "$3/par.tasks")" ;;
  esac
  echo "$s: $(( $(date +%s) - a )) s"
done
