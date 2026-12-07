# Sedno 2 converter, step 3: how many bound variables of enclosing binders
# each node uses (its loose range).  Run with -n on the parsed node lines
#   decl|axiom|E17||TERM |;
# in the order of their numbers.  Output: the same lines with the range
# written after each child,  $:5{ii} , and for each node that uses any a
# record  17 7=iii^U\  for the pages of ranges (trie.sed, mode Q).
# A node's range comes from its children's: for those of this run from the
# table kept in the hold space (lines N=iii;), for earlier ones from the
# pages of earlier runs (put in at the mark by sedno-export); a node in
# neither uses none.  So the nodes are handed over in runs of a few hundred:
# the table stays small.
# (The kernel does not rely on this: a child that got too few values is a
# bound variable without a binder.)
/^decl|axiom|E[0-9]*||[^(#]/{
p
d
}
/^decl|axiom|E[0-9]*||#/{
p
s/^decl|axiom|E\([0-9]*\)||#\(i*\) |;$/\1=i\2;/
b rec
}
s/\$:\([0-9]*\) /$:\1? /g
G
:lt
s/^\(.*\$:\([0-9]*\)\)? \(.*\n\2=\(i*\);\)/\1{\4} \3/
t lt
s/\n.*//
:lp
/? /{
s/^\(.*\$:\([0-9]*\)\)? /ex|\2;\1 /
t ls
:ls
/^=/b xd
#@LBR@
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
s/^.*[0-9];//
s/^ex|[0-9]*;//
s/^\(i*\)\(.*\) /\2{\1} /
b lp
}
# the node's own range: the largest of its children's; a binder's body
# counts one less
s/.*/&&/
s/decl|axiom|E[0-9]*||(\([A-Z]\) [^$]*/\1/
:cp
s/\(.*\)\$:[0-9]*{\(i*\)} /\1\2,/
t cp
s/|;$//
/[LPZ]/s/i,$/,/
s/.//
:mx
s/\(i*\),\1\(i*\),/\1\2,/
t mx
s/\(i*\)\(i*\),\1,/\1\2,/
t mx
s/^\(decl|axiom|E\([0-9]*\)||.*\)\(i*\),$/\1\
\2=\3;/
P
s/^.*\n//
:rec
/=;$/d
H
s/^\([0-9]*\)\([0-9]\)=\(i*\);$/\1\2 \2=\3\\/
p
d
