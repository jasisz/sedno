# Sedno 2 converter, for step 3 (lbr.sed): the nodes that a share needs of the
# runs before its own, numbered anew from 0 in their order, so that they are
# a few whole runs and not a few lines in each of many.  Run with -n on the
# node lines; sedno-export puts the pages of the new numbers at the mark
# (trie.sed, mode Q: a record  D=NUMBER^U ), and they are asked as lbr.sed
# asks the pages of sets.  Every number of a line is looked up, the node's
# own (put in front as one more reference) last.  A number without a page
# is left as  $:! : sedno-export then does these runs the long way.
/^decl|axiom|E[0-9]*||(/s/\$:\([0-9]*\) /$:\1? /g
s/^decl|axiom|E\([0-9]*\)||/$:\1? &/
:lp
/? /{
s/^\(.*\$:\([0-9]*\)\)? /ex|\2;\1 /
t ls
:ls
/^=/b xd
#@MAP@
:xd
s/^.*\n0=\([^]*\).*0;/\1/
s/^.*\n1=\([^]*\).*1;/\1/
s/^.*\n2=\([^]*\).*2;/\1/
s/^.*\n3=\([^]*\).*3;/\1/
s/^.*\n4=\([^]*\).*4;/\1/
s/^.*\n5=\([^]*\).*5;/\1/
s/^.*\n6=\([^]*\).*6;/\1/
s/^.*\n7=\([^]*\).*7;/\1/
s/^.*\n8=\([^]*\).*8;/\1/
s/^.*\n9=\([^]*\).*9;/\1/
s/^.*[0-9];/!/
s/^ex|[0-9]*;/!/
s/^\([0-9!]*\)\(.*\$:\)[0-9]* /\2\1 /
b lp
}
s/^\$:\([0-9!]*\) decl|axiom|E[0-9]*||/decl|axiom|E\1||/
p
