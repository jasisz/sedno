# Sedno 2 converter, step 3: a node  decl|axiom|E17||TERM |;  (a raw.sed
# line after resolve, strings, parse and lbr) as a record of the kernel's node
# pages (trie.sed, mode Q):   17 7=ONE LEVEL\
# In it a child $:5{ii} is written [:502 (one that uses none: $:500):
# ex puts the levels and the first two values of the node there (the count
# in two decimal digits: the kernel has one rule for each count).  A child
# that takes other values has each of them after the count by its place,
# {ioi} is [:50103 .  The body of a binder that uses its variable is
# [:502 : one more value, #, in front; one that does not is a child like
# the others with  before the count.   says that the bound variables
# among the values move up (0103 : it stands where the first values
# end).  A bound variable is B01: it is the node's one value.  A choice of a
# hundred places or more stays as written, {ioi..}, for the general loop of
# the run layout (the fast one rejects it).
# A leaf (constant, sort, literal) is pl|LEAF; .
/^decl|axiom|E[0-9]*||.* |;$/!{
s/^/-- not a node: /
q
}
s/^decl|axiom|E\([0-9]*\)||\(.*\)|;$/\1 \2/
s/[\\&/]/\\&/g
/^[0-9]* #/{
s/^\([0-9]*\) #i* $/\1 =B{i}/
b dec
}
/^[0-9]* (/{
/^[0-9]* ([LPZ] /{
# (a body that is a bound variable, marked  by the rules sedno-export
# writes before these: its own variable is #, as before; another is a
# child like the others,  in front)
# (a mask of a hundred places or more is not folded: the general form, below)
s/\(\[:[0-9]*\)\({[oi]\{100,\}} \)$/\1\2/
s/\(\[:[0-9]*\){i} $/\1{i} /
s/\(\[:[0-9]*\){o\([oi]*\)} $/\1{\2} /
s/\$:\([0-9]*\)\({}\) $/$:\1\2 /
s/\$:\([0-9]*\)\({[oi]*}\) $/[:\1\2 /
}
s/\$:\([0-9]*\)\({}\) /$:\1\2 /g
s/\$:\([0-9]*\)\({[oi]*}\) /[:\1\2 /g
s/^\([0-9]*\) \(.*\)$/\1 =\2;/
/{[oi]\{100\}/{
s/{/{o/
s/{/{/g
b out
}
# a child that does not take the first values only: the first ones by their
# count as before, each of the others by its place among the node's values
# ( and the place).  A body that does not use its own variable is a child
# like the others, with  in front: its loose variables move up.
s/\(\[:[0-9]*\){o\([oi]*\)}/\1{\2}/
s/\({ii*\)\(o[oi]*}\)/\1\2/
s/\({i*\)\(o[oi]*}\)/\1\2/g
:pk
s/\([oi]*\)\([]\)o/\1o\2/
t pk
s/{\(i*\)\([oi]*\)i\([oi]*\)}\([^ ]*\) /{\1\2i\3}\4{\1\2i} /
t pk
s/{\(i*\)\([oi]*\)i\([oi]*\)}\([^ ]*\) /{\1\2i\3}\4{\1\2} /
t pk
s/[oi]*[]}/}/g
:pn
s/\({i*\)o/\1i/
t pn
# a child that is a bound variable takes one value: its place alone (
# before it: the kernel writes the value there, not a closure)
:py
s/\({i*\)o/\1i/
t py
b dec
}
s/^\([0-9]*\) \(.*\)$/\1 pl|\2;/
b out
# the counts in decimal: {iii} -> 03 (after ,  or B)
:dec
/[B]{i\{100\}/b out
s/\([B]\){\(i*\)}/\10\2/g
s/0iiiiiiiiii/1/g
s/1iiiiiiiiii/2/g
s/2iiiiiiiiii/3/g
s/3iiiiiiiiii/4/g
s/4iiiiiiiiii/5/g
s/5iiiiiiiiii/6/g
s/6iiiiiiiiii/7/g
s/7iiiiiiiiii/8/g
s/8iiiiiiiiii/9/g
s/iiiiiiiii/9/g
s/iiiiiiii/8/g
s/iiiiiii/7/g
s/iiiiii/6/g
s/iiiii/5/g
s/iiii/4/g
s/iii/3/g
s/ii/2/g
s/i/1/g
s//0/g
s///g
# (a body with its own variable alone among the first: the mark for the others)
s/01/01/
s///g
:out
s/^\([0-9]*\)\([0-9]\) \(.*\)$/\1\2 \2=\3\\/
