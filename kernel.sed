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

# ----------------------------------------------------------- declarations --
# decl|KIND|NAME|:u:v|TYPE|VALUE;  (from parse.sed)
s/^decl|bad|\([^|;]*\)|.*/REJECT: malformed declaration \1/
t top
# iota rule (decl|iota|R|C|RHS;): trusted, like the rules Lean derives
s/^decl|iota|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{R \1|.*\)$/dI|\1|\2|\3;\4/
t top
s/^decl|iota|\([^|;]*\)|.*/REJECT: \1 is not a recursor/
t top
s/^dI|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{a \2|.*\)$/dJ|\1|\2|\3;\4/
t top
s/^dI|[^|;]*|\([^|;]*\)|.*/REJECT: \1 is not a declared constant/
t top
s/^dJ|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{a \1|\([^|}]*\)|.*\)$/pc|\5|\3;sc|ck|n||||\3;dr;ok|{r \1|\2|\3};\4/
t top
s/^decl|[a-z]*|\([^|;]*\)|.*{[adtR] \1|.*/REJECT: \1 is already declared/
t top
s/^decl|[a-z]*|[^|;]*|[^|;]*:\([^:|;]*\)[^|;]*:\1[:|].*/REJECT: universe parameter \1 twice/
t top
s/^decl|axiom|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|;/pc|\2|\3;sc|ck|n||||\3;dr;ty|\3;ds;ok|{a \1|\2|\3|};/
t top
s/^decl|recursor|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3;sc|ck|n||||\3;dr;ty|\3;ds;ok|{a \1|\2|\3|}{R \1|\4|\5};/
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
