# Sedno 2: declared before used (step 3 of 3).  Run with -n on the lines of
# step 2 joined by name with the table of declared names "NAME LO O" (LO
# from step 1, O the place of the declaration), the lines of "same" among
# them, then one line END.  Prints "ordered" when every line holds:
#   NAME nK LO O   node K has a number above LO (or LO is -)
#   NAME sP LO O   O is before P
# and nothing otherwise: a name that is not declared (no LO and O), a BAD of
# the steps before, a stream that does not end in END.  With "ordered" the
# kernel of check asks no more whether an answer of the environment was
# declared before the declaration it checks: a declaration reaches only
# nodes written before it, the names in them were declared before those
# nodes, and so on down.
/^END$/{
x
/./!{
s/.*/ordered/p
}
d
}
/^[^ ]* n[0-9]\{9\} - [0-9]\{9\}$/d
/^[^ ]* n[0-9]\{9\} [0-9]\{9\} [0-9]\{9\}$/{
/^[^ ]* n\([0-9]*\)1[0-9]* \1[0]/d
/^[^ ]* n\([0-9]*\)2[0-9]* \1[01]/d
/^[^ ]* n\([0-9]*\)3[0-9]* \1[012]/d
/^[^ ]* n\([0-9]*\)4[0-9]* \1[0123]/d
/^[^ ]* n\([0-9]*\)5[0-9]* \1[01234]/d
/^[^ ]* n\([0-9]*\)6[0-9]* \1[012345]/d
/^[^ ]* n\([0-9]*\)7[0-9]* \1[0123456]/d
/^[^ ]* n\([0-9]*\)8[0-9]* \1[01234567]/d
/^[^ ]* n\([0-9]*\)9[0-9]* \1[012345678]/d
}
/^[^ ]* s[0-9]\{9\} [^ ]* [0-9]\{9\}$/{
/^[^ ]* s\([0-9]*\)1[0-9]* [^ ]* \1[0]/d
/^[^ ]* s\([0-9]*\)2[0-9]* [^ ]* \1[01]/d
/^[^ ]* s\([0-9]*\)3[0-9]* [^ ]* \1[012]/d
/^[^ ]* s\([0-9]*\)4[0-9]* [^ ]* \1[0123]/d
/^[^ ]* s\([0-9]*\)5[0-9]* [^ ]* \1[01234]/d
/^[^ ]* s\([0-9]*\)6[0-9]* [^ ]* \1[012345]/d
/^[^ ]* s\([0-9]*\)7[0-9]* [^ ]* \1[0123456]/d
/^[^ ]* s\([0-9]*\)8[0-9]* [^ ]* \1[01234567]/d
/^[^ ]* s\([0-9]*\)9[0-9]* [^ ]* \1[012345678]/d
}
s/^$/BAD/
h
