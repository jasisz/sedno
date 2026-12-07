# Sedno 2 converter, step 3: a node  decl|axiom|E17||TERM |;  (a raw.sed
# line after resolve, strings, parse and lbr) as a record of the kernel's node
# pages (trie.sed, mode Q):   17 7=ONE LEVEL^U\
# In it a child $:5{ii} is written [:5^Q{ii} : ex puts the levels and the
# first two values of the parent there; the body of a binder is [:5^R{ii} :
# the same with one more value, #, in front.  A bound variable is B{i..}: ex takes the value at that place.
# A leaf (constant, sort, literal) is pl|LEAF; .
/^decl|axiom|E[0-9]*||.* |;$/!{
s/^/-- not a node: /
q
}
s/^decl|axiom|E\([0-9]*\)||\(.*\)|;$/\1 \2/
s/[\\&/]/\\&/g
/^[0-9]* #/{
s/^\([0-9]*\) #\(i*\) $/\1 =B{i\2}/
b out
}
/^[0-9]* (/{
/^[0-9]* ([LPZ] /s/\$:\([0-9]*\)\({i*}\) $/[:\1\2 /
s/\$:\([0-9]*\)\({i*}\) /[:\1\2 /g
s/^\([0-9]*\) \(.*\)$/\1 =\2;/
b out
}
s/^\([0-9]*\) \(.*\)$/\1 pl|\2;/
:out
s/^\([0-9]*\)\([0-9]\) \(.*\)$/\1\2 \2=\3\\/
