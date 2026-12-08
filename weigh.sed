# Sedno 2: the nodes that a declaration names (for "weights" in build).
# Reads the task lines with their numbers in front ("I LINE"), prints for
# each token $:N of line I a line "N 1 I".  Only an order of work comes of
# it, no verdict.
/^[0-9]* decl|inductive|/d
/^[0-9]* decl|quot|/d
s/^\([0-9]*\) [^$]*\$:\([0-9]*\) \(.*\)$/\2 1 \1\
\1 \3/
t one
d
:one
P
D
