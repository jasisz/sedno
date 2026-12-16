# Sedno 2 converter, step 3: which bound variables of enclosing binders each
# node uses.  Run with -n on the parsed node lines
#   decl|axiom|E17||TERM |;
# in the order of their numbers.  A node's set is a mask, one letter a
# variable from the innermost: i used, o not (it ends in i; a closed node has
# none).  A closure holds a value for each i and no other, so the output is
# the same lines with, after each child, its choice among the node's own
# values:  $:5{ioi}  takes the first and the third ({ii} the first two; the
# body of a binder has its own variable in front); and for each node that
# uses any a record  17 7=ooi\  for the pages of sets (trie.sed, mode Q),
# printed before the node's line with its number in front as eight digits
# (00000017 17 7=ooi\: sedno-export keeps the lines that begin with a
# digit, already in the order join needs).
# A node's set comes from its children's: for those of this run from the
# table kept in the hold space (one entry per node, in order, closed by \x03;
# every tenth also by \x02, every hundredth by \x01 and every
# thousandth by \x10. The last four digits select the entry within
# a run of 10000 nodes), for earlier ones from the
# pages of earlier runs (put in at the mark by sedno-export); a node in
# neither uses none.  The table is local to this run.
# (The kernel does not rely on this: a child that got too few values is a
# bound variable without a binder.)
# The entries of the node's own ten are not looked up in the table: they are
# the end of the hold space, behind its first newline (the line 1 below puts
# it there, and the end of this file again when a ten is full), and a node
# ends with g, N, D: the table, the next line behind it, and all up to that
# first newline dropped.  So a line arrives as  ^D \n ENTRY ^C .. \n LINE
# with the entries of the nodes of its ten before it.  The prefix before
# the final digit identifies the ten. The rules below mark the
# children of that ten with ^E, and the rules at w put the entry of the
# child's last digit after it.  A child that stays marked (no such entry) is
# looked up in the table like the others.
# (a line  E17  stands for a node of an earlier run that this process does not
# need: an entry in the table that is never read)
1{
x
s/^/\
/
x
s/^/\
/
}
t z0
:z0
/\ndecl|axiom|E[0-9]*||(/{
# Match a child with the same prefix before its last digit. Avoid
# an empty back-reference for single-digit nodes on BSD sed.
:ten
s/^\(.*\ndecl|axiom|E\([0-9][0-9]*\)[0-9]||(.*\$:\2[0-9]\) /\1 /
t ten
s/^\(.*\ndecl|axiom|E[0-9]||(.*\$:[0-9]\) /\1 /
t ten
/ /b w
b nw
:w
s/^\(\n\)\([oi]*\)\(.*\$:[0-9]*0\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*1\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*2\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n[oi]*\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*3\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*4\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*5\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*6\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*7\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*8\) /\1\2\3{\2} /
t w
s/^\(\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n[oi]*\n\)\([oi]*\)\(.*\$:[0-9]*9\) /\1\2\3{\2} /
t w
s/ / /g
}
:nw
s/^.*\n//
# (a line  E17=ooi  stands for a node of the same run that a share before
# this one masks: its set is known, as an entry of the table, and its
# record is not written again)
/^E[0-9]*=/{
s/^E\([0-9]*\)=\([oi]*\)$/\1=\2;/
b kept
}
/^E/{
s/^E\([0-9]*\)$/\1=;/
b rec
}
/^decl|axiom|E[0-9]*||[^(#]/{
p
s/^decl|axiom|E\([0-9]*\)||.*/\1=;/
b rec
}
/^decl|axiom|E[0-9]*||#/{
p
s/^decl|axiom|E\([0-9]*\)||#\(i*\) |;$/\1=\2I;/
y/iI/oi/
b rec
}
s/\$:\([0-9]*\) /$:\1? /g
# Pad ids to at least four digits for the table lookup.
s/\$:\([0-9]\)? /$:000\1? /g
s/\$:\([0-9][0-9]\)? /$:00\1? /g
s/\$:\([0-9][0-9][0-9]\)? /$:0\1? /g
s/^decl|axiom|E\([0-9]*\)||/P\1&/
s/^P\([0-9]\)/P000\1/
s/^P\([0-9][0-9]\)/P00\1/
s/^P\([0-9][0-9][0-9]\)/P0\1/
:lt
t lt0
:lt0
# Earlier runs go to the external trie. The first run has no prefix.
s/^\(P[0-9]\{4\}.*\$:[0-9]\{4\}\)? /\1 /
t l1
s/^\(P\([0-9][0-9]*\)[0-9]\{4\}.*\$:\2[0-9]\{4\}\)? /\1 /
t l1
b l9
:l1
s/$//
# Drop whole thousands first, then the hundreds within the chosen
# thousand. The table contains only entries already seen in this run.
# (the child's last four digits are copied to the front of the line, so the
# tests below are anchored: each reads one character, not the line with
# the table behind it; s/^....// takes them off again)
s/^.*\([0-9][0-9][0-9][0-9]\) /\1&/
t kh
:kh
G
/^1/s/\n[^]*/\
/
/^2/s/\n[^]*[^]*/\
/
/^3/s/\n[^]*[^]*[^]*/\
/
/^4/s/\n[^]*[^]*[^]*[^]*/\
/
/^5/s/\n[^]*[^]*[^]*[^]*[^]*/\
/
/^6/s/\n[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^7/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^8/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^9/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
s/.*//
/^.1/s/\n[^]*/\
/
/^.2/s/\n[^]*[^]*/\
/
/^.3/s/\n[^]*[^]*[^]*/\
/
/^.4/s/\n[^]*[^]*[^]*[^]*/\
/
/^.5/s/\n[^]*[^]*[^]*[^]*[^]*/\
/
/^.6/s/\n[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^.7/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^.8/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^.9/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
s/.*//
/^..1/s/\n[^]*/\
/
/^..2/s/\n[^]*[^]*/\
/
/^..3/s/\n[^]*[^]*[^]*/\
/
/^..4/s/\n[^]*[^]*[^]*[^]*/\
/
/^..5/s/\n[^]*[^]*[^]*[^]*[^]*/\
/
/^..6/s/\n[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^..7/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^..8/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^..9/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
s/.*//
/^...1/s/\n[^]*/\
/
/^...2/s/\n[^]*[^]*/\
/
/^...3/s/\n[^]*[^]*[^]*/\
/
/^...4/s/\n[^]*[^]*[^]*[^]*/\
/
/^...5/s/\n[^]*[^]*[^]*[^]*[^]*/\
/
/^...6/s/\n[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^...7/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^...8/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
/^...9/s/\n[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*[^]*/\
/
s/.*//
s/^....\(.*\) \([^]*\)[^oi]*\([oi]*\)$/\1{\3} \2/
t lt
s/^....//
s/.*//
s/ /{} /
b lt
:l9
s/^P[0-9]*//
s/\$:0*\([0-9]\)/$:\1/g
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
s/^\([oi]*\)\(.*\) /\2{\1} /
b lp
}
# the node's own set: the union of its children's; a binder's body without
# its own variable (the first place).  A set is written as a mask, one
# letter a variable from the innermost: i used, o not; it ends in i.
s/.*/&&/
s/decl|axiom|E[0-9]*||(\([A-Z]\) [^$]*/\1/
:cp
s/\(.*\)\$:[0-9]*{\([oi]*\)} /\1\2,/
t cp
s/|;$//
/[LPZ]/s/,[oi]\([oi]*\),$/,\1,/
s/./|/
# (the union, a place a step: RESULT|A,B,REST)
:or
s/|\([oi]\)\([oi]\)\([oi]\)\([oi]\)\([oi]*\),\([oi]\)\([oi]\)\([oi]\)\([oi]\)/\1\6\2\7\3\8\4\9|\5,/
t or
s/\([oi]*\)|i\([oi]*\),[oi]\([oi]*\),/\1i|\2,\3,/
t or
s/\([oi]*\)|o\([oi]*\),\([oi]\)\([oi]*\),/\1\3|\2,\4,/
t or
//{
s/oo/o/g
s/[oi][oi]/i/g
t or
}
s/\([oi]*\)|,\([oi]*\),/|\1\2,/
t or
s/\([oi]*\)|\([oi]*\),,/|\1\2,/
t or
# each child's set is written anew as its choice among the node's values
# (the places of the node's own mask that are i, in order: i taken, o not;
# the o's at the end are dropped).  The body of a binder: its own variable
# first, as before.  A plain count {iii} is the choice of the first three.
/^decl|axiom|E[0-9]*||([LPZ] /s/{\([oi]\)\([oi]*\)} |;/{\1\2} |;/
:sl
t sl0
:sl0
s/{\([oi]\)\{0,1\}\([oi]*\)}\(.*|\)\([oi]*\),$/\1\2\4\3\4,/
t s1
b s9
:s1
s/\([oi]\)\([oi]\)\([oi]\)\([oi]\)\([oi]*\)\([oi]\)\([oi]\)\([oi]\)\([oi]\)/\1\6\2\7\3\8\4\9\5/
t s1
s/\([oi]\)\([oi]*\)i/\1\2/
t s1
s/o\([oi]*\)o/\1/
t s1
//{
s/oo//g
s/\([oi]\)i/\1/g
t s3
:s3
}
s/\([oi]*\)[oi]*/\1/
t s2
s/.*/-- lbr: a child uses a variable that its node does not/
p
d
:s2
s/\([oi]*\)/\1/
s/o*//g
b sl
:s9
y//{}/
s/^\(decl|axiom|E\([0-9]*\)||.*\)|\([oi]*\),$/\1\
\2=\3;/
P
s/^.*\n//
:rec
/=;$/!{
s/^\([0-9]*\)\([0-9]\)=\([oi]*\);$/0000000\1\2 \1\2 \2=\3\\\
&/
s/^0*\([0-9]\{8\} \)/\1/
P
s/^.*\n//
}
:kept
s/^[0-9]*999=\([oi]*\);$/\1/
s/^[0-9]*99=\([oi]*\);$/\1/
s/^[0-9]*9=\([oi]*\);$/\1/
s/^[0-9]*=\([oi]*\);$/\1/
H
/[]$/{
x
s/\n//g
x
s/.*//
H
}
g
N
D
