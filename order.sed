# Sedno 2 converter: every node must refer only to nodes before it (a term
# graph with a cycle is not a term).  Run with -n on the parsed node lines;
# prints a REJECT line for a node that does not.  Numbers are compared in
# sed: the shorter one is smaller; of equal length, by the first digit that
# differs.
/^decl|axiom|E[0-9]*||[^(]/d
s/^decl|axiom|E\([0-9]*\)||/\1|/
:n
/\$:/!d
s/^\([0-9]*\)|\(.*\)\$:\([0-9]*\) /\1:\3;\1|\2/
h
s/;.*//
s/[0-9]/x/g
/^\(x*\):\1x/b bad
/^\(x*\)xx*:\1$/b ok
g
s/;.*//
/^\([0-9]*\)1[0-9]*:\1[0]/b ok
/^\([0-9]*\)2[0-9]*:\1[01]/b ok
/^\([0-9]*\)3[0-9]*:\1[012]/b ok
/^\([0-9]*\)4[0-9]*:\1[0123]/b ok
/^\([0-9]*\)5[0-9]*:\1[01234]/b ok
/^\([0-9]*\)6[0-9]*:\1[012345]/b ok
/^\([0-9]*\)7[0-9]*:\1[0123456]/b ok
/^\([0-9]*\)8[0-9]*:\1[01234567]/b ok
/^\([0-9]*\)9[0-9]*:\1[012345678]/b ok
b bad
:ok
g
s/^[^;]*;//
b n
:bad
g
s/^\([0-9]*\):\([0-9]*\);.*/REJECT: node \1 refers to node \2, which is not before it/
p
d
