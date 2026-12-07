# Sedno speed-up, applied to kernel.sed by ./sedno before a run, on the
# output of 'sed = kernel.sed' joined to one line per rule ("N rule").  It
# changes how fast the rules run, never what they do:
#
# 1. A rule that looks up the global environment ({a ..} {d ..} {R ..} and
#    so on) runs with the environment appended from the hold space (G) and
#    cut off again after it; the line itself holds only the task.  Such a
#    rule is tried only when its part before the lookup matches.
# 2. Every other rule whose pattern has a backreference gets an address in
#    front: the same pattern with each backreference \N replaced by .* .
#    A pattern with no backreference is matched by the fast regex engine; one
#    with backreferences by a slow backtracking one, at every position of
#    the line.  Now the slow match only runs when the fast one may succeed.
#    (The address can only be weaker than the rule.)

# 1: environment lookups; NUM gives the labels a unique name
/^[0-9]* s\/[^/]*{[adtRrICSK] /b env
/^[0-9]* s\/[^/]*{\[[adtRrICSK]*\] /b env
# 2: backreferences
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
b
:env
h
# the address: the pattern up to the environment part, backreferences .*
s/^[0-9]* s\/\([^/]*\)\/.*/\1/
s/\\(\.\*{.*//
s/\.\*{.*//
s/\\[1-9]/.*/g
G
s/^\(.*\)\n\([0-9]*\) \(s\/.*\)$/\/\1\/{\
G\
\3\
t g\2\
s\/\\n.*\/\/\
t h\2\
:g\2\
s\/\\n.*\/\/\
b top\
}\
:h\2/
