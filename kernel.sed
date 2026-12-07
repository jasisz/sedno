# Sedno kernel: a Lean-style type checker as one list of string rewrite rules.
#
# Input: one line   FRAMES~@COUNTER~ENV
#   FRAMES   a stack of tasks, top first, each ended by ';' (fields split by '|')
#   COUNTER  the next fresh free variable, @ followed by i's
#   ENV      {a N|PS|T|} axiom, {d N|PS|T|V} definition, {t N|PS|T|V} theorem,
#            {R N|PFX|PP} recursor: PFX has one '(A ' per argument before the
#            major premise, PP one per constructor parameter,
#            {r N|C|RHS} iota rule, {x @i|T} free variable of the local context.
#            PS lists universe parameters as :u:v
# Output: 'ACCEPT {entry}' or 'REJECT: reason'.
#
# Terms are Polish notation, every token followed by one space:
#   (A f a   application        (L T b   lambda        (P T b   pi
#   (Z T v b let                !L       Sort L
#   #i..     bound variable, de Bruijn index in unary (# = 0, #ii = 2)
#   @i..     free variable      N:L1:L2  constant N at universe levels L1 L2
# Levels: 0, s<L> succ, m<L,L> max, i<L,L> imax, 'u' parameter u.
# Every node has a fixed arity, so the closing parentheses carry no information
# and are dropped.  A finished task leaves its result as a frame '=VALUE;' for
# the task under it.  Every rule is tried in order; after any rule fires we jump
# back to the top.  The line stops changing when the check is over.

:top

# ---------------------------------------------------------------- scanner --
# sc|MODE|SLOTS|DEPTH|ARG|OUT|IN;  walks IN one token at a time into OUT.
# SLOTS is a stack of places still to fill: n plain, b under one more binder,
# u leaves a binder.  DEPTH (i's) counts the binders around the current token.
# Modes: sp split off the first term (returns =FIRST|REST;)
#        in replace #DEPTH by the closed term ARG, lower looser indices by one
#        ab replace the free variable ARG by #DEPTH
#        ck check the input: known tokens only, no loose bound variable.

