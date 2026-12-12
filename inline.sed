# Inline closed children that are constants. The lookup is the same
# paged Q trie as for loose ranges, built from leaves in node order.
# Remember the original token in front of ^Q. A miss keeps that token.
# Tag every answer with ^S until all children have been considered.
/ \$:[0-9][0-9]*\({}\)\{0,1\} /!b
:again
t ready
:ready
s/^\(.* \)\(\$:\([0-9][0-9]*\)\({}\)\{0,1\}\) /ex|\3;\2\1 /
t get
s///g
b
:get
#@LEAVES@
:xd
s/^.*\n0=\([^]*\).*0;[^]*/\1/
s/^.*\n1=\([^]*\).*1;[^]*/\1/
s/^.*\n2=\([^]*\).*2;[^]*/\1/
s/^.*\n3=\([^]*\).*3;[^]*/\1/
s/^.*\n4=\([^]*\).*4;[^]*/\1/
s/^.*\n5=\([^]*\).*5;[^]*/\1/
s/^.*\n6=\([^]*\).*6;[^]*/\1/
s/^.*\n7=\([^]*\).*7;[^]*/\1/
s/^.*\n8=\([^]*\).*8;[^]*/\1/
s/^.*\n9=\([^]*\).*9;[^]*/\1/
s/^.*[0-9];//
s/^ex|[0-9]*;//
s/^\([^]*\)\(.*\)/\2\1/
b again
