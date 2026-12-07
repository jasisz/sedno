# Sedno: the environment as sed rules (sed writes sed).  Input: one line per
# accepted declaration, its entries {a ..}{d ..}{R ..}...  Output, for every
# name N it declares:   s/^en|N;/F<N's own entries>;/
# These rules are put into the kernel's en block, so that asking for a
# constant is a rule like any other, with no table to search.
# (Working line: ENTRIES LEFT ^A ESCAPED COPY; ^A is the byte 01.)
# An iota rule {r R|C|RHS} is asked for by itself, as en|R|C: the answer is
# that one rule, not the whole declaration with all its rules.
:rr
/{r [^}]*}/{
h
s/.*\({r [^}]*}\).*/\1/
# The rule's leading lambdas are always applied (iota gives every argument),
# so their binder types are never read: each becomes !0, and the rule is as
# short as its body.  A type is cut off by folding its innermost nodes into
# single tokens ('(' and inner spaces as \x1b and \x1c; y puts them back).
s/^\({r [^|}]*|[^|}]*|\)/\1/
:rs
s/(L [^( ]* /(L !0 /
t rs
/(L (/{
s/(\([ALP]\) \([^( ]*\) \([^( ]*\) /\1\2\3 /
t rs
s/(Z \([^( ]*\) \([^( ]*\) \([^( ]*\) /Z\1\2\3 /
t rs
s/(J \([^( ]*\) \([^( ]*\) \([^( ]*\) /J\1\2\3 /
t rs
}
s///
y//( /
# a body without a binder: the lambdas go, the rule is DEPTHBODY with one
# i for each lambda (the kernel puts each argument in place of its variable)
s/^\({r [^|}]*|[^|}]*|\)(L !0 /\1i/
:ri
s/^\({r [^|}]*|[^|}]*|i*\)(L !0 /\1i/
t ri
/.*([LPZ] /{
:rb
s/i/(L !0 /
t rb
s///
}
# (the variables of such a body are written with \x1e for #)
//{
y/#//
s//i/g
}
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
# the next declared name N:  N ^B copy to filter ^D entries left ^A copy
s/^{[adt] \([^|}]*\)|[^}]*}\([^]*\)\(.*\)$/\1\3\2\3/
t own
s/^{[^}]*}//
t k
d
:own
h
s/.*//
# N's own records are kept: those whose first field is N, {S I|N|..} of the
# structure N constructs, and the place and height of the declaration
:f
s/^\([^]*\)\(.*\){\([a-zA-Z] \1[|}]\)/\1\2\3/
t f
s/^\([^]*\)\(.*\){\(S [^|}]*|\1|\)/\1\2\3/
t f
s/{\([oh] \)/\1/g
s/{[^}]*}//g
y//{/
s/^\([^]*\)\(.*\)$/s\/^en|\1;\/F\2;\//
:key
s/^\(s\/^en|[^;]*[^\;]\)\./\1\\./
t key
p
s/.*/t nd/p
g
s/^[^]*//
b k
