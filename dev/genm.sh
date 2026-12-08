#!/bin/sh
# The memo of types in the fast layout (spliced into fast.parts by hand):
#   genm.sh ask    the request  ty|TOKEN ;  for one node token (closed or a
#                  closure) looks for {T TOKEN |TYPE} in the hold space: by
#                  the last two digits of the node's number the entries
#                  that may fit are marked, then the whole token is compared.
#                  Found: =TYPE; if not, the node is opened as before, with
#                  tM|TOKEN ; behind the request.  The hold space is the
#                  pattern space meanwhile (H, x), the line stands at its end.
#                  Only after the declaration has named 1000 things: before
#                  that the entries cost more than they give (measured:
#                  Trans.noConfusion 6.1 s without, 9.1 s from 100 names on,
#                  6.2 s from 1000 on; Lean.Omega.Constraint.scale_sat 56 s
#                  without, 18 s with either).
#   genm.sh rout   the look-up's end (:tMv)
# The entry is written when the result meets tM (fast.parts).  It stands at
# the end of the hold space: what it mentions was there before it, so a gc
# that cuts a name it mentions cuts the entry too; names are never given
# twice, and what a name stands for does not change.
G=$(printf '\007'); S=$(printf '\023')
case $1 in
ask)
  # (the item must begin with /~: dispfastb.sed leaves such an item as it is)
  printf '%s\n' '/~ty|[[$]:[0-9][0-9][0-9]*[^ ]* ;/{' '/{Q}@[0-9]*[1-9][0-9][0-9][0-9][^0-9]/{'
  for a in 0 1 2 3 4 5 6 7 8 9; do
    printf '%s\n' "/~ty|[[\$]:[0-9]*$a[^0-9]/{"
    for b in 0 1 2 3 4 5 6 7 8 9; do
      printf '%s\n' "/~ty|[[\$]:[0-9]*$b$a[^0-9]/{" 'H' 'x' "s/{T \\([[\$]:[0-9]*$b$a[^0-9]\\)/$G\\1/g" 'b tMv' '}'
    done
    printf '%s\n' '}'
  done
  printf '%s\n' '}' '}'
  ;;
rout)
  printf '%s\n' ':tMv' 't tMw' 'b tMm' ':tMw' \
    "s/\\($G\\([^|]*\\)|\\([^}]*\\)}.*\\n[^~]*~\\)ty|\\2;/\\1=\\3;/" 't tMh' \
    "s/$G/{T /g" ':tMm' 's/\n.*//' 'x' \
    's/@\([0-9]*\)~ty|\([^;]*\);/@\1~ty|\2;tM|\1|\2;/' "s/~ty|[[\$]:/&$S/" 'b xi' \
    ':tMh' "s/$G/{T /g" 'h' 's/.*\n//' 'x' 's/\n.*//' 'x' 'b top'
  ;;
esac
# genm.sh keep   the item of fast.parts that writes the entry.  tM carries
#                the counter of names as it was at the request: a result
#                that named nothing is as quick to make again, and is not kept
if [ "$1" = keep ]; then
  E=$(printf '\005'); F=$(printf '\006')
  printf '%s\n' '#@ s\/\^\\(=\[\^;\]\*;\\)tM|' '/~=[^;]*;tM|/{' \
    '/@\([0-9]*\)~=[^;]*;tM|\1|/{' 's/\(~=[^;]*;\)tM|[^;]*;/\1/' 'b top' '}' \
    "s/~=\\([^;]*\\);tM|[0-9]*|\\([^;]*\\);/~${E}{T \\2|\\1}${F}=\\1;/" 'H' 'x' \
    "s/\\n.*${E}//" "s/${F}.*//" 'x' "s/${E}[^${F}]*${F}//" 'b top' '}'
fi
