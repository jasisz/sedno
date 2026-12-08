# Sedno 2: declared before used, once for the whole export (step 1 of 3).
# Run with -n on the declarations in their order, each behind the number of
# the last node that the export writes before it (- when none): "P TASK".
# Prints
#   T O LO     for the declaration at place O: a node that refers to a name
#              it declares must have a number above LO.  LO is its own P; for
#              an inductive type or quot, which pre checks with the names of
#              the block in sight, the P of the declaration before it
#   R NAME sO  "same NAME" at place O: NAME must be declared at a place before
#   BAD        a declaration whose own nodes are not all written before it
#              (a number above P), a P that falls, a line that is not read
# Numbers are nine digits: of two, the first digit that differs decides.
/^- /!{
s/^/00000000/
s/^0*\([0-9]\{9\} \)/\1/
}
/^[0-9]\{9\} decl|[a-z]*|.*{O [0-9]\{9\}}{Q}$/b ok
/^- decl|[a-z]*|.*{O [0-9]\{9\}}{Q}$/b ok
s/.*/BAD/p
d
:ok
# the P before (hold space) in front: it is not above this one
x
G
/^[0-9][0-9]*\n- /b bad
/^\([0-9]*\)1[0-9]*\n\1[0]/b bad
/^\([0-9]*\)2[0-9]*\n\1[01]/b bad
/^\([0-9]*\)3[0-9]*\n\1[012]/b bad
/^\([0-9]*\)4[0-9]*\n\1[0123]/b bad
/^\([0-9]*\)5[0-9]*\n\1[01234]/b bad
/^\([0-9]*\)6[0-9]*\n\1[012345]/b bad
/^\([0-9]*\)7[0-9]*\n\1[0123456]/b bad
/^\([0-9]*\)8[0-9]*\n\1[01234567]/b bad
/^\([0-9]*\)9[0-9]*\n\1[012345678]/b bad
/^\n/s/^/-/
h
/^[^ ]*\n[^ ]* decl|inductive|/b pre
/^[^ ]*\n[^ ]* decl|quot|/b pre
s/^.*\n//
s/^\([^ ]*\) .*{O \([0-9]*\)}{Q}$/T \2 \1/p
g
s/^.*\n//
/^[^ ]* decl|same|/{
s/^[^ ]* decl|same|\([^|; ]*\)|.*{O \([0-9]*\)}{Q}$/R \1 s\2/
/^R /!b bad
p
}
b roots
:pre
s/^\(.*\)\n.*{O \([0-9]*\)}{Q}$/T \2 \1/p
:roots
# every node the declaration names is written before it: none above P
g
s/^.*\n//
:r
/\$:/!b done
s/^\([^ ]*\) \(.*\)\$:\([0-9]*\)/00000000\3 \1 \2/
s/^0*\([0-9]\{9\} \)/\1/
/^[0-9]\{9\} [0-9]/!b bad
/^\([0-9]*\)1[0-9]* \1[0]/b bad
/^\([0-9]*\)2[0-9]* \1[01]/b bad
/^\([0-9]*\)3[0-9]* \1[012]/b bad
/^\([0-9]*\)4[0-9]* \1[0123]/b bad
/^\([0-9]*\)5[0-9]* \1[01234]/b bad
/^\([0-9]*\)6[0-9]* \1[012345]/b bad
/^\([0-9]*\)7[0-9]* \1[0123456]/b bad
/^\([0-9]*\)8[0-9]* \1[01234567]/b bad
/^\([0-9]*\)9[0-9]* \1[012345678]/b bad
s/^[^ ]* //
b r
:bad
s/.*/BAD/p
:done
# this P waits for the next declaration
g
s/^.*\n//
s/ .*//
h
d
