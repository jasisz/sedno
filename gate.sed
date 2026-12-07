# Sedno speed-up, applied to kernel.sed by ./sedno before a run: every rule
# whose pattern has a backreference gets an address in front: the same
# pattern with each backreference \N replaced by .* .  The address can only
# be weaker than the rule, so nothing changes in what the rules do; but a
# pattern with no backreference is matched by the fast regex engine, while
# one with backreferences is tried by a slow backtracking one at every
# position of the (long) line.  Now the slow match only runs when the fast
# one says it may succeed.
/^s\/[^/]*\\[1-9][^/]*\//{
h
s/^s\/\([^/]*\)\/.*/\1/
s/\\[1-9]/.*/g
G
s/^\(.*\)\n/\/\1\//
}
