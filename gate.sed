# Sedno speed-up, applied to kernel.sed by ./sedno before a run, on the
# output of 'sed = kernel.sed' joined to one line per rule ("N rule").  It
# changes how fast the rules run, never what they do:
#
# Every rule whose pattern has a backreference gets an address in front: the
# same pattern with each backreference \N replaced by .* .  A pattern with
# no backreference is matched by the fast regex engine; one with
# backreferences by a slow backtracking one.  Now the slow match only runs
# when the fast one may succeed.  (The address can only be weaker than the
# rule.)
/^[0-9]* s\/[^/]*\\[1-9][^/]*\//{
s/^[0-9]* //
h
s/^s\/\([^/]*\)\/.*/\1/
s/\\[1-9]/.*/g
G
s/^\(.*\)\n/\/\1\//
b
}
s/^[0-9]* //