# leave a binder
s/^sc|\([a-z]*\)|u\([nbu]*\)|i\(i*\)|/sc|\1|\2|\3|/
t top
# enter a binder: the slot becomes plain, a 'u' below remembers to leave it
s/^sc|\([a-z]*\)|b\([nbu]*\)|\(i*\)|/sc|\1|nu\2|\3i|/
t top
# all slots filled: split returns both parts, the other modes need IN empty
s/^sc|sp||[^|]*|[^|]*|\([^|;]*\)|\([^|;]*\);/=\1|\2;/
t top
s/^sc|[a-z]*||[^|]*|[^|]*|\([^|;]*\)|;/=\1;/
t top
s/^sc|[a-z]*||.*/REJECT: malformed term (extra tokens)/
t top
s/^sc|[a-z]*|n[nbu]*|[^|]*|[^|]*|[^|;]*|;.*/REJECT: malformed term (missing subterm)/
t top
# a node fills its slot and opens slots for its children
s/^sc|\([a-z]*\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|(A /sc|\1|nn\2|\3|\4|\5(A |/
t top
s/^sc|\([a-z]*\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|(\([LP]\) /sc|\1|nb\2|\3|\4|\5(\6 |/
t top
s/^sc|\([a-z]*\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|(Z /sc|\1|nnb\2|\3|\4|\5(Z |/
t top
# instantiate: #DEPTH is the variable being replaced
s/^sc|in|n\([nbu]*\)|\(i*\)|\([^|]*\)|\([^|;]*\)|#\2 /sc|in|\1|\2|\3|\4\3|/
t top
# instantiate: an index pointing past the removed binder drops by one
s/^sc|in|n\([nbu]*\)|\(i*\)|\([^|]*\)|\([^|;]*\)|#\2i\(i*\) /sc|in|\1|\2|\3|\4#\2\5 |/
t top
# abstract: the free variable becomes #DEPTH
s/^sc|ab|n\([nbu]*\)|\(i*\)|\([^|]*\)|\([^|;]*\)|\3/sc|ab|\1|\2|\3|\4#\2 |/
t top
# check: an index not below the depth points outside the term
s/^sc|ck|n[nbu]*|\(i*\)|[^|]*|[^|;]*|#\1.*/REJECT: loose bound variable/
t top
# check: accepted token shapes (sort, bound variable, constant with levels)
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\(!['<>,0-9A-Za-z_.]* \)/sc|ck|\1|\2|\3|\4\5|/
t top
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\(#i* \)/sc|ck|\1|\2|\3|\4\5|/
t top
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([A-Za-z_][A-Za-z0-9_.]*\(:['<>,0-9A-Za-z_.]*\)* \)/sc|ck|\1|\2|\3|\4\5|/
t top
# any other atom is copied as it is
s/^sc|\([^c][a-z]\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^ (|;][^ |;]* \)/sc|\1|\2|\3|\4|\5\6|/
t top
s/^sc|.*/REJECT: malformed term (bad token)/
t top

# ------------------------------------------------------ universe parameters --
# ui|:u:v|:L1:L2|TERM;  returns =TERM with u:=L1, v:=L2 (all at once).
# The levels put in are written with " instead of ', so a later parameter
# never matches inside them; at the end every " turns back into '.
s/^\(ui|[^|]*|[^|']*\)'/\1"/
t top
s/^ui|:\([^:|]*\)\([^|]*\)|:\([^:|]*\)\([^|]*\)|\([^;]*\)'\1'/ui|:\1\2|:\3\4|\5\3/
t top
s/^ui|:[^:|]*\([^|]*\)|:[^:|]*\([^|]*\)|/ui|\1|\2|/
t top
/^ui|||/{
s/^ui|||\([^;]*\);/=\1;/
y/"/'/
b top
}
s/^ui|.*/REJECT: wrong number of universe levels/
t top

# --------------------------------------------------------- universe levels --
# le|A|B;  vanishes when A <= B for every value of the parameters.
# First each level becomes a list [a b ..] meaning max a b ..; an atom is _
# (zero) or 'u', followed by one + per succ.  Then imax is resolved: imax a b
# is max a b if b is never zero, 0 if b is zero, and otherwise we split on a
# parameter u in b: once u := 0, once u := u+1.  Finally A <= B holds iff every
# atom of A is below some atom of B.
s/^\(le[^;]*[|<,]\)0/\1[_]/
t top
s/^\(le[^;]*[|<,]\)\('[^']*'\)/\1[\2]/
t top
# succ: add one + to every atom, % walks through the list
s/^\(le|[^;]*\)s<\[\([^]]*\)\]>/\1[%\2]/
t top
s/^\(le|[^;]*\)%\([^] %]*\) /\1\2+ %/
t top
s/^\(le|[^;]*\)%\([^] %]*\)\]/\1\2+]/
t top
s/^\(le|[^;]*\)m<\[\([^]]*\)\],\[\([^]]*\)\]>/\1[\2 \3]/
t top
s/^\(le|[^;]*\)i<\[\([^]]*\)\],\[\([^]]*+[^]]*\)\]>/\1[\2 \3]/
t top
s/^\(le|[^;]*\)i<\[[^]]*\],\[_\( _\)*\]>/\1[_]/
t top
# imax over a parameter that may be zero: two cases
s/^le|\([^;]*i<\[[^]]*\],\[[^]+']*'\([^']*\)'[^;]*\);/lz|\2|\1;lx|\2|\1;/
t top
s/^lz|\([^|]*\)|\([^;]*\)'\1'/lz|\1|\2_/
t top
s/^lz|[^|]*|/le|/
t top
s/^lx|\([^|]*\)|\([^;]*\)'\1'/lx|\1|\2"\1"+/
t top
s/^lx|[^|]*|/ly|/
t top
s/^ly|\([^;]*\)"/ly|\1'/
t top
s/^ly|/le|/
t top
# compare: drop each atom of A that some atom of B bounds (the first atom of
# A ends at a space or at ']', so its + count is all of it)
s/^le|\[_\(+*\)\]|\(\[[^]]*[^]+ ]\1[^]]*\]\);/le|[]|\2;/
t top
s/^le|\[_\(+*\) \([^]]*\)\]|\(\[[^]]*[^]+ ]\1[^]]*\]\);/le|[\2]|\3;/
t top
s/^le|\['\([^']*\)'\(+*\)\]|\(\[[^]]*'\1'\2[^]]*\]\);/le|[]|\3;/
t top
s/^le|\['\([^']*\)'\(+*\) \([^]]*\)\]|\(\[[^]]*'\1'\2[^]]*\]\);/le|[\3]|\4;/
t top
s/^le|\[\]|[^;]*;//
t top
s/^le|\([^|;]*\)|\([^;]*\);.*/REJECT: universe level constraint fails, \1 <= \2/
t top
# lq|:A1:A2|:B1:B2;  equal level lists
s/^lq|:\([^:|]*\)\([^|]*\)|:\([^:|]*\)\([^|;]*\);/le|\1|\3;le|\3|\1;lq|\2|\4;/
t top
s/^lq||;//
t top
s/^lq|.*/REJECT: wrong number of universe levels/
t top

# ------------------------------------------------------------------- whnf --
# wh|TERM;  returns =TERM';  reduced until its head is stuck.
# A head redex sits after the leading '(A ' tokens (the spine).

