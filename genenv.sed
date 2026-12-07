# Sedno: the environment as sed rules (sed writes sed).  Input: one line per
# accepted declaration, its entries {a ..}{d ..}{R ..}...  Output, for every
# name N it declares:   s/^en|N;/F<all entries of the declaration>;/
# These rules are put into the kernel's en block, so that asking for a
# constant is a rule like any other, with no table to search.
# (Working line: ENTRIES LEFT ^A ESCAPED COPY; ^A is the byte 01.)
# An iota rule {r R|C|RHS} is asked for by itself, as en|R|C: the answer is
# that one rule, not the whole declaration with all its rules.
:rr
/{r [^}]*}/{
h
s/.*\({r [^}]*}\).*/\1/
s/[\\&/]/\\&/g
G
s/^\({r \([^|}]*\)|\([^|}]*\)|[^}]*}\)\n\({o [0-9]*}\)*.*/s\/^en|\2|\3;\/F\4\1;\//
:rk
s/^\(s\/^en|[^;]*[^\;]\)\./\1\\./
t rk
p
s/.*/t nd/p
g
s/\(.*\){r [^}]*}/\1/
b rr
}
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
