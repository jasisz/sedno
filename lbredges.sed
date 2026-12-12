# Sedno 2 converter, for step 3 (lbr.sed): the references of a run's nodes,
# one a line:  NODE CHILD , both as eight digits, in the order of the nodes.
# Run with -n.  sedno-export takes the second column, sorted, for the pages a
# run is given (the nodes it refers to, not all the nodes before it), and
# follows the lines from a share's nodes down to all the earlier nodes that
# the share needs.
/[$]:/!d
# Most nodes with children are a binary application or binder.
# Write both edges from the three padded ids without a P/D loop.
s/^decl|axiom|E\([0-9][0-9]*\)||([APL] \$:\([0-9][0-9]*\) \$:\([0-9][0-9]*\) |;$/0000000\1 0000000\2 0000000\3 /
t pair
s/^decl|axiom|E\([0-9]*\)||[^$]*/\1 /
s/[$]:\([0-9]*\)[^$]*/\1 /g
s/\([0-9][0-9]*\) /0000000\1 /g
s/0*\([0-9]\{8\}\) /\1 /g
:a
t b
:b
s/^\([0-9]* \)\([0-9]*\) \([0-9]\)/\1\2\
\1\3/
t p
s/ $//
p
d
:p
P
s/^[^\n]*\n//
b a
:pair
s/0*\([0-9]\{8\}\) /\1 /g
s/^\([0-9]* \)\([0-9]*\) \([0-9]*\) $/\1\2\
\1\3/
p