# beta: (A (L T B a  ->  B[a]      (bt/bb/ba split T, B, a; bw rebuilds)
s/^wh|\(\((A \)*\)(A (L \([^;]*\);/sc|sp|n||||\3;bt|\1;/
t top
s/^=[^|;]*|\([^|;]*\);bt|\([^|;]*\);/sc|sp|n||||\1;bb|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);bb|\([^|;]*\);/sc|sp|n||||\2;ba|\3|\1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ba|\([^|;]*\)|\([^|;]*\);/sc|in|n||\1||\4;bw|\3|\2;/
t top
s/^=\([^|;]*\);bw|\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
t top
# zeta: (Z T v B  ->  B[v]
s/^wh|\(\((A \)*\)(Z \([^;]*\);/sc|sp|n||||\3;zt|\1;/
t top
s/^=[^|;]*|\([^|;]*\);zt|\([^|;]*\);/sc|sp|n||||\1;zv|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);zv|\([^|;]*\);/sc|sp|n||||\2;zb|\3|\1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);zb|\([^|;]*\)|\([^|;]*\);/sc|in|n||\4||\1;bw|\3|\2;/
t top
# iota: head is a recursor R; collect the arguments before the major premise
# ia|SPINE|TODO|R:LEVELS|ARGS|REST|ORIG   (TODO: one '(A ' per argument to take)
s/^wh|\(\((A \)*\)\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* \([^;]*\);\(.*{R \3|\([^|}]*\)|.*\)$/ia|\1|\7|\3\4||\5|\1\3\4 \5;\6/
t top
s/^ia|(A \([^|]*\)|(A \([^|]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\5;ib|\1|\2|\3|\4|\6;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ib|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ia|\3|\4|\5|\6\1|\2|\7;/
t top
# now the major premise: split it off and reduce it
s/^ia|(A \([^|]*\)||\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\4;ic|\1|\2|\3|\5;/
t top
# too few arguments: stuck
s/^ia|[^;]*|\([^|;]*\);/=\1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ic|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\1;id|\4|\3|\5|\2|\6;/
t top
# major reduced to constructor C applied to ARGS: look up the rule {r R|C|RHS}
# ie|C's spine|C's args|RHS|R's levels
s/^=\(\((A \)*\)\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\);id|\([^:|;]*\)\(:[^|;]*\)*|\(.*{r \6|\3|\([^}]*\)}.*\)$/ie|\1|\5|\9|\7;id|\6\7|\8/
t top
# C's first arguments are the inductive's parameters, not fields: drop them
# ip|PARAMS TO DROP|C's spine|C's args|RHS|R's levels;ix|R's spine prefix;
s/^ie|\([^;]*\);id|\([^:|;]*\)\([:|][^;]*\);\(.*{R \2|\([^|}]*\)|\([^}]*\)}.*\)$/ip|\6|\1;ix|\5;id|\2\3;\4/
t top
s/^ip|(A \([^|]*\)|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\3;iq|\1|\2|\4|\5;/
t top
s/^=[^|;]*|\([^|;]*\);iq|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ip|\2|\3|\1|\4|\5;/
t top
# instantiate the rule at R's levels
s/^ip||\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);ix|\([^|;]*\);id|\([^:|;]*\)\([:|][^;]*\);\(.*{a \6|\([^|}]*\)|.*\)$/ui|\9|\4|\3;if|\1|\2|\5;id|\6\7;\8/
t top
# result: RHS applied to the arguments before the major, then to the fields
s/^=\([^|;]*\);if|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);id|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/wh|\5\4\2\1\6\3\7;/
t top
# major is not a constructor: stuck
s/^=[^;]*;id|[^;]*|\([^|;]*\);/=\1;/
t top
# delta: unfold a definition at the head, at the given levels
s/^wh|\(\((A \)*\)\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* \([^;]*\);\(.*{d \3|\([^|}]*\)|[^|}]*|\([^}]*\)}.*\)$/ui|\7|\4|\8;dw|\1|\5;\6/
t top
s/^=\([^|;]*\);dw|\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
t top
# nothing applies: weak head normal form
s/^wh|\([^;]*\);/=\1;/
t top

# ------------------------------------------------------ definitional equality
# eq|S|T;  vanishes when S and T are definitionally equal, else REJECT.
s/^eq|\([^|;]*\)|\1;//
t top
s/^eq|\([^|;]*\)|\([^|;]*\);/wh|\1;e1|\2;/
t top
s/^=\([^|;]*\);e1|\([^|;]*\);/wh|\2;e2|\1;/
t top
s/^=\([^|;]*\);e2|\([^|;]*\);/ew|\2|\1;/
t top
# ew|S|T;  both in whnf
s/^ew|\([^|;]*\)|\1;//
t top
# two sorts: levels equal, that is <= both ways
s/^ew|!\([^ |;]*\) |!\([^ |;]*\) ;/le|\1|\2;le|\2|\1;/
t top
# one constant at two lists of levels
s/^ew|\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\) |\1\(:[^ |;]*\) ;/lq|\2|\3;/
t top
# two binders of one kind: equal domains, and bodies equal at a fresh variable
s/^ew|(\([LP]\) \([^|;]*\)|(\1 \([^|;]*\);/sc|sp|n||||\2;eb|\3;/
t top
s/^=\([^|;]*\)|\([^|;]*\);eb|\([^|;]*\);/sc|sp|n||||\3;ec|\1|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ec|\([^|;]*\)|\([^|;]*\);/eq|\3|\1;ed|\4|\2;/
t top
s/^ed|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@i*\)~/sc|in|n||\4 ||\1;ef|\4 |\2;\3~\4i~/
t top
s/^=\([^|;]*\);ef|\([^|;]*\)|\([^|;]*\);/sc|in|n||\2||\3;eg|\1;/
t top
s/^=\([^|;]*\);eg|\([^|;]*\);/eq|\2|\1;/
t top
# two stuck applications: equal functions and equal arguments
s/^ew|(A \([^|;]*\)|(A \([^|;]*\);/sc|sp|n||||\1;ea|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ea|\([^|;]*\);/sc|sp|n||||\3;eh|\1|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);eh|\([^|;]*\)|\([^|;]*\);/eq|\3|\1;eq|\4|\2;/
t top
s/^ew|\([^|;]*\)|\([^|;]*\);.*/REJECT: not definitionally equal: `\1` =?= `\2`/
t top

# --------------------------------------------------------- type inference --
# ty|TERM;  returns =TYPE;
# Sort u : Sort (succ u)
s/^ty|!\([^ |;]*\) ;/=!s<\1> ;/
t top
# free variable: its type is in the local context
s/^ty|\(@i*\) ;\(.*{x \1|\([^}]*\)}.*\)$/=\3;\2/
t top
# constant: its type from the environment, at the given levels
s/^ty|\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* ;\(.*{[adt] \1|\([^|}]*\)|\([^|}]*\)|.*\)$/ui|\4|\2|\5;\3/
t top
s/^ty|\([^ (|;][^ |;]*\) ;.*/REJECT: unknown constant \1/
t top
# application f a: f : (P D B), a : D' with D' == D, then f a : B[a]
s/^ty|(A \([^;]*\);/sc|sp|n||||\1;ta;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ta;/ty|\1;tb|\2;/
t top
s/^=\([^|;]*\);tb|/wh|\1;tc|/
t top
s/^=(P \([^|;]*\);tc|\([^|;]*\);/sc|sp|n||||\1;td|\2;/
t top
s/^=\([^|;]*\);tc|.*/REJECT: function expected, its type is `\1`/
t top
s/^=\([^|;]*\)|\([^|;]*\);td|\([^|;]*\);/ty|\3;te|\1|\2|\3;/
t top
s/^=\([^|;]*\);te|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/eq|\1|\2;sc|in|n||\4||\3;/
t top
# lambda (L T B): T a type, B at a fresh x : T has type U, then (P T U[x:=#0])
s/^ty|(L \([^;]*\);/sc|sp|n||||\1;tl;/
t top
s/^=\([^|;]*\)|\([^|;]*\);tl;/ty|\1;tm|\1|\2;/
t top
s/^=\([^|;]*\);tm|/wh|\1;tn|/
t top
s/^=![^ |;]* ;tn|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@i*\)~\(.*\)$/sc|in|n||\4 ||\2;to|\1|\4 ;\3~\4i~\5{x \4|\1}/
t top
s/^=\([^|;]*\);tn|.*/REJECT: type expected, got `\1`/
t top
s/^=\([^|;]*\);to|\([^|;]*\)|\([^|;]*\);/ty|\1;tp|\2|\3;/
t top
s/^=\([^|;]*\);tp|\([^|;]*\)|\([^|;]*\);/sc|ab|n||\3||\1;tq|\2;/
t top
s/^=\([^|;]*\);tq|\([^|;]*\);/=(P \2\1;/
t top
# pi (P T B): T : Sort u, B at a fresh x : T has type Sort v, then Sort imax u v
s/^ty|(P \([^;]*\);/sc|sp|n||||\1;pa;/
t top
s/^=\([^|;]*\)|\([^|;]*\);pa;/ty|\1;pb|\1|\2;/
t top
s/^=\([^|;]*\);pb|/wh|\1;pc|/
t top
s/^=!\([^ |;]*\) ;pc|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@i*\)~\(.*\)$/sc|in|n||\5 ||\3;pd|\1;\4~\5i~\6{x \5|\2}/
t top
s/^=\([^|;]*\);pc|.*/REJECT: type expected, got `\1`/
t top
s/^=\([^|;]*\);pd|/ty|\1;pe|/
t top
s/^=\([^|;]*\);pe|/wh|\1;pf|/
t top
s/^=!\([^ |;]*\) ;pf|\([^|;]*\);/=!i<\2,\1> ;/
t top
s/^=\([^|;]*\);pf|.*/REJECT: type expected, got `\1`/
t top
# let (Z T v B): T a type, v : T, then the type of B[v]
s/^ty|(Z \([^;]*\);/sc|sp|n||||\1;za;/
t top
s/^=\([^|;]*\)|\([^|;]*\);za;/sc|sp|n||||\2;zc|\1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);zc|\([^|;]*\);/ty|\3;zd|\3|\1|\2;/
t top
s/^=\([^|;]*\);zd|/wh|\1;ze|/
t top
s/^=![^ |;]* ;ze|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ty|\2;zf|\1|\2|\3;/
t top
s/^=\([^|;]*\);ze|.*/REJECT: type expected, got `\1`/
t top
s/^=\([^|;]*\);zf|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/eq|\1|\2;sc|in|n||\3||\4;zg;/
t top
s/^=\([^|;]*\);zg;/ty|\1;/
t top

# ------------------------------------------------------- building blocks --
# tw|N|FVS|TERM;  open N leading Pis (N: i's, or * for all) with fresh free
# variables, recording their types; returns =FVS|BODY;
s/^tw|i\(i*\)|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\3;tf|\1|\2;/
t top
s/^tw|\*|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\2;tf|*|\1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);tf|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@i*\)~\(.*\)$/sc|in|n||\6 ||\2;tg|\3|\4\6 ;\5~\6i~\7{x \6|\1}/
t top
s/^=\([^|;]*\);tg|\([^|;]*\)|\([^|;]*\);/tw|\2|\3|\1;/
t top
s/^tw|\**|\([^|;]*\)|\([^|;]*\);/=\1|\2;/
t top
s/^tw|.*/REJECT: fewer binders than parameters/
t top
# mk|K|FVS|BODY;  bind the free variables FVS around BODY (the last one
# innermost) with K = P (pi) or L (lambda); returns =TERM;
s/^mk|\([PL]\)|\([^|;]*\)\(@i*\) |\([^|;]*\);\(.*{x \3|\([^}]*\)}.*\)$/sc|ab|n||\3 ||\4;ml|\1|\2|\6;\5/
t top
s/^=\([^|;]*\);ml|\([PL]\)|\([^|;]*\)|\([^|;]*\);/mk|\2|\3|(\2 \4\1;/
t top
s/^mk|[PL]||\([^|;]*\);/=\1;/
t top
# ap|PFX|COUNT|F|ARGS;  F applied to ARGS: one '(A ' per token of COUNT
s/^ap|\([^|]*\)|[^ |;]* \([^|;]*\)|/ap|\1(A |\2|/
t top
s/^ap|\([^|;]*\)||\([^|;]*\)|\([^|;]*\);/=\1\2\3;/
t top
# oc|I|TEXT;  TEXT must not mention the constant I
s/^oc|\([^|;]*\)|\([^|;]* \)\{0,1\}\1[ :].*/REJECT: \1 occurs where it may not/
t top
s/^oc|[^;]*;//
t top
# nz|LEVEL;  =N; if the level is never zero, =Z; if it may be (as Lean's
# is_not_zero: succ, max with such an arm, imax with such a second argument)
s/^\(nz|[^;]*\)'[^']*'/\1Z/
t top
s/^\(nz|[^;]*\)0/\1Z/
t top
s/^\(nz|[^;]*\)s<[NZ]>/\1N/
t top
s/^\(nz|[^;]*\)m<N,[NZ]>/\1N/
t top
s/^\(nz|[^;]*\)m<Z,\([NZ]\)>/\1\2/
t top
s/^\(nz|[^;]*\)i<[NZ],\([NZ]\)>/\1\2/
t top
s/^nz|\([NZ]\);/=\1;/
t top

# ------------------------------------------------------------- inductives --
# decl|inductive|I|:u|TYPE|$c1 T1 $c2 T2 |#PARAMS;   as Lean's kernel does it:
# check the type and the constructors, then generate the recursor I.rec and
# its iota rules.  Working state lives in tags {_x ...} after the environment:
#   _n I  _s :u  _t TYPE  _v :'u' (levels of I)  _p params  _i indices
#   _u result level  _c c|fields|result indices  _r f|ys|indices (recursive
#   field f : ys -> I .. indices)  _z f (field in Prop)  _E L/S large or small
#   elimination  _R/_W/_S levels, level list and motive sort of the recursor
#   _T major  _A indices+major  _m motive  _k c|minor|ihs  _Q c|rule
s/^dN|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|#\(i*\);/pc|\2|\3\4;iX|\1|\4;sc|ck|n||||\3;dr;iY|\4;ty|\3;ds;iA|\1|\2|\5|\3;iC|\1|\4;iE|\1;iM|\1;iB|\1|\4;iR|\1|\4;iK|\1|\4;kK|\1|\4;/
t top
# names: I.rec and the constructors must be new and distinct
s/^iX|\([^|;]*\)|[^;]*;.*{[adtR] \1\.rec|.*/REJECT: \1.rec is already declared/
t top
s/^iX|[^|;]*|\$\([^ ]*\) [^$|;]*\([^;]*\);.*{[adtR] \1|.*/REJECT: \1 is already declared/
t top
s/^iX|\([^|;]*\)|\$\1 .*/REJECT: a constructor named like its type/
t top
s/^iX|[^|;]*|\$\([^ ]*\) [^$|;]*[^;]*\$\1 .*/REJECT: constructor \1 twice/
t top
s/^iX|\([^|;]*\)|\$[^ ]* [^$|;]*\([^|;]*\);/iX|\1|\2;/
t top
s/^iX|[^|;]*|;//
t top
# input check of every constructor type
s/^iY|\$[^ ]* \([^$|;]*\)\([^;]*\);/sc|ck|n||||\1;dr;iY|\2;/
t top
s/^iY|;//
t top
# I becomes a constant (for the constructor types); open its parameters and
# indices; the rest must reduce to a sort, the result level
s/^iA|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*\)$/iv|\2|;tw|\3||\4;iT;\5{a \1|\2|\4|}{_n \1}{_s \2}{_t \4}/
t top
s/^iv|:\([^:|]*\)\([^|;]*\)|\([^;]*\);/iv|\2|\3:'\1';/
t top
s/^iv||\([^;]*\);\(.*\)$/\2{_v \1}/
t top
s/^=\([^|;]*\)|\([^|;]*\);iT;/tw|*||\2;iU|\1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);iU|\([^|;]*\);/wh|\2;iW|\3|\1;/
t top
s/^=!\([^ |;]*\) ;iW|\([^|;]*\)|\([^|;]*\);\(.*\)$/\4{_p \2}{_i \3}{_u \1}/
t top
s/^=\([^|;]*\);iW|.*/REJECT: an inductive type must end in a sort, not `\1`/
t top

# each constructor c : T.  T is a type; its first binders are the parameters
# (defeq to I's, and opened with I's parameter variables); then the fields
s/^iC|\([^|;]*\)|\$\([^ ]*\) \([^$|;]*\)\([^;]*\);\(.*{_p \([^}]*\)}.*\)$/ty|\3;ds;cp|\2|\6|\3;iC|\1|\4;\5/
t top
s/^iC|[^|;]*|;//
t top
s/^cp|\([^|;]*\)|\(@i*\) \([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\4;cq|\1|\2|\3;/
t top
s/^=\([^|;]*\)|\([^|;]*\);cq|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{x \4|\([^}]*\)}.*\)$/eq|\1|\7;sc|in|n||\4 ||\2;cr|\3|\5;\6/
t top
s/^=\([^|;]*\);cr|\([^|;]*\)|\([^|;]*\);/cp|\2|\3|\1;/
t top
s/^cp|\([^|;]*\)||\([^|;]*\);/tw|*||\2;cs|\1;/
t top
s/^cp|\([^|;]*\)|.*/REJECT: constructor \1 does not take the parameters of its type/
t top
# the result must be I (at its own levels) applied to the parameters, then to
# indices that do not mention I
s/^=\([^|;]*\)|\([^|;]*\);cs|\([^|;]*\);\(.*{_n \([^}]*\)}.*{_v \([^}]*\)}.*{_p \([^}]*\)}{_i \([^}]*\)}.*\)$/ap||\7\8|\5\6 |\7;rr|\3|\1|\2;\4/
t top
s/^=\([^|;]*\);rr|\([^|;]*\)|\([^|;]*\)|\1\([^|;]*\);\(.*{_n \([^}]*\)}.*{_i \([^}]*\)}.*\)$/oc|\6|\4;rs|\7|\4;fl|\2|\3;\5{_c \2|\3|\4}/
t top
s/^=[^;]*;rr|\([^|;]*\)|.*/REJECT: constructor \1 must return its type applied to the parameters/
t top
# rs|COUNT|TERMS;  exactly as many terms as COUNT has tokens
s/^rs|[^ |;]* \([^|;]*\)|\([^|;]*\);/sc|sp|n||||\2;ru|\1;/
t top
s/^=[^|;]*|\([^|;]*\);ru|\([^|;]*\);/rs|\2|\1;/
t top
s/^rs||;//
t top
s/^rs|.*/REJECT: wrong number of indices/
t top
# each field f : F.  F's sort must fit under the result level (unless I is
# a Prop); a field in Prop is noted; then positivity
s/^fl|\([^|;]*\)|\(@i*\) \([^|;]*\);\(.*{x \2|\([^}]*\)}.*\)$/ty|\5;fu|\2;po|\2||\5;fl|\1|\3;\4/
t top
s/^fl|[^|;]*|;//
t top
s/^=\([^|;]*\);fu|/wh|\1;fv|/
t top
s/^=!0 ;fv|\([^|;]*\);\(.*\)$/\2{_z \1}/
t top
s/^=![^ |;]* ;fv|[^|;]*;\(.*{_u 0}.*\)$/\1/
t top
s/^=!\([^ |;]*\) ;fv|[^|;]*;\(.*{_u \([^}]*\)}.*\)$/le|\1|\3;\2/
t top
# po|f|YS|F;  strict positivity of field f.  After whnf: a Pi must not have I
# in its domain and is opened (ys); where I occurs it must be I applied to the
# parameters and indices free of I, and f is recursive: {_r f|ys|indices}
s/^po|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\3;pw|\1|\2;/
t top
s/^=\([^|;]*\);pw|\([^|;]*\)|\([^|;]*\);\(.*{_n \([^}]*\)}.*\)$/px|\5|\2|\3|\1;\4/
t top
s/^px|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\4;py|\1|\2|\3;/
t top
s/^=\([^|;]*\)|\([^|;]*\);py|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@i*\)~\(.*\)$/oc|\3|\1;sc|in|n||\7 ||\2;pz|\4|\5\7 ;\6~\7i~\8{x \7|\1}/
t top
s/^=\([^|;]*\);pz|\([^|;]*\)|\([^|;]*\);/po|\2|\3|\1;/
t top
s/^px|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(\([^|;]* \)\{0,1\}\1[ :][^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}{_i \([^}]*\)}.*\)$/ap||\8\9|\1\7 |\8;pq|\2|\3|\4;\6/
t top
s/^=\([^|;]*\);pq|\([^|;]*\)|\([^|;]*\)|\1\([^|;]*\);\(.*{_n \([^}]*\)}.*{_i \([^}]*\)}.*\)$/oc|\6|\4;rs|\7|\4;\5{_r \2|\3|\4}/
t top
s/^=[^;]*;pq|.*/REJECT: non-positive occurrence of the inductive type/
t top
s/^px|[^;]*;//
t top

