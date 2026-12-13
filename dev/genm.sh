#!/bin/sh
# The memo of types in the fast layout (dev/genm.sh splice puts its parts
# into fast.parts):
#   genm.sh ask    the request  ty|TOKEN ;  for one node token (closed or a
#                  closure).
#                  When the memo is on ({M} before the counter) it looks for
#                  {T TOKEN |TYPE} in the hold space: by the last two digits
#                  of the node's number, first whether any entry may fit
#                  (an address on the hold space, nothing is copied), then
#                  the entries that may fit are marked, all else is cut
#                  away and the whole token is compared on that short text.
#                  Found: =TYPE; if not, the node is opened as before, with
#                  tM|TOKEN ; behind the request.
#                  The memo turns itself on: while it is off the last eight
#                  such requests wait as {m |R1|..|R8|} before the counter
#                  ({m |} at first), and a request that is one of them
#                  writes {M} there (a request for the type of a constant by
#                  its name counts the same way: fast.parts, the item of
#                  ty|NAME ; since the export writes a constant alone by its
#                  name, not as a token).  (Twice in a row was the rule
#                  before: a declaration whose repeats come only from other
#                  requests in between, Std.IterM.step_flatMapAfterM once
#                  proof irrelevance asked less, turned it on after 1.8
#                  million steps instead of 20 thousand.  A window of 2, 8
#                  and 32 gave the same times.)
#   genm.sh rout   the look-up's end (:tMv)
# The entry is written when the result meets tM (fast.parts).  It stands at
# the end of the hold space: what it mentions was there before it, so a gc
# that cuts a name it mentions cuts the entry too; names are never given
# twice, and what a name stands for does not change.
G=$(printf '\007'); S=$(printf '\023'); E=$(printf '\005'); B=$(printf '\002')
case $1 in
ask)
  # (the item must begin with /~: dispfastb.sed leaves such an item as it is)
  printf '%s\n' '/~ty|[[$]:[0-9][0-9][0-9]*[^ ]* ;/{' \
    '/{M}@/!{' \
    '/{m [^}]*|\([^|}]*\)|[^}]*}@[0-9]*~ty|\1;/s/{m [^}]*}@/{M}@/' \
    '/{M}@/!{' 's/{m |\([^}]*\)}@\([0-9]*~ty|\([^;]*\);\)/{m |\3|\1}@\2/' \
    's/{m \(\(|[^|}]*\)\{8\}\)|[^}]*}@/{m \1|}@/' '}' \
    '}' \
    '/{M}@/{'
  for a in 0 1 2 3 4 5 6 7 8 9; do
    printf '%s\n' "/~ty|[[\$]:[0-9]*$a[^0-9]/{"
    for b in 0 1 2 3 4 5 6 7 8 9; do
      printf '%s\n' "/~ty|[[\$]:[0-9]*$b$a[^0-9]/{" 'x' "/{T [[\$]:[0-9]*$b$a[^0-9]/!{" 'x' 'b tMn' '}' 'x' \
        'H' 's/^[^~]*~ty|//' 's/;.*//' 'G' "s/{T [[\$]:[0-9]*$b$a[^0-9]/$G&/g" 'b tMv' '}'
    done
    printf '%s\n' '}'
  done
  printf '%s\n' '}' '}'
  ;;
rout)
  # the pattern space is  TOKEN \n HOLD \n LINE  with the entries that may
  # fit marked; the hold space is  HOLD \n LINE
  printf '%s\n' ':tMv' "s/\\n[^$G]*/\\n/" "s/}[^$G]*/}/g" 't tMa' ':tMa' \
    "s/^\\(.*\\)\\n.*$G{T \\1|\\([^}]*\\)}.*/\\2/" 't tMh' \
    'g' 's/.*\n//' 'x' 's/\n{U .*//' 'x' ':tMn' \
    's/@\([0-9]*\)~ty|\([^;]*\);/@\1~ty|\2;tM|\1|\2;/' "s/~ty|[[\$]:/&$S/" 'b xi' \
    ':tMh' 'x' "s/\\(\\n[^~$B]*~\\)ty|[^;]*;/\\1$E/" 'G' "s/$E\\(.*\\)\\n\\(.*\\)\$/=\\2;\\1/" \
    'h' 's/.*\n//' 'x' 's/\n{U .*//' 'x' 'b top'
  ;;
splice)
  # fast.parts with the two parts written anew: the ask item stands between
  # its key line and the rule for ti and ty without a memo, the routine from :tMv to its b top
  # (glue: the places are found by line number)
  f=$(dirname "$0")/../fast.parts
  a=$(grep -n -F '/~ty|[[$]:[0-9][0-9][0-9]*[^ ]* ;/{' "$f" | head -1 | cut -d: -f1)
  b=$(grep -n -F '/~t[iy]|[[$]:[0-9]/{' "$f" | head -1 | cut -d: -f1)
  r=$(grep -n '^:tMv$' "$f" | cut -d: -f1)
  e=$(tail -n +"$r" "$f" | grep -n '^b top$' | head -1 | cut -d: -f1)
  { head -n $((a-1)) "$f"; sh "$0" ask; sed -n "$b,$((r-1))p" "$f"; sh "$0" rout; tail -n +$((r+e)) "$f"; } > "$f.new" && mv "$f.new" "$f"
  ;;
esac
# genm.sh keep   the item of fast.parts that writes the entry.  tM carries
#                the counter of names as it was at the request: a result
#                that named nothing is as quick to make again, and is not kept
if [ "$1" = keep ]; then
  E=$(printf '\005'); F=$(printf '\006'); B=$(printf '\002')
  printf '%s\n' '#@ s\/\^\\(=\[\^;\]\*;\\)tM|' '/~=[^;]*;tM|/{' \
    '/@\([0-9]*\)~=[^;]*;tM|\1|/{' 's/\(~=[^;]*;\)tM|[^;]*;/\1/' 'b top' '}' \
    "s/~=\\([^;]*\\);tM|[0-9]*|\\([^;]*\\);/~${E}{T \\2|\\1}${F}=\\1;/" 'H' 'x' \
    "s/\\n[^${B}]*${E}//" "s/${F}.*//" 'x' "s/${E}[^${F}]*${F}//" 'b top' '}'
fi
