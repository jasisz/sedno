# Sedno kernel: a Lean-style type checker as one list of string rewrite rules.
#
# Input: one line   FRAMES~@COUNTER~ENV
#   FRAMES   a stack of tasks, top first, each ended by ';' (fields split by '|')
#   COUNTER  the next fresh free variable, @ followed by i's
#   ENV      {a N|PS|T|} axiom, {d N|PS|T|V} definition, {t N|PS|T|V} theorem,
#            {R N|PFX|PP} recursor: PFX has one '(A ' per argument before the
#            major premise, PP one per constructor parameter,
#            {r N|C|RHS} iota rule, {x @i|T} free variable of the local context,
#            {S I|C|NP|NF} I is structure-like (one constructor C, no indices,
#            not recursive; NP and NF: one '(A ' per parameter / field),
#            {K N|I|C} recursor N of I has K-like reduction (C has no fields).
#            PS lists universe parameters as :u:v
# Output: 'ACCEPT {entry}' or 'REJECT: reason'.
#
# Terms are Polish notation, every token followed by one space:
#   (A f a   application        (L T b   lambda        (P T b   pi
#   (Z T v b let                !L       Sort L      (J I %i t  projection
#                                                       of field i (unary) of t
#   #i..     bound variable, de Bruijn index in unary (# = 0, #ii = 2)
#   @i..     free variable      N:L1:L2  constant N at universe levels L1 L2
#   +D..     Nat literal (decimal)        "C.C..   String literal (code points;
#            uB,B.. a character still in UTF-8 bytes)
# Levels: 0, s<L> succ, m<L,L> max, i<L,L> imax, 'u' parameter u.
# Every node has a fixed arity, so the closing parentheses carry no information
# and are dropped.  A finished task leaves its result as a frame '=VALUE;' for
# the task under it.  Every rule is tried in order; after any rule fires we jump
# back to the top.  The line stops changing when the check is over.