# elimination: into any sort if the result level is never zero; else only
# into Prop, unless I has no constructor, or one whose every field is in
# Prop or appears among its result indices (Lean's elim_only_at_universe_zero)
s/^iE|[^;]*;\(.*{_u \([^}]*\)}.*\)$/nz|\2;iF;\1/
t top
s/^=N;iF;\(.*\)$/\1{_E L}/
t top
s/^=Z;iF;\(.*{_c [^}]*}.*{_c .*\)$/\1{_E S}/
t top
s/^=Z;iF;\(.*{_c [^|}]*|\([^|}]*\)|\([^}]*\)}.*\)$/iG|\2|\3;\1/
t top
s/^=Z;iF;\(.*\)$/\1{_E L}/
t top
s/^iG|\(@i*\) \([^|;]*\)|\([^|;]*\);\(.*{_z \1}.*\)$/iG|\2|\3;\4/
t top
s/^iG|\(@i*\) \([^|;]*\)|\(\([^|;]* \)\{0,1\}\1 [^|;]*\);/iG|\2|\3;/
t top
s/^iG||[^;]*;\(.*\)$/\1{_E L}/
t top
s/^iG|[^;]*;\(.*\)$/\1{_E S}/
t top

# the recursor's universes: large elimination adds a fresh parameter r
s/^iM|\([^|;]*\);\(.*{_E L}.*\)$/iN|r;\2/
t top
s/^iN|\([^|;]*\);\(.*{_s [^}]*:\1[:}].*\)$/iN|\1_;\2/
t top
s/^iN|\([^|;]*\);\(.*{_s \([^}]*\)}.*{_v \([^}]*\)}.*\)$/iO;\2{_R :\1\3}{_W :'\1'\4}{_S !'\1' }/
t top
s/^iM|\([^|;]*\);\(.*{_s \([^}]*\)}.*{_v \([^}]*\)}.*\)$/iO;\2{_R \3}{_W \4}{_S !0 }/
t top
# major t : I params indices; motive m : (indices) -> (t) -> Sort
s/^iO;\(.*{_n \([^}]*\)}.*{_v \([^}]*\)}.*{_p \([^}]*\)}{_i \([^}]*\)}.*\)$/ap||\4\5|\2\3 |\4\5;iP;\1/
t top
s/^=\([^|;]*\);iP;\([^~]*\)~\(@i*\)~\(.*{_i \([^}]*\)}.*{_S \([^}]*\)}.*\)$/mk|P|\5\3 |\6;iQ;\2~\3i~\4{x \3|\1}{_T \3}{_A \5\3 }/
t top
s/^=\([^|;]*\);iQ;\([^~]*\)~\(@i*\)~\(.*\)$/\2~\3i~\4{x \3|\1}{_m \3}/
t top

