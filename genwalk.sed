# Sedno 2 converter: a node  decl|axiom|E17||TERM |;  as a record in the
# general form, for the pages that the converter itself walks (gendelta.sed;
# the kernel reads the pages of gennodes.sed):   17 7=ONE LEVEL\
# A child $:5{ii} is written [:5{ii} , the body of a binder [:5{ii} ,
# a bound variable B{i..}, a leaf (constant, sort, literal) pl|LEAF; .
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
