# Sedno 2, pre: what the environment answers for a constant, for the
# pages of nodes.  Run with -n on the rules of the environment (env0, env1:
#   s/^en|NAME;/F{o ..}{h ..}{a NAME|PARAMS|TYPE|..}..;/   and  t nd ).
# For each such rule whose first entry behind {o} and {h} is {a..}, {d..} or
# {t..} of the same NAME, one line
#   NAME^Ak|PARAMS|TYPE       (^A is \001)
# with k when the answer holds no definition and no recursor ({d , {R ),
# else u.  PARAMS and TYPE stand as in the rule (a replacement: what a page
# of nodes needs too).  A name that either side writes with a backslash is
# left out.  pre (sedno-export) puts these beside the leaf records of the
# pages,  D=pl|NAME:LEVELS ;  becomes  D=pK|NAME:LEVELS ;k|PARAMS|TYPE ,
# by the names (sort and join only put lines side by side), and the kernel
# (yp in fast.parts) takes the type from the record, and for k the constant
# under wh as its own value, where it would have asked the environment and
# got this answer.  Only in an export that is in order ("ordered"): else
# the place of each answer is tested, which the record skips.
/^s\/^en|[^;]*;\/F/!d
h
s/^s\/^en|\([^;]*\);\/F.*$/\1/
s/\\\././g
/\\/d
x
s/^s\/^en|[^;]*;\/F\(.*\);\/$/\1/
/{[dR] /!s/^/k/
/^{/s/^/u/
t a
:a
s/^\(.\)\({[oh] [^}]*}\)*{[adt] \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|.*$/\3\
\1|\4|\5/
t b
d
:b
x
G
/^\([^\n]*\)\n\1\n/!d
s/^\([^\n]*\)\n[^\n]*\n/\1/
p