# minor premise of each constructor c with fields fs: for each recursive
# field f : ys -> I .. js an ih : ys -> motive js (f ys); then
# minor : fs -> ihs -> motive (c's indices) (c params fs)
s/^iB|\([^|;]*\)|\$\([^ ]*\) [^$|;]*\([^;]*\);\(.*{_c \2|\([^|}]*\)|[^}]*}.*\)$/ih|\2|\5|;iB|\1|\3;\4/
t top
s/^iB|[^|;]*|;//
t top
s/^ih|\([^|;]*\)|\(@i*\) \([^|;]*\)|\([^|;]*\);\(.*{_r \2|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\6|\2 |\6;iI|\1|\2|\3|\4|\6|\7;\5/
t top
s/^=\([^|;]*\);iI|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/iJ|\2|\3|\4|\5|\6|\7\1;/
t top
s/^iJ|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_A \([^}]*\)}.*{_m \([^}]*\)}.*\)$/ap||\8|\9 |\6;iL|\1|\2|\3|\4|\5;\7/
t top
s/^=\([^|;]*\);iL|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/mk|P|\6|\1;iV|\2|\3|\4|\5;/
t top
s/^=\([^|;]*\);iV|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@i*\)~\(.*\)$/ih|\2|\4|\5\7 ;\6~\7i~\8{x \7|\1}/
t top
s/^ih|\([^|;]*\)|@i* \([^|;]*\)|\([^|;]*\);/ih|\1|\2|\3;/
t top
s/^ih|\([^|;]*\)||\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_c \1|\([^|}]*\)|.*\)$/ap||\5\6|\1\4 |\5\6;iS|\1|\2;\3/
t top
s/^=\([^|;]*\);iS|\([^|;]*\)|\([^|;]*\);\(.*{_c \2|[^|}]*|\([^}]*\)}.*{_A \([^}]*\)}.*{_m \([^}]*\)}.*\)$/ap||\6|\7 |\5\1;iZ|\2|\3;\4/
t top
s/^=\([^|;]*\);iZ|\([^|;]*\)|\([^|;]*\);\(.*{_c \2|\([^|}]*\)|.*\)$/mk|P|\5\3|\1;jA|\2|\3;\4/
t top
s/^=\([^|;]*\);jA|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@i*\)~\(.*\)$/\4~\5i~\6{x \5|\1}{_k \2|\5 |\3}/
t top

