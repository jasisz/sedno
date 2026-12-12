# Sedno: the environment as sed rules (sed writes sed).  Input: one line per
# accepted declaration, its entries {a ..}{d ..}{R ..}...  Output, for every
# name N it declares:   s/^en|N;/F<N's own entries>;/
# These rules are put into the kernel's en block, so that asking for a
# constant is a rule like any other, with no table to search.
# (Working line: ENTRIES LEFT ^A ESCAPED COPY; ^A is the byte 01.)
# An iota rule {r R|C|RHS} is asked for by itself, as en|R|C: the answer is
# that one rule, not the whole declaration with all its rules.
# Delta: a definition N whose value is  fun x1 .. xn => BODY  is unfolded by
# one rule of its own.  {D N|PS|DEPTH|BODY}: DEPTH is one i per lambda taken
# off, BODY has  with k+1 i's for the variable of index k (so i is
# the last argument), 'u' for the universe parameter u, and  after the
# number of a node token, where the levels are noted.  The rule:
#   s/^en|N;[dw][uhD]|\([(A ]*\)(A (A N:\(L1\) \(A1\) \(A2\) /D{o ..}wh|\1BODY/
# with every variable and parameter of BODY as a back-reference: it fires
# when the frame that asked (wh, wD, du) has N applied to n arguments that
# are single tokens, and as many levels as N has parameters; if not, the
# request is answered as any other.  (A sed rule has nine groups: the
# lambdas taken off and the parameters are at most eight together.)
# For an export gendelta.sed writes {D ..} from the nodes.  Here: from a
# value written as a tree, when the body under the lambdas has no binder
# (their types are cut off as for the iota rules below).
/{D /!{
/{d [^|}]*|[^|}]*|[^|}]*|[^}]*}/{
h
s/.*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}.*/{D \1|\2|\2iiiiiiii\3}/
:tp
s/|:[^:|]*\([^|]*\)i/|\1/
t tp
/|/!b tx
s/|/|/
:tl
s/i\(i*\)(L [^( ]* /\1i/
t tl
/ii*(L (/{
s/(\([ALP]\) \([^( ]*\) \([^( ]*\) /\1\2\3 /
t tl
s/(Z \([^( ]*\) \([^( ]*\) \([^( ]*\) /Z\1\2\3 /
t tl
s/(J \([^( ]*\) \([^( ]*\) \([^( ]*\) /J\1\2\3 /
t tl
}
y//( /
/.*([LPZ] /b tx
y/#//
s//i/g
s/|i*\(i*\)/|\1|/
# (a node token in BODY, as an export's value is when gendelta wrote no
# {D ..}: the place of its levels, as gendelta marks it)
s/\([$[]:[0-9]*\)\([ =]\)/\1\2/g
G
s/^\(.*\)\n\(.*\)$/\2\1/
b td
:tx
g
:td
}
}
:rd
/{D [^}]*}/{
h
s/^\({o [0-9]*}\)\{0,1\}.*\({D [^}]*}\).*/\2\1/
s/[\\&/]/\\&/g
# N ^A PS left ^A DEPTH left ^A BODY ^A group numbers left ^A the pattern of
# levels and arguments ^A the levels as groups ^A PS ^A spine ^A place
s/^{D \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}\(.*\)$/\1\2\3\423456789\2\5/
:dn
s/^\([^.]*\)\./\1/
t dn
# each parameter: the next group; 'u' in BODY is that group
:dp
/^[^]*:/{
/^[^]*[^]*[^]*[^]*/b dx
:dq
s/^\([^]*:\([^:]*\)\(:[^]*\)*[^]*[^]*\)'\2'\([^]*\(.\)\)/\1\5\4/
t dq
s/^\([^]*\):[^:]*\([^]*[^]*[^]*\)\(.\)\([^]*[^]*\)\([^]*\)/\1\2\4:\\([^ :|;]*\\)\5:\3/
b dp
}
# each argument, the first (the outermost variable) first: the next group
:da
/^[^]*i/{
/^[^]*i*[^]*/b dx
# (a variable that is a value of a node token takes atoms only: )
/^[^]*\(i*\)[^]*=\1[^i]/s/^//
:db
s/^\([^]*\(i*\)[^]*\)\2\([^i][^]*\(.\)\)/\1\4\3/
t db
/^/{
s/^//
s/^\([^]*\)i\(i*[^]*\)\(.\)\([^]*[^]*\)\([^]*[^]*\)\([^]*\)/\1\2\4 \\([^ ([|;#][^ |;]*\\)\5(A \6/
b da
}
s/^\([^]*\)i\(i*[^]*\)\(.\)\([^]*[^]*\)\([^]*[^]*\)\([^]*\)/\1\2\4 \\([^ (|;#][^ |;]*\\)\5(A \6/
b da
}
# a variable is left: no lambda binds it
//b dx
# the levels of a node token: \PS\LEVELS (none without parameters)
/^[^]*[^]*[^]*[^]*/s///g
:dv
s/\([^]*[^]*[^]*\([^]*\)\([^]*\)\)/\\\\\3\\\\\2\1/
t dv
s/^\([^]*\)\([^]*\)[^]*\([^]*\)[^]*[^]*\([^]*\)\(.*\)$/s\/^en|\1;[dw][uhD]|\\([(A ]*\\)\4\1\3 \/D\5wh|\\1\2\//
s//\\/g
s//\\./g
p
s/.*/t nd/p
:dx
g
s/\(.*\){D [^}]*}/\1/
b rd
}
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