# The input is two lines: the global environment (kept in the hold space),
# then the task line FRAMES~@COUNTER~LOCAL.  Rules that look up the global
# environment append it for that one rule (gate.sed arranges this).
x
s/.*//
x
:top
# the counter of names is a decimal number of fixed width; a rule that takes
# a name leaves an i after it: one more
/i~/{
:ci
s/9i\(0*\)~/i0\1~/
t ci
s/0i\(0*~\)/1\1/
s/1i\(0*~\)/2\1/
s/2i\(0*~\)/3\1/
s/3i\(0*~\)/4\1/
s/4i\(0*~\)/5\1/
s/5i\(0*~\)/6\1/
s/6i\(0*~\)/7\1/
s/7i\(0*~\)/8\1/
s/8i\(0*~\)/9\1/
s/^.*@i0*~.*/REJECT: too many variables/
t cz
:cz
}
# every declaration notes its universe parameters as {U :u:v}
#@G 0
/^[=F]/!{
/^[des]/!b g0
}
/^=/{
/^=[^;]*;[ns]/!b g0
}
/^F/b g0
#@g 0
/^decl|/{
/{U /!s/^\(decl|[a-z]*|[^|;]*|\([^|;]*\)|.*\)$/\1{U \2}/
}
# a term that is not one token is named before it is put in for a variable:
# -iii stands for it, {v -iii|TERM} keeps it (so closures hold only atoms)
s/^sc|in|n||\([([][^|;]*\)||\([^;]*\);\([^~]*\)~@\([0-9]*\)~\(.*\)$/sc|in|n||-\4 ||\2;\3~@\4i~\5{v -\4|\1}/
t top
# ex|TOKEN ;  one level of a node: returns =TERM; whose children are tokens
s/^ex|\(-[0-9]*\) ;\(.*{v \1|\([^}]*\)}.*\)$/=\3;\2/
t top
/^ex|/{
s/^//
H
s/^//
s/;.*/;/
t xs
:xs
/^=/b xd
s/^ex|[$[]:\{0,1\}\([0-9][0-9]*\)\([^ ]*\) ;/ex|\1;\2/
#@NODES@
:xd
# the node's record out of its page; after it: the levels and values asked
/0;/{
s/^.*\n0=//
s/.*0;//
}
/1;/{
s/^.*\n1=//
s/.*1;//
}
/2;/{
s/^.*\n2=//
s/.*2;//
}
/3;/{
s/^.*\n3=//
s/.*3;//
}
/4;/{
s/^.*\n4=//
s/.*4;//
}
/5;/{
s/^.*\n5=//
s/.*5;//
}
/6;/{
s/^.*\n6=//
s/.*6;//
}
/7;/{
s/^.*\n7=//
s/.*7;//
}
/8;/{
s/^.*\n8=//
s/.*8;//
}
/9;/{
s/^.*\n9=//
s/.*9;//
}
//s/.*/REJECT: unknown node/
# the body of a binder: one more value, #; the bound variables among the
# others move up
s/^\([^]*\)\(.*\)\(\\[^=]*\)\{0,1\}\(.*\)$/\1\3=#\4\2\3\4/
:xq
s/^\([^]*\)\(.*\)\(\\[^=]*\)\{0,1\}\(.*\)$/\1\3\4\2\3\4/
t xq
:x1
s/\([^ ]*=\)#/\1%i/
t x1
:x2
s/\([^ ]*=\)%/\1#/
t x2
s///g
# a child keeps as many values as it uses: {ii} after them
:x3
s/\(=[^= {]*\)\([^ {]*\){i/\1\2{/
t x3
s/[^ {]*{}//g
//s/.*/REJECT: a bound variable without a binder/
# a bound variable is its value, counted from the innermost
/^=B{/{
s/\\[^=]*//
:xb
s/^\(=B{i\)i\(i*}\)=[^=]*/\1\2/
t xb
s/^=B{i}=\([^=]*\).*/=\1 ;/
s/^=B{.*/REJECT: a bound variable without a binder/
}
# a leaf: of a constant used at levels, or of the declaration itself
s/^pl|\([^;]*\);\\\([^\\=]*\)\\\([^=]*\).*/ui|\2|\3|\1;/
s/^pl|\([^;]*\);.*/pu|\1;/
s/.*//
# no values: a reference
s/\[\(:[0-9]*\(\\[^= ]*\)\{0,1\}\) /$\1 /g
/^ex|/s/^ex|\([^;]*\);/REJECT: unknown node \1/
G
/^REJECT/s/\n.*//
s/^\([^;]*;\)\n[^]*[^;]*;/\1/
x
s/\n.*//
x
b top
}
# en|NAME;  the environment entries declared with NAME: returns F{..}{..};
/^en|/{
s/^//
H
s/^//
# With a definition's request comes the frame that asked (wh, wD or du; not
# a wh that must not unfold, nd): the definition's compiled rule (genenv.sed)
# rewrites both to the unfolded term in one step (the answer D..).  After the
# frames, behind : the place of the declaration being checked ({O N}).
/^en|[^;]*;w[hD]|[^;]*;nd;/!s/^\(en|[^;]*;[dw][uhD]|[^;]*;\)/\1/
//!s/^\(en|[^;]*;\)/\1/
s/[^~]*~[^~]*~{O \([0-9]*\)}.*/\1/
/[0-9]*$/!s/.*//
t ns
:ns
/^[FD]/b nd
#@ENV@
# no rule R|C: the recursor R itself
s/^en|\([^|;]*\)|[^;]*;/en|\1;/
t ns
:nd
# {o N}: the place of the declaration in the export; it must come before
# the declaration being checked
/^[FD]{o /{
/^[FD]{o \([0-9]*\)0[0-9]*}.*\1[123456789]/b no
/^[FD]{o \([0-9]*\)1[0-9]*}.*\1[23456789]/b no
/^[FD]{o \([0-9]*\)2[0-9]*}.*\1[3456789]/b no
/^[FD]{o \([0-9]*\)3[0-9]*}.*\1[456789]/b no
/^[FD]{o \([0-9]*\)4[0-9]*}.*\1[56789]/b no
/^[FD]{o \([0-9]*\)5[0-9]*}.*\1[6789]/b no
/^[FD]{o \([0-9]*\)6[0-9]*}.*\1[789]/b no
/^[FD]{o \([0-9]*\)7[0-9]*}.*\1[89]/b no
/^[FD]{o \([0-9]*\)8[0-9]*}.*\1[9]/b no
s/^F[^;]*{[adt] \([^|}]*\)|.*/REJECT: \1 is used before it is declared/
s/^D.*/REJECT: a definition is used before it is declared/
:no
}
/^D/{
s/^D\({o [0-9]*}\)\{0,1\}//
s/.*//
G
s/^\([^;]*;\)\n[^]*[^;]*;[^;]*;/\1/
x
s/\n.*//
x
b top
}
s/^\(F[^;]*;\).*/\1/
s/^en|.*/F;/
G
/^REJECT/s/\n.*//
s/^\([^;]*;\)\n[^]*[^;]*;/\1/
x
s/\n.*//
x
b top
}
s/^=\([^;]*\);sC|\([^;]*|\)\([^|;]*\);/sc|\2\1\3;/
t top
s/^\(=[^;]*;\)nd;/\1/
t top
:g0
# gc|@x ;  the binder opened with @x is closed: what stands after gc (and a
# result before it) was made before @x or has it bound, so @x and every
# variable and named value made after it are forgotten
#@G 1
/^[=F]/!{
/^[fgps]/!b g1
}
/^=/{
/^=[^;]*;[fg]/!b g1
}
/^F/b g1
#@g 1
s/^gc|\(@[0-9]*\) ;\(.*\){x \1|.*$/\2/
t top
s/^\(=[^;]*;\)gc|\(@[0-9]*\) ;\(.*\){x \2|.*$/\1\3/
t top
s/^gc|[^;]*;//
t top
s/^\(=[^;]*;\)gc|[^;]*;/\1/
t top
# fx|OUT|IN;  IN with every token spelled out as a tree: returns =TREE;
s/^fx|\([^|;]*\)|\([^$[|;-][^$[|;-]*\)/fx|\1\2|/
t top
s/^fx|\([^|;]*\)|\(\$[A-Za-z_][^ ]* \)/fx|\1\2|/
t top
s/^fx|\([^|;]*\)|\([$[-][^ ]*\) \([^;]*\);/ex|\2 ;fy|\1|\3;/
t top
s/^=\([^;]*\);fy|\([^|;]*\)|\([^;]*\);/fx|\2|\1\3;/
t top
s/^fx|\([^|;]*\)|;/=\1;/
t top
s/^=\([^|;]*\);fx;/fx||\1;/
t top
# pu|LEAF;  a leaf of the declaration itself: its universe parameters must
# be declared ({U}); returns =LEAF;
s/^\(pu|[^;']*\)'\([^']*\)'\(.*{U [^}]*:\2[:}]\)/\1^\2^\3/
t top
s/^pu|[^;']*'\([^']*\)'.*/REJECT: undeclared universe parameter \1/
t top
/^pu|/{
s/^pu|\([^;]*\);/=\1;/
y/^/'/
b top
}

# ---------------------------------------------------------------- scanner --
# sc|MODE|SLOTS|DEPTH|ARG|OUT|IN;  walks IN one token at a time into OUT.
# SLOTS is a stack of places still to fill: n plain, b under one more binder,
# u leaves a binder.  DEPTH (i's) counts the binders around the current token.
# Modes: sp split off the first term (returns =FIRST|REST;)
#        in replace #DEPTH by the closed term ARG, lower looser indices by one
#        ab replace the free variable ARG by #DEPTH
#        ck check the input: known tokens only, no loose bound variable.

# leave a binder
# The scanner works on its own frame: the rest of the line waits in the hold
# space (after the environment, behind a \x04 byte), so a step costs the
# length of the term, not of the whole line.
# the commonest walks are one rule, without setting the rest of the line aside:
# split when the first term is one token; instantiate when the term is one token
s/^sc|sp|n||||\([^ (|;][^ |;]* \)\([^|;]*\);/=\1|\2;/
t top
s/^sc|in|n||\([^ (|;[][^ |;]*\) ||# ;/=\1 ;/
t top
s/^sc|in|n||[^ (|;[][^ |;]* ||\([^ (|;#[][^ |;]* \);/=\1;/
t top
/^sc|/{
s/^//
H
s/^//
s/;.*/;/
:scan
# Fast paths: whole-term steps instead of one token at a time.  No atom holds
# a '(' (names are mangled, closures hold atoms), so '(X ' followed by plain
# tokens is an innermost node.  Split: every innermost node becomes one token
# (its '(' and inner spaces turn into \x1b and \x1c, same length) until the
# first term is a single token; then one cut, and y puts the bytes back.
/^sc|sp|n||||/{
:spf
/^sc|sp|n||||(/{
s/(\([ALP]\) \([^( ]*\) \([^( ]*\) /\1\2\3 /g
t spf
s/(Z \([^( ]*\) \([^( ]*\) \([^( ]*\) /Z\1\2\3 /g
t spf
s/(J \([^( ]*\) \([^( ]*\) \([^( ]*\) /J\1\2\3 /g
t spf
}
/^sc|sp|n||||[^( |;][^ |;]* /{
s/^sc|sp|n||||\([^ |;]* \)\([^|;]*\);/=\1|\2;/
y//( /
b scx
}
y//( /
}
# Instantiate a term without binders: every #, as a token or as a closure's
# value, is the variable; then every other index drops by one, all at once.
/^sc|in|n||[^( |;][^ |;]* ||/{
/([LPZ] /!{
:inf
s/^\(sc|in|n||\([^ |;]*\) |[^;]*[ =|]\)#\([ =]\)/\1\2\3/
t inf
s/#i/#/g
s/^sc|in|n||[^|;]*||\([^|;]*\);/=\1;/
b scx
}
}
s/^sc|\([a-z]*\)|u\([nbu]*\)|i\(i*\)|/sc|\1|\2|\3|/
t scan
# enter a binder: the slot becomes plain, a 'u' below remembers to leave it
s/^sc|\([a-z]*\)|b\([nbu]*\)|\(i*\)|/sc|\1|nu\2|\3i|/
t scan
# all slots filled: split returns both parts, the other modes need IN empty
s/^sc|sp||[^|]*|[^|]*|\([^|;]*\)|\([^|;]*\);/=\1|\2;/
t scan
s/^sc|[a-z]*||[^|]*|[^|]*|\([^|;]*\)|;/=\1;/
t scan
s/^sc|[a-z]*||.*/REJECT: malformed term (extra tokens)/
t scan
s/^sc|[a-z]*|n[nbu]*|[^|]*|[^|]*|[^|;]*|;.*/REJECT: malformed term (missing subterm)/
t scan
# a node fills its slot and opens slots for its children
s/^sc|\([a-z]*\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|(A /sc|\1|nn\2|\3|\4|\5(A |/
t scan
s/^sc|\([a-z]*\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|(\([LP]\) /sc|\1|nb\2|\3|\4|\5(\6 |/
t scan
s/^sc|\([a-z]*\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|(Z /sc|\1|nnb\2|\3|\4|\5(Z |/
t scan
s/^sc|\([a-z]*\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|(J /sc|\1|nnn\2|\3|\4|\5(J |/
t scan
# instantiate: #DEPTH is the variable being replaced
s/^sc|in|n\([nbu]*\)|\(i*\)|\([^|]*\)|\([^|;]*\)|#\2 /sc|in|\1|\2|\3|\4\3|/
t scan
# instantiate: an index pointing past the removed binder drops by one
s/^sc|in|n\([nbu]*\)|\(i*\)|\([^|]*\)|\([^|;]*\)|#\2i\(i*\) /sc|in|\1|\2|\3|\4#\2\5 |/
t scan
# abstract: the free variable becomes #DEPTH
s/^sc|ab|n\([nbu]*\)|\(i*\)|\([^|]*\)|\([^|;]*\)|\3/sc|ab|\1|\2|\3|\4#\2 |/
t scan
# check: an index not below the depth points outside the term
s/^sc|ck|n[nbu]*|\(i*\)|[^|]*|[^|;]*|#\1.*/REJECT: loose bound variable/
t scan
# check: accepted token shapes (sort, bound variable, constant with levels)
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\(!['<>,0-9A-Za-z_.]* \)/sc|ck|\1|\2|\3|\4\5|/
t scan
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([#%]i* \)/sc|ck|\1|\2|\3|\4\5|/
t scan
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\(+[0-9][0-9]* \)/sc|ck|\1|\2|\3|\4\5|/
t scan
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\("[0-9u,.]* \)/sc|ck|\1|\2|\3|\4\5|/
t scan
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\(\$:\{0,1\}[0-9][0-9]* \)/sc|ck|\1|\2|\3|\4\5|/
t scan
s/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([A-Za-z_][A-Za-z0-9_.]*\(:['<>,0-9A-Za-z_.]*\)* \)/sc|ck|\1|\2|\3|\4\5|/
t scan
# any other atom is copied as it is
# a closure [N=v=v: its values are atoms; instantiate and abstract work on them
# abstracting @x: a named value made after @x may mention it (names and
# variables share the counter, so -K longer than @x): it is spelled out here;
# a closure holding such a value is opened one level first (ex, then sC
# resumes the walk)
/^sc|ab|n[nbu]*|i*|@[0-9]* |[^|;]*|-/{
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)0[0-9]* |[^|;]*|-\1[123456789]/b ab1
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)1[0-9]* |[^|;]*|-\1[23456789]/b ab1
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)2[0-9]* |[^|;]*|-\1[3456789]/b ab1
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)3[0-9]* |[^|;]*|-\1[456789]/b ab1
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)4[0-9]* |[^|;]*|-\1[56789]/b ab1
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)5[0-9]* |[^|;]*|-\1[6789]/b ab1
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)6[0-9]* |[^|;]*|-\1[789]/b ab1
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)7[0-9]* |[^|;]*|-\1[89]/b ab1
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)8[0-9]* |[^|;]*|-\1[9]/b ab1
b ab3
:ab1
G
s/^\(sc|[^;]*|\)\(-[0-9]*\) \([^;]*;\)\n.*{v \2|\([^}]*\)}.*/\1\4\3/
s/\n.*//
b scan
}
:ab3
/^sc|ab|n[nbu]*|i*|@[0-9]* |[^|;]*|\[[^ ]*=-/{
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)0[0-9]* |[^|;]*|\[[^ ]*=-\1[123456789]/b ab2
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)1[0-9]* |[^|;]*|\[[^ ]*=-\1[23456789]/b ab2
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)2[0-9]* |[^|;]*|\[[^ ]*=-\1[3456789]/b ab2
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)3[0-9]* |[^|;]*|\[[^ ]*=-\1[456789]/b ab2
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)4[0-9]* |[^|;]*|\[[^ ]*=-\1[56789]/b ab2
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)5[0-9]* |[^|;]*|\[[^ ]*=-\1[6789]/b ab2
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)6[0-9]* |[^|;]*|\[[^ ]*=-\1[789]/b ab2
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)7[0-9]* |[^|;]*|\[[^ ]*=-\1[89]/b ab2
/^sc|ab|n[nbu]*|i*|@\([0-9]*\)8[0-9]* |[^|;]*|\[[^ ]*=-\1[9]/b ab2
b ab4
:ab2
s/^sc|\([^;]*|\)\(\[[^ ]* \)\([^|;]*\);/ex|\2;sC|\1\3;/
b scx
}
:ab4
s/^\(sc|in|n[nbu]*|\(i*\)|\([^ |]*\) |[^|;]*|\[[^ ]*=\)#\2\([= ]\)/\1\3\4/
t scan
s/^\(sc|in|n[nbu]*|\(i*\)|[^|]*|[^|;]*|\[[^ ]*=\)#\2i\(i*\)\([= ]\)/\1%\2\3\4/
t scan
s/^\(sc|[a-z]*|[^|]*|[^|]*|[^|]*|[^|;]*|\[[^ ]*=\)%/\1#/
t scan
s/^\(sc|ab|n[nbu]*|\(i*\)|\(@[0-9]*\) |[^|;]*|\[[^ ]*=\)\3\([= ]\)/\1#\2\4/
t scan
s/^sc|\([^c][a-z]\)|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^ (|;][^ |;]* \)/sc|\1|\2|\3|\4|\5\6|/
t scan
s/^sc|.*/REJECT: malformed term (bad token)/
t scan
:scx
G
/^REJECT/s/\n.*//
s/^\(ex|[^;]*;[^;]*;\)\n[^]*[^;]*;/\1/
s/^\([^;]*;\)\n[^]*[^;]*;/\1/
x
s/\n.*//
x
b top
}
:g1

# ---------------------------------------------------------------- control --
# X|MESSAGE;  a failed check.  It drops the frames above the nearest !K|ALT;
# (an attempt) and goes on with ALT; with no attempt pending it is final.
# !K|ALT; reached normally: the attempt succeeded, ALT is not needed.
# The first failure caught by a fallback of definitional equality (xs) is
# kept as {w reason} until that fallback succeeds (w0), and is the reason
# given if the check fails in the end: it names the innermost terms that
# differ.
#@G 2
/^[=F]/!{
/^[!Xuw]/!b g2
}
/^=/b g2
/^F/b g2
#@g 2
s/^X|[^;]*;\([^!;~][^;]*;\)*!K|\(xs|[^;]*\);\(.*{w [^}]*}.*\)$/\2;w0;\3/
t top
s/^X|\([^;]*\);\([^!;~][^;]*;\)*!K|\(xs|[^;]*\);\(.*\)$/\3;w0;\4{w \1}/
t top
s/^X|[^;]*;\([^!;~][^;]*;\)*!K|\([^;]*\);/\2;/
t top
s/^X|[^;]*;.*{w \([^}]*\)}.*/REJECT: \1/
t top
s/^X|\([^;]*\);.*/REJECT: \1/
t top
s/^!K|[^;]*;//
t top
s/^w0;\(.*\){w [^}]*}\(.*\)$/\1\2/
t top
s/^w0;//
t top

# ------------------------------------------------------ universe parameters --
# ui|:u:v|:L1:L2|TERM;  returns =TERM with u:=L1, v:=L2 (all at once).
# The levels put in are written with ^ instead of ', so a later parameter
# never matches inside them; at the end every ^ turns back into '.
s/^\(ui|[^|]*|[^|']*\)'/\1^/
t top
s/^\(ui|\([^|]*[^|]\)|\([^|]*\)|[^;]*[$[]:[0-9]*\)\([= ]\)/\1\\\2\\\3\4/
t top
# (each name is taken whole: after it comes ':' or '|', so u never stands
# for the start of u_1)
s/^ui|:\([^:|]*\)\(\(:[^:|]*\)*\)|:\([^:|]*\)\(\(:[^:|]*\)*\)|\([^;]*\)'\1'/ui|:\1\2|:\4\5|\7\4/
t top
s/^ui|:[^:|]*\([^|]*\)|:[^:|]*\([^|]*\)|/ui|\1|\2|/
t top
/^ui|||/{
s/^ui|||\([^;]*\);/=\1;/
y/^/'/
b top
}
s/^ui|.*/REJECT: wrong number of universe levels/
t top
:g2

# --------------------------------------------------------- universe levels --
# le|A|B;  vanishes when A <= B for every value of the parameters.
# First each level becomes a list [a b ..] meaning max a b ..; an atom is _
# (zero) or 'u', followed by one + per succ.  Then imax is resolved: imax a b
# is max a b if b is never zero, 0 if b is zero, and otherwise we split on a
# parameter u in b: once u := 0, once u := u+1.  Finally A <= B holds iff every
# atom of A is below some atom of B.
#@G 3
/^[=F]/!{
/^[LNlw]/!b g3
}
/^=/{
/^=[^;]*;[Lw]/!b g3
}
/^F/b g3
#@g 3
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
s/^le|\([^|;]*\)|\([^;]*\);/X|universe level constraint fails, \1 <= \2;/
t top
# lq|:A1:A2|:B1:B2;  equal level lists
s/^lq|:\([^:|]*\)\([^|]*\)|:\([^:|]*\)\([^|;]*\);/le|\1|\3;le|\3|\1;lq|\2|\4;/
t top
s/^lq||;//
t top
s/^lq|[^;]*;/X|wrong number of universe levels;/
t top

# --------------------------------------------------------- Nat arithmetic --
# Decimal arithmetic for Nat literals.  Numbers are digit strings with no
# leading zeros ('0' is zero).  Every N.. frame returns =DIGITS; (=L;/=E;/=G;
# for a comparison, =T;/=F; for a test).  The section works on the top frame
# alone: the rest of the line waits in the hold space, so a step costs the
# length of the numbers.  One digit at a time, through unary: a digit d
# becomes d i's, a sum of digits is counted off by tens.
/^N[A-Za-z0-9]*|/{
s/^//
H
s/^//
s/;.*/;/
:ar
# Nz|D;  drop leading zeros
s/^Nz|0*\([0-9][0-9]*\);/=\1;/
t ar
s/^Nz|;/=0;/
t ar
# Na|A|B;  A+B.  Na|A|B|C|R;  C carry (c), R the digits done
s/^Na|\([0-9]*\)|\([0-9]*\);/Na|\1|\2||;/
t ar
s/^Na|||c|\([0-9]*\);/Nz|1\1;/
t ar
s/^Na||||\([0-9]*\);/Nz|\1;/
t ar
# a number that ran out counts as 0
s/^Na||\([0-9]\)/Na|0|\1/
t ar
s/^Na|\([0-9][0-9]*\)||/Na|\1|0|/
t ar
# last digits and carry to unary, then count off ten
s/^Na|\([0-9]*\)\([0-9]\)|\([0-9]*\)\([0-9]\)|\(c*\)|/Nu|\1|\3|\5\2\4|/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)0/\1/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)1/\1i/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)2/\1ii/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)3/\1iii/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)4/\1iiii/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)5/\1iiiii/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)6/\1iiiiii/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)7/\1iiiiiii/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)8/\1iiiiiiii/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)9/\1iiiiiiiii/
t ar
s/^\(Nu|[^|]*|[^|]*|i*\)c/\1i/
t ar
s/^Nu|\([^|]*\)|\([^|]*\)|iiiiiiiiii\(i*\)|/Nv|\1|\2|\3|c|/
t ar
s/^Nu|\([^|]*\)|\([^|]*\)|\(i*\)|/Nv|\1|\2|\3||/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|iiiiiiiii|\(c*\)|/Na|\1|\2|\3|9/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|iiiiiiii|\(c*\)|/Na|\1|\2|\3|8/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|iiiiiii|\(c*\)|/Na|\1|\2|\3|7/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|iiiiii|\(c*\)|/Na|\1|\2|\3|6/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|iiiii|\(c*\)|/Na|\1|\2|\3|5/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|iiii|\(c*\)|/Na|\1|\2|\3|4/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|iii|\(c*\)|/Na|\1|\2|\3|3/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|ii|\(c*\)|/Na|\1|\2|\3|2/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)|i|\(c*\)|/Na|\1|\2|\3|1/
t ar
s/^Nv|\([^|]*\)|\([^|]*\)||\(c*\)|/Na|\1|\2|\3|0/
t ar
# Nc|A|B;  =L; =E; =G;  first the lengths, then the first different digit
s/^Nc|\([0-9]*\)|\([0-9]*\);/Nl|\1|\2|\1|\2;/
t ar
s/^Nl|\([^|]*\)|\([^|]*\)|[0-9]\([0-9]*\)|[0-9]\([0-9]*\);/Nl|\1|\2|\3|\4;/
t ar
s/^Nl|[^|]*|[^|]*||[0-9][0-9]*;/=L;/
t ar
s/^Nl|[^|]*|[^|]*|[0-9][0-9]*|;/=G;/
t ar
s/^Nl|\([^|]*\)|\([^|]*\)||;/Nf|\1|\2;/
t ar
s/^Nf||;/=E;/
t ar
s/^Nf|\([0-9]\)\([0-9]*\)|\1\([0-9]*\);/Nf|\2|\3;/
t ar
s/^Nf|\([0-9]\)[0-9]*|\([0-9]\)[0-9]*;/Ny|\1\2|0123456789;/
t ar
# the digit met first in 0123456789 is the smaller
s/^Ny|\([0-9]\)\([0-9]\)|[0-9]*\1[0-9]*\2[0-9]*;/=L;/
t ar
s/^Ny|[^;]*;/=G;/
t ar
# NS|A|B;  A-B, or 0 if B > A (Nat.sub)
s/^NS|\([0-9]*\)|\([0-9]*\);/Nc|\1|\2;Ns|\1|\2;/
t ar
s/^=L;Ns|[^;]*;/=0;/
t ar
s/^=[EG];Ns|\([0-9]*\)|\([0-9]*\);/Nn|\1|\2||;/
t ar
# Nn|A|B|W|R;  A-B for A >= B; W borrow (w)
s/^Nn||[0-9]*|w*|\([0-9]*\);/Nz|\1;/
t ar
s/^Nn|\([0-9][0-9]*\)||/Nn|\1|0|/
t ar
# ten plus the digit of A as i's, minus (digit of B, borrow) as j's
s/^Nn|\([0-9]*\)\([0-9]\)|\([0-9]*\)\([0-9]\)|\(w*\)|/Nt|\1|\3|iiiiiiiiii\2-\4\5|/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)0/\1/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)1/\1i/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)2/\1ii/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)3/\1iii/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)4/\1iiii/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)5/\1iiiii/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)6/\1iiiiii/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)7/\1iiiiiii/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)8/\1iiiiiiii/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)9/\1iiiiiiiii/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)0/\1/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)1/\1j/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)2/\1jj/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)3/\1jjj/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)4/\1jjjj/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)5/\1jjjjj/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)6/\1jjjjjj/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)7/\1jjjjjjj/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)8/\1jjjjjjjj/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)9/\1jjjjjjjjj/
t ar
s/^\(Nt|[^|]*|[^|]*|i*-j*\)w/\1j/
t ar
s/^\(Nt|[^|]*|[^|]*|i*\)i-j/\1-/
t ar
s/^Nt|\([^|]*\)|\([^|]*\)|iiiiiiiiii\(i*\)-|/Nx|\1|\2|\3||/
t ar
s/^Nt|\([^|]*\)|\([^|]*\)|\(i*\)-|/Nx|\1|\2|\3|w|/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|iiiiiiiii|\(w*\)|/Nn|\1|\2|\3|9/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|iiiiiiii|\(w*\)|/Nn|\1|\2|\3|8/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|iiiiiii|\(w*\)|/Nn|\1|\2|\3|7/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|iiiiii|\(w*\)|/Nn|\1|\2|\3|6/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|iiiii|\(w*\)|/Nn|\1|\2|\3|5/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|iiii|\(w*\)|/Nn|\1|\2|\3|4/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|iii|\(w*\)|/Nn|\1|\2|\3|3/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|ii|\(w*\)|/Nn|\1|\2|\3|2/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)|i|\(w*\)|/Nn|\1|\2|\3|1/
t ar
s/^Nx|\([^|]*\)|\([^|]*\)||\(w*\)|/Nn|\1|\2|\3|0/
t ar
# Nm|A|B;  A*B: for each digit d of B (from the right) add A*d, shifted.  NM|A|B|ZEROS|ACC;
s/^Nm|\([0-9]*\)|\([0-9]*\);/NM|\1|\2||0;/
t ar
s/^NM|[^|]*||[^|]*|\([0-9]*\);/=\1;/
t ar
s/^NM|\([0-9]*\)|\([0-9]*\)\([0-9]\)|\([0-9]*\)|\([0-9]*\);/NK|\1\4|\3|0;N8|\1|\2|\40|\5;/
t ar
# NK|X|d|SUM;  X*d by d additions
s/^NK|\([0-9]*\)|0|/NJ|\1||/
t ar
s/^NK|\([0-9]*\)|1|/NJ|\1|i|/
t ar
s/^NK|\([0-9]*\)|2|/NJ|\1|ii|/
t ar
s/^NK|\([0-9]*\)|3|/NJ|\1|iii|/
t ar
s/^NK|\([0-9]*\)|4|/NJ|\1|iiii|/
t ar
s/^NK|\([0-9]*\)|5|/NJ|\1|iiiii|/
t ar
s/^NK|\([0-9]*\)|6|/NJ|\1|iiiiii|/
t ar
s/^NK|\([0-9]*\)|7|/NJ|\1|iiiiiii|/
t ar
s/^NK|\([0-9]*\)|8|/NJ|\1|iiiiiiii|/
t ar
s/^NK|\([0-9]*\)|9|/NJ|\1|iiiiiiiii|/
t ar
s/^NJ|\([0-9]*\)|i\(i*\)|\([0-9]*\);/Na|\3|\1||;NI|\1|\2;/
t ar
s/^=\([0-9]*\);NI|\([0-9]*\)|\(i*\);/NJ|\2|\3|\1;/
t ar
s/^NJ|[0-9]*||\([0-9]*\);/=\1;/
t ar
s/^=\([0-9]*\);N8|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\);/Na|\5|\1||;N9|\2|\3|\4;/
t ar
s/^=\([0-9]*\);N9|\([0-9]*\)|\([0-9]*\)|\([0-9]*\);/NM|\2|\3|\4|\1;/
t ar
# Nd|A|B; Nr|A|B;  A/B and A%B (B = 0: 0 and A), by long division:
s/^Nd|[0-9]*|0;/=0;/
t ar
s/^Nr|\([0-9]*\)|0;/=\1;/
t ar
# ND|B|A|REM|Q|d/r;  bring down the next digit of A
s/^Nd|\([0-9]*\)|\([0-9]*\);/ND|\2|\1|0||d;/
t ar
s/^Nr|\([0-9]*\)|\([0-9]*\);/ND|\2|\1|0||r;/
t ar
s/^ND|[^|]*||\([0-9]*\)|[0-9]*|r;/=\1;/
t ar
s/^ND|[^|]*||[0-9]*|\([0-9]*\)|d;/Nz|\1;/
t ar
s/^ND|\([0-9]*\)|\([0-9]\)\([0-9]*\)|0|\([0-9]*\)|\([dr]\);/NF|\1|\3|\2|\4|\5|;/
t ar
s/^ND|\([0-9]*\)|\([0-9]\)\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\);/NF|\1|\3|\4\2|\5|\6|;/
t ar
# NF|B|A|REM|Q|d/r|K;  subtract B while it fits, K counts
s/^NF|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|\(i*\);/Nc|\3|\1;NG|\1|\2|\3|\4|\5|\6;/
t ar
s/^=[EG];NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|\(i*\);/Nn|\3|\1||;NH|\1|\2|\4|\5|\6i;/
t ar
s/^=\([0-9]*\);NH|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|\(i*\);/NF|\2|\3|\1|\4|\5|\6;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|iiiiiiiii;/ND|\1|\2|\3|\49|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|iiiiiiii;/ND|\1|\2|\3|\48|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|iiiiiii;/ND|\1|\2|\3|\47|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|iiiiii;/ND|\1|\2|\3|\46|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|iiiii;/ND|\1|\2|\3|\45|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|iiii;/ND|\1|\2|\3|\44|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|iii;/ND|\1|\2|\3|\43|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|ii;/ND|\1|\2|\3|\42|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|i;/ND|\1|\2|\3|\41|\5;/
t ar
s/^=L;NG|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([0-9]*\)|\([dr]\)|;/ND|\1|\2|\3|\40|\5;/
t ar
# Nh|A;  A/2, digit by digit from the left with the remainder r
s/^Nh|\([0-9]*\);/NX|\1||0;/
t ar
s/^NX||\([0-9]*\)|[01];/Nz|\1;/
t ar
s/^NX|0\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\20|0;/
t ar
s/^NX|1\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\20|1;/
t ar
s/^NX|2\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\21|0;/
t ar
s/^NX|3\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\21|1;/
t ar
s/^NX|4\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\22|0;/
t ar
s/^NX|5\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\22|1;/
t ar
s/^NX|6\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\23|0;/
t ar
s/^NX|7\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\23|1;/
t ar
s/^NX|8\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\24|0;/
t ar
s/^NX|9\([0-9]*\)|\([0-9]*\)|0;/NX|\1|\24|1;/
t ar
s/^NX|0\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\25|0;/
t ar
s/^NX|1\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\25|1;/
t ar
s/^NX|2\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\26|0;/
t ar
s/^NX|3\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\26|1;/
t ar
s/^NX|4\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\27|0;/
t ar
s/^NX|5\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\27|1;/
t ar
s/^NX|6\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\28|0;/
t ar
s/^NX|7\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\28|1;/
t ar
s/^NX|8\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\29|0;/
t ar
s/^NX|9\([0-9]*\)|\([0-9]*\)|1;/NX|\1|\29|1;/
t ar
# Nb|A;  A in binary, most significant bit first
s/^Nb|0;/=0;/
t ar
s/^Nb|\([0-9]*\);/NB|\1|;/
t ar
s/^NB|0|\([01]*\);/=\1;/
t ar
s/^NB|\([0-9]*[13579]\)|\([01]*\);/Nh|\1;N0|1\2;/
t ar
s/^NB|\([0-9]*\)|\([01]*\);/Nh|\1;N0|0\2;/
t ar
s/^=\([0-9]*\);N0|\([01]*\);/NB|\1|\2;/
t ar
# Ni|BITS;  back to decimal: double, add the bit
s/^Ni|\([01]*\);/Ni|\1|0;/
t ar
s/^Ni||\([0-9]*\);/=\1;/
t ar
s/^Ni|\([01]\)\([01]*\)|\([0-9]*\);/Na|\3|\3||;Nj|\1|\2;/
t ar
s/^=\([0-9]*\);Nj|1|\([01]*\);/Na|\1|1||;Nj|0|\2;/
t ar
s/^=\([0-9]*\);Nj|0|\([01]*\);/Ni|\2|\1;/
t ar
# Nwa|A|B; Nwo|..; Nwx|..;  and, or, xor bit by bit from the right
s/^Nw\([aox]\)|\([0-9]*\)|\([0-9]*\);/Nb|\2;NU|\1|\3;/
t ar
s/^=\([01]*\);NU|\([aox]\)|\([0-9]*\);/Nb|\3;NT|\2|\1;/
t ar
s/^=\([01]*\);NT|\([aox]\)|\([01]*\);/NV|\2|\3|\1|;/
t ar
s/^NV|[aox]|||\([01]*\);/Ni|\1;/
t ar
s/^NV|\([aox]\)||\([01]\)/NV|\1|0|\2/
t ar
s/^NV|\([aox]\)|\([01][01]*\)||/NV|\1|\2|0|/
t ar
s/^NV|a|\([01]*\)1|\([01]*\)1|/NV|a|\1|\2|1/
t ar
s/^NV|a|\([01]*\)[01]|\([01]*\)[01]|/NV|a|\1|\2|0/
t ar
s/^NV|o|\([01]*\)0|\([01]*\)0|/NV|o|\1|\2|0/
t ar
s/^NV|o|\([01]*\)[01]|\([01]*\)[01]|/NV|o|\1|\2|1/
t ar
s/^NV|x|\([01]*\)\([01]\)|\([01]*\)\2|/NV|x|\1|\3|0/
t ar
s/^NV|x|\([01]*\)[01]|\([01]*\)[01]|/NV|x|\1|\2|1/
t ar
# Np|A|K;  A^K by K multiplications
s/^Np|\([0-9]*\)|\([0-9]*\);/NY|\1|\2|1;/
t ar
s/^NY|[0-9]*|0|\([0-9]*\);/=\1;/
t ar
s/^NY|\([0-9]*\)|\([0-9]*\)|\([0-9]*\);/NS|\2|1;N1|\1|\3;/
t ar
s/^=\([0-9]*\);N1|\([0-9]*\)|\([0-9]*\);/Nm|\3|\2;N2|\2|\1;/
t ar
s/^=\([0-9]*\);N2|\([0-9]*\)|\([0-9]*\);/NY|\2|\3|\1;/
t ar
# NL|A|K; NR|A|K;  A*2^K, A/2^K
s/^NL|\([0-9]*\)|\([0-9]*\);/Np|2|\2;N3|\1;/
t ar
s/^=\([0-9]*\);N3|\([0-9]*\);/Nm|\2|\1;/
t ar
s/^NR|\([0-9]*\)|\([0-9]*\);/Np|2|\2;N4|\1;/
t ar
s/^=\([0-9]*\);N4|\([0-9]*\);/Nd|\2|\1;/
t ar
# NO|A;  log2 (0 for 0): halve until 1, counting
s/^NO|\([0-9]*\);/NO|\1|0;/
t ar
s/^NO|[01]|\([0-9]*\);/=\1;/
t ar
s/^NO|\([0-9]*\)|\([0-9]*\);/Nh|\1;N5|\2;/
t ar
s/^=\([0-9]*\);N5|\([0-9]*\);/Na|\2|1||;N6|\1;/
t ar
s/^=\([0-9]*\);N6|\([0-9]*\);/NO|\2|\1;/
t ar
# Ng|A|B;  gcd, by Euclid
s/^Ng|\([0-9]*\)|0;/=\1;/
t ar
s/^Ng|\([0-9]*\)|\([0-9]*\);/Nr|\1|\2;N7|\2;/
t ar
s/^=\([0-9]*\);N7|\([0-9]*\);/Ng|\2|\1;/
t ar
# Nq|A|B;  A == B;  Ne|A|B;  A <= B
s/^Nq|\([0-9]*\)|\1;/=T;/
t ar
s/^Nq|[^;]*;/=F;/
t ar
s/^Ne|\([0-9]*\)|\([0-9]*\);/Nc|\1|\2;NA;/
t ar
s/^=G;NA;/=F;/
t ar
s/^=[LE];NA;/=T;/
t ar
/^=[^;|]*;$/!s/^/REJECT: arithmetic stuck at /
G
/^REJECT/s/\n.*//
s/^\([^;]*;\)\n[^]*[^;]*;/\1/
x
s/\n.*//
x
b top
}


# ------------------------------------------------------------------- whnf --
# wh|TERM;  returns =TERM';  reduced until its head is stuck.
# A head redex sits after the leading '(A ' tokens (the spine).

# Nat literals.  Nat.succ of a literal, and Nat.add .. Nat.log2 of literals
# (or Nat.zero), compute in decimal (the arithmetic section); if an argument
# does not reduce to a literal, the definition unfolds as usual (wD: whnf
# without this rule).  L8 turns the answer into a literal or a Bool.
s/^\(w[hD]\)|\(\((A \)*\)\([$[-][^ ]*\) \([^;]*\);/ex|\4 ;wx|\1|\2|\5;/
t top
s/^=\([^;]*\);wx|\(w[hD]\)|\([^|;]*\)|\([^;]*\);/\2|\3\1\4;/
t top
s/^wh|(A Nat.succ \([^;]*\);/wh|\1;L1|(A Nat.succ \1;/
t top
s/^=+\([0-9]*\) ;L1|[^;]*;/Na|\1|1;L8;/
t top
s/^=Nat\.zero ;L1|[^;]*;/=+1 ;/
t top
s/^=[^;]*;L1|\([^;]*\);/=\1;/
t top
s/^wh|(A (A Nat.add \([^;]*\);/L4|Na|\1|(A (A Nat.add \1;/
t top
s/^wh|(A (A Nat.sub \([^;]*\);/L4|NS|\1|(A (A Nat.sub \1;/
t top
s/^wh|(A (A Nat.mul \([^;]*\);/L4|Nm|\1|(A (A Nat.mul \1;/
t top
s/^wh|(A (A Nat.div \([^;]*\);/L4|Nd|\1|(A (A Nat.div \1;/
t top
s/^wh|(A (A Nat.mod \([^;]*\);/L4|Nr|\1|(A (A Nat.mod \1;/
t top
s/^wh|(A (A Nat.gcd \([^;]*\);/L4|Ng|\1|(A (A Nat.gcd \1;/
t top
s/^wh|(A (A Nat.beq \([^;]*\);/L4|Nq|\1|(A (A Nat.beq \1;/
t top
s/^wh|(A (A Nat.ble \([^;]*\);/L4|Ne|\1|(A (A Nat.ble \1;/
t top
s/^wh|(A (A Nat.land \([^;]*\);/L4|Nwa|\1|(A (A Nat.land \1;/
t top
s/^wh|(A (A Nat.lor \([^;]*\);/L4|Nwo|\1|(A (A Nat.lor \1;/
t top
s/^wh|(A (A Nat.xor \([^;]*\);/L4|Nwx|\1|(A (A Nat.xor \1;/
t top
s/^wh|(A (A Nat.shiftLeft \([^;]*\);/L4|NL|\1|(A (A Nat.shiftLeft \1;/
t top
s/^wh|(A (A Nat.shiftRight \([^;]*\);/L4|NR|\1|(A (A Nat.shiftRight \1;/
t top
s/^wh|(A (A Nat.pow \([^;]*\);/L4|Np|\1|(A (A Nat.pow \1;/
t top
s/^wh|(A Nat.log2 \([^;]*\);/wh|\1;L9|(A Nat.log2 \1;/
t top
s/^=+\([0-9]*\) ;L9|[^;]*;/NO|\1;L8;/
t top
s/^=Nat\.zero ;L9|[^;]*;/=+0 ;/
t top
s/^=[^;]*;L9|\([^;]*\);/wD|\1;/
t top
# L4|OP|ARGS|ORIG;  split the two arguments, reduce each (L6, L7)
s/^L4|\(N[^|]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\2;L5|\1|\3;/
t top
s/^=\([^|;]*\)|\([^|;]*\);L5|\([^|;]*\)|\([^|;]*\);/wh|\1;L6|\3|\2|\4;/
t top
s/^=Nat\.zero ;L6|/=+0 ;L6|/
t top
s/^=+\([0-9]*\) ;L6|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\3;L7|\2|\1|\4;/
t top
s/^=[^;]*;L6|[^|;]*|[^|;]*|\([^|;]*\);/wD|\1;/
t top
s/^=Nat\.zero ;L7|/=+0 ;L7|/
t top
s/^=+\([0-9]*\) ;L7|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/\2|\3|\1;L8;/
t top
s/^=[^;]*;L7|[^|;]*|[^|;]*|\([^|;]*\);/wD|\1;/
t top
s/^=\([0-9][0-9]*\);L8;/=+\1 ;/
t top
s/^=T;L8;/=Bool.true ;/
t top
s/^=F;L8;/=Bool.false ;/
t top
# a literal as a constructor: 0 is Nat.zero, n+1 is Nat.succ n (L0)
s/^=\([0-9][0-9]*\);L0;/=(A Nat.succ +\1 ;/
t top
:g3
# a String literal as constructors: String.ofList [Char.ofNat c, ..]
# S1|CODES|OUT;  (a character in UTF-8 bytes uB,B,..: S2..S5 decode it)
#@G 4
/^[=F]/!{
/^[Sw]/!b g4
}
/^=/{
/^=[^;]*;[Sbz]/!b g4
}
/^F/{
/^F[^;]*;[w]/!b g4
}
#@g 4
s/^S1|\([0-9][0-9]*\)\.\{0,1\}\([0-9u,.]*\)|\([^|;]*\);/S1|\2|\3(A (A (A List.cons:0 Char (A Char.ofNat +\1 ;/
t top
s/^S1||\([^|;]*\);/=(A String.ofList \1(A List.nil:0 Char ;/
t top
s/^S1|u\([0-9]*\),\([0-9]*\)\./NS|\1|192;S3|,\2|/
t top
s/^S1|u\([0-9]*\),\([0-9]*\)|/NS|\1|192;S3|,\2||/
t top
s/^S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\)\./NS|\1|224;S3|,\2,\3|/
t top
s/^S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\)|/NS|\1|224;S3|,\2,\3||/
t top
s/^S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\),\([0-9]*\)\./NS|\1|240;S3|,\2,\3,\4|/
t top
s/^S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\),\([0-9]*\)|/NS|\1|240;S3|,\2,\3,\4||/
t top
s/^=\([0-9]*\);S3|,\([0-9]*\)\([^|;]*\)|/Nm|\1|64;S4|\2|\3|/
t top
s/^=\([0-9]*\);S4|\([0-9]*\)|/NS|\2|128;S5|\1|/
t top
s/^=\([0-9]*\);S5|\([0-9]*\)|/Na|\2|\1;S3|/
t top
s/^=\([0-9]*\);S3||\([^|;]*\)|/S1|\1.\2|/
t top

# beta: (A (L T B a  ->  B[a]      (bt/bb/ba split T, B, a; bw rebuilds)
# beta in one rule when type, body and argument are single tokens: the body
# is a closure whose first value is the bound variable (the argument goes
# there), the variable itself, or a closed token
s/^wh|\(\((A \)*\)(A (L [^ (|;]* \(\[[^ =|;]*\)=#\(\(=[^ #=|;]*\)*\) \([^ ([|;#][^ |;]*\) /wh|\1\3=\6\4 /
t top
s/^wh|\(\((A \)*\)(A (L [^ (|;]* # \([^ (|;#][^ |;]* \)/wh|\1\3/
t top
s/^wh|\(\((A \)*\)(A (L [^ (|;]* \([^ ([|;#][^ |;]* \)[^ (|;]* /wh|\1\3/
t top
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
# a constant at the head: its entries F..; then iota (R), delta (d), or stuck
s/^\(w[hD]|\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/en|\3;\1\3\4/
t top
s/^F[^;]*{R \([^|}]*\)|\([^|}]*\)|[^;]*;wh|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ia|\3|\2|\1\5||\6|\3\1\5 \6;/
t top
s/^F[^;]*{d \([^|}]*\)|[^;]*;w[hD]|\(\((A \)*\1[: ][^;]*\);nd;/=\2;/
t top
s/^F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;w[hD]|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ui|\2|\6|\3;dw|\4|\7;/
t top
s/^F[^;]*;w[hD]|\([^;]*\);/=\1;/
t top
:g4
#@G 5
/^[=F]/!{
/^[i]/!b g5
}
/^=/{
/^=[^;]*;[i]/!b g5
}
/^F/{
/^F[^;]*;[i]/!b g5
}
#@g 5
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
# (the constructor rule is below, after the literals)
# C's first arguments are the inductive's parameters, not fields: drop them
# ip|PARAMS TO DROP|C's spine|C's args|RHS|R's levels;ix|R's spine prefix;
s/^ie|[^;]*;id|\([^:|;]*\)/en|\1;&/
t top
s/^F[^;]*{R \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;ie|\([^;]*\);id|\1\([:|][^;]*\);/ip|\3|\4;ix|\2;id|\1\5;/
t top
s/^ip|(A \([^|]*\)|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\3;iq|\1|\2|\4|\5;/
t top
s/^=[^|;]*|\([^|;]*\);iq|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ip|\2|\3|\1|\4|\5;/
t top
# instantiate the rule at R's levels
s/^ip||[^;]*;ix|[^;]*;id|\([^:|;]*\)/en|\1;&/
t top
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|[^;]*;ip||\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);ix|\([^|;]*\);id|\1\([:|][^;]*\);/ui|\2|\6|\5;if|\3|\4|\7;id|\1\8;/
t top
# result: RHS applied to the arguments before the major, then to the fields
# A rule whose body has no binder comes from the environment as DEPTHBODY
# (genenv.sed): its N leading lambdas are gone, DEPTH is N i's, and the
# variable of index k is \x1e with k+1 i's (never an empty back-reference).  Every
# lambda is applied and nothing under them is bound, so each argument just
# takes the place of its variable, the outermost first: no index moves.
# (The rule's variables are written with \x1e for #, so a bound variable
# inside an argument already put in is never taken for one of them.)
# im|DEPTHBODY|ARGS|SPINE|REST;   ij|DEPTHBODY|ARG|ARGS|SPINE|REST;
s/^=\(i*\)\([^|;]*\);if|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);id|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/im|\1\2|\7\4|\6|\8;/
t top
s/^im|\([^|;]*\)|\([^ (|;][^ |;]* \)\([^|;]*\)|/ij|\1|\2|\3|/
t top
s/^im|\([^|;]*\)|\(([^|;]*\)|/sc|sp|n||||\2;ik|\1|/
t top
s/^=\([^|;]*\)|\([^|;]*\);ik|\([^|;]*\)|/ij|\3|\1|\2|/
t top
/^ij|/{
:ijl
s/^\(ij|\(i*\)\([^ |;]* \)*\)\2 \([^|;]*\)|\([^|;]*\)|/\1\5\4|\5|/
t ijl
s/^ij|i\(ii*[^|;]*\)|[^|;]*|/im|\1|/
s/^ij|i\([^|;]*\)|[^|;]*||\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
s/^ij|.*/REJECT: an iota rule and its arguments do not fit/
b top
}
s/^=\([^|;]*\);if|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);id|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/wh|\5\4\2\1\6\3\7;/
t top
# a literal major premise: as constructors
s/^=+0 ;id|/=Nat.zero ;id|/
t top
s/^=+\([0-9]*\) ;id|/NS|\1|1;L0;id|/
t top
s/^="\([0-9u,.]*\) ;id|/S1|\1|;id|/
t top
# K-like recursor (an equality-like Prop: one constructor, no fields): the
# major premise need not be a constructor.  From its type I params indices
# build C params; if that has the major's type, use it (an attempt: if not,
# the term is stuck).  k3 collects the parameters, k6 compares the types.
# the major premise is in whnf: the recursor's entries, then the rule of
# its constructor (r), K-like reduction (K), or stuck
# (a constant at the major's head: ask for the rule of that constructor alone;
# when there is none, the environment answers with the recursor's entries)
s/^=\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ][^;]*\);id|\([^:|;]*\)/en|\5|\3;&/
t top
s/^=\([^;]*\);id|\([^:|;]*\)/en|\2;&/
t top
:g5
s/^F[^;]*{r \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;=\(\((A \)*\)\2\(:[^ |;]*\)* \([^|;]*\);id|\1\(:[^|;]*\)*|/ie|\4|\7|\3|\8;id|\1\8|/
t top
s/^F[^;]*{R \([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*{K \1|\([^|}]*\)|\([^}]*\)}[^;]*;=\([^;]*\);id|\1\([^;]*\);/ti|\5;k1|\3|\4|\2;!K|kn;id|\1\6;/
t top
s/^F[^;]*;=[^;]*;id|[^;]*|\([^|;]*\);/=\1;/
t top
#@G 6
/^[=F]/!{
/^[kw]/!b g6
}
/^=/{
/^=[^;]*;[kw]/!b g6
}
/^F/b g6
#@g 6
s/^=\([^|;]*\);k1|/wh|\1;k2|/
t top
s/^=\([^|;]*\);k2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/k7|\1|\2|\3|\4|\1;/
t top
s/^k7|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\)|\3|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/k3|\7|\5||\6\4 |\7|\8;/
t top
s/^k7|[^;]*;/X|the major premise has another type;/
t top
s/^k3|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\2;k4|\1|\3|\4|\5|\6;/
t top
s/^=\([^|;]*\)|\([^|;]*\);k4|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/k3|\3|\2|\4\1|\5|\6|\7;/
t top
s/^k3||[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ap||\3|\2|\1;k5|\4;/
t top
s/^=\([^|;]*\);k5|\([^|;]*\);/ti|\1;k6|\1|\2;/
t top
s/^=\([^|;]*\);k6|\([^|;]*\)|\([^|;]*\);!K|kn;/eq|\1|\3;!K|kn;=\2;/
t top
s/^kn;\(=[^;]*;\)\{0,1\}id|[^;]*|\([^|;]*\);/=\2;/
t top
# major is not a constructor: stuck
# (stuck: above, with the F frame)
# projection (J I %i t: reduce t; if it is I's constructor applied to the
# parameters and the fields, take field i (w3 skips the parameters, then i
# fields); otherwise stuck
s/^wh|\(\((A \)*\)(J \([^ ]*\) \(%i*\) \([^;]*\);/sc|sp|n||||\5;w1|\1|\3|\4;/
t top
s/^="\([0-9u,.]*\) ;w2|/S1|\1|;w2|/
t top
s/^=\([^|;]*\)|\([^|;]*\);w1|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\1;w2|\3|\4|\5|\2;/
t top
s/^=[^;]*;w2|[^|;]*|\([^|;]*\)|/en|\1;&/
t top
:g6
s/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\((A \)*\2\(:[^ |;]*\)* \([^|;]*\);w2|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/w3|\3\8|\6|\7|\9;/
t top
s/^F[^;]*;=\([^|;]*\);w2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/=\2(J \3 \4 \1\5;/
t top
# (stuck projection: above)
#@G 7
/^[=F]/!{
/^[delw]/!b g7
}
/^=/{
/^=[^;]*;[delw]/!b g7
}
/^F/{
/^F[^;]*;[dl]/!b g7
}
#@g 7
s/^\(w3|[^|;]*\)%i/\1(A %/
t top
s/^w3|\([^|;]*\)%|/w3|\1|/
t top
s/^w3|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\2;w4|\1|\3;/
t top
s/^=[^|;]*|\([^|;]*\);w4|\([^|;]*\)|\([^;]*\);/w3|\2|\1|\3;/
t top
s/^w3||\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\1;w5|\2|\3;/
t top
s/^=\([^|;]*\)|[^|;]*;w5|\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
t top
# delta: unfold a definition at the head, at the given levels
# (delta: above, with iota)
s/^=\([^|;]*\);dw|\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
t top
# nothing applies: weak head normal form
s/^w[hD]|\([^;]*\);/=\1;/
t top

# ------------------------------------------------------ definitional equality
# eq|S|T;  vanishes when S and T are definitionally equal, else raises X.
s/^eq|\([^|;]*\)|\1;//
t top
s/^eq|\([^|;]*\)|\([^|;]*\);/wh|\1;nd;l1|\2;/
t top
# Lazy unfolding, as Lean's kernel does it.  Both sides are first reduced
# without unfolding definitions (wh with nd; after it).  Then, while a side
# has a definition at its head: the taller one is unfolded (its height {h}
# comes from the export; none: 0); of two equally tall ones with the same
# head the arguments are compared first (ls), and only if that fails both
# are unfolded.  Neither has one: ew.
# lw|S|T;  la/lb/lc find the heights;  ld|HS|HT|S|T;
s/^=\([^|;]*\);l1|\([^|;]*\);/wh|\2;nd;l2|\1;/
t top
s/^=\([^|;]*\);l2|\([^|;]*\);/lw|\2|\1;/
t top
s/^=\([^|;]*\);l4|\([^|;]*\);/lw|\1|\2;/
t top
s/^=\([^|;]*\);l5|\([^|;]*\);/du|\2;nd;l2|\1;/
t top
s/^lw|\([^|;]*\)|\1;//
t top
s/^lw|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^;]*\);/en|\3;la|\1;/
t top
s/^lw|\([^;]*\);/lb||\1;/
t top
s/^F[^;]*{h \([0-9]*\)}{d \([^|}]*\)|[^;]*;la|\(\((A \)*\2[: ][^;]*\);/lb|\1|\3;/
t top
s/^F[^;]*{d \([^|}]*\)|[^;]*;la|\(\((A \)*\1[: ][^;]*\);/lb|000000|\2;/
t top
s/^F[^;]*;la|\([^;]*\);/lb||\1;/
t top
s/^lb|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\);/en|\5;lc|\1|\2|\3;/
t top
s/^lb|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ld|\1||\2|\3;/
t top
s/^F[^;]*{h \([0-9]*\)}{d \([^|}]*\)|[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\2[: ][^|;]*\);/ld|\3|\1|\4|\5;/
t top
s/^F[^;]*{d \([^|}]*\)|[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\1[: ][^|;]*\);/ld|\2|000000|\3|\4;/
t top
s/^F[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ld|\1||\2|\3;/
t top
s/^ld|||\([^;]*\);/ew|\1;/
t top
s/^ld|[0-9]*||\([^|;]*\)|\([^|;]*\);/du|\1;nd;l4|\2;/
t top
s/^ld||[0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l2|\1;/
t top
s/^ld|\([0-9]*\)1[0-9]*|\1[0][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)2[0-9]*|\1[01][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)3[0-9]*|\1[012][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)4[0-9]*|\1[0123][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)5[0-9]*|\1[01234][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)6[0-9]*|\1[012345][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)7[0-9]*|\1[0123456][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)8[0-9]*|\1[01234567][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)9[0-9]*|\1[012345678][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t top
s/^ld|\([0-9]*\)0[0-9]*|\1[123456789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|\([0-9]*\)1[0-9]*|\1[23456789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|\([0-9]*\)2[0-9]*|\1[3456789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|\([0-9]*\)3[0-9]*|\1[456789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|\([0-9]*\)4[0-9]*|\1[56789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|\([0-9]*\)5[0-9]*|\1[6789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|\([0-9]*\)6[0-9]*|\1[789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|\([0-9]*\)7[0-9]*|\1[89][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|\([0-9]*\)8[0-9]*|\1[9][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t top
s/^ld|[0-9]*|[0-9]*|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\)|\(\((A \)*\3[: ][^|;]*\);/ls|\1|\4;!K|lf|\1|\4;/
t top
s/^ld|[0-9]*|[0-9]*|\([^;]*\);/lf|\1;/
t top
s/^lf|\([^|;]*\)|\([^|;]*\);/du|\1;nd;l5|\2;/
t top
# du|TERM;  the definition at the head unfolded, then reduced as above
s/^du|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/en|\3;du|\1\3\4/
t top
s/^F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;du|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ui|\2|\6|\3;dw|\4|\7;/
t top
# ls|S|T;  one head, argument by argument
s/^ls|\([^|;]*\)|\1;//
t top
s/^ls|\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\) |\1\(:[^ |;]*\) ;/lq|\2|\3;/
t top
s/^ls|(A \([^|;]*\)|(A \([^|;]*\);/sc|sp|n||||\1;lg|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);lg|\([^|;]*\);/sc|sp|n||||\3;lh|\1|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);lh|\([^|;]*\)|\([^|;]*\);/ls|\3|\1;eq|\4|\2;/
t top
s/^ls|\([^|;]*\)|\([^|;]*\);/X|`\1` and `\2` are not definitionally equal;/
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
s/^=\([^|;]*\)|\([^|;]*\);ec|\([^|;]*\)|\([^|;]*\);/eq|\3|\1;ed|\4|\2|\3;/
t top
s/^ed|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\5 ||\1;ef|\5 |\2;gc|\5 ;\4~\5i~\6{x \5|\3}/
t top
s/^=\([^|;]*\);ef|\([^|;]*\)|\([^|;]*\);/sc|in|n||\2||\3;eg|\1;/
t top
s/^=\([^|;]*\);eg|\([^|;]*\);/eq|\2|\1;/
t top
# literals against constructors: 0 is Nat.zero, n+1 is Nat.succ n; a String
# literal is String.ofList of its characters
s/^ew|+0 |Nat.zero ;//
t top
s/^ew|Nat.zero |+0 ;//
t top
s/^ew|+\([1-9][0-9]*\) |\([^+][^|;]*\);/NS|\1|1;L0;ey|\2;/
t top
s/^ew|\([^+][^|;]*\)|+\([1-9][0-9]*\) ;/NS|\2|1;L0;ey|\1;/
t top
s/^ew|"\([0-9u,.]*\) |\([^"][^|;]*\);/S1|\1|;ex|\2;/
t top
s/^ew|\([^"][^|;]*\)|"\([0-9u,.]*\) ;/S1|\2|;ex|\1;/
t top
s/^=\([^|;]*\);ex|\([^|;]*\);/eq|\1|\2;/
t top
# (Nat.succ n is compared as it stands: whnf would make it a literal again)
s/^=\([^|;]*\);ey|\([^|;]*\);/ew|\1|\2;/
t top
# two projections of one field: equal structures
s/^ew|(J \([^ ]* %i* \)\([^|;]*\)|(J \1\([^|;]*\);/eq|\2|\3;/
t top
# eta: a lambda and a term t that is not one: compare with fun x => t x
s/^ew|(L \([^|;]*\)|\([^(][^|;]*\);/sc|sp|n||||\1;en|\2;/
t top
s/^ew|(L \([^|;]*\)|\(([AJ] [^|;]*\);/sc|sp|n||||\1;en|\2;/
t top
s/^ew|\([^(][^|;]*\)|(L \([^|;]*\);/sc|sp|n||||\2;en|\1;/
t top
s/^ew|\(([AJ] [^|;]*\)|(L \([^|;]*\);/sc|sp|n||||\2;en|\1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);en|\([^|;]*\);/eq|(L \1\2|(L \1(A \3# ;/
t top
# two stuck applications: equal functions and equal arguments; if that
# fails, still try structure eta and unit-like types (xs)
s/^ew|(A \([^|;]*\)|(A \([^|;]*\);/sc|sp|n||||\1;ea|\2;!K|xs|(A \1|(A \2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ea|\([^|;]*\);/sc|sp|n||||\3;eh|\1|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);eh|\([^|;]*\)|\([^|;]*\);/eq|\3|\1;eq|\4|\2;/
t top
s/^ew|\([^|;]*\)|\([^|;]*\);/xs|\1|\2;/
t top
:g7
# xs|S|T;  S and T in whnf did not match.  Proof irrelevance: if S's type A
# is a proposition, S and T are equal exactly when T's type is A.  (Lean
# tries this first; here only after the cheaper comparison failed, which
# decides the same: two proofs whose parts differ meet again here.)
#@G 8
/^[=F]/!{
/^[x]/!b g8
}
/^=/{
/^=[^;]*;[ex]/!b g8
}
/^F/{
/^F[^;]*;[x]/!b g8
}
#@g 8
s/^xs|\([^|;]*\)|\([^|;]*\);/ti|\1;ei|\1|\2;/
t top
s/^=!\([^;]*\);ei|\([^|;]*\)|\([^|;]*\);/xp|\2|\3;/
t top
s/^=\([^|;]*\);ei|\([^|;]*\)|\([^|;]*\);/ti|\1;ej|\1|\2|\3;/
t top
s/^=\([^|;]*\);ej|/wh|\1;ek|/
t top
s/^=!0 ;ek|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ti|\3;el|\1;/
t top
s/^=\([^|;]*\);el|\([^|;]*\);/eq|\2|\1;/
t top
s/^=[^;]*;ek|[^|;]*|\([^|;]*\)|\([^|;]*\);/xp|\1|\2;/
t top
# xp|S|T;  structure eta: if S is C params fields for a structure-like I,
# T must have S's type and each field i must equal (J I %i T)
s/^xp|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([^|;]*\)|/en|\3;&/
t top
s/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xp|\(\((A \)*\)\2\([: ][^|;]*\)|\([^|;]*\);/xt|\3\4|\5\2\7|\8|\1|\3;/
t top
s/^F[^;]*;xp|/xq|/
t top
s/^xp|/xq|/
t top
s/^xq|\([^|;]*\)|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([^|;]*\);/en|\4;&/
t top
s/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xq|\([^|;]*\)|\(\((A \)*\)\2\([: ][^|;]*\);/xt|\3\4|\6\2\8|\5|\1|\3;/
t top
s/^F[^;]*;xq|/xa|/
t top
s/^xq|/xa|/
t top
# xt|RUNS|S|T|I|NP;  only when C has all its arguments (RUNS of them)
s/^xt|\([^|;]*\)|\1\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ti|\1\2\3 \4;xu|\5;xv|\7|\4|\5|\6|%;/
t top
s/^xt|[^|;]*|\([^|;]*\)|\([^|;]*\)|[^;]*;/xa|\1|\2;/
t top
s/^=\([^|;]*\);xu|\([^|;]*\);/ti|\2;xw|\1;/
t top
s/^=\([^|;]*\);xw|\([^|;]*\);/eq|\2|\1;/
t top
s/^xv|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\2;xx|\1|\3;/
t top
s/^=[^|;]*|\([^|;]*\);xx|\([^|;]*\)|\([^;]*\);/xv|\2|\1|\3;/
t top
s/^xv|||[^;]*;//
t top
s/^xv||\([^|;]*\)|\([^;]*\);/sc|sp|n||||\1;xy|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);xy|\([^|;]*\)|\([^|;]*\)|\(%i*\);/eq|\1|(J \4 \5 \3;xv||\2|\3|\4|\5i;/
t top
# unit-like: S's type is a structure-like I whose constructor has no fields;
# then S and T are equal exactly when T has S's type
# (no structure: xq goes on to xa)
s/^xa|\([^|;]*\)|\([^|;]*\);/ti|\1;xb|\1|\2;/
t top
s/^=\([^|;]*\);xb|/wh|\1;xc|/
t top
s/^=\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[^|;]*;xc|/en|\3;&/
t top
:g8
s/^F[^;]*{S \([^|}]*\)|[^|}]*|[^|}]*|}[^;]*;=\(\((A \)*\1[: ][^|;]*\);xc|\([^|;]*\)|\([^|;]*\);/ti|\5;xw|\2;/
t top
s/^F[^;]*;=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/X|`\1` and `\2` are not definitionally equal;/
t top
#@G 9
/^[=F]/!{
/^[t]/!b g9
}
/^=/{
/^=[^;]*;[tx]/!b g9
}
/^F/b g9
#@g 9
s/^=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/X|`\1` and `\2` are not definitionally equal;/
t top

# --------------------------------------------------------- type inference --
# ty|TERM;  returns =TYPE;
# Sort u : Sort (succ u)
s/^t\([iy]\)|\([$[-][^ ]*\) ;/ex|\2 ;tx|\1;/
t top
s/^=\([^;]*\);tx|\([iy]\);/t\2|\1;/
t top
s/^ty|!\([^ |;]*\) ;/=!s<\1> ;/
t top
# literals: Nat and String
s/^ty|+[0-9][0-9]* ;/=Nat ;/
t top
s/^ty|"[0-9u,.]* ;/=String ;/
t top
# free variable: its type is in the local context
s/^ty|\(@[0-9]*\) ;\(.*{x \1|\([^}]*\)}.*\)$/=\3;\2/
t top
:g9
# constant: its type from the environment, at the given levels
/{a /s/^ty|\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* ;\(.*{[adt] \1|\([^|}]*\)|\([^|}]*\)|.*\)$/ui|\4|\2|\5;\3/
t top
#@G 10
/^[=F]/!{
/^[ty]/!b g10
}
/^=/{
/^=[^;]*;[ty]/!b g10
}
/^F/{
/^F[^;]*;[t]/!b g10
}
#@g 10
s/^ty|\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)* ;/en|\1;&/
t top
s/^F[^;]*{[adt] \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;ty|\1\(:[^ |;]*\)* ;/ui|\2|\4|\3;/
t top
s/^F[^;]*;ty|\([^ |;]*\) ;.*/REJECT: unknown constant \1/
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
# projection (J I %i t): t : I params, I structure-like; the type of field
# i of I's constructor at those parameters, each earlier field j replaced by
# (J I %j t).  In a Prop structure only proofs may be projected (y8 notes
# P/N), and no earlier field that is not a proof may be depended on.
s/^\(t[iy]\)|(J \([^ ]*\) \(%i*\) \([^;]*\);/\1|\4;y1|\2|\3|\4;/
t top
s/^=\([^|;]*\);y1|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ti|\1;y0|\1|\2|\3|\4;/
t top
s/^=\([^|;]*\);y0|/wh|\1;y9|/
t top
s/^=!0 ;y9|\([^;]*\);/y8|\1|P;/
t top
s/^=[^;]*;y9|\([^;]*\);/y8|\1|N;/
t top
s/^y8|\([^|;]*\)|\([^;]*\);/wh|\1;y2|\2;/
t top
s/^=[^;]*;y2|\([^|;]*\)|/en|\1;&/
t top
:g10
s/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\(\((A \)*\)\1\(:[^ |;]*\)* \([^|;]*\);y2|\1|\([^;]*\);/y3|\2|\6|\3|\7|\1|\8;/
t top
s/^F[^;]*;=[^;]*;y2|.*/REJECT: projection out of a term whose type is not a structure/
t top
# (not a structure: above)
#@G 11
/^[=F]/!{
/^[ty]/!b g11
}
/^=/{
/^=[^;]*;[ptyz]/!b g11
}
/^F/{
/^F[^;]*;[y]/!b g11
}
#@g 11
s/^y3|\([^|;]*\)|/en|\1;&/
t top
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;y3|\1|\([^|;]*\)|\([^;]*\);/ui|\2|\4|\3;y4|\5;/
t top
s/^F[^;]*;y3|.*/REJECT: a structure without its constructor/
t top
s/^=\([^|;]*\);y4|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\3;y5|\1|\2|\4;/
t top
s/^=\([^|;]*\)|\([^|;]*\);y5|\([^|;]*\)|\([^|;]*\)|\([^;]*\);/wh|\3;y6|\1|\4|\2|\5;/
t top
s/^=(P \([^|;]*\);y6|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\1;y7|\2|\3;/
t top
s/^=[^|;]*|\([^|;]*\);y7|\([^|;]*\)|\([^;]*\);/sc|in|n||\2||\1;y4|\3;/
t top
s/^=\([^|;]*\);y4||[^|;]*|\([^;]*\);/wh|\1;ya|\2|%;/
t top
# ya|I|%i|t|P/N|%j;  at field j
s/^=(P \([^|;]*\);ya|[^|;]*|\(%i*\)|[^|;]*|\([PN]\)|\2;/sc|sp|n||||\1;yb|\3;/
t top
s/^=\([^|;]*\)|[^|;]*;yb|N;/=\1;/
t top
s/^=\([^|;]*\)|[^|;]*;yb|P;/ti|\1;yc|\1;/
t top
s/^=\([^|;]*\);yc|/wh|\1;yd|/
t top
s/^=!0 ;yd|\([^|;]*\);/=\1;/
t top
s/^=[^;]*;yd|.*/REJECT: projection of a proposition to a non-proposition/
t top
s/^=(P \([^|;]*\);ya|\([^;]*\);/sc|sp|n||||\1;ye|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ye|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|N|\([^|;]*\);/sc|in|n||(J \3 \6 \5||\2;yg|\3|\4|\5|N|\6;/
t top
s/^=\([^|;]*\)|\([^|;]*\);ye|\([^;]*\);/ti|\1;yh|\2|\3;/
t top
s/^=\([^|;]*\);yh|/wh|\1;yi|/
t top
s/^=!0 ;yi|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|P|\([^|;]*\);/sc|in|n||(J \2 \5 \4||\1;yg|\2|\3|\4|P|\5;/
t top
s/^=[^;]*;yi|\([^|;]*\)|\([^;]*\);/sc|in|n||? ||\1;yj|\2;/
t top
s/^=[^;]*? [^;]*;yj|.*/REJECT: projection depends on a field that is not a proof/
t top
s/^=\([^|;]*\);yj|/=\1;yg|/
t top
s/^=\([^|;]*\);yg|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(%i*\);/wh|\1;ya|\2|\3|\4|\5|\6i;/
t top
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
# lambda (L T B): T a type, B at a fresh x : T has type U, then (P T U[x:=#0])
s/^ty|(L \([^;]*\);/sc|sp|n||||\1;tl;/
t top
s/^=\([^|;]*\)|\([^|;]*\);tl;/ty|\1;tm|\1|\2;/
t top
s/^=\([^|;]*\);tm|/wh|\1;tn|/
t top
s/^=![^ |;]* ;tn|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\4 ||\2;to|\1|\4 ;\3~\4i~\5{x \4|\1}/
t top
s/^=\([^|;]*\);tn|.*/REJECT: type expected, got `\1`/
t top
s/^=\([^|;]*\);to|\([^|;]*\)|\([^|;]*\);/ty|\1;tp|\2|\3;/
t top
s/^=\([^|;]*\);tp|\([^|;]*\)|\([^|;]*\);/sc|ab|n||\3||\1;tq|\2;gc|\3;/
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
s/^=!\([^ |;]*\) ;pc|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\5 ||\3;pd|\1;gc|\5 ;\4~\5i~\6{x \5|\2}/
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

# ti|TERM;  infer only: the type of a term already known to be well typed,
# without checking it again (Lean's infer_only); returns =TYPE;
s/^ti|\([^(]\)/ty|\1/
t top
s/^ti|(A \([^;]*\);/sc|sp|n||||\1;tj;/
t top
s/^=\([^|;]*\)|\([^|;]*\);tj;/ti|\1;tk|\2;/
t top
s/^=\([^|;]*\);tk|/wh|\1;tu|/
t top
s/^=(P \([^|;]*\);tu|\([^|;]*\);/sc|sp|n||||\1;tv|\2;/
t top
s/^=[^|;]*|\([^|;]*\);tv|\([^|;]*\);/sc|in|n||\2||\1;/
t top
s/^ti|(L \([^;]*\);/sc|sp|n||||\1;t1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);t1;\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\4 ||\2;t2|\1|\4 ;\3~\4i~\5{x \4|\1}/
t top
s/^=\([^|;]*\);t2|\([^|;]*\)|\([^|;]*\);/ti|\1;tp|\2|\3;/
t top
s/^ti|(P \([^;]*\);/sc|sp|n||||\1;t3;/
t top
s/^=\([^|;]*\)|\([^|;]*\);t3;/ti|\1;t4|\1|\2;/
t top
s/^=\([^|;]*\);t4|/wh|\1;t5|/
t top
s/^=!\([^ |;]*\) ;t5|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\5 ||\3;t6|\1;gc|\5 ;\4~\5i~\6{x \5|\2}/
t top
s/^=\([^|;]*\);t6|/ti|\1;pe|/
t top
s/^ti|(Z \([^;]*\);/sc|sp|n||||\1;t7;/
t top
s/^=[^|;]*|\([^|;]*\);t7;/sc|sp|n||||\1;t8;/
t top
s/^=\([^|;]*\)|\([^|;]*\);t8;/sc|in|n||\1||\2;t9;/
t top
s/^=\([^|;]*\);t9;/ti|\1;/
t top

# ------------------------------------------------------- building blocks --
# tw|N|FVS|TERM;  open N leading Pis (N: i's, or * for all) with fresh free
# variables, recording their types; returns =FVS|BODY;
s/^tw|i\(i*\)|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\3;tf|\1|\2;/
t top
s/^tw|\*|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\2;tf|*|\1;/
t top
s/^=\([^|;]*\)|\([^|;]*\);tf|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\6 ||\2;tg|\3|\4\6 ;\5~\6i~\7{x \6|\1}/
t top
s/^=\([^|;]*\);tg|\([^|;]*\)|\([^|;]*\);/tw|\2|\3|\1;/
t top
s/^tw|\**|\([^|;]*\)|\([^|;]*\);/=\1|\2;/
t top
s/^tw|.*/REJECT: fewer binders than parameters/
t top
:g11
# mk|K|FVS|BODY;  bind the free variables FVS around BODY (the last one
# innermost) with K = P (pi) or L (lambda); returns =TERM;
#@G 12
/^[=F]/!{
/^[amno]/!b g12
}
/^=/{
/^=[^;]*;[m]/!b g12
}
/^F/b g12
#@g 12
s/^mk|\([PL]\)|\([^|;]*\)\(@[0-9]*\) |\([^|;]*\);\(.*{x \3|\([^}]*\)}.*\)$/sc|ab|n||\3 ||\4;ml|\1|\2|\6;\5/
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
# oc|I|TEXT;  TEXT must not mention the constant I; oc|I J ..|TEXT: any of them
s/^oc|\([^ |;]*\) \([^|;]*\)|\([^|;]*\);/oc|\1|\3;oc|\2|\3;/
t top
s/^oc||[^;]*;//
t top
s/^oc|\([^|;]*\)|\([^|;]* \)\{0,1\}\1[ :].*/REJECT: \1 occurs where it may not/
t top
s/^oc|[^;]*;//
t top
# nz|LEVEL;  =N; if the level is never zero, =Z; if it may be (as Lean's
# is_not_zero: succ, max with such an arm, imax with such a second argument)
s/^\(nz|[^;]*\)'[^';]*'/\1Z/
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
:g12

# ------------------------------------------------------------- inductives --
# dN|I|:u|BLOCK|#PARAMS;   a block of (mutual) inductive types, as Lean's
# kernel does it: check the types and the constructors, then generate for
# each type I the recursor I.rec and its iota rules.
# BLOCK is  &I1 T1 $c T $c T &I2 T2 $c T ..  (each $c belongs to the &I before)
# Working state lives in tags {_x ...} after the environment:
#   _s :u  _v :'u' (the levels of the types)  _N names of the types
#   _p parameter variables  _y I|index variables  _u result level
#   _c c|I|fields|result indices   _r f|J|ys|indices  (recursive field f :
#   ys -> J .. indices)  _z f (field in Prop)  _E L/S (large or small
#   elimination)  _R/_W/_S the recursor's parameters, levels, motive sort
#   _T I|major  _A I|indices major  _m I|motive  _k c|minor|ihs
#   _H params motives minors  _G I|_H indices major  _Y I|type of I.rec
#   _P I|spine before I.rec's major  _Q c|iota rule  _Z parameter spine
# Nested inductive types, as Lean's kernel does them.  A type of the block
# may occur inside the parameters of an inductive type J declared before
# (Array Syntax, in a constructor of Syntax).  Every such J As becomes an
# auxiliary type of the block: its type and its constructors are J's, at
# J's levels there, with As for J's parameters.  The block so widened is
# checked as any mutual block (dO); in what it declares the auxiliary types
# are put back (vf, at the end): AUX params -> J As, a constructor AUX.c
# params -> c As, and the recursor of the k-th auxiliary type is I.rec_k.
#   {_0 names}  the types of the block so far   {_1}  the block as given is mutual
#   {_2 fvs}  the parameters, opened once       {_3}/{_4}  ' ' / '|' and their spine
#   {_5 K}  auxiliary types so far
#   {_6 AUX|I.rec_K|J's parameter spine|J LEVELS|As}   {_8 items}  new items
# vC|DONE|TODO;  walks the constructors; vw|OUT|IN;  walks one constructor
# type (parameters opened) from the left, as Lean's replace does.
s/^dN|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|#\(i*\);\(.*\)$/vm|\3|;vA|\1|\2|\3|#\4;\5{_5 0}/
t top
s/^vm|&\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^;]*\);/vm|\2|\3\1 ;/
t top
s/^vm|\$[^ ]* [^&$|;]*\([^|;]*\)|/vm|\1|/
t top
s/^vm||\([^ ;]* [^ ;][^;]*\);\(.*\)$/\2{_0 \1}{_1}/
t top
s/^vm||\([^;]*\);\(.*\)$/\2{_0 \1}/
t top
s/^vm|.*/REJECT: malformed inductive declaration/
t top
s/^vA|\([^|;]*\)|\([^|;]*\)|\(&[^ ]* \([^&$|;]*\)[^|;]*\)|#\(i*\);/qv|\2|;tw|\5||\4;vB|\1|\2|\3|#\5;/
t top
s/^=\([^|;]*\)|[^|;]*;vB|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(#i*\);\(.*\)$/ap| |\1||;v3;ap|\&|\1||;v4;vC||\4;vZ|\2|\3|\5;\6{_2 \1}/
t top
s/^= \([^|;]*\);v3;\(.*\)$/\2{_3  \1}/
t top
s/^=&\([^|;]*\);v4;\(.*\)$/\2{_4 |\1}/
t top
s/^vC|\([^|;]*\)|\(&[^ ]* [^&$|;]*\)\([^|;]*\);/vC|\1\2|\3;/
t top
s/^vC|\([^|;]*\)|\$\([^ ]*\) \([^&$|;]*\)\([^|;]*\);\(.*{_2 \([^}]*\)}.*\)$/vo|\6|\3;vD|\1|\2|\3|\4;\5/
t top
s/^vC|\([^|;]*\)|;vZ|\([^|;]*\)|\([^|;]*\)|\(#i*\);/dO|\2|\3|\1|\4;/
t top
s/^vC|.*/REJECT: malformed inductive declaration/
t top
# vo|FVS|T;  T's leading binders opened with the parameters: =BODY;  a binder
# type that is not the parameter's own type, letter for letter, is noted
# (vd): such a constructor may not hold a nested occurrence
s/^vo|\(@[0-9]*\) \([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\3;vp|\1|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);vp|\(@[0-9]*\)|\([^|;]*\);\(.*{x \3|\1}.*\)$/sc|in|n||\3 ||\2;vq|\4;\5/
t top
s/^=[^|;]*|\([^|;]*\);vp|\(@[0-9]*\)|\([^|;]*\);vD|/sc|in|n||\2 ||\1;vq|\3;vd|/
t top
s/^=[^|;]*|\([^|;]*\);vp|\(@[0-9]*\)|\([^|;]*\);/sc|in|n||\2 ||\1;vq|\3;/
t top
s/^=\([^|;]*\);vq|\([^|;]*\);/vo|\2|\1;/
t top
s/^vo||\([^|;]*\);/=\1;/
t top
s/^vo|.*/REJECT: a declaration does not take the parameters of its inductive type/
t top
s/^=\([^|;]*\);vD|/vw||\1;vE|/
t top
s/^=\([^|;]*\);vd|/vw||\1;ve|/
t top
# the constructor is walked: unchanged (vE, ve) it stays as it was given;
# changed (vF) it is closed again over the parameters
s/^=[^|;]*;v[Ee]|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vH|\1$\2 \3|\4;/
t top
s/^=\([^|;]*\);vF|\([^|;]*\)|\([^|;]*\)|[^|;]*|\([^|;]*\);\(.*{_2 \([^}]*\)}.*\)$/mk|P|\6|\1;vG|\2|\3|\4;\5/
t top
s/^=\([^|;]*\);vG|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vH|\2$\3 \1|\4;/
t top
s/^vH|\([^|;]*\)|\([^|;]*\);\(.*\){_8 \([^}]*\)}\(.*\)$/vC|\1|\2\4;\3\5/
t top
s/^vH|/vC|/
t top
# the walk: atoms and binders pass; a spine with a constant at its head that
# is not a type of the block is looked up
s/^vw|\([^|;]*\)|\(\([^ (|;][^ |;]* \)\{1,\}\)/vw|\1\2|/
t top
s/^vw|\([^|;]*\)|\(([LPZJ] \)/vw|\1\2|/
t top
s/^vw|\([^|;]*\)|\(\((A \)\{1,\}\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)\{0,1\} \)\([^;]*;.*{_0 \([^}]* \)\{0,1\}\4 \)/vw|\1\2|\6/
t top
s/^vw|\([^|;]*\)|\(\((A \)\{1,\}\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)\{0,1\} \([^;]*\);/en|\4;vx|\1|\2|\4|\5|\6;/
t top
s/^vw|\([^|;]*\)|\(\((A \)\{1,\}\)/vw|\1\2|/
t top
s/^vw|\([^|;]*\)|;/=\1;/
t top
s/^vw|.*/REJECT: malformed term in an inductive declaration/
t top
# vx|OUT|SPINE|J|LEVELS|REST;  J an inductive type: its parameters' worth of
# arguments is split off (vy); they are nested if they name a type of the block
s/^F[^;]*{i \([^|}]*\)|\([^|}]*\)|[^}]*}[^;]*;vx|\([^|;]*\)|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/vy|\2|\4||\6;vz|\3|\4|\1|\5|\6|\2;/
t top
s/^F[^;]*;vx|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vw|\1\2\3\4 |\5;/
t top
s/^vy|(A \([^|;]*\)|(A \([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\4;vY|\1|\2|\3;/
t top
s/^=\([^|;]*\)|\([^|;]*\);vY|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vy|\3|\4|\5\1|\2;/
t top
s/^vy||\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/=\1|\2|\3;/
t top
s/^vy|[^;]*;vz|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/vw|\1\2\3\4 |\5;/
t top
s/^=\([^|;]*\)|\([^|;]*\)|\([^|;]*\);vz|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/v5|\2|\1|\3|\4|\5|\6\7|\8|\9;/
t top
# v5|As|SPINE LEFT|REST|OUT|SPINE|J LEVELS|REST AS IT WAS|J's SPINE;
/^v5|\([^|;]* \)\{0,1\}\([^ (|;:][^ |;:]*\)\(:[^ |;]*\)\{0,1\} [^;]*;.*{_0 \([^}]* \)\{0,1\}\2 /s/^v5|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*|\([^|;]*\)|[^|;]*|\([^|;]*\);/vn|\4|\2|\5|\1|\3|\6;/
t top
s/^v5|[^|;]*|[^|;]*|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/vw|\1\2\3 |\4;/
t top
# vn|OUT|SPINE LEFT|J LEVELS|As|REST|J's SPINE;  a nested occurrence: the
# auxiliary type of J LEVELS As, made (vK) if there is none yet
s/^vn|[^|;]*|[^|;]*|[^|;]*|[^|;]*#.*/REJECT: the parameters of a nested inductive type contain local variables/
t top
s/^vn|[^|;]*|[^|;]*|[^|;]*|[^|;]*([LPZ] .*/REJECT: a binder in the parameters of a nested inductive type is not supported/
t top
s/^vn|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;\(.*{_6 \([^|}]*\)|[^|}]*|[^|}]*|\3|\4}.*\)$/vt|\1|\2|\7|\5;\6/
t top
s/^vn|\([^|;]*|[^|;]*|\([^|;]*\)|\([^|;]*\)|[^|;]*|\([^|;]*\)\);\(.*\){_5 \([0-9]*\)}/Na|\6|1;vK|\2|\3|\4;vn|\1;\5/
t top
s/^=\([0-9]*\);vK|\(\([^:|;]*\)[^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_0 \([^ }]*\) .*\)$/en|\7.rec_\1;v2;en|\3;vL|\7._n\1|\2|\4;\6{_5 \1}{_6 \7._n\1|\7.rec_\1|\5|\2|\4}/
t top
s/^F;v2;//
t top
s/^F[^;]*;v2;.*/REJECT: the recursor of a nested inductive type is already declared/
t top
s/^F[^;]*{i [^|}]*|[^|}]*|m}[^;]*;vL|.*/REJECT: a nested occurrence of a mutual inductive type is not supported/
t top
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|}[^;]*;vL|\([^|;]*\)|\1\([^|;]*\)|\([^|;]*\);\(.*\){_0 \([^}]*\)}/ui|\2|\5|\3;vP|\6;vQ|\&\4;vR|\4|\1|\5|\6;\7{_0 \8\4 }/
t top
s/^F[^;]*;vL|.*/REJECT: malformed nested inductive declaration/
t top
# J's type, or a constructor's, at the levels, with As for J's parameters
s/^=\([^|;]*\);vP|\([^|;]*\);/fx||\1;vS|\2;/
t top
s/^=\([^|;]*\);vS|\([^|;]*\);/vi|\2|\1;/
t top
s/^vi|\([^|;][^|;]*\)|(P \([^;]*\);/sc|sp|n||||\1;vI|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);vI|\([^|;]*\);/sc|sp|n||||\3;vJ|\1|\2;/
t top
s/^=[^|;]*|\([^|;]*\);vJ|\([^|;]*\)|\([^|;]*\);/sc|in|n||\2||\1;vU|\3;/
t top
s/^=\([^|;]*\);vU|\([^|;]*\);/vi|\2|\1;/
t top
s/^vi||\([^|;]*\);/fx||\1;/
t top
s/^vi|.*/REJECT: malformed nested inductive declaration/
t top
s/^=\([^|;]*\);vQ|\([^|;]*\);\(.*{_2 \([^}]*\)}.*\)$/mk|P|\4|\1;vT|\2;\3/
t top
s/^=\([^|;]*\);vT|\([^|;]*\);\(.*{_8 [^}]*\)}/\3\2 \1}/
t top
s/^=\([^|;]*\);vT|\([^|;]*\);\(.*\)$/\3{_8 \2 \1}/
t top
s/^vR|\([^|;]*\)|\([^|;]*\)|/en|\2;vW|\1|\2|/
t top
s/^F\([^;]*\){j \([^|}]*\)|\([^|}]*\)}\([^;]*\);vW|\([^|;]*\)|\2|\([^|;]*\)|\([^|;]*\);/F\1\4;vW|\5|\2|\6|\7;vX|\5|\3|\6|\7;/
t top
s/^F[^;]*;vW|[^;]*;//
t top
s/^vX|\([^|;]*\)|\([^|;]*\)|/en|\2;v1|\1|\2|/
t top
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|}[^;]*;v1|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/ui|\2|\5|\3;vP|\6;vQ|$\4.\1;/
t top
s/^F[^;]*;v1|.*/REJECT: malformed nested inductive declaration/
t top
# vt|OUT|SPINE LEFT|AUX|REST;  the occurrence becomes AUX at the block's
# levels applied to the parameters; the constructor is marked changed (vF)
s/^vt|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_v \([^}]*\)}.*{_2 \([^}]*\)}.*\)$/ap||\7|\3\6 |\7;vu|\1\2|\4;\5/
t top
s/^=[^|;]*;vu|[^|;]*|[^|;]*;ve|.*/REJECT: the parameters of a constructor with a nested occurrence differ from the type's/
t top
s/^=\([^|;]*\);vu|\([^|;]*\)|\([^|;]*\);v[EF]|/vw|\2\1|\3;vF|/
t top
s/^dO|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|#\(i*\);/pc|\2|\3;nm|\3|;qy|\3;qa|\2|\4|\3;qc||\3;qe;qm;qo|\3;qb|\3;gm|\3||;gt|\3;ja|\3;ks;kK|\3;/
t top
# names: every type, I.rec and every constructor must be new and distinct
/{Q}/s/^nm|\([&$]\)/nN|\1/
t top
#@G 13
/^[=F]/!{
/^[noqr]/!b g13
}
/^=/{
/^=[^;]*;[oqr]/!b g13
}
/^F/{
/^F[^;]*;[n]/!b g13
}
#@g 13
s/^nm|\([&$]\)\([^ ]*\) /en|\2;nM|\1\2 /
t top
s/^F[^;]*{[adtR] \([^|}]*\)|[^;]*;nM|[&$]\1 .*/REJECT: \1 is already declared/
t top
s/^F[^;]*;nM|&\([^ ]*\) /en|\1.rec;nR|\&\1 /
t top
s/^F[^;]*;nM|\$/nN|$/
t top
s/^F[^;]*{[adtR] \([^|}]*\)\.rec|[^;]*;nR|&\1 .*/REJECT: \1.rec is already declared/
t top
s/^F[^;]*;nR|/nN|/
t top
s/^nN|[&$]\([^ ]*\) [^|;]*|[^|;]* \1 .*/REJECT: \1 declared twice/
t top
s/^nN|&\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^|;]*\);/nm|\2|\3 \1 \1.rec ;/
t top
s/^nN|\$\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^|;]*\);/nm|\2|\3 \1 ;/
t top
s/^nm||[^;]*;//
t top
# input check of every term; the types of the types must be types
s/^qy|&[^ ]* \([^&$|;]*\)\([^|;]*\);/sc|ck|n||||\1;dr;ty|\1;ds;qy|\2;/
t top
s/^qy|\$[^ ]* \([^&$|;]*\)\([^|;]*\);/sc|ck|n||||\1;dr;qy|\2;/
t top
s/^qy|;//
t top
# the types become constants (for the constructor types); the parameters
# are the first type's first binders
s/^qa|\([^|;]*\)|\([^|;]*\)|&\([^ ]*\) \([^&$|;]*\)\([^|;]*\);\(.*\)$/qv|\1|;qn|\&\3 \4\5|;tw|\2||\4;qt|\&\3 \4\5;\6{_s \1}/
t top
s/^qv|:\([^:|]*\)\([^|;]*\)|\([^;]*\);/qv|\2|\3:'\1';/
t top
s/^qv||\([^;]*\);\(.*\)$/\2{_v \1}/
t top
s/^qn|&\([^ ]*\) \([^&$|;]*\)\([^|;]*\)|\([^|;]*\);\(.*{_s \([^}]*\)}.*\)$/qn|\3|\4\1 ;\5{a \1|\6|\2|}/
t top
s/^qn|\$[^ ]* [^&$|;]*\([^|;]*\)|/qn|\1|/
t top
s/^qn||\([^|;]*\);\(.*\)$/\2{_N \1}/
t top
s/^=\([^|;]*\)|[^|;]*;qt|\([^|;]*\);\(.*\)$/qu|\2;\3{_p \1}/
t top
# every type: same parameters (defeq), then indices, then a sort; all the
# types live in the same universe
s/^qu|&\([^ ]*\) \([^&$|;]*\)\([^|;]*\);\(.*{_p \([^}]*\)}.*\)$/op|\5|\2;qw|\1;qu|\3;\4/
t top
s/^qu|\$[^ ]* [^&$|;]*\([^|;]*\);/qu|\1;/
t top
s/^qu|;//
t top
s/^=\([^|;]*\);qw|\([^|;]*\);/tw|*||\1;qx|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);qx|\([^|;]*\);/wh|\2;qz|\3|\1;/
t top
s/^=!\([^ |;]*\) ;qz|\([^|;]*\)|\([^|;]*\);\(.*{_u \([^}]*\)}.*\)$/le|\1|\5;le|\5|\1;\4{_y \2|\3}/
t top
s/^=!\([^ |;]*\) ;qz|\([^|;]*\)|\([^|;]*\);\(.*\)$/\4{_y \2|\3}{_u \1}/
t top
s/^=\([^|;]*\);qz|.*/REJECT: an inductive type must end in a sort, not `\1`/
t top
# op|PARAMS|T;  T's first binders must have the parameters' types; they are
# opened with the parameter variables themselves; returns =REST;
s/^op|\(@[0-9]*\) \([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\3;oq|\1|\2;/
t top
s/^=\([^|;]*\)|\([^|;]*\);oq|\([^|;]*\)|\([^|;]*\);\(.*{x \3|\([^}]*\)}.*\)$/eq|\1|\6;sc|in|n||\3 ||\2;or|\4;\5/
t top
s/^=\([^|;]*\);or|\([^|;]*\);/op|\2|\1;/
t top
s/^op||\([^|;]*\);/=\1;/
t top
s/^op|.*/REJECT: a declaration does not take the parameters of its inductive type/
t top

# each constructor c : T of type I.  T is a type; its first binders are the
# parameters, then come the fields; the result must be I (at its own levels)
# applied to the parameters, then to indices that do not mention the types
s/^qc|[^|;]*|&\([^ ]*\) [^&$|;]*\([^|;]*\);/qc|\1|\2;/
t top
s/^qc|\([^|;]*\)|\$\([^ ]*\) \([^&$|;]*\)\([^|;]*\);\(.*{_p \([^}]*\)}.*\)$/ty|\3;ds;op|\6|\3;qd|\1|\2;qc|\1|\4;\5/
t top
s/^qc|[^|;]*|;//
t top
s/^=\([^|;]*\);qd|\([^|;]*\)|\([^|;]*\);/tw|*||\1;qs|\2|\3;/
t top
s/^=\([^|;]*\)|\([^|;]*\);qs|\([^|;]*\)|\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_y \3|\([^}]*\)}.*\)$/ap||\7\8|\3\6 |\7;qr|\3|\4|\1|\2;\5/
t top
s/^=\([^|;]*\);qr|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\1\([^|;]*\);\(.*{_N \([^}]*\)}.*{_y \2|\([^}]*\)}.*\)$/oc|\7|\5;rs|\8|\5;fl|\3|\4;\6{_c \3|\2|\4|\5}/
t top
s/^=[^;]*;qr|[^|;]*|\([^|;]*\)|.*/REJECT: constructor \1 must return its type applied to the parameters/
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
:g13
# each field f : F.  F's sort must fit under the result level (unless the
# types are propositions); a field in Prop is noted; then positivity
#@G 14
/^[=F]/!{
/^[fhpq]/!b g14
}
/^=/{
/^=[^;]*;[fhpq]/!b g14
}
/^F/b g14
#@g 14
s/^fl|\([^|;]*\)|\(@[0-9]*\) \([^|;]*\);\(.*{x \2|\([^}]*\)}.*\)$/ty|\5;fu|\2;po|\2||\5;fl|\1|\3;\4/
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
# po|f|YS|F;  strict positivity of field f.  After whnf: a Pi must not have
# the types in its domain and is opened (ys); if the head is one of the types
# J, it must be J applied to the parameters and to indices free of the types,
# and f is recursive: {_r f|J|ys|indices}; any other term must not mention them
s/^po|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\3;fx;pw|\1|\2;/
t top
s/^=\([^|;]*\);pw|\([^|;]*\)|\([^|;]*\);\(.*{_N \([^}]*\)}.*\)$/px|\5|\2|\3|\1;\4/
t top
s/^px|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\4;py|\1|\2|\3;/
t top
s/^=\([^|;]*\)|\([^|;]*\);py|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/oc|\3|\1;sc|in|n||\7 ||\2;pz|\4|\5\7 ;\6~\7i~\8{x \7|\1}/
t top
s/^=\([^|;]*\);pz|\([^|;]*\)|\([^|;]*\);/po|\2|\3|\1;/
t top
s/^px|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\)\([^ (!#@|;:][^ |;:]*\)\([^|;]*\);/pj|\6|\1|\2|\3|\4\6\7;/
t top
s/^px|\([^|;]*\)|[^|;]*|[^|;]*|\([^|;]*\);/oc|\1|\2;/
t top
s/^pj|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_y \1|\([^}]*\)}.*\)$/ap||\8\9|\1\7 |\8;pq|\2|\1|\3|\4|\5;\6/
t top
s/^pj|[^|;]*|\([^|;]*\)|[^|;]*|[^|;]*|\([^|;]*\);/oc|\1|\2;/
t top
s/^=\([^|;]*\);pq|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\1\([^|;]*\);\(.*{_y \3|\([^}]*\)}.*\)$/oc|\2|\6;rs|\8|\6;\7{_r \4|\3|\5|\6}/
t top
s/^=[^;]*;pq|.*/REJECT: non-positive occurrence of an inductive type/
t top

# elimination: into any sort if the result level is never zero; else only
# into Prop, unless there is a single type with no constructor, or with one
# whose every field is in Prop or is itself one of its result indices
s/^qe;\(.*{_u \([^}]*\)}.*\)$/nz|\2;qf;\1/
t top
s/^=N;qf;\(.*\)$/\1{_E L}/
t top
s/^=Z;qf;\(.*{_y [^}]*}.*{_y .*\)$/\1{_E S}/
t top
s/^=Z;qf;\(.*{_c [^}]*}.*{_c .*\)$/\1{_E S}/
t top
s/^=Z;qf;\(.*{_c [^|}]*|[^|}]*|\([^|}]*\)|\([^}]*\)}.*\)$/qi|\3|;qg|\2;\1/
t top
# qi|TERMS|ACC;  the terms that are free variables themselves: =VARS;
s/^qi||\([^|;]*\);/=\1;/
t top
s/^qi|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\1;qj|\2;/
t top
s/^=\(@[0-9]* \)|\([^|;]*\);qj|\([^|;]*\);/qi|\2|\3\1;/
t top
s/^=[^|;]*|\([^|;]*\);qj|\([^|;]*\);/qi|\1|\2;/
t top
s/^=\([^|;]*\);qg|\([^|;]*\);/qg|\2|\1;/
t top
s/^=Z;qf;\(.*\)$/\1{_E L}/
t top
s/^qg|\(@[0-9]*\) \([^|;]*\)|\([^|;]*\);\(.*{_z \1}.*\)$/qg|\2|\3;\4/
t top
s/^qg|\(@[0-9]*\) \([^|;]*\)|\(\([^|;]* \)\{0,1\}\1 [^|;]*\);/qg|\2|\3;/
t top
s/^qg||[^;]*;\(.*\)$/\1{_E L}/
t top
s/^qg|[^;]*;\(.*\)$/\1{_E S}/
t top

# the recursors' universes: large elimination adds a fresh parameter r
s/^qm;\(.*{_E L}.*\)$/qk|r;\1/
t top
s/^qk|\([^|;]*\);\(.*{_s [^}]*:\1[:}].*\)$/qk|\1_;\2/
t top
s/^qk|\([^|;]*\);\(.*{_s \([^}]*\)}.*{_v \([^}]*\)}.*\)$/\2{_R :\1\3}{_W :'\1'\4}{_S !'\1' }/
t top
s/^qm;\(.*{_s \([^}]*\)}.*{_v \([^}]*\)}.*\)$/\1{_R \2}{_W \3}{_S !0 }/
t top
# for each type I: major t : I params indices; motive m : indices -> t -> Sort
s/^qo|&\([^ ]*\) [^&$|;]*\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_y \1|\([^}]*\)}.*\)$/ap||\5\6|\1\4 |\5\6;qp|\1;qo|\2;\3/
t top
s/^qo|\$[^ ]* [^&$|;]*\([^|;]*\);/qo|\1;/
t top
s/^qo|;//
t top
s/^=\([^|;]*\);qp|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*{_y \2|\([^}]*\)}.*{_S \([^}]*\)}.*\)$/mk|P|\6\4 |\7;qq|\2;\3~\4i~\5{x \4|\1}{_T \2|\4}{_A \2|\6\4 }/
t top
s/^=\([^|;]*\);qq|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/\3~\4i~\5{x \4|\1}{_m \2|\4}/
t top

# minor premise of each constructor c of I with fields fs: for each
# recursive field f : ys -> J .. js an ih : ys -> motive_J js (f ys); then
# minor : fs -> ihs -> motive_I (c's indices) (c params fs)
s/^qb|&[^ ]* [^&$|;]*\([^|;]*\);/qb|\1;/
t top
s/^qb|\$\([^ ]*\) [^&$|;]*\([^|;]*\);\(.*{_c \1|[^|}]*|\([^|}]*\)|.*\)$/ha|\1|\4|;qb|\2;\3/
t top
s/^qb|;//
t top
s/^ha|\([^|;]*\)|\(@[0-9]*\) \([^|;]*\)|\([^|;]*\);\(.*{_r \2|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\7|\2 |\7;hb|\1|\3|\4|\6|\7|\8;\5/
t top
s/^=\([^|;]*\);hb|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/hc|\2|\3|\4|\5|\6|\7\1;/
t top
s/^hc|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_A \4|\([^}]*\)}.*{_m \4|\([^}]*\)}.*\)$/ap||\8|\9 |\6;hd|\1|\2|\3|\5;\7/
t top
s/^=\([^|;]*\);hd|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/mk|P|\5|\1;he|\2|\3|\4;/
t top
s/^=\([^|;]*\);he|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/ha|\2|\3|\4\6 ;\5~\6i~\7{x \6|\1}/
t top
s/^ha|\([^|;]*\)|@[0-9]* \([^|;]*\)|\([^|;]*\);/ha|\1|\2|\3;/
t top
s/^ha|\([^|;]*\)||\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_c \1|[^|}]*|\([^|}]*\)|.*\)$/ap||\5\6|\1\4 |\5\6;hf|\1|\2;\3/
t top
s/^=\([^|;]*\);hf|\([^|;]*\)|\([^|;]*\);\(.*{_c \2|\([^|}]*\)|[^|}]*|\([^}]*\)}.*{_A \5|\([^}]*\)}.*{_m \5|\([^}]*\)}.*\)$/ap||\7|\8 |\6\1;hg|\2|\3;\4/
t top
s/^=\([^|;]*\);hg|\([^|;]*\)|\([^|;]*\);\(.*{_c \2|[^|}]*|\([^|}]*\)|.*\)$/mk|P|\5\3|\1;hh|\2|\3;\4/
t top
s/^=\([^|;]*\);hh|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/\4~\5i~\6{x \5|\1}{_k \2|\5 |\3}/
t top
:g14

# the recursors: I.rec : params -> motives -> minors -> I's indices
#   -> (t : I params indices) -> motive_I indices t
#@G 15
/^[=F]/!{
/^[dgjk]/!b g15
}
/^=/{
/^=[^;]*;[gjk]/!b g15
}
/^F/{
/^F[^;]*;[d]/!b g15
}
#@g 15
s/^gm|&\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_m \1|\([^}]*\)}.*\)$/gm|\2|\3\6 |\4;\5/
t top
s/^gm|\$\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_k \1|\([^|}]*\)|.*\)$/gm|\2|\3|\4\6;\5/
t top
s/^gm||\([^|;]*\)|\([^|;]*\);\(.*{_p \([^}]*\)}.*\)$/\3{_H \4\1\2}/
t top
s/^gt|&\([^ ]*\) [^&$|;]*\([^|;]*\);\(.*{_A \1|\([^}]*\)}.*{_m \1|\([^}]*\)}.*\)$/ap||\4|\5 |\4;gu|\1;gt|\2;\3/
t top
s/^gt|\$[^ ]* [^&$|;]*\([^|;]*\);/gt|\1;/
t top
s/^gt|;//
t top
s/^=\([^|;]*\);gu|\([^|;]*\);\(.*{_A \2|\([^}]*\)}.*{_H \([^}]*\)}.*\)$/mk|P|\5\4|\1;gv|\2;\3{_G \2|\5\4}/
t top
s/^=\([^|;]*\);gv|\([^|;]*\);\(.*{_G \2|\([^}]*\)}.*\)$/ap||\4||;gw|\2;\3{_Y \2|\1}/
t top
s/^=(A \([^|;]*\);gw|\([^|;]*\);\(.*\)$/\3{_P \2|\1}/
t top

# iota rule of c: params motives minors indices fs => minor fs ihs, where
# the ih of a recursive field f : ys -> J .. js is
#   fun ys => J.rec params motives minors js (f ys)
s/^ja|&[^ ]* [^&$|;]*\([^|;]*\);/ja|\1;/
t top
s/^ja|\$\([^ ]*\) [^&$|;]*\([^|;]*\);\(.*{_c \1|[^|}]*|\([^|}]*\)|.*\)$/jv|\1|\4|;ja|\2;\3/
t top
s/^ja|;//
t top
s/^jv|\([^|;]*\)|\(@[0-9]*\) \([^|;]*\)|\([^|;]*\);\(.*{_r \2|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\7|\2 |\7;jw|\1|\3|\4|\6|\7|\8;\5/
t top
s/^=\([^|;]*\);jw|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/jx|\5|\6|\7\1;jz|\2|\3|\4;/
t top
s/^jx|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_W \([^}]*\)}.*{_H \([^}]*\)}.*{_G \1|\([^}]*\)}.*\)$/ap||\7|\1.rec\5 |\6\3;jy|\2;\4/
t top
s/^=\([^|;]*\);jy|\([^|;]*\);/mk|L|\2|\1;/
t top
s/^=\([^|;]*\);jz|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/jv|\2|\3|\4\1;/
t top
s/^jv|\([^|;]*\)|@[0-9]* \([^|;]*\)|\([^|;]*\);/jv|\1|\2|\3;/
t top
s/^jv|\([^|;]*\)||\([^|;]*\);\(.*{_c \1|[^|}]*|\([^|}]*\)|.*{_k \1|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\4\6|\5|\4\2;jb|\1;\3/
t top
s/^=\([^|;]*\);jb|\([^|;]*\);\(.*{_c \2|\([^|}]*\)|.*\)$/jd|\4|\2|\1;\3/
t top
s/^jd|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_y \1|\([^}]*\)}.*{_c \2|[^|}]*|\([^|}]*\)|.*{_H \([^}]*\)}.*\)$/mk|L|\7\5\6|\3;jc|\2;\4/
t top
s/^=\([^|;]*\);jc|\([^|;]*\);\(.*\)$/\3{_Q \2|\1}/
t top

# flags: K-like (one type in Prop, one constructor, no fields) and
# structure-like (one type, one constructor, no indices, not recursive)
s/^ks;\(.*{_y .*{_y .*\)$/\1/
t top
s/^ks;\(.*{_c .*{_c .*\)$/\1/
t top
s/^ks;\(.*{_u 0}.*{_c \([^|}]*\)|\([^|}]*\)||[^}]*}.*\)$/kt;\1{_K \3.rec|\3|\2}/
t top
s/^ks;/kt;/
t top
s/^kt;\(.*{_r .*\)$/\1/
t top
s/^kt;\(.*{_p \([^}]*\)}.*{_y [^|}]*|}.*{_c \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|.*\)$/ap||\2||;kv|\5;ku|\4|\3;\1/
t top
s/^=\([^|;]*\);kv|\([^|;]*\);/ap||\2||;kw|\1;/
t top
s/^=\([^|;]*\);kw|\([^|;]*\);ku|\([^|;]*\)|\([^|;]*\);\(.*\)$/\5{_S \3|\4|\2|\1}/
t top
s/^kt;//
t top

# the new declarations: the types, their constructors, each I.rec with its
# iota rules
s/^kK|\([^|;]*\);\(.*{_p \([^}]*\)}.*\)$/ap||\3||;kA|\1;\2/
t top
s/^=\([^|;]*\);kA|\([^|;]*\);\(.*\)$/kC||\2|\&;\3{_Z \1}/
t top
s/^kC|[^|;]*|&\([^ ]*\) \([^&$|;]*\)\([^|;]*\)|\([^&;]*\)&\([^;]*\);\(.*{_s \([^}]*\)}.*\)$/kD|\1|\3|\4{a \1|\7|\2|}{I \1}\&\5;\6/
t top
s/^kD|\([^|;]*\)|\([^|;]*\)|\([^&;]*\)&\([^;]*\);\(.*{_R \([^}]*\)}.*{_Y \1|\([^}]*\)}.*{_P \1|\([^}]*\)}.*{_Z \([^}]*\)}.*\)$/kC|\1|\2|\3\&\4{a \1.rec|\6|\7|}{R \1.rec|\8|\9}{i \1|\9|};\5/
t top
s/^kC|\([^|;]*\)|\$\([^ ]*\) \([^&$|;]*\)\([^|;]*\)|\([^&;]*\)&\([^;]*\);\(.*{_s \([^}]*\)}.*{_Q \2|\([^}]*\)}.*\)$/kC|\1|\4|\5{a \2|\8|\3|}{C \2|\1}{j \1|\2}\&\6{r \1.rec|\2|\9};\7/
t top
s/^kC|[^|;]*||\([^&;]*\)&\([^;]*\);/kE|\1\2;/
t top
s/^kE|\([^;]*\);\(.*{_S \([^}]*\)}.*\)$/kF|\1{S \3};\2/
t top
s/^kE|/kF|/
t top
s/^kF|\([^;]*\);\(.*{_K \([^}]*\)}.*\)$/vf|\1{K \3};\2/
t top
s/^kF|/vf|/
t top
# vf|ENTRIES;  what the block declares.  For each auxiliary type ({_6}, then
# {_7} while it is done): its recursor takes its name of the export (v0);
# the type and its constructors are not declared; every use of the type or
# of a constructor, applied to the parameters, is put back (vg: the
# arguments are split off, vk puts them into As for the parameters).
s/^vf|\([^;]*\);\(.*\){_6 \([^}]*\)}\(.*\)$/v0|\1;\2\4{_7 \3}/
t top
s/^\(v0|[^;]*[ |]\)\([^ |};:]*\)\.rec\([:| ][^;]*;.*{_7 \2|\([^|}]*\)|\)/\1\4\3/
t top
s/^\(v0|[^;]*\){[aIij] \([^|}]*\)\(|[^}]*\)\{0,1\}}\([^;]*;.*{_7 \2|\)/\1\4/
t top
s/^\(v0|[^;]*\){a \(\([^|}]*\)\.[^|}]*\)|[^}]*}{C \2|\3}\([^;]*;.*{_7 \3|\)/\1\4/
t top
s/^v0|\([^;]*{R \([^|}]*\)|[^|}]*|\)[^}]*\(}[^;]*;.*\){_7 \(\([^|}]*\)|\2|\([^|}]*\)|[^}]*\)}/vf|\1\6\3{_9 \4}/
t top
s/^v0|.*/REJECT: the recursor of an auxiliary type is missing/
t top
/{_9 /s/^vf|/vg|/
t top
# vg: every use of an auxiliary type or constructor is found by the shape
# of its name (no search with a remembered text over the long line)
s/^\(vg|[^;]*|\)[^ |};:(]*\._n[0-9][0-9]*\.\([^|}]*|\)/\1\2/
t top
s/^vg|\([^;]*[ |]\)\([^ |};:(]*\._n[0-9][0-9]*\)\([: ][^|};]*\)\([^;]*\);/v6|\2||\3;vj|\1\4;/
t top
s/^vg|\([^;]*[ |]\)\([^ |};:(]*\._n[0-9][0-9]*\)\.\([^ |};:]*\)\([: ][^|};]*\)\([^;]*\);/v6|\2|\3|\4;vj|\1\5;/
t top
s/^vg|/v7|/
t top
s/^\(v7|.*\){_9 [^}]*}/\1/
t top
s/^v7|/vf|/
t top
# v6|AUX|CONSTRUCTOR|LEVELS ARGS;vj|BEFORE^A AFTER;  applied to the parameters
s/^\(v6|[^;]*;vj|[^;]*\)\( \((A \)*\)\([^;]*;.*{_3 \2}\)/\1 \4/
t top
s/^\(v6|[^;]*;vj|[^;]*\)\(|\((A \)*\)\([^;]*;.*{_4 \2}\)/\1|\4/
t top
s/^v6|[^;]*;vj|[^;]*.*/REJECT: an auxiliary type is left in a nested inductive declaration/
t top
# the use stands at the block's own levels
s/^v6|\([^|;]*\)|\([^|;]*\)|\(:[^ ]*\) \([^;]*\);vj|\([^;]*;.*{_v \3}.*{_2 \([^}]*\)}.*{_9 \1|[^|}]*|[^|}]*|[^|}]*|\([^}]*\)}.*\)$/vk|\6|\7|\4;vj|\1|\2|\5/
t top
s/^v6|\([^|;]*\)|\([^|;]*\)| \([^;]*\);vj|\([^;]*;.*{_v }.*{_2 \([^}]*\)}.*{_9 \1|[^|}]*|[^|}]*|[^|}]*|\([^}]*\)}.*\)$/vk|\5|\6|\3;vj|\1|\2|\4/
t top
s/^v6|.*/REJECT: an auxiliary type is used at other levels/
t top
s/^vk|\(@[0-9]*\) \([^|;]*\)|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\4;vl|\1|\2|\3;/
t top
s/^\(=\([^|;]*\)|[^|;]*;vl|\(@[0-9]*\)|[^|;]*|[^|;]*\)\3 /\1\2/
t top
s/^=[^|;]*|\([^|;]*\);vl|[^|;]*|\([^|;]*\)|\([^|;]*\);/vk|\2|\3|\1;/
t top
s/^vk||\([^|;]*\)|\([^|;]*\);vj|\([^|;]*\)||\([^;]*\)\([^;]*\);\(.*{_9 \3|[^|}]*|\([^|}]*\)|\([^|}]*\)|.*\)$/vg|\4\7\8 \1\2\5;\6/
t top
s/^vk||\([^|;]*\)|\([^|;]*\);vj|\([^|;]*\)|\([^|;]*\)|\([^;]*\)\([^;]*\);\(.*{_9 \3|[^|}]*|\([^|}]*\)|[^:|}]*\([^|}]*\)|.*\)$/vg|\5\8\4\9 \1\2\6;\7/
t top
# nothing auxiliary may be left, and no name twice; a mutual block marks
# its types ({i I|..|m}: no nesting through them)
/{_5 [1-9]/s/^vf|[^;]*\._n[0-9][^;]*;.*/REJECT: an auxiliary type is left in a nested inductive declaration/
t top
/{_5 [1-9]/s/^vf|[^;]*{a \([^|}]*\)|[^;]*{a \1|.*/REJECT: \1 is declared twice/
t top
s/^\(vf|[^;]*{i [^|}]*|[^|}]*|\)\(}[^;]*;.*{_1}\)/\1m\2/
t top
s/^vf|/ok|/
t top

# ----------------------------------------------------------- declarations --
# decl|KIND|NAME|:u:v|TYPE|VALUE;  (from parse.sed)
s/^decl|bad|\([^|;]*\)|.*/REJECT: malformed declaration \1/
t top
# same: NAME is declared, at these universe parameters its type is TYPE
# (used to compare the recursors Sedno derives with those Lean exported)
s/^decl|same|\([^|;]*\)|/en|\1;&/
t top
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;decl|same|\1|\([^|;]*\)|\([^|;]*\)|;/sv|\4|;sm|\2|\3|\5;/
t top
s/^F[^;]*;decl|same|\([^|;]*\)|.*/REJECT: \1 is not declared/
t top
:g15
# (not declared: above)
s/^sv|:\([^:|]*\)\([^|;]*\)|\([^;]*\);/sv|\2|\3:'\1';/
t top
s/^sv||\([^;]*\);/=\1;/
t top
s/^=\([^;]*\);sm|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ui|\2|\1|\3;sn|\4;/
t top
s/^=\([^|;]*\);sn|\([^|;]*\);/eq|\1|\2;ok|;/
t top
# the name must be new ({Q}: the environment is the whole export, and the
# order of its declarations is checked apart)
/{Q}/s/^decl|\([a-z]\)/dcl|\1/
t top
#@G 16
/^[=F]/!{
/^[dop]/!b g16
}
/^=/{
/^=[^;]*;[d]/!b g16
}
/^F/{
/^F[^;]*;[d]/!b g16
}
#@g 16
s/^decl|\([a-z]*\)|\([^|;]*\)|/en|\2;&/
t top
s/^F[^;]*{[adtR] \([^|}]*\)|[^;]*;decl|[a-z]*|\1|.*/REJECT: \1 is already declared/
t top
s/^F[^;]*;decl|/dcl|/
t top
s/^dcl|[a-z]*|[^|;]*|[^|;]*:\([^:|;]*\)\(:[^:|;]*\)*:\1[:|].*/REJECT: universe parameter \1 twice/
t top
# quot: Lean's built-in quotients, with their fixed types, once Eq is Lean's
# Eq.  Quot.lift f h (Quot.mk r a) reduces to f a, Quot.ind h (Quot.mk r a)
# to h a: recursor-like entries {R}{r} (the rule's right-hand side takes the
# arguments before Quot.mk, then a)
s/^dcl|quot|/en|Eq;&/
t top
s/^F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*;dcl|quot|/en|Eq.refl;dcq|quot|/
t top
s/^F[^;]*{a Eq\.refl|:\([^:|]*\)|(P !'\1' (P # (A (A (A Eq:'\1' #i # # |}[^;]*;dcq|quot|[^;]*;/ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
s/^F[^;]*;dc[lq]|quot|.*/REJECT: quotients need Lean's Eq and Eq.refl first/
t top
# an inductive declaration goes on to the inductive section above
s/^dcl|inductive|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/fx||\3;dM|\1|\2|/
t top
s/^=\([^|;]*\);dM|\([^|;]*\)|\([^|;]*\)|/dN|\2|\3|\1|/
t top
s/^dcl|axiom|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|;/pc|\2|\3;sc|ck|n||||\3;dr;ty|\3;ds;ok|{a \1|\2|\3|};/
t top
s/^dcl|def|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{d \1|\2|\3|\4};/
t top
s/^dcl|theorem|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;dp;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
t top
# opaque: checked like a definition, kept like a theorem (never unfolded)
s/^dcl|opaque|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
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
:g16