# the recursor: I.rec : params -> motive -> minors -> indices -> (t : I ..)
#   -> motive indices t
s/^iR|\([^|;]*\)|\([^;]*\);/jm|\2|;jn|\1;/
t top
s/^jm|\$\([^ ]*\) [^$|;]*\([^|;]*\)|\([^;]*\);\(.*{_k \1|\([^|}]*\)|.*\)$/jm|\2|\3\5;\4/
t top
s/^jm||\([^;]*\);/=\1;/
t top
s/^=\([^|;]*\);jn|\([^|;]*\);\(.*{_p \([^}]*\)}.*{_W \([^}]*\)}.*{_A \([^}]*\)}.*{_m \([^}]*\)}.*\)$/ap||\6|\7 |\6;jo;\3{_H \4\7 \1}{_G \4\7 \1\6}{_F \2.rec\5}/
t top
s/^=\([^|;]*\);jo;\(.*{_H \([^}]*\)}{_G \([^}]*\)}.*\)$/mk|P|\4|\1;jp;\2/
t top
s/^=\([^|;]*\);jp;\(.*\)$/\2{_Y \1}/
t top
# iota rule of c: params motive minors indices fs => minor fs ihs, where the
# ih of a recursive field f is  fun ys => I.rec params motive minors js (f ys)
s/^iK|[^|;]*|\([^;]*\);/jr|\1;/
t top
s/^jr|\$\([^ ]*\) [^$|;]*\([^;]*\);\(.*{_c \1|\([^|}]*\)|.*\)$/jv|\1|\4|;jr|\2;\3/
t top
s/^jr|;//
t top
s/^jv|\([^|;]*\)|\(@i*\) \([^|;]*\)|\([^|;]*\);\(.*{_r \2|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\6|\2 |\6;jw|\1|\3|\4|\6|\7;\5/
t top
s/^=\([^|;]*\);jw|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_H \([^}]*\)}{_G \([^}]*\)}.*\)$/jx|\2|\3|\4|\5|\8\6\1;\7/
t top
s/^jx|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_G \([^}]*\)}{_F \([^}]*\)}.*\)$/ap||\7|\8 |\5;jy|\1|\2|\3|\4;\6/
t top
s/^=\([^|;]*\);jy|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/mk|L|\5|\1;jz|\2|\3|\4;/
t top
s/^=\([^|;]*\);jz|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/jv|\2|\3|\4\1;/
t top
s/^jv|\([^|;]*\)|@i* \([^|;]*\)|\([^|;]*\);/jv|\1|\2|\3;/
t top
s/^jv|\([^|;]*\)||\([^|;]*\);\(.*{_c \1|\([^|}]*\)|.*{_k \1|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\4\6|\5|\4\2;jb|\1;\3/
t top
s/^=\([^|;]*\);jb|\([^|;]*\);\(.*{_i \([^}]*\)}.*{_c \2|\([^|}]*\)|.*{_H \([^}]*\)}.*\)$/mk|L|\6\4\5|\1;jc|\2;\3/
t top
s/^=\([^|;]*\);jc|\([^|;]*\);\(.*\)$/\3{_Q \2|\1}/
t top

