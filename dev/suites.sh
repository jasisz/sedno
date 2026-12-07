#!/bin/sh
# dev/suites.sh: both test suites on both seds, under the guard (dev tool)
cd "$(dirname "$0")/.." || exit 1
g="nice -n 19 $HOME/PycharmProjects/kompost/bin/guard"
export GUARD_GB=4 GUARD_SECS=1500
( SED=/opt/homebrew/bin/gsed $g ./test.sh > dev/test.gnu 2>&1; SED=/opt/homebrew/bin/gsed $g ./test-export.sh > dev/testx.gnu 2>&1 ) &
( SED=/usr/bin/sed $g ./test.sh > dev/test.bsd 2>&1; SED=/usr/bin/sed $g ./test-export.sh > dev/testx.bsd 2>&1 ) &
wait
for f in dev/test.gnu dev/testx.gnu dev/test.bsd dev/testx.bsd; do echo "$f: $(tail -1 $f)"; grep '^FAIL' $f | head -5 | cut -c1-200; done
