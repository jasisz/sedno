# Sedno 2 converter, step 3: a node  decl|axiom|E17||TERM |;  (a raw.sed
# line after resolve, strings, parse and lbr) as a record of the kernel's node
# pages (trie.sed, mode Q):   17 7=ONE LEVEL\
# In it a child $:5{ii} is written [:502 (one that uses none: $:500):
# ex puts the levels and the
# first two values of the parent there (the count in two decimal digits: the
# kernel has one rule for each count); the body of a binder is [:502 :
# the same with one more value, #, in front.  A bound variable is B03: ex
# takes the value at that place.  A count of a hundred or more stays as
# written, {iii..}, for the kernel's general loop.
# A leaf (constant, sort, literal) is pl|LEAF; .
/^decl|axiom|E[0-9]*||.* |;$/!{
s/^/-- not a node: /
q
}
s/^decl|axiom|E\([0-9]*\)||\(.*\)|;$/\1 \2/
s/[\\&/]/\\&/g
/^[0-9]* #/{
s/^\([0-9]*\) #\(i*\) $/\1 =B{i\2}/
b dec
}
/^[0-9]* (/{
/^[0-9]* ([LPZ] /{
s/\$:\([0-9]*\)\({}\) $/$:\1\2 /
s/\$:\([0-9]*\)\({i*}\) $/[:\1\2 /
}
s/\$:\([0-9]*\)\({}\) /$:\1\2 /g
s/\$:\([0-9]*\)\({i*}\) /[:\1\2 /g
s/^\([0-9]*\) \(.*\)$/\1 =\2;/
b dec
}
s/^\([0-9]*\) \(.*\)$/\1 pl|\2;/
b out
# the counts in decimal: {iii} -> 03 (after ,  or B)
:dec
/[B]{i\{100\}/b out
s/\([B]\){\(i*\)}/\10\2/g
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
:out
s/^\([0-9]*\)\([0-9]\) \(.*\)$/\1\2 \2=\3\\/