# the new declarations: I, its constructors, I.rec with its iota rules
s/^kK|\([^|;]*\)|\([^;]*\);\(.*{_p \([^}]*\)}.*{_H \([^}]*\)}.*\)$/ap||\4||;kA|\1|\2;\3/
t top
s/^=\([^|;]*\);kA|\([^|;]*\)|\([^;]*\);\(.*{_i \([^}]*\)}.*{_H \([^}]*\)}.*\)$/ap||\6\5||;kB|\2|\3|\1;\4/
t top
s/^=\([^|;]*\);kB|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_s \([^}]*\)}{_t \([^}]*\)}.*{_R \([^}]*\)}.*{_Y \([^}]*\)}.*\)$/kC|\2|\3|{a \2|\6|\7|}{I \2}\&{a \2.rec|\8|\9|}{R \2.rec|\1|\4};\5/
t top
s/^kC|\([^|;]*\)|\$\([^ ]*\) \([^$|;]*\)\([^|;]*\)|\([^&;]*\)&\([^;]*\);\(.*{_s \([^}]*\)}.*{_Q \2|\([^}]*\)}.*\)$/kC|\1|\4|\5{a \2|\8|\3|}{C \2|\1}\&\6{r \1.rec|\2|\9};\7/
t top
s/^kC|[^|;]*||\([^&;]*\)&\([^;]*\);/ok|\1\2;/
t top

