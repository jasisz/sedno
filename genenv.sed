# Sedno: the environment as sed rules (sed writes sed).  Input: one line per
# accepted declaration, its entries {a ..}{d ..}{R ..}...  Output, for every
# name N it declares:   s/^en|N;/F<all entries of the declaration>;/
# These rules are put into the kernel's en block, so that asking for a
# constant is a rule like any other, with no table to search.
# (Working line: ENTRIES LEFT ^A ESCAPED COPY; ^A is the byte 01.)
h
s/[\\&/]/\\&/g
x
G
s/\n//
:k
t r
:r
/^/d
s/^{[adt] \([^|}]*\)|[^}]*}\([^]*\)\(.*\)$/s\/^en|\1;\/F\3;\/t nd\2\3/
t key
s/^{[^}]*}//
t k
d
:key
s/^\(s\/^en|[^;]*[^\;]\)\./\1\\./
t key
h
s/[^]*[^]*$//
y//\n/
p
g
s/^[^]*[^]*//
b k