# ----------------------------------------------------------- declarations --
# decl|KIND|NAME|:u:v|TYPE|VALUE;  (from parse.sed)
s/^decl|bad|\([^|;]*\)|.*/REJECT: malformed declaration \1/
t top
s/^decl|[a-z]*|\([^|;]*\)|.*{[adtR] \1|.*/REJECT: \1 is already declared/
t top
s/^decl|[a-z]*|[^|;]*|[^|;]*:\([^:|;]*\)[^|;]*:\1[:|].*/REJECT: universe parameter \1 twice/
t top
# an inductive declaration goes on to the inductive section above
s/^decl|inductive|/dN|/
t top
s/^decl|axiom|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|;/pc|\2|\3;sc|ck|n||||\3;dr;ty|\3;ds;ok|{a \1|\2|\3|};/
t top
s/^decl|def|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{d \1|\2|\3|\4};/
t top
s/^decl|theorem|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;dp;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
t top
# pc|:u:v|TEXT;  every universe parameter in TEXT must be declared
s/^pc|\([^|]*:\([^:|]*\)\)\(\(:[^|]*\)*\)|\([^;']*\)'\2'/pc|\1\3|\5/
t top
s/^pc|[^|]*|[^;']*;//
t top
s/^pc|[^|]*|[^;']*'\([^']*\)'.*/REJECT: undeclared universe parameter \1/
t top
# dr drops a value; ds: it must be a sort; dp: it must be Prop; dv: compare
s/^=[^;]*;dr;//
t top
s/^=\([^|;]*\);ds;/wh|\1;dt;/
t top
s/^=![^ |;]* ;dt;//
t top
s/^=\([^|;]*\);dt;.*/REJECT: type expected, got `\1`/
t top
s/^=\([^|;]*\);dp;/wh|\1;dq;/
t top
s/^=!\([^ |;]*\) ;dq;/le|\1|0;/
t top
s/^=\([^|;]*\);dq;.*/REJECT: a theorem must state a proposition, its type is `\1`/
t top
s/^=\([^|;]*\);dv|\([^|;]*\);/eq|\1|\2;/
t top
s/^ok|\([^;]*\);.*/ACCEPT \1/
t top
