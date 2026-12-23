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
#            {B I|ILKPE} checked export flags: impredicative, large,
#            K, projections, eta. Absent for a legacy declaration.
#            {K N|I|C} recursor N of I has K-like reduction (C has no fields).
#            {H N|I|C|NF} a flagged structure recursor eliminating
#            into all sorts. Expand before reducing its major premise.
#            {E N|I|C|NF} recursor N of the structure-like I (constructor C,
#            NF as in {S}) whose sort is not written 0: a major premise that
#            is no constructor is expanded.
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
# environment append it for that one rule.
//{
/\n/D
s/.*//
b top
}
x
s/.*//
y//\n/
x
s/$//
:top
t top0
:top0
# the counter of names is a decimal number; a rule that takes a name leaves
# an i after it: one more.  The names grow longer in place and no name is
# the beginning of another: when the first digit behind the leading 9s
# turns from 8 to 9, three zeros come to the end (0001..8999, 9000000..
# 9899999, 9900000000..).  So a later name comes later in the order of the
# digits too, whatever the lengths, which is how the scanner tells that a
# named value is newer than a variable
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
:topx
/~X|/{
/;!K|/!{
//!{
s/\(~X|[^;]*;\).*/\1/
b split
}
}
}
/~=/b topr
/~F/b topf
/~[!LSXadefgik]/{
/~[!LSXa]/{
/~[!L]/{
/~!/{
/~!/!b Op
/~!K/b Kp214b
b Op
}
/~L/!b Op
/~L4/b Kp4c34
b Op
}
/~S/{
/~S/!b Op
/~S1/{
/~S1/b Kp5331
b Op
}
/~SO/b Kp534f
b Op
}
/~X/{
/~X/!b Op
/~X|/b Kp587c
b Op
}
/~a/!b Op
/~ap/{
/~ap/b Kp6170
b Op
}
/~az/b Kp617a
b Op
}
/~[def]/{
/~d/{
/~d/!b Op
/~dc/{
/~dc/b Kp6463
b Op
}
/~de/{
/~de/b Kp6465
b Op
}
/~du/b Kp6475
b Op
}
/~e/{
/~e/!b Op
/~e[HQSWZ]/{
/~e[HQ]/{
/~eH/{
/~eH/b Kp6548
b Op
}
/~eQ/b Kp6551
b Op
}
/~eS/{
/~eS/b Kp6553
b Op
}
/~eW/{
/~eW/b Kp6557
b Op
}
/~eZ/b Kp655a
b Op
}
/~e[dn]/{
/~ed/{
/~ed/b Kp6564
b Op
}
/~en/b Kp656e
b Op
}
/~eq/{
/~eq/b Kp6571
b Op
}
/~ew/{
/~ew/b Kp6577
b Op
}
/~ex/b Kp6578
b Op
}
/~f/!b Op
/~fx/b Kp6678
b Op
}
/~g/{
/~g/!b Op
/~gc/b Kp6763
b Op
}
/~i/{
/~i/!b Op
/~i[Mae]/{
/~iM/{
/~iM/b Kp694d
b Op
}
/~ia/{
/~ia/b Kp6961
b Op
}
/~ie/b Kp6965
b Op
}
/~ij/{
/~ij/b Kp696a
b Op
}
/~im/{
/~im/b Kp696d
b Op
}
/~ip/b Kp6970
b Op
}
/~k/!b Op
/~k[37]/{
/~k3/{
/~k3/b Kp6b33
b Op
}
/~k7/b Kp6b37
b Op
}
/~kn/{
/~kn/b Kp6b6e
b Op
}
/~ky/b Kp6b79
b Op
}
/~[lmnop]/{
/~[lm]/{
/~l/{
/~l/!b Op
/~l[CDFGITXY]/{
/~l[CDFG]/{
/~l[CD]/{
/~lC/{
/~lC/b Kp6c43
b Op
}
/~lD/b Kp6c44
b Op
}
/~lF/{
/~lF/b Kp6c46
b Op
}
/~lG/b Kp6c47
b Op
}
/~l[IT]/{
/~lI/{
/~lI/b Kp6c49
b Op
}
/~lT/b Kp6c54
b Op
}
/~lX/{
/~lX/b Kp6c58
b Op
}
/~lY/b Kp6c59
b Op
}
/~l[bdef]/{
/~l[bd]/{
/~lb/{
/~lb/b Kp6c62
b Op
}
/~ld/b Kp6c64
b Op
}
/~le/{
/~le/b Kp6c65
b Op
}
/~lf/b Kp6c66
b Op
}
/~l[pq]/{
/~lp/{
/~lp/b Kp6c70
b Op
}
/~lq/b Kp6c71
b Op
}
/~ls/{
/~ls/b Kp6c73
b Op
}
/~lw/b Kp6c77
b Op
}
/~m/!b Op
/~mk/b Kp6d6b
b Op
}
/~n/{
/~n/!b Op
/~nz/b Kp6e7a
b Op
}
/~o/{
/~o/!b Op
/~oC/{
/~oC/b Kp6f43
b Op
}
/~oc/{
/~oc/b Kp6f63
b Op
}
/~ok/b Kp6f6b
b Op
}
/~p/!b Op
/~pc/{
/~pc/b Kp7063
b Op
}
/~pu/b Kp7075
b Op
}
/~[stu]/{
/~s/{
/~s/!b Op
/~sc/{
/~sc/b Kp7363
b Op
}
/~sv/{
/~sv/b Kp7376
b Op
}
/~sy/b Kp7379
b Op
}
/~t/{
/~t/!b Op
/~ti/{
/~ti/b Kp7469
b Op
}
/~tw/{
/~tw/b Kp7477
b Op
}
/~ty/b Kp7479
b Op
}
/~u/!b Op
/~uO/{
/~uO/b Kp754f
b Op
}
/~ui/b Kp7569
b Op
}
/~w/{
/~w/!b Op
/~w3/{
/~w3/b Kp7733
b Op
}
/~wD/{
/~wD/b Kp7744
b Op
}
/~wh/b Kp7768
b Op
}
/~x/{
/~x/!b Op
/~x[Rap]/{
/~xR/{
/~xR/b Kp7852
b Op
}
/~xa/{
/~xa/b Kp7861
b Op
}
/~xp/b Kp7870
b Op
}
/~x[qs]/{
/~xq/{
/~xq/b Kp7871
b Op
}
/~xs/b Kp7873
b Op
}
/~xt/{
/~xt/b Kp7874
b Op
}
/~xv/b Kp7876
b Op
}
/~y/!b Op
/~y3/{
/~y3/b Kp7933
b Op
}
/~y8/b Kp7938
b Op
b Op
:topr
/~=[^;]*;[LSbdefgikl]/{
/~=[^;]*;[LSbde]/{
/~=[^;]*;[LS]/{
/~=[^;]*;L/{
/~=[^;]*;L/!b Or
/~=[^;]*;L[015]/{
/~=[^;]*;L0/{
/~=[^;]*;L0/b Kr4c30
b Or
}
/~=[^;]*;L1/{
/~=[^;]*;L1/b Kr4c31
b Or
}
/~=[^;]*;L5/b Kr4c35
b Or
}
/~=[^;]*;L6/{
/~=[^;]*;L6/b Kr4c36
b Or
}
/~=[^;]*;L7/{
/~=[^;]*;L7/b Kr4c37
b Or
}
/~=[^;]*;L8/b Kr4c38
b Or
}
/~=[^;]*;S/!b Or
/~=[^;]*;S[34]/{
/~=[^;]*;S3/{
/~=[^;]*;S3/b Kr5333
b Or
}
/~=[^;]*;S4/b Kr5334
b Or
}
/~=[^;]*;S5/{
/~=[^;]*;S5/b Kr5335
b Or
}
/~=[^;]*;Sw/b Kr5377
b Or
}
/~=[^;]*;b/{
/~=[^;]*;b/!b Or
/~=[^;]*;b[ab]/{
/~=[^;]*;ba/{
/~=[^;]*;ba/b Kr6261
b Or
}
/~=[^;]*;bb/b Kr6262
b Or
}
/~=[^;]*;bt/{
/~=[^;]*;bt/b Kr6274
b Or
}
/~=[^;]*;bw/b Kr6277
b Or
}
/~=[^;]*;d/{
/~=[^;]*;d/!b Or
/~=[^;]*;d[MQpq]/{
/~=[^;]*;d[MQ]/{
/~=[^;]*;dM/{
/~=[^;]*;dM/b Kr644d
b Or
}
/~=[^;]*;dQ/b Kr6451
b Or
}
/~=[^;]*;dp/{
/~=[^;]*;dp/b Kr6470
b Or
}
/~=[^;]*;dq/b Kr6471
b Or
}
/~=[^;]*;d[rs]/{
/~=[^;]*;dr/{
/~=[^;]*;dr/b Kr6472
b Or
}
/~=[^;]*;ds/b Kr6473
b Or
}
/~=[^;]*;dt/{
/~=[^;]*;dt/b Kr6474
b Or
}
/~=[^;]*;dv/{
/~=[^;]*;dv/b Kr6476
b Or
}
/~=[^;]*;dw/b Kr6477
b Or
}
/~=[^;]*;e/!b Or
/~=[^;]*;e[12ABKUVabc]/{
/~=[^;]*;e[12ABK]/{
/~=[^;]*;e[12]/{
/~=[^;]*;e1/{
/~=[^;]*;e1/b Kr6531
b Or
}
/~=[^;]*;e2/b Kr6532
b Or
}
/~=[^;]*;eA/{
/~=[^;]*;eA/b Kr6541
b Or
}
/~=[^;]*;eB/{
/~=[^;]*;eB/b Kr6542
b Or
}
/~=[^;]*;eK/b Kr654b
b Or
}
/~=[^;]*;e[UV]/{
/~=[^;]*;eU/{
/~=[^;]*;eU/b Kr6555
b Or
}
/~=[^;]*;eV/b Kr6556
b Or
}
/~=[^;]*;ea/{
/~=[^;]*;ea/b Kr6561
b Or
}
/~=[^;]*;eb/{
/~=[^;]*;eb/b Kr6562
b Or
}
/~=[^;]*;ec/b Kr6563
b Or
}
/~=[^;]*;e[fghij]/{
/~=[^;]*;e[fg]/{
/~=[^;]*;ef/{
/~=[^;]*;ef/b Kr6566
b Or
}
/~=[^;]*;eg/b Kr6567
b Or
}
/~=[^;]*;eh/{
/~=[^;]*;eh/b Kr6568
b Or
}
/~=[^;]*;ei/{
/~=[^;]*;ei/b Kr6569
b Or
}
/~=[^;]*;ej/b Kr656a
b Or
}
/~=[^;]*;e[kl]/{
/~=[^;]*;ek/{
/~=[^;]*;ek/b Kr656b
b Or
}
/~=[^;]*;el/b Kr656c
b Or
}
/~=[^;]*;en/{
/~=[^;]*;en/b Kr656e
b Or
}
/~=[^;]*;ex/{
/~=[^;]*;ex/b Kr6578
b Or
}
/~=[^;]*;ey/b Kr6579
b Or
}
/~=[^;]*;[fg]/{
/~=[^;]*;f/{
/~=[^;]*;f/!b Or
/~=[^;]*;fx/{
/~=[^;]*;fx/b Kr6678
b Or
}
/~=[^;]*;fy/b Kr6679
b Or
}
/~=[^;]*;g/!b Or
/~=[^;]*;gc/b Kr6763
b Or
}
/~=[^;]*;i/{
/~=[^;]*;i/!b Or
/~=[^;]*;i[LNbc]/{
/~=[^;]*;i[LN]/{
/~=[^;]*;iL/{
/~=[^;]*;iL/b Kr694c
b Or
}
/~=[^;]*;iN/b Kr694e
b Or
}
/~=[^;]*;ib/{
/~=[^;]*;ib/b Kr6962
b Or
}
/~=[^;]*;ic/b Kr6963
b Or
}
/~=[^;]*;i[df]/{
/~=[^;]*;id/{
/~=[^;]*;id/b Kr6964
b Or
}
/~=[^;]*;if/b Kr6966
b Or
}
/~=[^;]*;ik/{
/~=[^;]*;ik/b Kr696b
b Or
}
/~=[^;]*;iq/b Kr6971
b Or
}
/~=[^;]*;k/{
/~=[^;]*;k/!b Or
/~=[^;]*;k[12456M]/{
/~=[^;]*;k[124]/{
/~=[^;]*;k1/{
/~=[^;]*;k1/b Kr6b31
b Or
}
/~=[^;]*;k2/{
/~=[^;]*;k2/b Kr6b32
b Or
}
/~=[^;]*;k4/b Kr6b34
b Or
}
/~=[^;]*;k5/{
/~=[^;]*;k5/b Kr6b35
b Or
}
/~=[^;]*;k6/{
/~=[^;]*;k6/b Kr6b36
b Or
}
/~=[^;]*;kM/b Kr6b4d
b Or
}
/~=[^;]*;k[Nop]/{
/~=[^;]*;kN/{
/~=[^;]*;kN/b Kr6b4e
b Or
}
/~=[^;]*;ko/{
/~=[^;]*;ko/b Kr6b6f
b Or
}
/~=[^;]*;kp/b Kr6b70
b Or
}
/~=[^;]*;kq/{
/~=[^;]*;kq/b Kr6b71
b Or
}
/~=[^;]*;kr/{
/~=[^;]*;kr/b Kr6b72
b Or
}
/~=[^;]*;kx/b Kr6b78
b Or
}
/~=[^;]*;l/!b Or
/~=[^;]*;l[12345E]/{
/~=[^;]*;l[123]/{
/~=[^;]*;l1/{
/~=[^;]*;l1/b Kr6c31
b Or
}
/~=[^;]*;l2/{
/~=[^;]*;l2/b Kr6c32
b Or
}
/~=[^;]*;l3/b Kr6c33
b Or
}
/~=[^;]*;l4/{
/~=[^;]*;l4/b Kr6c34
b Or
}
/~=[^;]*;l5/{
/~=[^;]*;l5/b Kr6c35
b Or
}
/~=[^;]*;lE/b Kr6c45
b Or
}
/~=[^;]*;l[Ogh]/{
/~=[^;]*;lO/{
/~=[^;]*;lO/b Kr6c4f
b Or
}
/~=[^;]*;lg/{
/~=[^;]*;lg/b Kr6c67
b Or
}
/~=[^;]*;lh/b Kr6c68
b Or
}
/~=[^;]*;lm/{
/~=[^;]*;lm/b Kr6c6d
b Or
}
/~=[^;]*;ln/{
/~=[^;]*;ln/b Kr6c6e
b Or
}
/~=[^;]*;lo/b Kr6c6f
b Or
}
/~=[^;]*;[mnops]/{
/~=[^;]*;[mn]/{
/~=[^;]*;m/{
/~=[^;]*;m/!b Or
/~=[^;]*;ml/b Kr6d6c
b Or
}
/~=[^;]*;n/!b Or
/~=[^;]*;nd/b Kr6e64
b Or
}
/~=[^;]*;o/{
/~=[^;]*;o/!b Or
/~=[^;]*;o[ABD]/{
/~=[^;]*;oA/{
/~=[^;]*;oA/b Kr6f41
b Or
}
/~=[^;]*;oB/{
/~=[^;]*;oB/b Kr6f42
b Or
}
/~=[^;]*;oD/b Kr6f44
b Or
}
/~=[^;]*;oE/{
/~=[^;]*;oE/b Kr6f45
b Or
}
/~=[^;]*;oL/{
/~=[^;]*;oL/b Kr6f4c
b Or
}
/~=[^;]*;oM/b Kr6f4d
b Or
}
/~=[^;]*;p/{
/~=[^;]*;p/!b Or
/~=[^;]*;p[abc]/{
/~=[^;]*;pa/{
/~=[^;]*;pa/b Kr7061
b Or
}
/~=[^;]*;pb/{
/~=[^;]*;pb/b Kr7062
b Or
}
/~=[^;]*;pc/b Kr7063
b Or
}
/~=[^;]*;pd/{
/~=[^;]*;pd/b Kr7064
b Or
}
/~=[^;]*;pe/{
/~=[^;]*;pe/b Kr7065
b Or
}
/~=[^;]*;pf/b Kr7066
b Or
}
/~=[^;]*;s/!b Or
/~=[^;]*;s[CJ]/{
/~=[^;]*;sC/{
/~=[^;]*;sC/b Kr7343
b Or
}
/~=[^;]*;sJ/b Kr734a
b Or
}
/~=[^;]*;sQ/{
/~=[^;]*;sQ/b Kr7351
b Or
}
/~=[^;]*;sm/{
/~=[^;]*;sm/b Kr736d
b Or
}
/~=[^;]*;sn/b Kr736e
b Or
}
/~=[^;]*;[tuw]/{
/~=[^;]*;t/{
/~=[^;]*;t/!b Or
/~=[^;]*;t[123456789MSXabc]/{
/~=[^;]*;t[1234567]/{
/~=[^;]*;t[123]/{
/~=[^;]*;t1/{
/~=[^;]*;t1/b Kr7431
b Or
}
/~=[^;]*;t2/{
/~=[^;]*;t2/b Kr7432
b Or
}
/~=[^;]*;t3/b Kr7433
b Or
}
/~=[^;]*;t[45]/{
/~=[^;]*;t4/{
/~=[^;]*;t4/b Kr7434
b Or
}
/~=[^;]*;t5/b Kr7435
b Or
}
/~=[^;]*;t6/{
/~=[^;]*;t6/b Kr7436
b Or
}
/~=[^;]*;t7/b Kr7437
b Or
}
/~=[^;]*;t[89MS]/{
/~=[^;]*;t[89]/{
/~=[^;]*;t8/{
/~=[^;]*;t8/b Kr7438
b Or
}
/~=[^;]*;t9/b Kr7439
b Or
}
/~=[^;]*;tM/{
/~=[^;]*;tM/b Kr744d
b Or
}
/~=[^;]*;tS/b Kr7453
b Or
}
/~=[^;]*;t[Xa]/{
/~=[^;]*;tX/{
/~=[^;]*;tX/b Kr7458
b Or
}
/~=[^;]*;ta/b Kr7461
b Or
}
/~=[^;]*;tb/{
/~=[^;]*;tb/b Kr7462
b Or
}
/~=[^;]*;tc/b Kr7463
b Or
}
/~=[^;]*;t[defgjkl]/{
/~=[^;]*;t[def]/{
/~=[^;]*;td/{
/~=[^;]*;td/b Kr7464
b Or
}
/~=[^;]*;te/{
/~=[^;]*;te/b Kr7465
b Or
}
/~=[^;]*;tf/b Kr7466
b Or
}
/~=[^;]*;t[gj]/{
/~=[^;]*;tg/{
/~=[^;]*;tg/b Kr7467
b Or
}
/~=[^;]*;tj/b Kr746a
b Or
}
/~=[^;]*;tk/{
/~=[^;]*;tk/b Kr746b
b Or
}
/~=[^;]*;tl/b Kr746c
b Or
}
/~=[^;]*;t[mnop]/{
/~=[^;]*;t[mn]/{
/~=[^;]*;tm/{
/~=[^;]*;tm/b Kr746d
b Or
}
/~=[^;]*;tn/b Kr746e
b Or
}
/~=[^;]*;to/{
/~=[^;]*;to/b Kr746f
b Or
}
/~=[^;]*;tp/b Kr7470
b Or
}
/~=[^;]*;t[qu]/{
/~=[^;]*;tq/{
/~=[^;]*;tq/b Kr7471
b Or
}
/~=[^;]*;tu/b Kr7475
b Or
}
/~=[^;]*;tv/{
/~=[^;]*;tv/b Kr7476
b Or
}
/~=[^;]*;tx/b Kr7478
b Or
}
/~=[^;]*;u/{
/~=[^;]*;u/!b Or
/~=[^;]*;u[ABCFGH]/{
/~=[^;]*;u[ABC]/{
/~=[^;]*;uA/{
/~=[^;]*;uA/b Kr7541
b Or
}
/~=[^;]*;uB/{
/~=[^;]*;uB/b Kr7542
b Or
}
/~=[^;]*;uC/b Kr7543
b Or
}
/~=[^;]*;uF/{
/~=[^;]*;uF/b Kr7546
b Or
}
/~=[^;]*;uG/{
/~=[^;]*;uG/b Kr7547
b Or
}
/~=[^;]*;uH/b Kr7548
b Or
}
/~=[^;]*;u[IJP]/{
/~=[^;]*;uI/{
/~=[^;]*;uI/b Kr7549
b Or
}
/~=[^;]*;uJ/{
/~=[^;]*;uJ/b Kr754a
b Or
}
/~=[^;]*;uP/b Kr7550
b Or
}
/~=[^;]*;uW/{
/~=[^;]*;uW/b Kr7557
b Or
}
/~=[^;]*;uY/{
/~=[^;]*;uY/b Kr7559
b Or
}
/~=[^;]*;uZ/b Kr755a
b Or
}
/~=[^;]*;w/!b Or
/~=[^;]*;w[124]/{
/~=[^;]*;w1/{
/~=[^;]*;w1/b Kr7731
b Or
}
/~=[^;]*;w2/{
/~=[^;]*;w2/b Kr7732
b Or
}
/~=[^;]*;w4/b Kr7734
b Or
}
/~=[^;]*;w5/{
/~=[^;]*;w5/b Kr7735
b Or
}
/~=[^;]*;wk/{
/~=[^;]*;wk/b Kr776b
b Or
}
/~=[^;]*;wx/b Kr7778
b Or
}
/~=[^;]*;x/{
/~=[^;]*;x/!b Or
/~=[^;]*;x[DEFKMN]/{
/~=[^;]*;x[DEF]/{
/~=[^;]*;xD/{
/~=[^;]*;xD/b Kr7844
b Or
}
/~=[^;]*;xE/{
/~=[^;]*;xE/b Kr7845
b Or
}
/~=[^;]*;xF/b Kr7846
b Or
}
/~=[^;]*;xK/{
/~=[^;]*;xK/b Kr784b
b Or
}
/~=[^;]*;xM/{
/~=[^;]*;xM/b Kr784d
b Or
}
/~=[^;]*;xN/b Kr784e
b Or
}
/~=[^;]*;x[bcu]/{
/~=[^;]*;xb/{
/~=[^;]*;xb/b Kr7862
b Or
}
/~=[^;]*;xc/{
/~=[^;]*;xc/b Kr7863
b Or
}
/~=[^;]*;xu/b Kr7875
b Or
}
/~=[^;]*;xw/{
/~=[^;]*;xw/b Kr7877
b Or
}
/~=[^;]*;xx/{
/~=[^;]*;xx/b Kr7878
b Or
}
/~=[^;]*;xy/b Kr7879
b Or
}
/~=[^;]*;y/{
/~=[^;]*;y/!b Or
/~=[^;]*;y[01245679DI]/{
/~=[^;]*;y[01245]/{
/~=[^;]*;y[01]/{
/~=[^;]*;y0/{
/~=[^;]*;y0/b Kr7930
b Or
}
/~=[^;]*;y1/b Kr7931
b Or
}
/~=[^;]*;y2/{
/~=[^;]*;y2/b Kr7932
b Or
}
/~=[^;]*;y4/{
/~=[^;]*;y4/b Kr7934
b Or
}
/~=[^;]*;y5/b Kr7935
b Or
}
/~=[^;]*;y[67]/{
/~=[^;]*;y6/{
/~=[^;]*;y6/b Kr7936
b Or
}
/~=[^;]*;y7/b Kr7937
b Or
}
/~=[^;]*;y9/{
/~=[^;]*;y9/b Kr7939
b Or
}
/~=[^;]*;yD/{
/~=[^;]*;yD/b Kr7944
b Or
}
/~=[^;]*;yI/b Kr7949
b Or
}
/~=[^;]*;y[Zabcd]/{
/~=[^;]*;y[Za]/{
/~=[^;]*;yZ/{
/~=[^;]*;yZ/b Kr795a
b Or
}
/~=[^;]*;ya/b Kr7961
b Or
}
/~=[^;]*;yb/{
/~=[^;]*;yb/b Kr7962
b Or
}
/~=[^;]*;yc/{
/~=[^;]*;yc/b Kr7963
b Or
}
/~=[^;]*;yd/b Kr7964
b Or
}
/~=[^;]*;y[eg]/{
/~=[^;]*;ye/{
/~=[^;]*;ye/b Kr7965
b Or
}
/~=[^;]*;yg/b Kr7967
b Or
}
/~=[^;]*;yh/{
/~=[^;]*;yh/b Kr7968
b Or
}
/~=[^;]*;yi/{
/~=[^;]*;yi/b Kr7969
b Or
}
/~=[^;]*;yj/b Kr796a
b Or
}
/~=[^;]*;z/!b Or
/~=[^;]*;z[abcd]/{
/~=[^;]*;z[ab]/{
/~=[^;]*;za/{
/~=[^;]*;za/b Kr7a61
b Or
}
/~=[^;]*;zb/b Kr7a62
b Or
}
/~=[^;]*;zc/{
/~=[^;]*;zc/b Kr7a63
b Or
}
/~=[^;]*;zd/b Kr7a64
b Or
}
/~=[^;]*;z[ef]/{
/~=[^;]*;ze/{
/~=[^;]*;ze/b Kr7a65
b Or
}
/~=[^;]*;zf/b Kr7a66
b Or
}
/~=[^;]*;zg/{
/~=[^;]*;zg/b Kr7a67
b Or
}
/~=[^;]*;zt/{
/~=[^;]*;zt/b Kr7a74
b Or
}
/~=[^;]*;zv/b Kr7a76
b Or
b Or
:topf
/~F[^;]*;[Sdik]/{
/~F[^;]*;[Sd]/{
/~F[^;]*;S/{
/~F[^;]*;S/!b Of
/~F[^;]*;S[ABC]/{
/~F[^;]*;SA/{
/~F[^;]*;SA/b Kf5341
b Of
}
/~F[^;]*;SB/{
/~F[^;]*;SB/b Kf5342
b Of
}
/~F[^;]*;SC/b Kf5343
b Of
}
/~F[^;]*;S[DE]/{
/~F[^;]*;SD/{
/~F[^;]*;SD/b Kf5344
b Of
}
/~F[^;]*;SE/b Kf5345
b Of
}
/~F[^;]*;SF/{
/~F[^;]*;SF/b Kf5346
b Of
}
/~F[^;]*;SG/b Kf5347
b Of
}
/~F[^;]*;d/!b Of
/~F[^;]*;dc/{
/~F[^;]*;dc/b Kf6463
b Of
}
/~F[^;]*;de/{
/~F[^;]*;de/b Kf6465
b Of
}
/~F[^;]*;du/b Kf6475
b Of
}
/~F[^;]*;i/{
/~F[^;]*;i/!b Of
/~F[^;]*;iE/{
/~F[^;]*;iE/b Kf6945
b Of
}
/~F[^;]*;ie/{
/~F[^;]*;ie/b Kf6965
b Of
}
/~F[^;]*;ip/b Kf6970
b Of
}
/~F[^;]*;k/!b Of
/~F[^;]*;kz/b Kf6b7a
b Of
}
/~F[^;]*;[lt]/{
/~F[^;]*;l/{
/~F[^;]*;l/!b Of
/~F[^;]*;l[MN]/{
/~F[^;]*;lM/{
/~F[^;]*;lM/b Kf6c4d
b Of
}
/~F[^;]*;lN/b Kf6c4e
b Of
}
/~F[^;]*;la/{
/~F[^;]*;la/b Kf6c61
b Of
}
/~F[^;]*;lc/b Kf6c63
b Of
}
/~F[^;]*;t/!b Of
/~F[^;]*;ty/b Kf7479
b Of
}
/~F[^;]*;w/{
/~F[^;]*;w/!b Of
/~F[^;]*;wD/{
/~F[^;]*;wD/b Kf7744
b Of
}
/~F[^;]*;wh/b Kf7768
b Of
}
/~F[^;]*;x/{
/~F[^;]*;x/!b Of
/~F[^;]*;xp/{
/~F[^;]*;xp/b Kf7870
b Of
}
/~F[^;]*;xq/b Kf7871
b Of
}
/~F[^;]*;y/!b Of
/~F[^;]*;y3/b Kf7933
b Of
b Of
:Kp214b
s/~!K|[^;]*;/~/
t Dtop
b end
:Kp4c34
s/~\(L4|[^;]*;\)nG;/~\1/
t top
s/~L4|\(N[^|]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\2;L5|\1|\3;/
t DKp7363
b end
:Kp5331
s/~S1|\([0-9][0-9]*\)\.\{0,1\}\([0-9u,.]*\)|\([^|;]*\);/~S1|\2|\3(A (A (A List.cons:0 Char (A Char.ofNat +\1 ;/
t Kp5331
s/~S1||\([^|;]*\);/~=(A String.ofList \1(A List.nil:0 Char ;/
t topr
s/~S1|u\([0-9]*\),\([0-9]*\)\./~NS|\1|192;S3|,\2|/
t Utop
s/~S1|u\([0-9]*\),\([0-9]*\)|/~NS|\1|192;S3|,\2||/
t Utop
s/~S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\)\./~NS|\1|224;S3|,\2,\3|/
t Utop
s/~S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\)|/~NS|\1|224;S3|,\2,\3||/
t Utop
s/~S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\),\([0-9]*\)\./~NS|\1|240;S3|,\2,\3,\4|/
t Utop
s/~S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\),\([0-9]*\)|/~NS|\1|240;S3|,\2,\3,\4||/
t Utop
b end
:Kp534f
s/~SO|\([^|;]*\);=String ;/~S1|\1|;tS;/
t Kp5331
b end
:Kp587c
s/~X|[^;]*;\([^!;~][^;]*;\)*!K|\([^;]*\);/~\2;/
t top
s/~X|[^;]*;.*{w \([^}]*\)}.*/~REJECT: \1/
t top
s/~X|\([^;]*\);.*/~REJECT: \1/
t top
b end
:Kp6170
s/~ap|\([^|]*\)|[^ |;]* \([^|;]*\)|/~ap|\1(A |\2|/
t top
s/~ap|\([^|;]*\)||\([^|;]*\)|\([^|;]*\);/~=\1\2\3;/
t topr
b end
:Kp617a
s/~\(az|[^;]*\)'[^';]*'/~\1N/
t topx
s/~\(az|[^;]*\)0/~\1Z/
t topx
s/~\(az|[^;]*\)s<[NZ]>/~\1N/
t topx
s/~\(az|[^;]*\)m<Z,Z>/~\1Z/
t topx
s/~\(az|[^;]*\)m<[NZ],[NZ]>/~\1N/
t topx
s/~\(az|[^;]*\)i<[NZ],\([NZ]\)>/~\1\2/
t topx
s/~az|\([NZ]\);/~=\1;/
t topr
s/~az|.*/~REJECT: a universe level that cannot be read/
t top
b end
:Kp6463
s/~dcl|[a-z]*|[^|;]*|[^|;]*:\([^:|;]*\)\(:[^:|;]*\)*:\1[:|].*/~REJECT: universe parameter \1 twice/
t top
s/~dcl|quot|Quot|;/~dcl|quot|Quot|!'u';/
t topx
s/~dcl|quot|Quot|:\([^:|;]*\)|\([^|;]*\)|;/~fx||\2;dQ|\1;/
t UKp6678
s/~\(dcl|quot|\)/~en|Eq;\1/
t Kp656e
s/~dcl|inductive|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/~fx||\3;dM|\1|\2|/
t UKp6678
s/~dcl|axiom|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|;/~pc|\2|\3;sc|ck|n||||\3;dr;ty|\3;ds;ok|{a \1|\2|\3|};/
t UKp7063
s/~dcl|def|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{d \1|\2|\3|\4};/
t UKp7063
s/~dcl|theorem|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;dp;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
t UKp7063
s/~dcl|opaque|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
t UKp7063
b end
:Kp6465
s/~decl|bad|\([^|;]*\)|.*/~REJECT: malformed declaration \1/
t top
s/~\(decl|same|\([^|;]*\)|\)/~en|\2;\1/
t Kp656e
/{Q}/s/~decl|\([a-z]\)/~dcl|\1/
t topx
s/~\(decl|\([a-z]*\)|\([^|;]*\)|\)/~en|\3;\1/
t Kp656e
b end
:Kp6475
s/~du|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/~en|\3;du|\1\3\4/
t Kp656e
b end
:Kp6548
s/~eH;/~/
t Dtop
b end
:Kp6551
s/~eQ|\([^|;]*\)|\1;/~/
t Dtop
s/~eQ|\([^|;]*\)|\([^|;]*\);/~wh|\1;nd;eU|\2;/
t UKp7768
b end
:Kp6553
s/~eS|\([^|;]*\)|\1;/~/
t Dtop
s/~eS|(A \(\((A \)*[^ (|;][^(|;]* \)\([^ (|;][^ |;]* \)|(A \(\((A \)*[^ (|;][^(|;]* \)\([^ (|;][^ |;]* \);/~eQ|\3|\6;eS|\1|\4;/
t UKp6551
s/~eS|(A \([^|;]*\)|(A \([^|;]*\);/~sc|sp|n||||\1;eA|\2;/
t Kp7363
s/~eS|\([^|;]*\)|\([^|;]*\);/~eq|\1|\2;eH;/
t UKp6571
b end
:Kp6557
s/~eW|\([^;]*\);\(eS|[^;]*;\)/~\2lw|\1;lp;/
t top
s/~eW|\([^;]*\);/~lw|\1;lp;/
t UKp6c77
b end
:Kp655a
s/~eZ|\([^|;]*\)|\([^|;]*\);/~wh|\1;nd;l1|\2;/
t UKp7768
b end
:Kp6564
s/\(@[0-9]*\)~ed|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/\1i~\4sc|in|n||\1 ||\2;ef|\1 |\3;gc|\1 ;/
t bindg
b end
:Kp656e
/~en|/{
/~en|[^;]*;w[hD]|[^;]*;nd;/s/~en|[^;]*;/&/
t ns
:ns
#@ENV@
s/~en|\([^|;]*\)|[^;]*;/~en|\1;/
t ns
:nd
/~F[^;]*{d [^;]*;[dw][uhD]|[(A ]*[^ (|;]*\( [^ (|;[][^ |;]*\)* \[/b nam
/~[FD]{o /{
/{O \([0-9]*\)1[0-9]*}[^~]*~[FD]{o \1[0]/b no
/{O \([0-9]*\)2[0-9]*}[^~]*~[FD]{o \1[01]/b no
/{O \([0-9]*\)3[0-9]*}[^~]*~[FD]{o \1[012]/b no
/{O \([0-9]*\)4[0-9]*}[^~]*~[FD]{o \1[0123]/b no
/{O \([0-9]*\)5[0-9]*}[^~]*~[FD]{o \1[01234]/b no
/{O \([0-9]*\)6[0-9]*}[^~]*~[FD]{o \1[012345]/b no
/{O \([0-9]*\)7[0-9]*}[^~]*~[FD]{o \1[0123456]/b no
/{O \([0-9]*\)8[0-9]*}[^~]*~[FD]{o \1[01234567]/b no
/{O \([0-9]*\)9[0-9]*}[^~]*~[FD]{o \1[012345678]/b no
s/^[^~]*~F[^;]*{[adt] \([^|}]*\)|.*/REJECT: \1 is used before it is declared/
s/^[^~]*~D.*/REJECT: a definition is used before it is declared/
/^REJECT/b end
:no
}
/~D/{
# Resume a generated wh directly after the declaration order check.
# Use the usual depth check, including a possible split of the stack.
s/~D{o [0-9]*}wh|/~wh|/
t DKp7768
s/~D\({o [0-9]*}\)\{0,1\}/~/
/~=[^;]*;wx|/b rwx
b top
}
s/~en|[^;]*;/~F;/
s/;/;/
/~F/!b top
t topf
b topf
}
b end
:Kp6571
s/~eq|\([^|;]*\)|\1;/~/
t Dtop
s/~eq|\([^|;]*-[0-9][^|;]*\)|\([^|;]*-[0-9][^|;]*\);/~sy|\1|\1|\2|;!K|eZ|\1|\2;/
t UKp7379
s/~eq|\([^|;]*\)|\([^|;]*\);/~wh|\1;nd;l1|\2;/
t UKp7768
b end
:Kp6577
s/~ew|\([^|;]*\)|\1;/~/
t Dtop
s/~ew|!\([^ |;]*\) |!\([^ |;]*\) ;/~le|\1|\2;le|\2|\1;/
t UKp6c65
s/~ew|\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\) |\1\(:[^ |;]*\) ;/~lq|\2|\3;/
t Kp6c71
s/~ew|(\([LP]\) \([^ (|;][^ |;]* \)\([^|;]*\)|(\1 \([^ (|;][^ |;]* \)\([^|;]*\);/~eq|\2|\4;ed|\3|\5|\2;/
t UKp6571
s/~ew|(\([LP]\) \([^|;]*\)|(\1 \([^|;]*\);/~sc|sp|n||||\2;eb|\3;/
t Kp7363
s/~ew|+0 |Nat.zero ;/~/
t top
s/~ew|Nat.zero |+0 ;/~/
t top
s/~ew|+\([1-9][0-9]*\) |\([^+][^|;]*\);/~NS|\1|1;L0;ey|\2;/
t top
s/~ew|\([^+][^|;]*\)|+\([1-9][0-9]*\) ;/~NS|\2|1;L0;ey|\1;/
t top
s/~ew|"\([0-9u,.]*\) |\([^"][^|;]*\);/~S1|\1|;ex|\2;/
t top
s/~ew|\([^"][^|;]*\)|"\([0-9u,.]*\) ;/~S1|\2|;ex|\1;/
t top
s/~ew|(J \([^ ]* %i* \)\([^|;]*\)|(J \1\([^|;]*\);/~eq|\2|\3;/
t top
s/~ew|(L \([^|;]*\)|\([^(][^|;]*\);/~sc|sp|n||||\1;en|\2;/
t DKp7363
s/~ew|(L \([^|;]*\)|\(([AJ] [^|;]*\);/~sc|sp|n||||\1;en|\2;/
t Kp7363
s/~ew|\([^(][^|;]*\)|(L \([^|;]*\);/~sc|sp|n||||\2;en|\1;/
t DKp7363
s/~ew|\(([AJ] [^|;]*\)|(L \([^|;]*\);/~sc|sp|n||||\2;en|\1;/
t Kp7363
s/~ew|(A \(\((A \)*[^ (|;][^(|;]* \)\([^ (|;][^ |;]* \)|(A \(\((A \)*[^ (|;][^(|;]* \)\([^ (|;][^ |;]* \);/~eQ|\3|\6;eS|\1|\4;!K|xs|(A \1\3|(A \4\6;/
t UKp6551
s/~ew|(A \([^|;]*\)|(A \([^|;]*\);/~sc|sp|n||||\1;ea|\2;!K|xs|(A \1|(A \2;/
t Kp7363
s/~ew|\([^|;]*\)|\([^|;]*\);/~xs|\1|\2;/
t Kp7873
b end
:Kp6578
/~ex|-/b dres
/~ex|/{
/~ex|[[$]:[0-9]/!{
s/.*/REJECT: unknown node/
b end
}
s/~ex|[[$]:/&/
b xi
}
b end
:Kp6678
s/~fx|\([^|;]*\)|\([^$[|;-][^$[|;-]*\)/~fx|\1\2|/
t Kp6678
s/~fx|\([^|;]*\)|\(\$[A-Za-z_][^ ]* \)/~fx|\1\2|/
t top
s/~fx|\([^|;]*\)|\([$[-][^ ]*\) \([^;]*\);/~ex|\2 ;fy|\1|\3;/
t DKp6578
s/~fx|\([^|;]*\)|;/~=\1;/
t topr
b end
:Kp6763
/~gc|/{
s/~gc|[^;]*;/~/
b gcut
}
s/~gc|[^;]*;/~/
t Dtop
b end
:Kp694d
s/~iM|\(\((A \)*\)\([$[-][^ |;]* \)\([^|;]*\)|/~ex|\3;iN|\1|\4|/
t Kp6578
s/~iM|\([+"]\([^|;]*\)\)|[^;]*;/~wh|\1;/
t Kp7768
s/~iM|\(\((A \)*\)\([^ |;:]*\)\([: ][^|;]*\)|[^|;]*|\3|[^;]*;/~=\1\3\4;/
t topr
s/~iM|\([^|;]*\)|\([^;]*\);/~ti|\1;kM|\2|\1;/
t UKp7469
b end
:Kp6961
s/~ia|(A \([^|]*\)|(A \([^|]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\5;ib|\1|\2|\3|\4|\6;/
t DKp7363
s/~ia|(A \([^|]*\)||\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\4;ic|\1|\2|\3|\5;/
t DKp7363
s/~ia|[^;]*|\([^|;]*\);/~=\1;/
t topr
b end
:Kp6965
s/~\(ie|[^;]*;id|\([^:|;]*\)\)/~en|\2;\1/
t DKp656e
b end
:Kp696a
/~ij|/{
:ijl
s/~\(ij|\(i*\)\([^ |;]* \)*\)\2 \([^|;]*\)|\([^|;]*\)|/~\1\5\4|\5|/
t ijl
s/~ij|i\(ii*[^|;]*\)|[^|;]*|/~im|\1|/
s/~ij|i\([^|;]*\)|[^|;]*||\([^|;]*\)|\([^|;]*\);/~wh|\2\1\3;/
s/~ij|.*/~REJECT: an iota rule and its arguments do not fit/
b top
}
b end
:Kp696d
s/~im|\([^|;]*\)|\([^ (|;][^ |;]* \)\([^|;]*\)|/~ij|\1|\2|\3|/
t Kp696a
s/~im|\([^|;]*\)|\(([^|;]*\)|/~sc|sp|n||||\2;ik|\1|/
t Kp7363
b end
:Kp6970
s/~ip|(A \([^|]*\)|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\3;iq|\1|\2|\4|\5;/
t DKp7363
s/~\(ip||[^;]*;ix|[^;]*;id|\([^:|;]*\)\)/~en|\2;\1/
t DKp656e
b end
:Kp6b33
s/~k3|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\2;k4|\1|\3|\4|\5|\6;/
t DKp7363
s/~k3||[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ap||\3|\2|\1;k5|\4;/
t UKp6170
b end
:Kp6b37
s/~k7|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\)|\3|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~k3|\7|\5||\6\4 |\7|\8;/
t Kp6b33
s/~k7|[^;]*;/~X|the major premise has another type;/
t topx
b end
:Kp6b6e
s/~kn|\([^|;]*\);\(=[^;]*;\)\{0,1\}id|/~wh|\1;id|/
t top
b end
:Kp6b79
s/~ky|\([^|;]*\)|(A \([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/~ky|(A \1(J \3 \4 \5|\2|\3|\4i|\5|/
t Kp6b79
s/~ky|\([^|;]*\)||[^|;]*|[^|;]*|[^|;]*|\([^|;]*\);id|\([^:|;]*\)/~en|\3|\2;kz|\1;id|\3/
t Kp656e
b end
:Kp6c43
s/~lC|[^|;]*@[^;]*;lV|(A (A \(Nat\.[A-Za-z]*\) \([^;]*\);nd;/~en|\1;wh|(A (A \1 \2;nd;/
t Kp656e
s/~lC|[^-|;]*|[^;]*;lV|\([^;]*\);nd;/~wh|\1;nG;nd;/
t Kp7768
s/~lC|[^|;]*@[^;]*;lS|\([^;]*\);/~=\1;/
t Dtopr
s/~lC|[^-|;]*|[^;]*;lS|(A Nat\.succ \([^;]*\);/~wh|\1;L1|(A Nat.succ \1;/
t Kp7768
s/~lC|\([^|;]*\)\(-[0-9][0-9]*\)\([^0-9][^|;]*\)|\([^|;]*\2 [^|;]*\);/~lC|\1\3|\4;/
t top
s/~lC|\([^|;]*\)\(-[0-9][0-9]*\)\([^0-9][^|;]*\)|\([^|;]*\);/~ex|\2 ;lE|\1\3|\4\2 ;/
t DKp6578
b end
:Kp6c44
s/~\(lD|[^|;(]*\)([^ |;]* /~\1/
t topx
s/~lD|[^|;]*+[^|;]*|\([^|;]*\)||\([^:;]*\):\([^:;]*\):\([^;]*\);/~le|\2[\1\3]\4;/
t Kp6c65
s/~\(lD|[^|;]*\)_ /~\1/
t topx
s/~\(lD|[^|;]*\) /~\1/
t topx
s/~lD||[^|;]*||\([^:;]*\):[^:;]*:\([^;]*\);/~le|\1[_]\2;/
t Kp6c65
s/~lD|\([^|;]*\)|\([^ |;]*\) \([^|;]*\)|\([^|;]*\)|/~lD|\1|\3|\4(\1)\2 |/
t Kp6c44
s/~lD|[^|;]*||\([^|;]*\)|\([^:;]*\):\([^:;]*\):\([^;]*\);/~le|\2[\1\3]\4;/
t Kp6c65
b end
:Kp6c46
s/~lF|\([^|;]*\)|\([^|;]*\);/~du|\1;nd;l5|\2;!K|lG|\1|\2;/
t UKp6475
b end
:Kp6c47
# (a pair that failed is kept in the head, {n S|T}, and the same pair fails
# at once the next time, as Lean's failure cache does.  Pairs that mention
# named values (-N) or variables (@N) are kept too: a name stands for one
# text as long as it lives, and a name is never given twice; the gc drops
# the pairs with named values, see :ggc.  The utf8Decode? lemma of Init
# proved one failure, Nat.sub X k against Nat.sub Y k, 3,837 times in two
# minutes without them.)
s/{m \([^}]*}@[0-9]*~\)lG|\([^;]*\);/{n \2}{m \1lG|\2;/
s/{M}\(@[0-9]*~\)lG|\([^;]*\);/{n \2}{M}\1lG|\2;/
s/~lG|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
t top
b end
:Kp6c49
s/~lI||[^;]*;/~/
t Dtop
s/~lI|\([^ |;]*\) \([^|;]*\)|\([^|;]* \1 [^|;]*\);/~lI|\2|\3;/
t Kp6c49
s/~lI|\([^ |;]*\) \([^|;]*\)| \([^|;]*\);/~lT|\1||\3;lI|\2| \3;/
t UKp6c54
b end
:Kp6c54
s/~lT|()[^;]*;/~/
t Dtop
s/~lT|(\('[^']*'\)[^)]*)\([^|;]*\)|\([^|;]*\1[^|;]*\)|/~lT|\2|\3|/
t top
s/~lT|(\('[^']*'\)\([^)]*\))\([^|;]*\)|\([^|;]*\)|\([^;]*\);/~lT|\3|\4\1|\5;lT|(\2)\3|\4|\5;/
t top
s/~lT|\('[^']*'\)\(++*\)|\([^|;]*\)|\([^;]*\);/~lX|\1\2|\3\1|\4;lX|_\2|\3|\4;/
t top
s/~lT|\('[^']*'\)|\([^|;]*\)|/~lX|\1|\2\1|/
t top
s/~lT|_|[^;]*;/~/
t Dtop
s/~lT|_/~lX|_/
t Kp6c58
b end
:Kp6c58
s/~lX|\([^|;]*\)|[^|;]*|;/~X|universe level constraint fails at \1;/
t topx
s/~lX|\([^|;]*\)|\([^|;]*\)|\([^ |;]*\) \([^;]*\);/~lY|\3|\1|\2|\4;/
t Kp6c59
b end
:Kp6c59
s/~lY|(\('[^']*'\)[^)]*)\([^|;]*|[^|;]*|[^|;]*\1[^|;]*|\)/~lY|\2/
t top
s/~lY|('[^']*'\([^)]*\))/~lY|(\1)/
t top
s/~lY|\('[^']*'+*\)+*|\1|[^;]*;/~/
t top
s/~lY|\('[^']*'\)\(+*\)|_\([+][+]*\)|\([^|;]*\1[^|;]*|\)/~lY|_\2+|_\3|\4/
t top
s/~lY|'[^']*'\(+*\)|_/~lY|_\1|_/
t top
s/~lY|\(_+*\)+*|\1|[^;]*;/~/
t Dtop
s/~lY|[^|;]*|/~lX|/
t Kp6c58
b end
:Kp6c62
s/~lb|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\);/~en|\5;lc|\1|\2|\3;/
t Kp656e
s/~lb|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ld|\1||\2|\3;/
t Kp6c64
b end
:Kp6c64
s/~ld|||\([^;]*\);lp;/~ew|\1;/
t DKp6577
s/~ld|\([^|;]*|[^|;]*\)|\([^|;]*\)|\([^|;]*\);lp;/~ti|\2;lm|\1|\2|\3;/
t Kp7469
s/~ld|||/~ew|/
t Kp6577
s/~ld|[0-9]*||\([^|;]*\)|\([^|;]*\);/~du|\1;nd;l4|\2;/
t UKp6475
s/~ld||[0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l2|\1;/
t UKp6475
s/~ld|\([0-9]*\)1[0-9]*|\1[0][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)2[0-9]*|\1[01][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)3[0-9]*|\1[012][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)4[0-9]*|\1[0123][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)5[0-9]*|\1[01234][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)6[0-9]*|\1[012345][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)7[0-9]*|\1[0123456][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)8[0-9]*|\1[01234567][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)9[0-9]*|\1[012345678][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t UKp6475
s/~ld|\([0-9]*\)0[0-9]*|\1[123456789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
s/~ld|\([0-9]*\)1[0-9]*|\1[23456789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
s/~ld|\([0-9]*\)2[0-9]*|\1[3456789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
s/~ld|\([0-9]*\)3[0-9]*|\1[456789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
s/~ld|\([0-9]*\)4[0-9]*|\1[56789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
s/~ld|\([0-9]*\)5[0-9]*|\1[6789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
s/~ld|\([0-9]*\)6[0-9]*|\1[789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
s/~ld|\([0-9]*\)7[0-9]*|\1[89][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
s/~ld|\([0-9]*\)8[0-9]*|\1[9][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t UKp6475
/{n \([^}]*\)}[^~]*~ld|[0-9]*|[0-9]*|\1;/{
s/~ld|[0-9]*|[0-9]*|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
b top
}
# (two applications of one constant whose texts part at the name of a
# value: sy first, kernel.sed.  The test costs one search; where it fails
# sy would fail too, and the rule below is what its failure leads to.)
/~ld|[0-9]*|[0-9]*|\([^|;]*-\)[0-9][0-9]*[^0-9|;][^|;]*|\1[0-9][0-9]*[^0-9|;][^|;]*;/{
s/~ld|[0-9]*|[0-9]*|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\)|\(\((A \)*\3[: ][^|;]*\);/~sy|\1|\1|\4|;!K|ls|\1|\4;!K|lF|\1|\4;/
t top
}
s/~ld|[0-9]*|[0-9]*|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\)|\(\((A \)*\3[: ][^|;]*\);/~ls|\1|\4;!K|lF|\1|\4;/
t top
s/~ld|[0-9]*|[0-9]*|/~lf|/
t Kp6c66
b end
:Kp6c65
s/~\(le[^;]*[|<,]\)0/~\1[_]/
t topx
s/~\(le[^;]*[|<,]\)\('[^']*'\)/~\1[\2]/
t top
s/~\(le|[^;]*\)s<\[\([^]]*\)\]>/~\1[%\2]/
t top
s/~\(le|[^;]*\)%\([^] %]*\) /~\1\2+ %/
t top
s/~\(le|[^;]*\)%\([^] %]*\)\]/~\1\2+]/
t top
s/~\(le|[^;]*\)m<\[\([^]]*\)\],\[\([^]]*\)\]>/~\1[\2 \3]/
t top
s/~\(le|[^;]*\)i<\[\([^]]*\)\],\[\([^](]*+[^](]*\)\]>/~\1[\2 \3]/
t top
s/~\(le|[^;]*\)i<\[[^]]*\],\[_\( _\)*\]>/~\1[_]/
t top
s/~le|\([^;]*\)i<\[\([^]]*\)\],\[\([^]]*\)\]>\([^;]*\);/~lD|\3 |\2 ||\1:\3:\4;/
t top
/~le|[^;]*(/s/~le|\[\([^]]*\)\]|\[\([^]]*\)\];/~lI|\1 | \2 ;/
t top
s/~le|\[_\(+*\)\]|\(\[[^]]*[^]+ ]\1[^]]*\]\);/~le|[]|\2;/
t top
s/~le|\[_\(+*\) \([^]]*\)\]|\(\[[^]]*[^]+ ]\1[^]]*\]\);/~le|[\2]|\3;/
t top
s/~le|\['\([^']*\)'\(+*\)\]|\(\[[^]]*'\1'\2[^]]*\]\);/~le|[]|\3;/
t top
s/~le|\['\([^']*\)'\(+*\) \([^]]*\)\]|\(\[[^]]*'\1'\2[^]]*\]\);/~le|[\3]|\4;/
t top
s/~le|\[\]|[^;]*;/~/
t Dtop
s/~le|\([^|;]*\)|\([^;]*\);/~X|universe level constraint fails, \1 <= \2;/
t topx
b end
:Kp6c66
s/~lf|\([^|;]*\)|\([^|;]*\);/~du|\1;nd;l5|\2;/
t UKp6475
b end
:Kp6c70
s/~lp;/~/
t Dtop
b end
:Kp6c71
s/~lq|:\([^:|;]*\)\([^|;]*\)|:\([^:|;]*\)\([^|;]*\);/~le|\1|\3;le|\3|\1;lq|\2|\4;/
t UKp6c65
s/~lq||;/~/
t Dtop
s/~lq|[^;]*;/~X|wrong number of universe levels;/
t topx
b end
:Kp6c73
s/~ls|\([^|;]*\)|\1;/~/
t Dtop
s/~ls|\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\) |\1\(:[^ |;]*\) ;/~lq|\2|\3;/
t Kp6c71
s/~ls|(A \(\((A \)*[^ (|;][^(|;]* \)\([^ (|;][^ |;]* \)|(A \(\((A \)*[^ (|;][^(|;]* \)\([^ (|;][^ |;]* \);/~ls|\1|\4;eq|\3|\6;/
t UKp6c73
s/~ls|(A \([^|;]*\)|(A \([^|;]*\);/~sc|sp|n||||\1;lg|\2;/
t Kp7363
s/~ls|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
t topx
b end
:Kp6c77
s/~lw|\([^|;]*\)|\1;/~/
t Dtop
s/~lw|\(+[0-9]* \)|\((A (A Nat\.add [^ |;]* [^ |;]* \);/~lw|\2|\1;/
t Kp6c77
s/~lw|\((A Nat\.succ [^ |;]* \)|\((A (A Nat\.add [^ |;]* [^ |;]* \);/~lw|\2|\1;/
t Kp6c77
s/~lw|\((A (A Nat\.add \([^ |;]*\) \([^ |;]*\) \)|\((A (A Nat\.add [^ |;]* [^ |;]* \);/~wh|\3 ;oA|\2|\1|\4;/
t UKp7768
s/~lw|\((A (A Nat\.add \([^ |;]*\) \([^ |;]*\) \)|\((A Nat\.succ [^ |;]* \);/~wh|\3 ;oA|\2|\1|\4;/
t UKp7768
s/~lw|\((A (A Nat\.add \([^ |;]*\) \([^ |;]*\) \)|\(+[0-9]* \);/~wh|\3 ;oA|\2|\1|\4;/
t UKp7768
s/~lw|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^;]*\);/~en|\3;la|\1;/
t Kp656e
s/~lw|/~lb||/
t Kp6c62
b end
:Kp6d6b
s/~mk|[PL]||\([^|;]*\);/~=\1;/
t topr
b end
:Kp6e7a
s/~\(nz|[^;]*\)'[^';]*'/~\1Z/
t topx
s/~\(nz|[^;]*\)0/~\1Z/
t topx
s/~\(nz|[^;]*\)s<[NZ]>/~\1N/
t topx
s/~\(nz|[^;]*\)m<N,[NZ]>/~\1N/
t topx
s/~\(nz|[^;]*\)m<Z,\([NZ]\)>/~\1\2/
t topx
s/~\(nz|[^;]*\)i<[NZ],\([NZ]\)>/~\1\2/
t topx
s/~nz|\([NZ]\);/~=\1;/
t topr
b end
:Kp6f43
s/~oC|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/~wh|(A (A Nat.sub +\2 +\4 ;oD|\1|\2|\3|\4|/
t UKp7768
b end
:Kp6f63
s/~oc|\([^ |;]*\) \([^|;]*\)|\([^|;]*\);/~oc|\1|\3;oc|\2|\3;/
t UKp6f63
s/~oc||[^;]*;/~/
t Dtop
s/~oc|\([^|;]*\)|\([^|;]* \)\{0,1\}\1[ :].*/~REJECT: \1 occurs where it may not/
t top
s/~oc|[^;]*;/~/
t Dtop
b end
:Kp6f6b
s/~ok|\([^;]*\);.*/~ACCEPT \1/
t top
b end
:Kp7063
s/~pc|\([^|]*:\([^:|]*\)\)\(\(:[^|]*\)*\)|\([^;']*\)'\2'/~pc|\1\3|\5/
t top
s/~pc|[^|]*|[^;']*;/~/
t top
s/~pc|[^|]*|[^;']*'\([^']*\)'.*/~REJECT: undeclared universe parameter \1/
t top
b end
:Kp7075
s/\({U [^}]*:\([^:}]*\)[:}][^~]*~pu|[^;']*\)'\2'/\1^\2^/
t Kp7075
s/~pu|[^;']*'\([^']*\)'.*/~REJECT: undeclared universe parameter \1/
t top
/~pu|/{
s/~pu|/~=/
y/^/'/
b top
}
b end
:Kp7363
/~sc|in|n||[([]/{
s/~sc|in|n||/~/
s/||//
H
x
s/.*$/}/
s/\n[^~]*@\([0-9]*\)~/{v -\1|/
x
s/@\([0-9]*\)~[^]*/@\1i~sc|in|n||-\1 ||/
b cinc
}
/~sc|in|n||[([]/{
s/~sc|in|n||/~/
s/||//
H
x
s/.*$/}/
s/\n[^~]*@\([0-9]*\)~/{v -\1|/
x
s/@\([0-9]*\)~[^]*/@\1i~sc|in|n||-\1 ||/
b cinc
}
s/~sc|sp|n||||\([^ (|;][^ |;]* \)\([^|;]*\);/~=\1|\2;/
t topr
s/~sc|in|n||\([^ (|;[][^ |;]*\) ||# ;/~=\1 ;/
t topr
s/~sc|in|n||[^ (|;[][^ |;]* ||\([^ (|;#[][^ |;]* \);/~=\1;/
t topr
/~sc|/{
/~sc|in|n||[^( |;][^ |;]* ||[^|;]*;/{
/~sc|in|n||[^|;]*||[^;]*([LPZ] /!b inpl
}
H
s/^[^~]*~//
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
# abstract many (mk): the variable that stands i-th in the list, under d
# binders, becomes #(d-i).  The token is taken to the front, looked up there
# (the comparison stays within the head of the line) and put down.
/^sc|am|n[nbu]*|i*|[^|]*|[^|;]*|@/{
s/^sc|am|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\(@[0-9]* \)/sc|am|\5|\1|\2|\3|\4|/
s/^sc|am|\(@[0-9]* \)|\([nbu]*\)|\(i*\)\(i*\)|\(\([^|]* \)\{0,1\}\)\3\1/sc|am|#\4 |\2|\3\4|\5\3\1/
s/^sc|am|\([^|]*\)|\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|/sc|am|\2|\3|\4|\5\1|/
b scan
}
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
s/^\(sc|[^;]*|\)\(-[0-9]*\) \([^;]*;\)\n.*{v \2|*\([^}]*\)}.*/\1\4\3/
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
b rst
}
b end
:Kp7376
s/~sv|:\([^:|]*\)\([^|;]*\)|\([^;]*\);/~sv|\2|\3:'\1';/
t top
s/~sv||/~=/
t topr
b end
:Kp7379
s/~\(sy|[^|;]*|[^|;]*|[^|;]*|\)\([0-9][0-9]*\),\2:/~\1/
t topx
s/~sy|[^|;]*|\([^|;]*\)|\1|;/~/
t Dtop
s/~sy|[^|;]\([^|;]*\)|\([^|;]*\)|\2|\([0-9][0-9]*\),\([0-9][0-9]*\):\([^|;]*\);/~ex|-\3 ;sJ|\4|\1|\5;/
t Kp6578
s/~sy|\([^|;]*\)|\([^|;]*-\)\([0-9][0-9]*\)\([^0-9|;][^|;]*\)|\2\([0-9][0-9]*\)\([^0-9|;][^|;]*\)|/~sy|\1|\4|\6|\3,\5:/
t Kp7379
s/~sy|[^;]*;!K|/~/
t Dtop
s/~sy|[^;]*;/~X|two texts;/
t topx
b end
:Kp7469
/~ty|[[$]:[0-9][0-9][0-9]*[^ ]* ;/{
/{M}@/!{
/{m [^}]*|\([^|}]*\)|[^}]*}@[0-9]*~ty|\1;/s/{m [^}]*}@/{M}@/
/{M}@/!{
s/{m |\([^}]*\)}@\([0-9]*~ty|\([^;]*\);\)/{m |\3|\1}@\2/
s/{m \(\(|[^|}]*\)\{8\}\)|[^}]*}@/{m \1|}@/
}
}
/{M}@/{
/~ty|[[$]:[0-9]*0[^0-9]/{
/~ty|[[$]:[0-9]*00[^0-9]/{
x
/{T [[$]:[0-9]*00[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*00[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*10[^0-9]/{
x
/{T [[$]:[0-9]*10[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*10[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*20[^0-9]/{
x
/{T [[$]:[0-9]*20[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*20[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*30[^0-9]/{
x
/{T [[$]:[0-9]*30[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*30[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*40[^0-9]/{
x
/{T [[$]:[0-9]*40[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*40[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*50[^0-9]/{
x
/{T [[$]:[0-9]*50[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*50[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*60[^0-9]/{
x
/{T [[$]:[0-9]*60[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*60[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*70[^0-9]/{
x
/{T [[$]:[0-9]*70[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*70[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*80[^0-9]/{
x
/{T [[$]:[0-9]*80[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*80[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*90[^0-9]/{
x
/{T [[$]:[0-9]*90[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*90[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*1[^0-9]/{
/~ty|[[$]:[0-9]*01[^0-9]/{
x
/{T [[$]:[0-9]*01[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*01[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*11[^0-9]/{
x
/{T [[$]:[0-9]*11[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*11[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*21[^0-9]/{
x
/{T [[$]:[0-9]*21[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*21[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*31[^0-9]/{
x
/{T [[$]:[0-9]*31[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*31[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*41[^0-9]/{
x
/{T [[$]:[0-9]*41[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*41[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*51[^0-9]/{
x
/{T [[$]:[0-9]*51[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*51[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*61[^0-9]/{
x
/{T [[$]:[0-9]*61[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*61[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*71[^0-9]/{
x
/{T [[$]:[0-9]*71[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*71[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*81[^0-9]/{
x
/{T [[$]:[0-9]*81[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*81[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*91[^0-9]/{
x
/{T [[$]:[0-9]*91[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*91[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*2[^0-9]/{
/~ty|[[$]:[0-9]*02[^0-9]/{
x
/{T [[$]:[0-9]*02[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*02[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*12[^0-9]/{
x
/{T [[$]:[0-9]*12[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*12[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*22[^0-9]/{
x
/{T [[$]:[0-9]*22[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*22[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*32[^0-9]/{
x
/{T [[$]:[0-9]*32[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*32[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*42[^0-9]/{
x
/{T [[$]:[0-9]*42[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*42[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*52[^0-9]/{
x
/{T [[$]:[0-9]*52[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*52[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*62[^0-9]/{
x
/{T [[$]:[0-9]*62[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*62[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*72[^0-9]/{
x
/{T [[$]:[0-9]*72[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*72[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*82[^0-9]/{
x
/{T [[$]:[0-9]*82[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*82[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*92[^0-9]/{
x
/{T [[$]:[0-9]*92[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*92[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*3[^0-9]/{
/~ty|[[$]:[0-9]*03[^0-9]/{
x
/{T [[$]:[0-9]*03[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*03[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*13[^0-9]/{
x
/{T [[$]:[0-9]*13[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*13[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*23[^0-9]/{
x
/{T [[$]:[0-9]*23[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*23[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*33[^0-9]/{
x
/{T [[$]:[0-9]*33[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*33[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*43[^0-9]/{
x
/{T [[$]:[0-9]*43[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*43[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*53[^0-9]/{
x
/{T [[$]:[0-9]*53[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*53[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*63[^0-9]/{
x
/{T [[$]:[0-9]*63[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*63[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*73[^0-9]/{
x
/{T [[$]:[0-9]*73[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*73[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*83[^0-9]/{
x
/{T [[$]:[0-9]*83[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*83[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*93[^0-9]/{
x
/{T [[$]:[0-9]*93[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*93[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*4[^0-9]/{
/~ty|[[$]:[0-9]*04[^0-9]/{
x
/{T [[$]:[0-9]*04[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*04[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*14[^0-9]/{
x
/{T [[$]:[0-9]*14[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*14[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*24[^0-9]/{
x
/{T [[$]:[0-9]*24[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*24[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*34[^0-9]/{
x
/{T [[$]:[0-9]*34[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*34[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*44[^0-9]/{
x
/{T [[$]:[0-9]*44[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*44[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*54[^0-9]/{
x
/{T [[$]:[0-9]*54[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*54[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*64[^0-9]/{
x
/{T [[$]:[0-9]*64[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*64[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*74[^0-9]/{
x
/{T [[$]:[0-9]*74[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*74[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*84[^0-9]/{
x
/{T [[$]:[0-9]*84[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*84[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*94[^0-9]/{
x
/{T [[$]:[0-9]*94[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*94[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*5[^0-9]/{
/~ty|[[$]:[0-9]*05[^0-9]/{
x
/{T [[$]:[0-9]*05[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*05[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*15[^0-9]/{
x
/{T [[$]:[0-9]*15[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*15[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*25[^0-9]/{
x
/{T [[$]:[0-9]*25[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*25[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*35[^0-9]/{
x
/{T [[$]:[0-9]*35[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*35[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*45[^0-9]/{
x
/{T [[$]:[0-9]*45[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*45[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*55[^0-9]/{
x
/{T [[$]:[0-9]*55[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*55[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*65[^0-9]/{
x
/{T [[$]:[0-9]*65[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*65[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*75[^0-9]/{
x
/{T [[$]:[0-9]*75[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*75[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*85[^0-9]/{
x
/{T [[$]:[0-9]*85[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*85[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*95[^0-9]/{
x
/{T [[$]:[0-9]*95[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*95[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*6[^0-9]/{
/~ty|[[$]:[0-9]*06[^0-9]/{
x
/{T [[$]:[0-9]*06[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*06[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*16[^0-9]/{
x
/{T [[$]:[0-9]*16[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*16[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*26[^0-9]/{
x
/{T [[$]:[0-9]*26[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*26[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*36[^0-9]/{
x
/{T [[$]:[0-9]*36[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*36[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*46[^0-9]/{
x
/{T [[$]:[0-9]*46[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*46[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*56[^0-9]/{
x
/{T [[$]:[0-9]*56[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*56[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*66[^0-9]/{
x
/{T [[$]:[0-9]*66[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*66[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*76[^0-9]/{
x
/{T [[$]:[0-9]*76[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*76[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*86[^0-9]/{
x
/{T [[$]:[0-9]*86[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*86[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*96[^0-9]/{
x
/{T [[$]:[0-9]*96[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*96[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*7[^0-9]/{
/~ty|[[$]:[0-9]*07[^0-9]/{
x
/{T [[$]:[0-9]*07[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*07[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*17[^0-9]/{
x
/{T [[$]:[0-9]*17[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*17[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*27[^0-9]/{
x
/{T [[$]:[0-9]*27[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*27[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*37[^0-9]/{
x
/{T [[$]:[0-9]*37[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*37[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*47[^0-9]/{
x
/{T [[$]:[0-9]*47[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*47[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*57[^0-9]/{
x
/{T [[$]:[0-9]*57[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*57[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*67[^0-9]/{
x
/{T [[$]:[0-9]*67[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*67[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*77[^0-9]/{
x
/{T [[$]:[0-9]*77[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*77[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*87[^0-9]/{
x
/{T [[$]:[0-9]*87[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*87[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*97[^0-9]/{
x
/{T [[$]:[0-9]*97[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*97[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*8[^0-9]/{
/~ty|[[$]:[0-9]*08[^0-9]/{
x
/{T [[$]:[0-9]*08[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*08[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*18[^0-9]/{
x
/{T [[$]:[0-9]*18[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*18[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*28[^0-9]/{
x
/{T [[$]:[0-9]*28[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*28[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*38[^0-9]/{
x
/{T [[$]:[0-9]*38[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*38[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*48[^0-9]/{
x
/{T [[$]:[0-9]*48[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*48[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*58[^0-9]/{
x
/{T [[$]:[0-9]*58[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*58[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*68[^0-9]/{
x
/{T [[$]:[0-9]*68[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*68[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*78[^0-9]/{
x
/{T [[$]:[0-9]*78[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*78[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*88[^0-9]/{
x
/{T [[$]:[0-9]*88[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*88[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*98[^0-9]/{
x
/{T [[$]:[0-9]*98[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*98[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*9[^0-9]/{
/~ty|[[$]:[0-9]*09[^0-9]/{
x
/{T [[$]:[0-9]*09[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*09[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*19[^0-9]/{
x
/{T [[$]:[0-9]*19[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*19[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*29[^0-9]/{
x
/{T [[$]:[0-9]*29[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*29[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*39[^0-9]/{
x
/{T [[$]:[0-9]*39[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*39[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*49[^0-9]/{
x
/{T [[$]:[0-9]*49[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*49[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*59[^0-9]/{
x
/{T [[$]:[0-9]*59[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*59[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*69[^0-9]/{
x
/{T [[$]:[0-9]*69[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*69[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*79[^0-9]/{
x
/{T [[$]:[0-9]*79[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*79[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*89[^0-9]/{
x
/{T [[$]:[0-9]*89[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*89[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*99[^0-9]/{
x
/{T [[$]:[0-9]*99[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*99[^0-9]/&/g
b tMv
}
}
}
}
/~t[iy]|[[$]:[0-9]/{
s/~t[iy]|[[$]:/&/
b xi
}
s/~t\([iy]\)|\(-[^ ]*\) ;/~ex|\2 ;tx|\1;/
s/~\(t[iy]\)|(J \([^ ]*\) \(%i*\) \([^;]*\);/~\1|\4;y1|\2|\3|\4;/
t top
s/~ti|\([^(]\)/~ty|\1/
t top
s/~ti|(A \([^ (|;][^ |;]* \)\([^|;]*\);/~ti|\1;tk|\2;/
t UKp7469
s/~ti|(A \([^;]*\);/~sc|sp|n||||\1;tj;/
t Kp7363
s/~ti|(L \([^;]*\);/~sc|sp|n||||\1;t1;/
t Kp7363
s/~ti|(P \([^ (|;][^ |;]* \)\([^|;]*\);/~ti|\1;t4|\1|\2;/
t UKp7469
s/~ti|(P \([^;]*\);/~sc|sp|n||||\1;t3;/
t Kp7363
s/~ti|(Z \([^;]*\);/~sc|sp|n||||\1;t7;/
t Kp7363
b end
:Kp7477
s/~tw|i\(i*\)|\([^|;]*\)|(P \([^;]*\);/~sc|sp|n||||\3;tf|\1|\2;/
t Kp7363
s/~tw|\*|\([^|;]*\)|(P \([^;]*\);/~sc|sp|n||||\2;tf|*|\1;/
t Kp7363
s/~tw|\**|\([^|;]*\)|\([^|;]*\);/~=\1|\2;/
t topr
s/~tw|.*/~REJECT: fewer binders than parameters/
t top
b end
:Kp7479
/~ty|[[$]:[0-9][0-9][0-9]*[^ ]* ;/{
/{M}@/!{
/{m [^}]*|\([^|}]*\)|[^}]*}@[0-9]*~ty|\1;/s/{m [^}]*}@/{M}@/
/{M}@/!{
s/{m |\([^}]*\)}@\([0-9]*~ty|\([^;]*\);\)/{m |\3|\1}@\2/
s/{m \(\(|[^|}]*\)\{8\}\)|[^}]*}@/{m \1|}@/
}
}
/{M}@/{
/~ty|[[$]:[0-9]*0[^0-9]/{
/~ty|[[$]:[0-9]*00[^0-9]/{
x
/{T [[$]:[0-9]*00[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*00[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*10[^0-9]/{
x
/{T [[$]:[0-9]*10[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*10[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*20[^0-9]/{
x
/{T [[$]:[0-9]*20[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*20[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*30[^0-9]/{
x
/{T [[$]:[0-9]*30[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*30[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*40[^0-9]/{
x
/{T [[$]:[0-9]*40[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*40[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*50[^0-9]/{
x
/{T [[$]:[0-9]*50[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*50[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*60[^0-9]/{
x
/{T [[$]:[0-9]*60[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*60[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*70[^0-9]/{
x
/{T [[$]:[0-9]*70[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*70[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*80[^0-9]/{
x
/{T [[$]:[0-9]*80[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*80[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*90[^0-9]/{
x
/{T [[$]:[0-9]*90[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*90[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*1[^0-9]/{
/~ty|[[$]:[0-9]*01[^0-9]/{
x
/{T [[$]:[0-9]*01[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*01[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*11[^0-9]/{
x
/{T [[$]:[0-9]*11[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*11[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*21[^0-9]/{
x
/{T [[$]:[0-9]*21[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*21[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*31[^0-9]/{
x
/{T [[$]:[0-9]*31[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*31[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*41[^0-9]/{
x
/{T [[$]:[0-9]*41[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*41[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*51[^0-9]/{
x
/{T [[$]:[0-9]*51[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*51[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*61[^0-9]/{
x
/{T [[$]:[0-9]*61[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*61[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*71[^0-9]/{
x
/{T [[$]:[0-9]*71[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*71[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*81[^0-9]/{
x
/{T [[$]:[0-9]*81[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*81[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*91[^0-9]/{
x
/{T [[$]:[0-9]*91[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*91[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*2[^0-9]/{
/~ty|[[$]:[0-9]*02[^0-9]/{
x
/{T [[$]:[0-9]*02[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*02[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*12[^0-9]/{
x
/{T [[$]:[0-9]*12[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*12[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*22[^0-9]/{
x
/{T [[$]:[0-9]*22[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*22[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*32[^0-9]/{
x
/{T [[$]:[0-9]*32[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*32[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*42[^0-9]/{
x
/{T [[$]:[0-9]*42[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*42[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*52[^0-9]/{
x
/{T [[$]:[0-9]*52[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*52[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*62[^0-9]/{
x
/{T [[$]:[0-9]*62[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*62[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*72[^0-9]/{
x
/{T [[$]:[0-9]*72[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*72[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*82[^0-9]/{
x
/{T [[$]:[0-9]*82[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*82[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*92[^0-9]/{
x
/{T [[$]:[0-9]*92[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*92[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*3[^0-9]/{
/~ty|[[$]:[0-9]*03[^0-9]/{
x
/{T [[$]:[0-9]*03[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*03[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*13[^0-9]/{
x
/{T [[$]:[0-9]*13[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*13[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*23[^0-9]/{
x
/{T [[$]:[0-9]*23[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*23[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*33[^0-9]/{
x
/{T [[$]:[0-9]*33[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*33[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*43[^0-9]/{
x
/{T [[$]:[0-9]*43[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*43[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*53[^0-9]/{
x
/{T [[$]:[0-9]*53[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*53[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*63[^0-9]/{
x
/{T [[$]:[0-9]*63[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*63[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*73[^0-9]/{
x
/{T [[$]:[0-9]*73[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*73[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*83[^0-9]/{
x
/{T [[$]:[0-9]*83[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*83[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*93[^0-9]/{
x
/{T [[$]:[0-9]*93[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*93[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*4[^0-9]/{
/~ty|[[$]:[0-9]*04[^0-9]/{
x
/{T [[$]:[0-9]*04[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*04[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*14[^0-9]/{
x
/{T [[$]:[0-9]*14[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*14[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*24[^0-9]/{
x
/{T [[$]:[0-9]*24[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*24[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*34[^0-9]/{
x
/{T [[$]:[0-9]*34[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*34[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*44[^0-9]/{
x
/{T [[$]:[0-9]*44[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*44[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*54[^0-9]/{
x
/{T [[$]:[0-9]*54[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*54[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*64[^0-9]/{
x
/{T [[$]:[0-9]*64[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*64[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*74[^0-9]/{
x
/{T [[$]:[0-9]*74[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*74[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*84[^0-9]/{
x
/{T [[$]:[0-9]*84[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*84[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*94[^0-9]/{
x
/{T [[$]:[0-9]*94[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*94[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*5[^0-9]/{
/~ty|[[$]:[0-9]*05[^0-9]/{
x
/{T [[$]:[0-9]*05[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*05[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*15[^0-9]/{
x
/{T [[$]:[0-9]*15[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*15[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*25[^0-9]/{
x
/{T [[$]:[0-9]*25[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*25[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*35[^0-9]/{
x
/{T [[$]:[0-9]*35[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*35[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*45[^0-9]/{
x
/{T [[$]:[0-9]*45[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*45[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*55[^0-9]/{
x
/{T [[$]:[0-9]*55[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*55[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*65[^0-9]/{
x
/{T [[$]:[0-9]*65[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*65[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*75[^0-9]/{
x
/{T [[$]:[0-9]*75[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*75[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*85[^0-9]/{
x
/{T [[$]:[0-9]*85[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*85[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*95[^0-9]/{
x
/{T [[$]:[0-9]*95[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*95[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*6[^0-9]/{
/~ty|[[$]:[0-9]*06[^0-9]/{
x
/{T [[$]:[0-9]*06[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*06[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*16[^0-9]/{
x
/{T [[$]:[0-9]*16[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*16[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*26[^0-9]/{
x
/{T [[$]:[0-9]*26[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*26[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*36[^0-9]/{
x
/{T [[$]:[0-9]*36[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*36[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*46[^0-9]/{
x
/{T [[$]:[0-9]*46[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*46[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*56[^0-9]/{
x
/{T [[$]:[0-9]*56[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*56[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*66[^0-9]/{
x
/{T [[$]:[0-9]*66[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*66[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*76[^0-9]/{
x
/{T [[$]:[0-9]*76[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*76[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*86[^0-9]/{
x
/{T [[$]:[0-9]*86[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*86[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*96[^0-9]/{
x
/{T [[$]:[0-9]*96[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*96[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*7[^0-9]/{
/~ty|[[$]:[0-9]*07[^0-9]/{
x
/{T [[$]:[0-9]*07[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*07[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*17[^0-9]/{
x
/{T [[$]:[0-9]*17[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*17[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*27[^0-9]/{
x
/{T [[$]:[0-9]*27[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*27[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*37[^0-9]/{
x
/{T [[$]:[0-9]*37[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*37[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*47[^0-9]/{
x
/{T [[$]:[0-9]*47[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*47[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*57[^0-9]/{
x
/{T [[$]:[0-9]*57[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*57[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*67[^0-9]/{
x
/{T [[$]:[0-9]*67[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*67[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*77[^0-9]/{
x
/{T [[$]:[0-9]*77[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*77[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*87[^0-9]/{
x
/{T [[$]:[0-9]*87[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*87[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*97[^0-9]/{
x
/{T [[$]:[0-9]*97[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*97[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*8[^0-9]/{
/~ty|[[$]:[0-9]*08[^0-9]/{
x
/{T [[$]:[0-9]*08[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*08[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*18[^0-9]/{
x
/{T [[$]:[0-9]*18[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*18[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*28[^0-9]/{
x
/{T [[$]:[0-9]*28[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*28[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*38[^0-9]/{
x
/{T [[$]:[0-9]*38[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*38[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*48[^0-9]/{
x
/{T [[$]:[0-9]*48[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*48[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*58[^0-9]/{
x
/{T [[$]:[0-9]*58[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*58[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*68[^0-9]/{
x
/{T [[$]:[0-9]*68[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*68[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*78[^0-9]/{
x
/{T [[$]:[0-9]*78[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*78[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*88[^0-9]/{
x
/{T [[$]:[0-9]*88[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*88[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*98[^0-9]/{
x
/{T [[$]:[0-9]*98[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*98[^0-9]/&/g
b tMv
}
}
/~ty|[[$]:[0-9]*9[^0-9]/{
/~ty|[[$]:[0-9]*09[^0-9]/{
x
/{T [[$]:[0-9]*09[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*09[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*19[^0-9]/{
x
/{T [[$]:[0-9]*19[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*19[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*29[^0-9]/{
x
/{T [[$]:[0-9]*29[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*29[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*39[^0-9]/{
x
/{T [[$]:[0-9]*39[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*39[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*49[^0-9]/{
x
/{T [[$]:[0-9]*49[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*49[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*59[^0-9]/{
x
/{T [[$]:[0-9]*59[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*59[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*69[^0-9]/{
x
/{T [[$]:[0-9]*69[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*69[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*79[^0-9]/{
x
/{T [[$]:[0-9]*79[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*79[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*89[^0-9]/{
x
/{T [[$]:[0-9]*89[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*89[^0-9]/&/g
b tMv
}
/~ty|[[$]:[0-9]*99[^0-9]/{
x
/{T [[$]:[0-9]*99[^0-9]/!{
x
b tMn
}
x
H
s/^[^~]*~ty|//
s/;.*//
G
s/{T [[$]:[0-9]*99[^0-9]/&/g
b tMv
}
}
}
}
/~t[iy]|[[$]:[0-9]/{
s/~t[iy]|[[$]:/&/
b xi
}
s/~t\([iy]\)|\(-[^ ]*\) ;/~ex|\2 ;tx|\1;/
s/~ty|!\([^ |;]*\) ;/~=!s<\1> ;/
t top
s/~ty|+[0-9][0-9]* ;/~en|Nat.zero;lN|;/
t Kp656e
s/~ty|"\(\([0-9][0-9]*\.\)*[0-9][0-9]*\) ;/~en|String.ofList;SA;!K|SO|\1;=String ;/
t Kp656e
s/~ty|"\([0-9u,.]*\) ;/~S1|\1|;tS;/
t UKp5331
/~ty|@/b dres
/~ty|[^ (!#@|;:$[&+"%?-][^ |;:}]*\(:[^ |;}]*\)* ;/{
/{M}@/!{
/{m [^}]*|\([^|}]*\)|[^}]*}@[0-9]*~ty|\1;/s/{m [^}]*}@/{M}@/
/{M}@/!{
s/{m |\([^}]*\)}@\([0-9]*~ty|\([^;]*\);\)/{m |\3|\1}@\2/
s/{m \(\(|[^|}]*\)\{8\}\)|[^}]*}@/{m \1|}@/
}
}
}
s/~\(ty|\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)* ;\)/~en|\2;\1/
t DKp656e
s/~ty|\([^ (|;][^ |;]*\) ;.*/~REJECT: unknown constant \1/
t top
s/~ty|(A \([^ (|;][^ |;]* \)\([^|;]*\);/~ty|\1;tb|\2;/
t UKp7479
s/~ty|(A \([^;]*\);/~sc|sp|n||||\1;ta;/
t Kp7363
s/~\(t[iy]\)|(J \([^ ]*\) \(%i*\) \([^;]*\);/~\1|\4;y1|\2|\3|\4;/
t top
s/~ty|(L \([^ (|;][^ |;]* \)\([^|;]*\);/~ty|\1;tm|\1|\2;/
t UKp7479
s/~ty|(L \([^;]*\);/~sc|sp|n||||\1;tl;/
t Kp7363
s/~ty|(P \([^ (|;][^ |;]* \)\([^|;]*\);/~ty|\1;pb|\1|\2;/
t UKp7479
s/~ty|(P \([^;]*\);/~sc|sp|n||||\1;pa;/
t Kp7363
s/~ty|(Z \([^;]*\);/~sc|sp|n||||\1;za;/
t Kp7363
b end
:Kp754f
s/\(@[0-9]*\)~uO|\([^|;]*\)|\([^|;]*\);\(u[AF]|[^;]*;\)/\1i~\2sc|in|n||\1 ||\3;uW;\4gc|\1 ;/
t bindg
b end
:Kp7569
/~ui|[^|]*|[^|']*'/{
:u1
s/~\(ui|[^|]*|[^|']*\)'/~\1^/
t u1
}
/~ui|[^|]*[^|]|[^|]*|[^;]*[$[]:[0-9]*[= ]/{
:u2
s/~\(ui|\([^|]*[^|]\)|\([^|]*\)|[^;]*[$[]:[0-9]*\)\([= ]\)/~\1\\\2\\\3\4/
t u2
}
s/~ui|:\([^:|]*\)\(\(:[^:|]*\)*\)|:\([^:|]*\)\(\(:[^:|]*\)*\)|\([^;]*\)'\1'/~ui|:\1\2|:\4\5|\7\4/
t top
s/~ui|:[^:|]*\([^|]*\)|:[^:|]*\([^|]*\)|/~ui|\1|\2|/
t DKp7569
/~ui|||/{
s/~ui|||/~=/
y/^/'/
b top
}
s/~ui|.*/~REJECT: wrong number of universe levels/
t top
b end
:Kp7733
s/~\(w3|[^|;]*\)%i/~\1(A %/
t topx
s/~w3|\([^|;]*\)%|/~w3|\1|/
t Kp7733
s/~w3|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\2;w4|\1|\3;/
t Kp7363
s/~w3||\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\1;w5|\2|\3;/
t Kp7363
b end
:Kp7744
# Try full WHNF on one closed node or closure, including all captures
# and universe arguments. Wait for the first named-value collection.
# Only strict arguments qualify. Never cache wD or lazy comparison.
/~w[hD]|[(A ]*[[$]:[0-9]/{
/{g /{
/~wh|[[$]:[0-9][^@#{}|; -]* ;\(id|[^;|]*|%3|\|w2|\|L[167]|\)/b zentry
}
s/~w[hD]|[(A ]*[[$]:/&/
b xi
}
s/~\(w[hD]\)|\(\((A \)*\)\(-[^ ]*\) \([^;]*\);/~ex|\4 ;wx|\1|\2|\5;/
t Kp6578
s/~\(w[hD]|\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/~en|\3;\1\3\4/
t Kp656e
s/~w[hD]|/~=/
t topr
b end
:Kp7768
/~wh|[!@]/{
s/~wh|\([!@][^ |;]* \);nd;l1|\1;/~/
t top
s/~wh|\([!@][^ |;]* \);nd;l1|\([^|;]*\);/~wh|\2;nd;l2|\1;/
t top
s/~wh|\([!@][^ |;]* \);nd;l2|\([^|;]*\);/~lw|\2|\1;/
t top
s/~wh|\([!@][^ |;]* \);nd;eU|\([^|;]*\);/~wh|\2;nd;eV|\1;/
t top
s/~wh|\([!@][^ |;]* \);nd;eV|/~=\1;eV|/
t top
s/~wh|!\([^ |;]*\) ;pf|\([^|;]*\);/~=!i<\2,\1> ;/
t top
s/~wh|\([!@][^ |;]* \);/~=\1;/
t top
}
/~wh|([PL] /{
s/~wh|\(([PL] [^|;]*\);nd;l1|\([^|;]*\);/~wh|\2;nd;l2|\1;/
t top
s/~wh|\(([PL] [^|;]*\);nd;l2|\([^|;]*\);/~lw|\2|\1;/
t top
s/~wh|(P \([^ (|;][^ |;]* \)\([^|;]*\);tc|\([^|;]*\);/~ty|\3;te|\1|\2|\3;/
t top
s/~wh|(P [^ (|;][^ |;]* \([^|;]*\);tu|\([^|;]*\);/~sc|in|n||\2||\1;/
t top
s/~wh|\(([PL] [^|;]*\);/~=\1;/
t top
}
s/~wh|\(\((A \)*@[^|;]*\);/~=\1;/
t top
# Try full WHNF on one closed node or closure, including all captures
# and universe arguments. Wait for the first named-value collection.
# Only strict arguments qualify. Never cache wD or lazy comparison.
/~w[hD]|[(A ]*[[$]:[0-9]/{
/{g /{
/~wh|[[$]:[0-9][^@#{}|; -]* ;\(id|[^;|]*|%3|\|w2|\|L[167]|\)/b zentry
}
s/~w[hD]|[(A ]*[[$]:/&/
b xi
}
s/~\(w[hD]\)|\(\((A \)*\)\(-[^ ]*\) \([^;]*\);/~ex|\4 ;wx|\1|\2|\5;/
t Kp6578
s/~wh|(A (A \(Nat\.[A-Za-z]*\) \([^;]*@[^;]*;nd;\)/~en|\1;wh|(A (A \1 \2/
t DKp656e
s/~wh|\((A (A Nat\.[A-Za-z]* \)\([^;]*-[0-9][^;]*\);nd;/~lC|\2|;lV|\1\2;nd;/
t UKp6c43
s/~wh|\((A Nat\.succ [^;]*@[^;]*\);/~=\1;/
t topr
s/~wh|(A Nat\.succ \([^;]*-[0-9][^;]*\);/~lC|\1|;lS|(A Nat.succ \1;/
t UKp6c43
s/~wh|(A Nat.succ \([^;]*\);/~wh|\1;L1|(A Nat.succ \1;/
t top
s/~wh|(A (A Nat.add \([^;]*\);/~L4|Na|\1|(A (A Nat.add \1;/
t top
s/~wh|(A (A Nat.sub \([^;]*\);/~L4|NS|\1|(A (A Nat.sub \1;/
t top
s/~wh|(A (A Nat.mul \([^;]*\);/~L4|Nm|\1|(A (A Nat.mul \1;/
t top
s/~wh|(A (A Nat.div \([^;]*\);/~L4|Nd|\1|(A (A Nat.div \1;/
t top
s/~wh|(A (A Nat.mod \([^;]*\);/~L4|Nr|\1|(A (A Nat.mod \1;/
t top
s/~wh|(A (A Nat.gcd \([^;]*\);/~L4|Ng|\1|(A (A Nat.gcd \1;/
t top
s/~wh|(A (A Nat.beq \([^;]*\);/~L4|Nq|\1|(A (A Nat.beq \1;/
t top
s/~wh|(A (A Nat.ble \([^;]*\);/~L4|Ne|\1|(A (A Nat.ble \1;/
t top
s/~wh|(A (A Nat.land \([^;]*\);/~L4|Nwa|\1|(A (A Nat.land \1;/
t top
s/~wh|(A (A Nat.lor \([^;]*\);/~L4|Nwo|\1|(A (A Nat.lor \1;/
t top
s/~wh|(A (A Nat.xor \([^;]*\);/~L4|Nwx|\1|(A (A Nat.xor \1;/
t top
s/~wh|(A (A Nat.shiftLeft \([^;]*\);/~L4|NL|\1|(A (A Nat.shiftLeft \1;/
t top
s/~wh|(A (A Nat.shiftRight \([^;]*\);/~L4|NR|\1|(A (A Nat.shiftRight \1;/
t top
s/~wh|(A (A Nat.pow \([^;]*\);/~L4|Np|\1|(A (A Nat.pow \1;/
t top
s/~wh|\([^;]*\);nG;/~wh|\1;/
t DKp7768
s/~wh|\(\((A \)*\)(A (L [^ (|;]* \(\[[^ =|;]*\)=#\(\(=[^ #=|;]*\)*\) \([^ ([|;#][^ |;]*\) /~wh|\1\3=\6\4 /
t Kp7768
s/~wh|\(\((A \)*\)(A (L [^ (|;]* # \([^ (|;#][^ |;]* \)/~wh|\1\3/
t Kp7768
s/~wh|\(\((A \)*\)(A (L [^ (|;]* \([^ ([|;#][^ |;]* \)[^ (|;]* /~wh|\1\3/
t Kp7768
s/~wh|\(\((A \)*\)(A (L \([^;]*\);/~sc|sp|n||||\3;bt|\1;/
t Kp7363
s/~wh|\(\((A \)*\)(Z \([^;]*\);/~sc|sp|n||||\3;zt|\1;/
t Kp7363
s/~\(w[hD]|\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/~en|\3;\1\3\4/
t Kp656e
s/~wh|\(\((A \)*\)(J \([^ ]*\) \(%i*\) \([^;]*\);/~sc|sp|n||||\5;w1|\1|\3|\4;/
t DKp7363
s/~w[hD]|/~=/
t topr
b end
:Kp7852
s/~xR|[^;]*;eH;/~X|different heads of applications;/
t Dtop
s/~xR|\([^|;]*\)|\1\([^|;]*\)|\([^|;]*\);/~xa|\1\2|\3;/
t Kp7861
s/~xR|[^|;]*|\([^|;]*\)|\([^|;]*\);/~ti|\1;xD|\1|\2;/
t UKp7469
b end
:Kp7861
s/~xa|\([^|;]*\)|\([^|;]*\);/~ti|\1;xb|\1|\2;/
t UKp7469
b end
:Kp7870
s/~\(xp|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([^|;]*\)|\)/~en|\4;\1/
t Kp656e
s/~xp|/~xq|/
t Kp7871
b end
:Kp7871
s/~\(xq|\([^|;]*\)|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([^|;]*\);\)/~en|\5;\1/
t DKp656e
s/~xq|/~xa|/
t Kp7861
b end
:Kp7873
s/~xs|\([^|;]*\)|\([^|;]*\);/~ti|\1;ei|\1|\2;/
t UKp7469
b end
:Kp7874
s/~xt|\([^|;]*\)|\1\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ti|\1\2\3 \4;xu|\5;xv|\7|\4|\5|\6|%;/
t UKp7469
s/~xt|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^;]*;/~xR|\1|\2|\3;/
t Kp7852
b end
:Kp7876
s/~xv|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\2;xx|\1|\3;/
t Kp7363
s/~xv|||[^;]*;/~/
t Dtop
s/~xv||\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\1;xy|\2;/
t Kp7363
b end
:Kp7933
s/~\(y3|\([^|;]*\)|\)/~en|\2;\1/
t Kp656e
b end
:Kp7938
s/~y8|\([^|;]*\)|\([^;]*\);/~wh|\1;y2|\2;/
t UKp7768
b end
:Kr4c30
s/~=\([0-9][0-9]*\);L0;/~=(A Nat.succ +\1 ;/
t Dtopr
b end
:Kr4c31
s/~=+\([0-9]*\) ;L1|[^;]*;/~Na|\1|1;L8;/
t topx
s/~=Nat\.zero ;L1|[^;]*;/~=+1 ;/
t Dtopr
s/~=[^;]*;L1|/~=/
t Dtopr
b end
:Kr4c35
s/~=\([^|;]*\)|\([^|;]*\);L5|\([^|;]*\)|\([^|;]*\);/~wh|\1;L6|\3|\2|\4;/
t Kp7768
b end
:Kr4c36
s/~=Nat\.zero ;L6|/~=+0 ;L6|/
t topr
s/~=+\([0-9]*\) ;L6|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~wh|\3;L7|\2|\1|\4;/
t Kp7768
s/~=\([([][^|;]*\);L6|[^|;]*|\([^|;]*\)|\((A (A Nat\.[A-Za-z]* \)[^|;]*;/~sc|in|n||\1||# ;iL|\3|\2;/
t Kp7363
s/~=\([^!|;][^|;]*\);L6|[^|;]*|\([^|;]*\)|\((A (A Nat\.[A-Za-z]* \)[^|;]*;/~wD|\3\1\2;/
t DKp7744
s/~=[^;]*;L6|[^|;]*|[^|;]*|\([^|;]*\);/~wD|\1;/
t DKp7744
b end
:Kr4c37
s/~=Nat\.zero ;L7|/~=+0 ;L7|/
t topr
s/~=+\([0-9]*\) ;L7|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~\2|\3|\1;L8;/
t topx
s/~=\([([][^|;]*\);L7|[^|;]*|\([0-9]*\)|\((A (A Nat\.[A-Za-z]* \)[^|;]*;/~sc|in|n||\1||# ;iL|\3+\2 |;/
t Kp7363
s/~=\([^!|;][^|;]*\);L7|[^|;]*|\([0-9]*\)|\((A (A Nat\.[A-Za-z]* \)[^|;]*;/~wD|\3+\2 \1;/
t DKp7744
s/~=[^;]*;L7|[^|;]*|[^|;]*|\([^|;]*\);/~wD|\1;/
t DKp7744
b end
:Kr4c38
s/~=\([0-9][0-9]*\);L8;/~=+\1 ;/
t Dtopr
s/~=T;L8;/~=Bool.true ;/
t Dtopr
s/~=F;L8;/~=Bool.false ;/
t Dtopr
b end
:Kr5333
s/~=\([0-9]*\);S3|,\([0-9]*\)\([^|;]*\)|/~Nm|\1|64;S4|\2|\3|/
t topx
s/~=\([0-9]*\);S3||\([^|;]*\)|/~S1|\1.\2|/
t DKp5331
b end
:Kr5334
s/~=\([0-9]*\);S4|\([0-9]*\)|/~NS|\2|128;S5|\1|/
t topx
b end
:Kr5335
s/~=\([0-9]*\);S5|\([0-9]*\)|/~Na|\2|\1;S3|/
t topx
b end
:Kr5377
s/~=\([^|;]*\);Sw;/~wh|\1;/
t DKp7768
b end
:Kr6261
s/~=\([^|;]*\)|\([^|;]*\);ba|\([^|;]*\)|\([^|;]*\);/~sc|in|n||\1||\4;bw|\3|\2;/
t Kp7363
b end
:Kr6262
s/~=\([^|;]*\)|\([^|;]*\);bb|\([^|;]*\);/~sc|sp|n||||\2;ba|\3|\1;/
t Kp7363
b end
:Kr6274
s/~=[^|;]*|\([^|;]*\);bt|\([^|;]*\);/~sc|sp|n||||\1;bb|\2;/
t Kp7363
b end
:Kr6277
s/~=\([^|;]*\);bw|\([^|;]*\)|\([^|;]*\);/~wh|\2\1\3;/
t DKp7768
b end
:Kr644d
s/~=\([^|;]*\);dM|\([^|;]*\)|\([^|;]*\)|/~dN|\2|\3|\1|/
t Dtop
b end
:Kr6451
s/~=(P !'\([^';]*\)' (P (P # (P #i !0 !'\1' ;dQ|\1;/~dcl|quot|Quot|!'u';/
t Dtop
s/~=(P !'\([^';]*\)' (P (P # (P #i !0 !m<s<0>,'\1'> ;dQ|\1;/~dcl|quot|Quot|!m<s<0>,'u'>;/
t Dtop
s/~=[^;]*;dQ|.*/~REJECT: invalid quotient type/
t top
b end
:Kr6470
s/~=\([^|;]*\);dp;/~wh|\1;dq;/
t Kp7768
b end
:Kr6471
s/~=!\([^ |;]*\) ;dq;/~le|\1|0;/
t DKp6c65
s/~=\([^|;]*\);dq;.*/~REJECT: a theorem must state a proposition, its type is `\1`/
t top
b end
:Kr6472
s/~=[^;]*;dr;/~/
t Dtop
b end
:Kr6473
s/~=\([^|;]*\);ds;/~wh|\1;dt;/
t Kp7768
b end
:Kr6474
s/~=![^ |;]* ;dt;/~/
t Dtop
s/~=\([^|;]*\);dt;.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr6476
s/~=\([^|;]*\);dv|\([^|;]*\);/~eq|\1|\2;/
t DKp6571
b end
:Kr6477
s/~=\([^|;]*\);dw|\([^|;]*\)|\([^|;]*\);/~wh|\2\1\3;/
t DKp7768
b end
:Kr6531
s/~=\([^|;]*\);e1|\([^|;]*\);/~wh|\2;e2|\1;/
t Kp7768
b end
:Kr6532
s/~=\([^|;]*\);e2|\([^|;]*\);/~ew|\2|\1;/
t DKp6577
b end
:Kr6541
s/~=\([^|;]*\)|\([^|;]*\);eA|\([^|;]*\);/~sc|sp|n||||\3;eB|\1|\2;/
t Kp7363
b end
:Kr6542
s/~=\([^|;]*\)|\([^|;]*\);eB|\([^|;]*\)|\([^|;]*\);/~eQ|\4|\2;eS|\3|\1;/
t Kp6551
b end
:Kr654b
s/~=Z;eK|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ti|\3;el|\1;/
t Kp7469
s/~=N;eK|[^|;]*|\([^|;]*\)|\([^|;]*\);/~xp|\1|\2;/
t DKp7870
b end
:Kr6555
s/~=\([^|;]*\);eU|\([^|;]*\);/~wh|\2;nd;eV|\1;/
t UKp7768
b end
:Kr6556
s/~=\([^|;]*\);eV|\1;/~/
t Dtop
s/~=\(\((A \)*\([^ (!#@|;:$[&"%?-][^ |;:]*\)[: ][^|;]*\);eV|\(\((A \)*\3[: ][^|;]*\);/~eW|\4|\1;/
t DKp6557
s/~=\(\((A \)*[^ (!#@|;:$[&"%?-][^ |;:]*[: ][^|;]*\);eV|\(\((A \)*[^ (!#@|;:$[&"%?-][^ |;:]*[: ][^|;]*\);/~lw|\3|\1;lp;/
t Kp6c77
s/~=\([^|;]*\);eV|\([^|;]*\);/~eW|\2|\1;/
t DKp6557
b end
:Kr6561
s/~=\([^|;]*\)|\([^|;]*\);ea|\([^|;]*\);/~sc|sp|n||||\3;eh|\1|\2;/
t Kp7363
b end
:Kr6562
s/~=\([^|;]*\)|\([^|;]*\);eb|\([^|;]*\);/~sc|sp|n||||\3;ec|\1|\2;/
t Kp7363
b end
:Kr6563
s/~=\([^|;]*\)|\([^|;]*\);ec|\([^|;]*\)|\([^|;]*\);/~eq|\3|\1;ed|\4|\2|\3;/
t Kp6571
b end
:Kr6566
s/~=\([^|;]*\);ef|\([^|;]*\)|\([^|;]*\);/~sc|in|n||\2||\3;eg|\1;/
t Kp7363
b end
:Kr6567
s/~=\([^|;]*\);eg|\([^|;]*\);/~eq|\2|\1;/
t DKp6571
b end
:Kr6568
s/~=\([^|;]*\)|\([^|;]*\);eh|\([^|;]*\)|\([^|;]*\);/~eQ|\4|\2;eS|\3|\1;/
t Kp6551
b end
:Kr6569
s/~=!\([^;]*\);ei|\([^|;]*\)|\([^|;]*\);/~xp|\2|\3;/
t DKp7870
s/~=\([^|;]*\);ei|\([^|;]*\)|\([^|;]*\);/~ti|\1;ej|\1|\2|\3;/
t Kp7469
b end
:Kr656a
s/~=\([^|;]*\);ej|/~wh|\1;ek|/
t Kp7768
b end
:Kr656b
s/~=!0 ;ek|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ti|\3;el|\1;/
t Kp7469
s/~=!\([mi]<[^ |;]*\) ;ek|/~az|\1;eK|/
t Kp617a
s/~=[^;]*;ek|[^|;]*|\([^|;]*\)|\([^|;]*\);/~xp|\1|\2;/
t DKp7870
b end
:Kr656c
s/~=\([^|;]*\);el|\([^|;]*\);/~eq|\2|\1;/
t DKp6571
b end
:Kr656e
s/~=\([^|;]*\)|\([^|;]*\);en|\([^|;]*\);/~eq|(L \1\2|(L \1(A \3# ;/
t DKp6571
b end
:Kr6578
s/~=\([^|;]*\);ex|\([^|;]*\);/~eq|\1|\2;/
t DKp6571
b end
:Kr6579
s/~=\([^|;]*\);ey|\([^|;]*\);/~ew|\1|\2;/
t DKp6577
b end
:Kr6678
s/~=\([^|;]*\);fx;/~fx||\1;/
t DKp6678
b end
:Kr6679
s/~=\([^;]*\);fy|/~=\1;fy|/
s/~=\([^;]*\);fy|\([^|;]*\)|\([^;]*\);/~fx|\2|\1\3;/
t top
b end
:Kr6763
/~=[^;]*;gc|/{
s/\(~=[^;]*;\)gc|[^;]*;/\1/
b gcut
}
s/~\(=[^;]*;\)gc|[^;]*;/~\1/
t top
b end
:Kr694c
s/~=\([^|;]*\);iL|\([^|;]*\)|\([^|;]*\);/~wD|\2\1\3;/
t DKp7744
b end
:Kr694e
s/~=\([^|;]*\);iN|\([^|;]*\)|\([^|;]*\)|/~iM|\2\1\3|/
t DKp694d
b end
:Kr6962
s/~=\([^|;]*\)|\([^|;]*\);ib|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ia|\3|\4|\5|\6\1|\2|\7;/
t DKp6961
b end
:Kr6963
s/~=\([^|;]*\)|\([^|;]*\);ic|\([^|;]*\)|+\(\([^:|;]*\)[^|;]*\)|\([^|;]*\)|\([^|;]*\);/~en|\5;iE|\1;id|\4|\3|\6|\2|\7;/
t Kp656e
s/~=\([^|;]*\)|\([^|;]*\);ic|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~wh|\1;id|\4|\3|\5|\2|\6;/
t Kp7768
b end
:Kr6964
s/~=+0 ;id|/~=Nat.zero ;id|/
t topr
s/~=+\([0-9]*\) ;id|/~NS|\1|1;L0;id|/
t Utop
s/~="\([0-9u,.]*\) ;id|/~S1|\1|;Sw;id|/
t UKp5331
s/~\(=\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ][^;]*\);id|\([^:|;]*\)\)/~en|\6|\4;\1/
t DKp656e
s/~\(=\([^;]*\);id|\([^:|;]*\)\)/~en|\3;\1/
t DKp656e
b end
:Kr6966
s/~=\(i*\)\([^|;]*\);if|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);id|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/~im|\1\2|\7\4|\6|\8;/
t DKp696d
s/~=\([^|;]*\);if|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);id|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/~wh|\5\4\2\1\6\3\7;/
t DKp7768
b end
:Kr696b
s/~=\([^|;]*\)|\([^|;]*\);ik|\([^|;]*\)|/~ij|\3|\1|\2|/
t DKp696a
b end
:Kr6971
s/~=[^|;]*|\([^|;]*\);iq|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ip|\2|\3|\1|\4|\5;/
t DKp6970
b end
:Kr6b31
s/~=\([^|;]*\);k1|/~wh|\1;k2|/
t Kp7768
b end
:Kr6b32
s/~=\([^|;]*\);k2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~k7|\1|\2|\3|\4|\1;/
t DKp6b37
b end
:Kr6b34
s/~=\([^|;]*\)|\([^|;]*\);k4|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~k3|\3|\2|\4\1|\5|\6|\7;/
t DKp6b33
b end
:Kr6b35
s/~=\([^|;]*\);k5|\([^|;]*\);/~ti|\1;k6|\1|\2;/
t Kp7469
b end
:Kr6b36
s/~=\([^|;]*\);k6|\([^|;]*\)|\([^|;]*\);!K|kn|\([^|;]*\);/~eq|\1|\3;!K|kn|\4;=\2;/
t Kp6571
b end
:Kr6b4d
s/~=\([^|;]*\);kM|/~wh|\1;kN|/
t Kp7768
b end
:Kr6b4e
s/~=\(\((A \)*\)\([^ |;:]*\)\(\(:[^ |;]*\)*\) \([^|;]*\);kN|\3|/~=N;ko|\1|\4 \6|\3|/
t topr
s/~=[^;]*;kN|[^;]*;id|[^;]*|\([^|;]*\);/~=\1;/
t Dtopr
b end
:Kr6b6f
s/~=Z;ko|[^;]*;id|[^;]*|\([^|;]*\);/~=\1;/
t Dtopr
s/~=N;ko|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ky|\1\4\2|\5|\3|%|\6|\4;/
t DKp6b79
b end
:Kr6b70
s/~=\([^|;]*\);kp|/~wh|\1;kq|/
t Kp7768
b end
:Kr6b71
s/~=\(\((A \)*\)\([^ |;:]*\)\(\(:[^ |;]*\)*\) \([^|;]*\);kq|\3|/~ti|\1\3\4 \6;kr|\1|\4 \6|\3|/
t Kp7469
s/~=[^;]*;kq|[^;]*;id|[^;]*|\([^|;]*\);/~=\1;/
t Dtopr
b end
:Kr6b72
s/~=\([^|;]*\);kr|/~wh|\1;kx|/
t Kp7768
b end
:Kr6b78
s/~=!\([^ |;]*\) ;kx|/~az|\1;ko|/
t Kp617a
s/~=[^;]*;kx|[^;]*;id|[^;]*|\([^|;]*\);/~=\1;/
t Dtopr
b end
:Kr6c31
s/~=\([^|;]*\);l1|\([^|;]*\);/~wh|\2;nd;l3|\1;/
t UKp7768
b end
:Kr6c32
s/~=\([^|;]*\);l2|\([^|;]*\);/~lw|\2|\1;/
t DKp6c77
b end
:Kr6c33
s/~=\([^|;]*\);l3|\([^|;]*\);/~lw|\2|\1;lp;/
t Kp6c77
b end
:Kr6c34
s/~=\([^|;]*\);l4|\([^|;]*\);/~lw|\1|\2;/
t DKp6c77
b end
:Kr6c35
s/~=\([^|;]*\);l5|\([^|;]*\);/~du|\2;nd;l2|\1;/
t UKp6475
b end
:Kr6c45
s/~=\([^;]*\);lE|\([^|;]*\)|\([^|;]*\);/~lC|\2 \1|\3;/
t DKp6c43
b end
:Kr6c4f
s/~=Z;lO|\([^|;]*\)|[^|;]*|[^|;]*|[^|;]*|\([^|;]*\);/~ti|\2;el|\1;/
t Kp7469
s/~=N;lO|[^|;]*|/~ld|/
t DKp6c64
b end
:Kr6c67
s/~=\([^|;]*\)|\([^|;]*\);lg|\([^|;]*\);/~sc|sp|n||||\3;lh|\1|\2;/
t Kp7363
b end
:Kr6c68
s/~=\([^|;]*\)|\([^|;]*\);lh|\([^|;]*\)|\([^|;]*\);/~ls|\3|\1;eq|\4|\2;/
t Kp6c73
b end
:Kr6c6d
s/~=![^;]*;lm|/~ld|/
t DKp6c64
s/~=\([^|;]*\);lm|/~ti|\1;ln|\1|/
t Kp7469
b end
:Kr6c6e
s/~=\([^|;]*\);ln|/~wh|\1;lo|/
t Kp7768
b end
:Kr6c6f
s/~=!0 ;lo|\([^|;]*\)|[^|;]*|[^|;]*|[^|;]*|\([^|;]*\);/~ti|\2;el|\1;/
t Kp7469
s/~=!\([mi]<[^ |;]*\) ;lo|/~az|\1;lO|/
t Kp617a
s/~=[^;]*;lo|[^|;]*|/~ld|/
t DKp6c64
b end
:Kr6d6c
s/~=\([^|;]*\);ml|\([PL]\)|\([^|;]*\)|\([^|;]*\);/~mk|\2|\3|(\2 \4\1;/
t DKp6d6b
b end
:Kr6e64
s/~=\([^|;]*\);nd;l1|\1;/~/
t Dtop
s/~=\([^|;]*\);nd;l1|\([^|;]*\);/~wh|\2;nd;l2|\1;/
t Kp7768
s/~=\([^|;]*\);nd;l2|\([^|;]*\);/~lw|\2|\1;/
t DKp6c77
s/~=\([^|;]*\);nd;eU|\([^|;]*\);/~wh|\2;nd;eV|\1;/
t Kp7768
s/~=\([^|;]*\);nd;eV|\1;/~/
t Dtop
/~=[^;]*;nd;/{
s/;nd;/;/
b top
}
b end
:Kr6f41
s/~=+\([0-9]*\) ;oA|\([^|;]*\)|\([^|;]*\)|(A (A Nat\.add \([^ |;]*\) \([^ |;]*\) ;/~wh|\5 ;oB|\2|\1|\4|\3|(A (A Nat.add \4 \5 ;/
t Kp7768
s/~=+\([0-9]*\) ;oA|\([^|;]*\)|\([^|;]*\)|(A Nat\.succ \([^ |;]*\) ;/~oC|\2|\1|\4|1|\3|(A Nat.succ \4 ;/
t DKp6f43
s/~=+\([0-9]*\) ;oA|\([^|;]*\)|\([^|;]*\)|+\([0-9]*\) ;/~wh|(A (A Nat.sub +\4 +\1 ;oL|\2|\1|\4|\3|+\4 ;/
t Kp7768
s/~=[^;]*;oA|[^|;]*|\([^|;]*|[^|;]*\);/~en|Nat.add;la|\1;/
t Kp656e
b end
:Kr6f42
s/~=+\([0-9]*\) ;oB|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/~oC|\2|\3|\4|\1|/
t DKp6f43
s/~=[^;]*;oB|[^|;]*|[^|;]*|[^|;]*|\([^|;]*|[^|;]*\);/~en|Nat.add;la|\1;/
t Kp656e
b end
:Kr6f44
s/~=+0 ;oD|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*|[^|;]*;/~wh|(A (A Nat.sub +\4 +\2 ;oE|\1|\3;/
t Kp7768
s/~=+\([0-9]*\) ;oD|\([^|;]*\)|[^|;]*|\([^|;]*\)|[^|;]*|[^|;]*|[^|;]*;/~eq|(A (A Nat.add \2 +\1 |\3 ;/
t DKp6571
b end
:Kr6f45
s/~=+0 ;oE|\([^|;]*\)|\([^|;]*\);/~eq|\1 |\2 ;/
t DKp6571
s/~=+\([0-9]*\) ;oE|\([^|;]*\)|\([^|;]*\);/~eq|\2 |(A (A Nat.add \3 +\1 ;/
t DKp6571
b end
:Kr6f4c
s/~=+0 ;oL|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/~wh|(A (A Nat.sub +\2 +\3 ;oM|\1|/
t Kp7768
s/~=+\([0-9]*\) ;oL|\([^|;]*\)|[^|;]*|[^|;]*|[^|;]*|[^|;]*;/~eq|\2 |+\1 ;/
t DKp6571
b end
:Kr6f4d
s/~=+0 ;oM|\([^|;]*\)|[^|;]*|[^|;]*;/~eq|\1 |+0 ;/
t DKp6571
s/~=[^;]*;oM|[^|;]*|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
t Dtop
b end
:Kr7061
s/~=\([^|;]*\)|\([^|;]*\);pa;/~ty|\1;pb|\1|\2;/
t Kp7479
b end
:Kr7062
s/~=\([^|;]*\);pb|/~wh|\1;pc|/
t Kp7768
b end
:Kr7063
s/\(@[0-9]*\)~=!\([^ |;]*\) ;pc|\([^|;]*\)|\([^|;]*\);/\1i~\3sc|in|n||\1 ||\4;pd|\2;gc|\1 ;/
t bindg
s/~=\([^|;]*\);pc|.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr7064
s/~=\([^|;]*\);pd|/~ty|\1;pe|/
t Kp7479
b end
:Kr7065
s/~=\([^|;]*\);pe|/~wh|\1;pf|/
t Kp7768
b end
:Kr7066
s/~=!\([^ |;]*\) ;pf|\([^|;]*\);/~=!i<\2,\1> ;/
t Dtopr
s/~=\([^|;]*\);pf|.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr7343
s/~=\([^;]*\);sC|\([^;]*|\)\([^|;]*\);/~sc|\2\1\3;/
t DKp7363
b end
:Kr734a
s/~=\([^|;]*\);sJ|/~=\1;sJ|/
s/~=\([^|;]*\);sJ|\([0-9]*\)|/~ex|-\2 ;sQ|\1|/
t top
b end
:Kr7351
s/~=\([^|;]*\);sQ|/~=\1;sQ|/
s/~=\([^|;]*\);sQ|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~sy|\3|\2|\1|\4;/
t top
b end
:Kr736d
s/~=\([^;]*\);sm|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ui|\2|\1|\3;sn|\4;/
t Kp7569
b end
:Kr736e
s/~=\([^|;]*\);sn|\([^|;]*\);/~eq|\1|\2;ok|;/
t Kp6571
b end
:Kr7431
s/\(@[0-9]*\)~=\([^|;]*\)|\([^|;]*\);t1;/\1i~\2sc|in|n||\1 ||\3;t2|\2|\1 ;/
t bindg
b end
:Kr7432
s/~=\([^|;]*\);t2|\([^|;]*\)|\([^|;]*\);/~ti|\1;tp|\2|\3;/
t Kp7469
b end
:Kr7433
s/~=\([^|;]*\)|\([^|;]*\);t3;/~ti|\1;t4|\1|\2;/
t Kp7469
b end
:Kr7434
s/~=\([^|;]*\);t4|/~wh|\1;t5|/
t Kp7768
b end
:Kr7435
s/\(@[0-9]*\)~=!\([^ |;]*\) ;t5|\([^|;]*\)|\([^|;]*\);/\1i~\3sc|in|n||\1 ||\4;t6|\2;gc|\1 ;/
t bindg
b end
:Kr7436
s/~=\([^|;]*\);t6|/~ti|\1;pe|/
t Kp7469
b end
:Kr7437
s/~=[^|;]*|\([^|;]*\);t7;/~sc|sp|n||||\1;t8;/
t Kp7363
b end
:Kr7438
s/~=\([^|;]*\)|\([^|;]*\);t8;/~sc|in|n||\1||\2;t9;/
t Kp7363
b end
:Kr7439
s/~=\([^|;]*\);t9;/~ti|\1;/
t DKp7469
b end
:Kr744d
/~=[^;]*;tM|/{
# A z frame holds the exact closed input. Save only closed answers,
# before id or w2 can turn literals into constructors. Put the record
# after the hold separator, outside the local scopes removed by gcut.
/~=[^;]*;tM|z/{
s/~=\([^@#{}|;-]*\);tM|z\([^;]*\);/~{z \2|\1}=\1;/
t zsave
s/;tM|z[^;]*;/;/
t Dtopr
:zsave
H
x
s/\n[^]*//
s/.*//
s/\(.*\)\({z [^}]*}\)$/\2\1/
x
s/[^]*//
t Dtopr
}
/@\([0-9]*\)~=[^;]*;tM|\1|/{
s/\(~=[^;]*;\)tM|[^;]*;/\1/
b top
}
s/~=\([^;]*\);tM|[0-9]*|\([^;]*\);/~{T \2|\1}=\1;/
H
x
s/\n[^]*//
s/.*//
x
s/[^]*//
b top
}
b end
:Kr7453
s/~=\([^;]*\);tS;/~ty|\1;/
t DKp7479
b end
:Kr7458
s/~=\([^ :;]*\)\([^ ;]*\) ;tX|\([^|;]*\)|\([^;]*\);/~ui|\3|\2|\4;/
t DKp7569
b end
:Kr7461
s/~=\([^|;]*\)|\([^|;]*\);ta;/~ty|\1;tb|\2;/
t Kp7479
b end
:Kr7462
s/~=(P \([^ (|;][^ |;]* \)\([^|;]*\);tb|\([^|;]*\);/~ty|\3;te|\1|\2|\3;/
t Kp7479
s/~=\([^|;]*\);tb|/~wh|\1;tc|/
t Kp7768
b end
:Kr7463
s/~=(P \([^ (|;][^ |;]* \)\([^|;]*\);tc|\([^|;]*\);/~ty|\3;te|\1|\2|\3;/
t Kp7479
s/~=(P \([^|;]*\);tc|\([^|;]*\);/~sc|sp|n||||\1;td|\2;/
t Kp7363
s/~=\([^|;]*\);tc|.*/~REJECT: function expected, its type is `\1`/
t top
b end
:Kr7464
s/~=\([^|;]*\)|\([^|;]*\);td|\([^|;]*\);/~ty|\3;te|\1|\2|\3;/
t Kp7479
b end
:Kr7465
s/~=\([^|;]*\);te|\1|\([^|;]*\)|\([^|;]*\);/~sc|in|n||\3||\2;/
t DKp7363
s/~=\([^|;]*\);te|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~eq|\1|\2;sc|in|n||\4||\3;/
t Kp6571
b end
:Kr7466
s/\(@[0-9]*\)~=\([^|;]*\)|\([^|;]*\);tf|\([^|;]*\)|\([^|;]*\);/\1i~\2sc|in|n||\1 ||\3;tg|\4|\5\1 ;/
t bind
b end
:Kr7467
s/~=\([^|;]*\);tg|\([^|;]*\)|\([^|;]*\);/~tw|\2|\3|\1;/
t DKp7477
b end
:Kr746a
s/~=\([^|;]*\)|\([^|;]*\);tj;/~ti|\1;tk|\2;/
t Kp7469
b end
:Kr746b
s/~=(P [^ (|;][^ |;]* \([^|;]*\);tk|\([^|;]*\);/~sc|in|n||\2||\1;/
t DKp7363
s/~=\([^|;]*\);tk|/~wh|\1;tu|/
t Kp7768
b end
:Kr746c
s/~=\([^|;]*\)|\([^|;]*\);tl;/~ty|\1;tm|\1|\2;/
t Kp7479
b end
:Kr746d
s/~=\([^|;]*\);tm|/~wh|\1;tn|/
t Kp7768
b end
:Kr746e
s/\(@[0-9]*\)~=![^ |;]* ;tn|\([^|;]*\)|\([^|;]*\);/\1i~\2sc|in|n||\1 ||\3;to|\2|\1 ;/
t bindg
s/~=\([^|;]*\);tn|.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr746f
s/~=\([^|;]*\);to|\([^|;]*\)|\([^|;]*\);/~ty|\1;tp|\2|\3;/
t Kp7479
b end
:Kr7470
s/~=\([^|;]*\);tp|\([^|;]*\)|\([^|;]*\);/~sc|ab|n||\3||\1;tq|\2;gc|\3;/
t Kp7363
b end
:Kr7471
s/~=\([^|;]*\);tq|\([^|;]*\);/~=(P \2\1;/
t Dtopr
b end
:Kr7475
s/~=(P [^ (|;][^ |;]* \([^|;]*\);tu|\([^|;]*\);/~sc|in|n||\2||\1;/
t DKp7363
s/~=(P \([^|;]*\);tu|\([^|;]*\);/~sc|sp|n||||\1;tv|\2;/
t Kp7363
b end
:Kr7476
s/~=[^|;]*|\([^|;]*\);tv|\([^|;]*\);/~sc|in|n||\2||\1;/
t DKp7363
b end
:Kr7478
s/~=\([^;]*\);tx|/~=\1;tx|/
s/~=\([^;]*\);tx|\([iy]\);/~t\2|\1;/
t top
b end
:Kr7541
s/~=\([^|;]*\);uA|\([^|;]*?\1?[^|;]*\);/~=\2;/
t Dtopr
s/~=(P \([^;]*\);uA|\([^;]*\);/~sc|sp|n||||\1;uB|\2;uY|(P \1;/
t Kp7363
s/~\(=\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^;]*;uA|\)/~en|\3;\1/
t DKp656e
s/~=[^;]*;uA|[^;]*;/~X|not a unit-like type;/
t Dtop
b end
:Kr7542
s/~=\([^|;]*\)|\([^|;]*\);uB|\([^;]*\);/~uO|\1|\2;uA|\3;/
t Kp754f
b end
:Kr7543
s/~=[^;]*;uC||\([^;]*\);/~=\1;/
t Dtopr
s/~=\([^;]*\);uC|(A /~wh|\1;uF|(A /
t Kp7768
b end
:Kr7546
s/~=[^;]*;uF||\([^;]*\);/~=\1;/
t Dtopr
s/~=(P \([^;]*\);uF|(A \([^|;]*\)|\([^;]*\);/~sc|sp|n||||\1;uG|\2|\3;/
t Kp7363
s/~=[^;]*;uF|[^;]*;/~X|missing constructor field;/
t Dtop
b end
:Kr7547
s/~=\([^|;]*\)|\([^|;]*\);uG|\([^|;]*\)|\([^;]*\);/~ti|\1;uH|\1|\4;uJ|\1|\2|\3;/
t UKp7469
b end
:Kr7548
s/~=\([^|;]*\);uH|/~wh|\1;uI|/
t Kp7768
b end
:Kr7549
s/~=!\([^ |;]*\) ;uI|/~az|\1;uP|/
t Kp617a
s/~=[^;]*;uI|[^;]*;/~X|field domain is not a type;/
t Dtop
b end
:Kr754a
s/~=\([^;]*\);uJ|\([^|;]*\)|\([^|;]*\)|\([^;]*\);/~uO|\2|\3;uF|\4|\1;/
t Kp754f
b end
:Kr7550
s/~=Z;uP|[^|;]*|\([^;]*\);/~=\1;/
t Dtopr
s/~=N;uP|\([^|;]*\)|\([^;]*\);/~wh|\1;uA|\2;/
t Kp7768
b end
:Kr7557
s/~=\([^;]*\);uW;/~wh|\1;/
t DKp7768
b end
:Kr7559
s/~=\([^;]*\);uY|\([^;]*\);/~=\1\2?;/
t Dtopr
b end
:Kr755a
s/~=[^;]*;uZ|\([^|;]*\)|\([^;]*\);/~ti|\2;xw|\1;/
t Kp7469
b end
:Kr7731
s/~=\([^|;]*\)|\([^|;]*\);w1|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~wh|\1;w2|\3|\4|\5|\2;/
t zproj
b end
:Kr7732
s/~="\([0-9u,.]*\) ;w2|/~S1|\1|;Sw;w2|/
t UKp5331
s/~\(=[^;]*;w2|[^|;]*|\([^|;]*\)|\)/~en|\2;\1/
t DKp656e
b end
:Kr7734
s/~=[^|;]*|\([^|;]*\);w4|\([^|;]*\)|\([^;]*\);/~w3|\2|\1|\3;/
t DKp7733
b end
:Kr7735
s/~=\([^|;]*\)|[^|;]*;w5|\([^|;]*\)|\([^|;]*\);/~wh|\2\1\3;/
t DKp7768
b end
:Kr776b
s/~=\([^;]*\);wk|\([^|;]*\)|\([^;]*\);/~=\2\1\3;/
t Dtopr
b end
:Kr7778
s/~=\([^;]*\);wx|w[hD]||;/~=\1;/
t Dtopr
s/~=\([^;]*\);wx|/~=\1;wx|/
s/~=\([^;]*\);wx|\(w[hD]\)|\([^|;]*\)|\([^;]*\);/~\2|\3\1\4;/
t top
b end
:Kr7844
s/~=\([^|;]*\);xD|/~wh|\1;xE|/
t Kp7768
b end
:Kr7845
s/~=(P \([^|;]*\);xE|/~sc|sp|n||||\1;xF|/
t Kp7363
s/~=[^;]*;x[EM]|[^;]*;/~X|eta requires two function types;/
t Dtop
b end
:Kr7846
s/~=\([^|;]*\)|[^;]*;xF|\([^|;]*\)|\([^|;]*\);/~ti|\3;xK|\1|\2|\3;/
t Kp7469
b end
:Kr784b
s/~=\([^|;]*\);xK|/~wh|\1;xM|/
t Kp7768
b end
:Kr784d
s/~=(P \([^|;]*\);xM|/~sc|sp|n||||\1;xN|/
t Kp7363
s/~=[^;]*;x[EM]|[^;]*;/~X|eta requires two function types;/
t Dtop
b end
:Kr784e
s/~=\([^|;]*\)|[^;]*;xN|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~eq|\1|\2;ed|(A \3# |(A \4# |\2;/
t Kp6571
b end
:Kr7862
s/~=\([^|;]*\);xb|/~wh|\1;xc|/
t Kp7768
b end
:Kr7863
s/~\(=\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[^|;]*;xc|\)/~en|\4;\1/
t DKp656e
s/~=\((P [^;]*\);xc|[^|;]*|\([^|;]*\);/~=\1;uA|?;uZ|\1|\2;/
t Utopr
s/~=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
t Dtop
b end
:Kr7875
s/~=\([^|;]*\);xu|\([^|;]*\);/~ti|\2;xw|\1;/
t Kp7469
b end
:Kr7877
s/~=\([^|;]*\);xw|\([^|;]*\);/~eq|\2|\1;/
t DKp6571
b end
:Kr7878
s/~=[^|;]*|\([^|;]*\);xx|\([^|;]*\)|\([^;]*\);/~xv|\2|\1|\3;/
t DKp7876
b end
:Kr7879
s/~=\([^|;]*\)|\([^|;]*\);xy|\([^|;]*\)|\([^|;]*\)|\(%i*\);/~eq|\1|(J \4 \5 \3;xv||\2|\3|\4|\5i;/
t Kp6571
b end
:Kr7930
s/~=\([^|;]*\);y0|/~wh|\1;y9|/
t Kp7768
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7931
s/~=\([^|;]*\);y1|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ti|\1;y0|\1|\2|\3|\4;/
t Kp7469
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7932
s/~\(=[^;]*;y2|\([^|;]*\)|\)/~en|\2;\1/
t DKp656e
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7934
s/~=\([^|;]*\);y4|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\3;y5|\1|\2|\4;/
t Kp7363
s/~=\([^|;]*\);y4||[^|;]*|\([^;]*\);/~wh|\1;ya|\2|%;/
t Kp7768
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7935
s/~=\([^|;]*\)|\([^|;]*\);y5|\([^|;]*\)|\([^|;]*\)|\([^;]*\);/~wh|\3;y6|\1|\4|\2|\5;/
t Kp7768
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7936
s/~=(P \([^|;]*\);y6|\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\1;y7|\2|\3;/
t Kp7363
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7937
s/~=[^|;]*|\([^|;]*\);y7|\([^|;]*\)|\([^;]*\);/~sc|in|n||\2||\1;y4|\3;/
t Kp7363
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7939
s/~=!0 ;y9|\([^;]*\);/~y8|\1|P;/
t DKp7938
s/~=!\([mi]<[^ |;]*\) ;y9|/~az|\1;yZ|/
t Kp617a
s/~=[^;]*;y9|\([^;]*\);/~y8|\1|N;/
t DKp7938
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7944
s/~=Z;yD|\([^|;]*\);/~=\1;/
t Dtopr
s/~=[^;]*;y[dD]|.*/~REJECT: projection of a proposition to a non-proposition/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7949
s/~=Z;yI|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|P|\([^|;]*\);/~sc|in|n||(J \2 \5 \4||\1;yg|\2|\3|\4|P|\5;/
t Kp7363
s/~=N;yI|\([^|;]*\)|\([^;]*\);/~sc|in|n||? ||\1;yj|\2;/
t Kp7363
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr795a
s/~=Z;yZ|\([^;]*\);/~y8|\1|P;/
t DKp7938
s/~=N;yZ|\([^;]*\);/~y8|\1|N;/
t DKp7938
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7961
s/~=(P \([^|;]*\);ya|[^|;]*|\(%i*\)|[^|;]*|\([PN]\)|\2;/~sc|sp|n||||\1;yb|\3;/
t Kp7363
s/~=(P \([^|;]*\);ya|\([^;]*\);/~sc|sp|n||||\1;ye|\2;/
t Kp7363
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7962
s/~=\([^|;]*\)|[^|;]*;yb|N;/~=\1;/
t Dtopr
s/~=\([^|;]*\)|[^|;]*;yb|P;/~ti|\1;yc|\1;/
t Kp7469
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7963
s/~=\([^|;]*\);yc|/~wh|\1;yd|/
t Kp7768
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7964
s/~=!\([^ |;]*\) ;yd|\([^|;]*\);/~az|\1;yD|\2;/
t Kp617a
s/~=[^;]*;y[dD]|.*/~REJECT: projection of a proposition to a non-proposition/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7965
s/~=\([^|;]*\)|\([^|;]*\);ye|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|N|\([^|;]*\);/~sc|in|n||(J \3 \6 \5||\2;yg|\3|\4|\5|N|\6;/
t Kp7363
s/~=\([^|;]*\)|\([^|;]*\);ye|\([^;]*\);/~ti|\1;yh|\2|\3;/
t Kp7469
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7967
s/~=\([^|;]*\);yg|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(%i*\);/~wh|\1;ya|\2|\3|\4|\5|\6i;/
t Kp7768
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7968
s/~=\([^|;]*\);yh|/~wh|\1;yi|/
t Kp7768
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7969
s/~=!0 ;yi|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|P|\([^|;]*\);/~sc|in|n||(J \2 \5 \4||\1;yg|\2|\3|\4|P|\5;/
t Kp7363
s/~=!\([mi]<[^ |;]*\) ;yi|/~az|\1;yI|/
t Kp617a
s/~=[^;]*;yi|\([^|;]*\)|\([^;]*\);/~sc|in|n||? ||\1;yj|\2;/
t Kp7363
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr796a
s/~=[^;]*? [^;]*;yj|.*/~REJECT: projection depends on a field that is not a proof/
t top
s/~=\([^|;]*\);yj|/~=\1;yg|/
t topr
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7a61
s/~=\([^|;]*\)|\([^|;]*\);za;/~sc|sp|n||||\2;zc|\1;/
t Kp7363
b end
:Kr7a62
s/~=\([^|;]*\)|\([^|;]*\);zb|\([^|;]*\)|\([^|;]*\);/~sc|in|n||\4||\1;bw|\3|\2;/
t Kp7363
b end
:Kr7a63
s/~=\([^|;]*\)|\([^|;]*\);zc|\([^|;]*\);/~ty|\3;zd|\3|\1|\2;/
t Kp7479
b end
:Kr7a64
s/~=\([^|;]*\);zd|/~wh|\1;ze|/
t Kp7768
b end
:Kr7a65
s/~=![^ |;]* ;ze|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ty|\2;zf|\1|\2|\3;/
t Kp7479
s/~=\([^|;]*\);ze|.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr7a66
s/~=\([^|;]*\);zf|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~eq|\1|\2;sc|in|n||\3||\4;zg;/
t UKp6571
b end
:Kr7a67
s/~=\([^|;]*\);zg;/~ty|\1;/
t DKp7479
b end
:Kr7a74
s/~=[^|;]*|\([^|;]*\);zt|\([^|;]*\);/~sc|sp|n||||\1;zv|\2;/
t Kp7363
b end
:Kr7a76
s/~=\([^|;]*\)|\([^|;]*\);zv|\([^|;]*\);/~sc|sp|n||||\2;zb|\3|\1;/
t Kp7363
b end
:Kf5341
s/~F[^;]*{[adt] String\.ofList||\([^|}]*\)|[^;]*;SA;/~en|List.cons;SB|\1;/
t DKp656e
s/~F[^;]*;S[A-G][|;]/~X|a String literal the long way;/
t top
b end
:Kf5342
s/~F[^;]*{a List\.cons|:\([^:|]*\)|(P !s<'\1'> (P # (P (A List:'\1' #i (A List:'\1' #ii |}{C List\.cons|List}[^;]*;SB|/~en|Char;SC|/
t DKp656e
s/~F[^;]*;S[A-G][|;]/~X|a String literal the long way;/
t top
b end
:Kf5343
s/~F[^;]*{[adt] Char||\([^|}]*\)|[^;]*;SC|\([^|;]*\);/~eq|\1|!s<0> ;eq|\2|(P (A List:0 Char String ;en|Char.ofNat;SD;/
t top
s/~F[^;]*;S[A-G][|;]/~X|a String literal the long way;/
t top
b end
:Kf5344
s/~F[^;]*{[adt] Char\.ofNat||\([^|}]*\)|[^;]*;SD;/~eq|\1|(P Nat Char ;en|Nat.zero;SE;/
t top
s/~F[^;]*;S[A-G][|;]/~X|a String literal the long way;/
t top
b end
:Kf5345
s/~F[^;]*{a Nat\.zero||Nat |}{C Nat\.zero|Nat}[^;]*;SE;/~en|Nat.succ;SF;/
t Kp656e
s/~F[^;]*;S[A-G][|;]/~X|a String literal the long way;/
t top
b end
:Kf5346
s/~F[^;]*{a Nat\.succ||(P Nat Nat |}{C Nat\.succ|Nat}[^;]*;SF;/~en|List.nil;SG;/
t Kp656e
s/~F[^;]*;S[A-G][|;]/~X|a String literal the long way;/
t top
b end
:Kf5347
s/~F[^;]*{a List\.nil|:\([^:|]*\)|(P !s<'\1'> (A List:'\1' # |}{C List\.nil|List}[^;]*;SG;/~/
t top
s/~F[^;]*;S[A-G][|;]/~X|a String literal the long way;/
t top
b end
:Kf6463
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*;dcl|quot|/~en|Eq.refl;dcq|quot|/
t DKp656e
s/~F[^;]*{a Eq\.refl|:\([^:|]*\)|(P !'\1' (P # (A (A (A Eq:'\1' #i # # |}[^;]*;dcq|quot|Quot|\([^;]*\);/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 \2 |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
s/~F[^;]*;dc[lq]|quot|.*/~REJECT: quotients need Lean's Eq and Eq.refl first/
t top
b end
:Kf6465
s/~F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;decl|same|\1|\([^|;]*\)|\([^|;]*\)|;/~sv|\4|;sm|\2|\3|\5;/
t top
s/~F[^;]*;decl|same|\([^|;]*\)|.*/~REJECT: \1 is not declared/
t top
s/~F[^;]*{[adtR] \([^|}]*\)|[^;]*;decl|[a-z]*|\1|.*/~REJECT: \1 is already declared/
t top
s/~F[^;]*;decl|/~dcl|/
t Dtop
b end
:Kf6475
s/~F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;du|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ui|\2|\6|\3;dw|\4|\7;/
t DKp7569
b end
:Kf6945
s/~F[^;]*{R \([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*{K \1|\([^|}]*\)|\([^}]*\)}[^;]*;iE|\([^;]*\);/~ti|\5;k1|\3|\4|\2;!K|kn|\5;/
t top
s/~F[^;]*{H [^|}]*|\([^}]*\)}[^;]*;iE|\([^;]*\);/~iM|\2|\1;/
t top
s/~F[^;]*;iE|/~wh|/
t DKp7768
b end
:Kf6965
s/~F[^;]*{R \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;ie|\([^;]*\);id|\1\([:|][^;]*\);/~ip|\3|\4;ix|\2;id|\1\5;/
t top
b end
:Kf6970
s/~F[^;]*{a \([^|}]*\)|\([^|}]*\)|[^;]*;ip||\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);ix|\([^|;]*\);id|\1\([:|][^;]*\);/~ui|\2|\6|\5;if|\3|\4|\7;id|\1\8;/
t DKp7569
b end
:Kf6b7a
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;kz|\(\((A \)*\)\2\(:[^ |;]*\)* \([^|;]*\);id|\1\(:[^|;]*\)*|/~ie|\4|\7|\3|\8;id|\1\8|/
t top
s/~F[^;]*;kz|[^;]*;id|[^;]*|\([^|;]*\);/~=\1;/
t Dtopr
b end
:Kf6c4d
s/~F[^;]*{a Nat\.succ||(P Nat Nat |}{C Nat\.succ|Nat}[^;]*;lM|;/~=Nat ;/
t Dtopr
s/~F[^;]*;l[NM]|;.*/~REJECT: a Nat literal, and Nat is not the inductive type with Nat.zero and Nat.succ/
t top
b end
:Kf6c4e
s/~F[^;]*{a Nat\.zero||Nat |}{C Nat\.zero|Nat}[^;]*;lN|;/~en|Nat.succ;lM|;/
t Kp656e
s/~F[^;]*;l[NM]|;.*/~REJECT: a Nat literal, and Nat is not the inductive type with Nat.zero and Nat.succ/
t top
b end
:Kf6c61
s/~F\({o [0-9]*}{y \(\((A \)*\)\((A \)*}\({h [0-9]*}\)\{0,1\}{[adt] \([^|}]*\)|[^;]*;la|\2\6[: ][^;]*\);lp;/~F\1;/
s/~F[^;]*{h \([0-9]*\)}{d \([^|}]*\)|[^;]*;la|\(\((A \)*\2[: ][^;]*\);/~lb|\1|\3;/
t top
s/~F[^;]*{d \([^|}]*\)|[^;]*;la|\(\((A \)*\1[: ][^;]*\);/~lb|000000|\2;/
t top
s/~F[^;]*;la|/~lb||/
t DKp6c62
b end
:Kf6c63
s/~F[^;]*{h \([0-9]*\)}{d \([^|}]*\)|[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\2[: ][^|;]*\);/~ld|\3|\1|\4|\5;/
t top
s/~F[^;]*{d \([^|}]*\)|[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\1[: ][^|;]*\);/~ld|\2|000000|\3|\4;/
t top
s/~F[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ld|\1||\2|\3;/
t DKp6c64
b end
:Kf7479
s/~F[^;]*{[adt] \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;ty|\1\(:[^ |;]*\)* ;/~ui|\2|\4|\3;/
t DKp7569
/~F[^;]*;ty|\([^ |;:]*\)\(:[^ |;]*\)* ;.*{_O [^}]*\$\1 /s/.*/REJECT: a nested argument naming a constructor of its own block is not supported/
t top
/~F[^;]*;ty|\([^ |;:]*\)\.rec[_0-9]*\(:[^ |;]*\)* ;.*{_O [^}]*&\1 /s/.*/REJECT: a nested argument naming a recursor of its own block is not supported/
t top
s/~F[^;]*;ty|\([^ |;]*\) ;.*/~REJECT: unknown constant \1/
t top
b end
:Kf7744
s/~F[^;]*{d \([^|}]*\)|[^;]*;w[hD]|\(\((A \)*\1[: ][^;]*\);nd;/~=\2;/
t top
s/~F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;w[hD]|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ui|\2|\6|\3;dw|\4|\7;/
t DKp7569
s/~F[^;]*;w[hD]|/~=/
t Dtopr
b end
:Kf7768
/~F[^;]*{[HK] [^;]*;wh|/s/~F[^;]*{R \([^|}]*\)|\([^|}]*\)|[^;]*;wh|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ia|\3|\2|+\1\5||\6|\3\1\5 \6;/
t top
# A compact id for a recursor with three arguments before the major
# and no parameters (%3), or four and one (%4 followed by the second
# universe parameter, if any). Only for atomic arguments through the major.
# id|R:LEVELS|TAG|EXTRA SPINE|ARGS|MAJOR REST; saves the second copy
# of the spine and arguments. REST holds the extra arguments.
/{R /{
s/~F[^;]*{a \([^|}]*\)|:r|[^}]*}{R \1|(A (A (A |};wh|\([(A ]*\)(A (A (A (A \(\1:[^ :|;]*\) \(\([^ (|;][^ |;]* \)\{3\}\)\([^ (|;][^ |;]* \)/~wh|\6;id|\3|%3|\2|\4|\6/
t Kp7768
s/~F[^;]*{a \([^|}]*\)|:r:\([^:|}]*\)|[^}]*}{R \1|(A (A (A (A |(A };wh|\([(A ]*\)(A (A (A (A (A \(\1:[^ :|;]*:[^ :|;]*\) \(\([^ (|;][^ |;]* \)\{4\}\)\([^ (|;][^ |;]* \)/~wh|\7;id|\4|%4\2|\3|\5|\7/
t Kp7768
s/~F[^;]*{a \([^|}]*\)|:r|[^}]*}{R \1|(A (A (A (A |(A };wh|\([(A ]*\)(A (A (A (A (A \(\1:[^ :|;]*\) \(\([^ (|;][^ |;]* \)\{4\}\)\([^ (|;][^ |;]* \)/~wh|\6;id|\3|%4|\2|\4|\6/
t Kp7768
}
s/~F[^;]*{R \([^|}]*\)|\([^|}]*\)|[^;]*;wh|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ia|\3|\2|\1\5||\6|\3\1\5 \6;/
t top
s/~F[^;]*{d \([^|}]*\)|[^;]*;w[hD]|\(\((A \)*\1[: ][^;]*\);nd;/~=\2;/
t top
s/~F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;w[hD]|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ui|\2|\6|\3;dw|\4|\7;/
t DKp7569
s/~F[^;]*;w[hD]|/~=/
t Dtopr
b end
:Kf7870
/~F[^;]*{[EHK] [^;]*;xp|/s/~F[^;]*{R [^|}]*|\([^|}]*\)|[^;]*;xp|/~xR|\1(A |/
t top
s/~F[^;]*{S [^|}]*|\([^|}]*\)|[^;]*;xp|\(\((A \)*\1[: ][^|;]*|\((A \)*\1[: ][^|;]*\);/~xa|\2;/
t top
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xp|\(\((A \)*\)\2\([: ][^|;]*\)|\([^|;]*\);/~xt|\3\4|\5\2\7|\8|\1|\3;/
t top
s/~F[^;]*;xp|/~xq|/
t DKp7871
b end
:Kf7871
/~F[^;]*{[EHK] [^;]*;xq|/s/~F[^;]*{R [^|}]*|\([^|}]*\)|[^;]*;xq|\([^|;]*\)|\([^|;]*\);/~xR|\1(A |\3|\2;/
t top
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xq|\([^|;]*\)|\(\((A \)*\)\2\([: ][^|;]*\);/~xt|\3\4|\6\2\8|\5|\1|\3;/
t top
s/~F[^;]*;xq|/~xa|/
t DKp7861
b end
:Kf7933
s/~F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;y3|\1|\([^|;]*\)|\([^;]*\);/~ui|\2|\4|\3;y4|\5;/
t DKp7569
s/~F[^;]*;y3|.*/~REJECT: a structure without its constructor/
t top
b end
:Op
/~N[A-Za-z0-9]*|/{
H
s/^[^~]*~//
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
# (0 shifted is 0, and A/2^K is 0 when K has more digits than A: then K > A
# and 2^K > K.  Neither needs 2^K, which may be beyond writing down.)
s/^N[LR]|0|[0-9]*;/=0;/
t ar
s/^NR|\([0-9]*\)|\([0-9]*\);/NQ|\1|\2|\1|\2;/
t ar
s/^NQ|\([0-9]*\)|\([0-9]*\)|[0-9]\([0-9]*\)|[0-9]\([0-9]*\);/NQ|\1|\2|\3|\4;/
t ar
s/^NQ|[0-9]*|[0-9]*||[0-9][0-9]*;/=0;/
t ar
s/^NL|\([0-9]*\)|\([0-9]*\);/Np|2|\2;N3|\1;/
t ar
s/^=\([0-9]*\);N3|\([0-9]*\);/Nm|\2|\1;/
t ar
s/^NQ|\([0-9]*\)|\([0-9]*\)|[0-9]*|;/Np|2|\2;N4|\1;/
t ar
s/^=\([0-9]*\);N4|\([0-9]*\);/Nd|\2|\1;/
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
b rst
}
b end
:Or
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Of
# Match the checked iota body, never just the name of the recursor.
# These are the substitutions of ip, ui and im on single-token fields.
# Leave REST in place. Prefix the contractum with the extra spine.
# %3 covers e.g. Int, Bool and Nat, %4 covers Option, Decidable and List.
/~F[^;]*;=[^;]*;id|[^|;]*|%[34]/{
/|%3|/{
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiii(A iii i };=(A \2 \([^ (|;][^ |;]* \);id|\1:[^|;]*|%3|\([(A ]*\)|[^ |;]* \([^ |;]* \)[^|;]*|[^ |;]* /~wh|\4(A \5\3/
t DKp7768
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiii(A ii i };=(A \2 \([^ (|;][^ |;]* \);id|\1:[^|;]*|%3|\([(A ]*\)|[^ |;]* [^ |;]* \([^ |;]* \)|[^ |;]* /~wh|\4(A \5\3/
t DKp7768
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiiii };=\2 ;id|\1:[^|;]*|%3|\([(A ]*\)|[^ |;]* \([^ |;]* \)[^|;]*|[^ |;]* /~wh|\3\4/
t DKp7768
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiii };=\2 ;id|\1:[^|;]*|%3|\([(A ]*\)|[^ |;]* [^ |;]* \([^ |;]* \)|[^ |;]* /~wh|\3\4/
t DKp7768
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiii(A (A ii i (A (A (A (A \1:'r' iiii iii ii i };=(A \2 \([^ (|;][^ |;]* \);id|\(\1:[^|;]*\)|%3|\([(A ]*\)|\([^ |;]* [^ |;]* \([^ |;]* \)\)|[^ |;]* /~wh|\5(A (A \7\3(A (A (A (A \4 \6\3/
t DKp7768
}
/|%4/{
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiiiii };=(A \2:[^ |;]* [^ (|;][^ |;]* ;id|\1:[^|;]*|%4[^|;]*|\([(A ]*\)|[^ |;]* [^ |;]* \([^ |;]* \)[^|;]*|[^ |;]* /~wh|\3\4/
t apj
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiiii(A ii i };=(A (A \2:[^ |;]* [^ (|;][^ |;]* \([^ (|;][^ |;]* \);id|\1:[^|;]*|%4[^|;]*|\([(A ]*\)|[^ |;]* [^ |;]* [^ |;]* \([^ |;]* \)|[^ |;]* /~wh|\4(A \5\3/
t DKp7768
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiiii(A iii i };=(A (A \2 [^ (|;][^ |;]* \([^ (|;][^ |;]* \);id|\1:[^|;]*|%4|\([(A ]*\)|[^ |;]* [^ |;]* \([^ |;]* \)[^ |;]* |[^ |;]* /~wh|\4(A \5\3/
t DKp7768
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiiii(A ii i };=(A (A \2 [^ (|;][^ |;]* \([^ (|;][^ |;]* \);id|\1:[^|;]*|%4|\([(A ]*\)|[^ |;]* [^ |;]* [^ |;]* \([^ |;]* \)|[^ |;]* /~wh|\4(A \5\3/
t DKp7768
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|iiiiii(A (A (A iii ii i (A (A (A (A (A \1:'r':'\([^'|; }]*\)' iiiiii iiiii iiii iii i };=(A (A (A \2:[^ |;]* [^ (|;][^ |;]* \([^ (|;][^ |;]* \)\([^ (|;][^ |;]* \);id|\(\1:[^|;]*\)|%4\3|\([(A ]*\)|\([^ |;]* [^ |;]* [^ |;]* \([^ |;]* \)\)|[^ |;]* /~wh|\7(A (A (A \9\4\5(A (A (A (A (A \6 \8\5/
t apj
}
# Stuck major or any other body: restore the ordinary id frame. The
# general rules below must see the original application if iota fails.
s/\(~F[^;]*;=[^;]*;id|\([^|;]*\)|\)%3|\([^|;]*\)|\([^|;]*\)|\([^ |;]* \)\([^|;]*\);/\1\3|\4|\6|\3(A (A (A (A \2 \4\5\6;/
s/\(~F[^;]*;=[^;]*;id|\([^|;]*\)|\)%4[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^ |;]* \)\([^|;]*\);/\1\3|\4|\6|\3(A (A (A (A (A \2 \4\5\6;/
t iorig
:iorig
}
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;=\(\((A \)*\)\2\(:[^ |;]*\)* \([^|;]*\);id|\1\(:[^|;]*\)*|/~ie|\4|\7|\3|\8;id|\1\8|/
t top
s/~F[^;]*{E \([^|}]*\)|\([^}]*\)}[^;]*;=\([^;]*\);id|\1\([:|]\)/~ti|\3;kp|\2|\3;id|\1\4/
t top
s/~F[^;]*;=[^;]*;id|[^;]*|\([^|;]*\);/~=\1;/
t Dtopr
s/~F[^;]*{B [^|}]*|[tf][tf][tf]f[tf]}[^;]*;=\([^|;]*\);w2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~=\2(J \3 \4 \1\5;/
t top
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\((A \)*\2\(:[^ |;]*\)* \([^|;]*\);w2|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/~w3|\3\8|\6|\7|\9;/
t top
/~F[^;]*{j \([^|}]*\)|[^;]*{j \1|/!s/~F[^;]*{j \([^|}]*\)|\([^|}]*\)}[^;]*{i \1|\([^|}]*\)|[^;]*;=\((A \)*\2\(:[^ |;]*\)* \([^|;]*\);w2|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/~w3|\3\8|\6|\7|\9;/
t top
/~F[^;]*{j \([^|}]*\)|[^;]*{j \1|/!s/~F[^;]*{i \([^|}]*\)|\([^|}]*\)|[^;]*{j \1|\([^|}]*\)}[^;]*;=\((A \)*\3\(:[^ |;]*\)* \([^|;]*\);w2|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/~w3|\2\8|\6|\7|\9;/
t top
s/~F[^;]*;=\([^|;]*\);w2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~=\2(J \3 \4 \1\5;/
t Dtopr
s/~F[^;]*{S \([^|}]*\)|[^|}]*|[^|}]*|}[^;]*;=\(\((A \)*\1[: ][^|;]*\);xc|\([^|;]*\)|\([^|;]*\);/~ti|\5;xw|\2;/
t top
s/~F[^;]*{S [^;]*;=\([^;]*\);xc|[^|;]*|\([^|;]*\);/~=\1;uA|?;uZ|\1|\2;/
t topr
s/~F[^;]*;=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
t Dtop
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;=\(\3\1\([: ][^|;]*\)\);uA|\([^;]*\);/~ti|\3\2\6;uC|\4|\7;uY|\5;/
t top
s/~F[^;]*;=[^;]*;uA|[^;]*;/~X|not a unit-like structure;/
t Dtop
s/~F[^;]*;S[A-G][|;]/~X|a String literal the long way;/
t top
s/~F[^;]*{B [^|}]*|[tf][tf][tf]f[tf]}[^;]*;=[^;]*;y2|.*/~REJECT: projections disabled for this type/
t top
s/~\(F[^;]*{B [^|}]*|[tf][tf][tf]t[tf]}[^;]*;=[^;]*;y2|[^;]*|\)P;/~\1N;/
t top
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\(\((A \)*\)\1\(:[^ |;]*\)* \([^|;]*\);y2|\1|\([^;]*\);/~y3|\2|\6|\3|\7|\1|\8;/
t top
/~F[^;]*{j \([^|}]*\)|[^;]*{j \1|/!s/~F[^;]*{j \([^|}]*\)|\([^|}]*\)}[^;]*{i \1|\([^|}]*\)|[^;]*;=\(\((A \)*\)\1\(:[^ |;]*\)* \([^|;]*\);y2|\1|\([^;]*\);/~y3|\2|\6|\3|\7|\1|\8;/
t top
/~F[^;]*{j \([^|}]*\)|[^;]*{j \1|/!s/~F[^;]*{i \([^|}]*\)|\([^|}]*\)|[^;]*{j \1|\([^|}]*\)}[^;]*;=\(\((A \)*\)\1\(:[^ |;]*\)* \([^|;]*\);y2|\1|\([^;]*\);/~y3|\3|\6|\2|\7|\1|\8;/
t top
/~F[^;]*;=[^;]*;y2|\([^|;]*\)|.*{_O [^}]*&\1 /s/.*/REJECT: a nested argument projecting out of a type of its own block is not supported/
t top
s/~F[^;]*;=[^;]*;y2|.*/~REJECT: projection out of a term whose type is not a structure/
t top
b end
:DKp5331
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp5331
:DKp6557
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6557
:DKp656e
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp656e
:DKp6571
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6571
:DKp6577
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6577
:DKp6578
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6578
:DKp6678
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6678
:DKp694d
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp694d
:DKp6961
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6961
:DKp696a
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp696a
:DKp696d
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp696d
:DKp6970
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6970
:DKp6b33
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6b33
:DKp6b37
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6b37
:DKp6b79
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6b79
:DKp6c43
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6c43
:DKp6c62
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6c62
:DKp6c64
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6c64
:DKp6c65
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6c65
:DKp6c77
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6c77
:DKp6d6b
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6d6b
:DKp6f43
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp6f43
:DKp7363
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7363
:DKp7469
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7469
:DKp7477
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7477
:DKp7479
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7479
:DKp7569
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7569
:DKp7733
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7733
:DKp7744
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7744
:DKp7768
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7768
:DKp7861
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7861
:DKp7870
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7870
:DKp7871
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7871
:DKp7876
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7876
:DKp7938
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b Kp7938
:Dtop
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b topx
:Dtopr
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
b topr
:UKp5331
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp5331
:UKp6170
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6170
:UKp6475
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6475
:UKp6551
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6551
:UKp6571
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6571
:UKp6678
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6678
:UKp6c43
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6c43
:UKp6c54
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6c54
:UKp6c65
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6c65
:UKp6c73
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6c73
:UKp6c77
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6c77
:UKp6f63
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp6f63
:UKp7063
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp7063
:UKp7379
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp7379
:UKp7469
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp7469
:UKp7479
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp7479
:UKp7768
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b Kp7768
:Utop
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b topx
:Utopr
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
b topr
# After the compact nil/cons iota, try to project the minor premise
# directly, before wh opens the product. nl1 returns here after naming
# one field. With no matching premise, resume the ordinary wh step.
:apj
/;w2|/{
#@PROJ@
}
b DKp7768
:cinc
:ci
s/9i\(0*\)~/i0\1~/
t ci
s/@\(9*\)8i\(0*\)~/@\19\2000~/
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
/^[^~]*@[0-9]*00~/{
/^[^~]*@99*0000*~/b ggc
/^{U [^}]*}{g /!{
/^[^~]*@[0-9]*000~/b ggc
}
/^{U [^}]*}{g \([0-9]*\)}[^~]*@\1~/b ggc
}
b top
# the gc of named values.  It runs when the counter of names reaches the
# number in {g N} behind the universe parameters (a whole number of hundreds:
# the test is made only at counters that end in 00), at the thousandth name
# while there is no such number yet, and when the counter has grown longer
# (nines, then zeros).  It keeps the values reached from the stack, the
# line and the names without their values.  The memo of types is not a
# root: its entries that mention a value are dropped by every gc
# (they are answers that can be found again), the others stay.  Every
# mention the gc reads leaves an "a" behind the mark, and
# the next gc falls at the counter plus the mentions read plus a hundred,
# cut to hundreds: a name pays for at most one search.  (A sum too long for
# the counter is written {g x}: the next gc is the one of the longer
# counter.)  The hold space is whole until the last step; a line the gc
# cannot read is left as it was.
:ggn
s/$//
:ggc
s/^\({U [^}]*}\){g [0-9x]*}/\1/
# (the failed pairs with named values go: they are answers that can be
# found again, and as roots they would keep their values)
s/{n [^}]*-[^}]*}//g
H
g
s/{v [^}]*}//g
s/{T [^}]*-[^}]*}//g
s/\n/ /
s/\n/ /
s/[^-]*\(-[0-9]*\)/\1/g
s/$/ /
G
s/\n[^]*//
s/\n{U [^]*$//
s/{T [^}]*-[^}]*}//g
:gm
s/^[^-]*//
t gm1
:gm1
/^/b gsw
s/^-\([0-9][0-9]*\)\([^0-9][^]*\)\(.*\){v -\1|\([^}]*\)}/\4 \2a\3{K -\1|\4}/
t gm
s/^-\([^]*\)/\1a/
b gm
:gsw
s/{v [^}]*}//g
s/{K -/{v -/g
G
t gs0
:gs0
s/^\(a*\)\([^]*\)\n\([^]*\)\n[^]*\n\({U [^}]*}[^~]*@\)\([0-9]*\)\(~.*\)$/\5:\1\n\3\n\2\n\4\5\6/
t gs1
g
s/.*\n//
b gs2
:gs1
h
s/\n.*//
s/$/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/
s/:/||/
:ga
/^[0-9][0-9]*|/!b gz
/^[0-9]*1|/{
s/^\([0-9]*\)1|\([0-9]*\)|/\1|\2|a/
b gb
}
/^[0-9]*2|/{
s/^\([0-9]*\)2|\([0-9]*\)|/\1|\2|aa/
b gb
}
/^[0-9]*3|/{
s/^\([0-9]*\)3|\([0-9]*\)|/\1|\2|aaa/
b gb
}
/^[0-9]*4|/{
s/^\([0-9]*\)4|\([0-9]*\)|/\1|\2|aaaa/
b gb
}
/^[0-9]*5|/{
s/^\([0-9]*\)5|\([0-9]*\)|/\1|\2|aaaaa/
b gb
}
/^[0-9]*6|/{
s/^\([0-9]*\)6|\([0-9]*\)|/\1|\2|aaaaaa/
b gb
}
/^[0-9]*7|/{
s/^\([0-9]*\)7|\([0-9]*\)|/\1|\2|aaaaaaa/
b gb
}
/^[0-9]*8|/{
s/^\([0-9]*\)8|\([0-9]*\)|/\1|\2|aaaaaaaa/
b gb
}
/^[0-9]*9|/{
s/^\([0-9]*\)9|\([0-9]*\)|/\1|\2|aaaaaaaaa/
b gb
}
s/^\([0-9]*\)0|/\1|/
:gb
s/aaaaaaaaaa/b/g
t gr
:gr
s/|\([0-9]*\)|\(b*\)aaaaaaaaa$/|9\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)aaaaaaaa$/|8\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)aaaaaaa$/|7\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)aaaaaa$/|6\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)aaaaa$/|5\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)aaaa$/|4\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)aaa$/|3\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)aa$/|2\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)a$/|1\1|\2/
t gd
s/|\([0-9]*\)|\(b*\)$/|0\1|\2/
:gd
y/b/a/
b ga
:gz
/^|[0-9]*|a/s/.*/x/
s/^|\([0-9]*\)|.*/\1/
s/[0-9][0-9]$/00/
G
t gs3
:gs3
s/^\([0-9x]*\)\n[0-9]*:a*\n\([^]*\n[^]*\n{U [^}]*}\)\(.*\)$/\2{g \1}\3/
t gs4
g
s/^[0-9]*:a*\n//
:gs4
h
s/^[^]*\n[^]*\n\({U \)/\1/
:gs2
x
s/\n{U .*//
x
/$/!b top
s/$//
b nl
:tMv
s/\n[^]*/\n/
s/}[^]*/}/g
t tMa
:tMa
s/^\(.*\)\n.*{T \1|\([^}]*\)}.*/\2/
t tMh
g
s/.*\n//
x
s/\n{U .*//
x
:tMn
s/@\([0-9]*\)~ty|\([^;]*\);/@\1~ty|\2;tM|\1|\2;/
s/~ty|[[$]:/&/
b xi
:tMh
x
s/\(\n[^~]*~\)ty|[^;]*;/\1/
G
s/\(.*\)\n\(.*\)$/=\2;\1/
h
s/.*\n//
x
s/\n{U .*//
x
b top
:bindg
s/~/~/
:bind
H
x
s/[^]*$/}/
s/\n[^~]*@\([0-9]*\)i~\(\{0,1\}\)/\2{x @\1|/
x
s/~\{0,1\}[^]*/~/
b cinc
:nam
s/~F[^;]*{d \([^|}]*\)|[^;]*;/~en|\1;/
:nl
t nl0
:nl0
s/\(~en|[^;]*;[dw][uhD]|[(A ]*[^ (|;]*\( [^ (|;[][^ |;]*\)* \)\(\[[^ ]* \)/\1\3/
t nl1
/~wh|/b apj
b Kp656e
:nl1
H
x
s/.*$/}/
s/\n[^~]*@\([0-9]*\)~[^]*/{v -\1|/
x
s/@\([0-9]*\)\(~[^]*\)[^]*/@\1i\2-\1 /
# the common step of the counter: a last digit of 0 to 8 that does not make
# the number longer; the address that chooses it reads only the head of
# the line, before the first ~ (the routine below would search the whole
# line once for each digit it is not)
/^[^~]*[0-7]i~/{
/^[^~]*[0-3]i~/{
/^[^~]*[01]i~/{
/^[^~]*0i~/{
s/0i~/1~/
t ncz
}
s/1i~/2~/
t ncz
}
/^[^~]*2i~/{
s/2i~/3~/
t ncz
}
s/3i~/4~/
t ncz
}
/^[^~]*[45]i~/{
/^[^~]*4i~/{
s/4i~/5~/
t ncz
}
s/5i~/6~/
t ncz
}
/^[^~]*6i~/{
s/6i~/7~/
t ncz
}
s/7i~/8~/
t ncz
}
/^[^~]*@9*8i~/!{
/^[^~]*8i~/{
s/8i~/9~/
t ncz
}
}
:nci
s/9i\(0*\)~/i0\1~/
t nci
s/@\(9*\)8i\(0*\)~/@\19\2000~/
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
t ncz
:ncz
/^REJECT/b end
/^[^~]*@[0-9]*00~/{
/^[^~]*@99*0000*~/b ggn
/^{U [^}]*}{g /!{
/^[^~]*@[0-9]*000~/b ggn
}
/^{U [^}]*}{g \([0-9]*\)}[^~]*@\1~/b ggn
}
b nl
:gcut
x
s/[^]*$//
x
b top
:split
/^REJECT/b fin
/~REJECT/b fin
/~ACCEPT /b fin
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/{
s/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/&/
H
s/^[^]*//
G
s/\n//
h
x
s/\n{U .*//
x
D
}
G
s/\n//
t sp1
:sp1
s/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/&/
t sp2
s/\(\n\)/\1/
:sp2
h
s/.*//
x
s/^[^]*//
x
b top
# instantiate a term without binders where it stands (the scanner's rules
# for it, on the frame in the line: nothing is set aside and nothing comes
# back): every # is the variable; then every other index drops by one, each
# marked \031 while the others are found
:inpl
s/\(~sc|in|n||\([^ |;]*\) |[^;]*[ =|]\)#\([ =]\)/\1\2\3/
t inpl
s/~sc|in|n||[^|;]*||/~=/
t inpm
:inpm
s/\(~=[^;#]*\)#i/\1/
t inpm
y//#/
b rstx
# (a list is entered with the flag of 't' down: a rule's 't' goes to the
# list of the frame the rule leaves, and must not jump for an earlier rule)
:rwx
t Kr7778
b Kr7778
:rst
/^REJECT/b end
G
s/\n.*\n//
s/^\([^]*\)\([^~]*~\)[^;]*;/\2\1/
x
s/\n{U .*//
x
:rstx
/~=[^;]*;wx|/b rwx
/~=/!b top
t topr
b topr
# Projections can also force a closed constant without a node.
:zproj
/{g /{
/~wh|[A-Za-z_][A-Za-z0-9_.]* ;w2|/b zentry
}
b Kp7768
# The key includes the whole token. G appends this declaration's
# hold space. On a miss use a separate return frame and the usual
# stack limit. On a hit resume the original consumer unchanged.
:zentry
s/$//
t ztest
:ztest
G
s/~wh|\([^;]*\)\(;[^]*\)\n.*{z \1|\([^}]*\)}.*/~=\3\2/
t zfound
:zmiss
s/.*//
s/~wh|\([^;]*\);/~wh|\1;tM|z\1;/
t UKp7768
b end
:zfound
/~=[^;]*;id|/b Kr6964
/~=[^;]*;w2|/b Kr7732
b topr
:xi
#@NODES@
/[0-9]/{
s/.*/REJECT: unknown node/
b end
}
# (a page found jumps here)
:yd
/[0-4]/{
/0/{
s/[^]*\n0=//
s/[^]*0//
b ye
}
/1/{
s/[^]*\n1=//
s/[^]*1//
b ye
}
/2/{
s/[^]*\n2=//
s/[^]*2//
b ye
}
/3/{
s/[^]*\n3=//
s/[^]*3//
b ye
}
/4/{
s/[^]*\n4=//
s/[^]*4//
b ye
}
}
/[5-9]/{
/5/{
s/[^]*\n5=//
s/[^]*5//
b ye
}
/6/{
s/[^]*\n6=//
s/[^]*6//
b ye
}
/7/{
s/[^]*\n7=//
s/[^]*7//
b ye
}
/8/{
s/[^]*\n8=//
s/[^]*8//
b ye
}
/9/{
s/[^]*\n9=//
s/[^]*9//
b ye
}
}
s/.*/REJECT: unknown node/
b end
:ye
/p[lK]|/b yp
/=B[0-9][0-9]/{
/=B0/{
/=B01/s/[[$]:=B01\(\\[^= ]*\)\{0,1\}=\([^= ]*\)[^ ]*/\2/
/=B02/s/[[$]:=B02\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{1\}=\([^= ]*\)[^ ]*/\3/
/=B03/s/[[$]:=B03\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{2\}=\([^= ]*\)[^ ]*/\3/
/=B04/s/[[$]:=B04\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{3\}=\([^= ]*\)[^ ]*/\3/
/=B05/s/[[$]:=B05\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{4\}=\([^= ]*\)[^ ]*/\3/
/=B06/s/[[$]:=B06\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{5\}=\([^= ]*\)[^ ]*/\3/
/=B07/s/[[$]:=B07\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{6\}=\([^= ]*\)[^ ]*/\3/
/=B08/s/[[$]:=B08\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{7\}=\([^= ]*\)[^ ]*/\3/
/=B09/s/[[$]:=B09\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{8\}=\([^= ]*\)[^ ]*/\3/
}
/=B1/{
/=B10/s/[[$]:=B10\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{9\}=\([^= ]*\)[^ ]*/\3/
/=B11/s/[[$]:=B11\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{10\}=\([^= ]*\)[^ ]*/\3/
/=B12/s/[[$]:=B12\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{11\}=\([^= ]*\)[^ ]*/\3/
/=B13/s/[[$]:=B13\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{12\}=\([^= ]*\)[^ ]*/\3/
/=B14/s/[[$]:=B14\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{13\}=\([^= ]*\)[^ ]*/\3/
/=B15/s/[[$]:=B15\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{14\}=\([^= ]*\)[^ ]*/\3/
/=B16/s/[[$]:=B16\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{15\}=\([^= ]*\)[^ ]*/\3/
/=B17/s/[[$]:=B17\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{16\}=\([^= ]*\)[^ ]*/\3/
/=B18/s/[[$]:=B18\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{17\}=\([^= ]*\)[^ ]*/\3/
/=B19/s/[[$]:=B19\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{18\}=\([^= ]*\)[^ ]*/\3/
}
/=B2/{
/=B20/s/[[$]:=B20\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{19\}=\([^= ]*\)[^ ]*/\3/
/=B21/s/[[$]:=B21\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{20\}=\([^= ]*\)[^ ]*/\3/
/=B22/s/[[$]:=B22\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{21\}=\([^= ]*\)[^ ]*/\3/
/=B23/s/[[$]:=B23\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{22\}=\([^= ]*\)[^ ]*/\3/
/=B24/s/[[$]:=B24\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{23\}=\([^= ]*\)[^ ]*/\3/
/=B25/s/[[$]:=B25\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{24\}=\([^= ]*\)[^ ]*/\3/
/=B26/s/[[$]:=B26\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{25\}=\([^= ]*\)[^ ]*/\3/
/=B27/s/[[$]:=B27\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{26\}=\([^= ]*\)[^ ]*/\3/
/=B28/s/[[$]:=B28\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{27\}=\([^= ]*\)[^ ]*/\3/
/=B29/s/[[$]:=B29\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{28\}=\([^= ]*\)[^ ]*/\3/
}
/=B3/{
/=B30/s/[[$]:=B30\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{29\}=\([^= ]*\)[^ ]*/\3/
/=B31/s/[[$]:=B31\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{30\}=\([^= ]*\)[^ ]*/\3/
/=B32/s/[[$]:=B32\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{31\}=\([^= ]*\)[^ ]*/\3/
/=B33/s/[[$]:=B33\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{32\}=\([^= ]*\)[^ ]*/\3/
/=B34/s/[[$]:=B34\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{33\}=\([^= ]*\)[^ ]*/\3/
/=B35/s/[[$]:=B35\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{34\}=\([^= ]*\)[^ ]*/\3/
/=B36/s/[[$]:=B36\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{35\}=\([^= ]*\)[^ ]*/\3/
/=B37/s/[[$]:=B37\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{36\}=\([^= ]*\)[^ ]*/\3/
/=B38/s/[[$]:=B38\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{37\}=\([^= ]*\)[^ ]*/\3/
/=B39/s/[[$]:=B39\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{38\}=\([^= ]*\)[^ ]*/\3/
}
/=B4/{
/=B40/s/[[$]:=B40\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{39\}=\([^= ]*\)[^ ]*/\3/
/=B41/s/[[$]:=B41\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{40\}=\([^= ]*\)[^ ]*/\3/
/=B42/s/[[$]:=B42\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{41\}=\([^= ]*\)[^ ]*/\3/
/=B43/s/[[$]:=B43\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{42\}=\([^= ]*\)[^ ]*/\3/
/=B44/s/[[$]:=B44\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{43\}=\([^= ]*\)[^ ]*/\3/
/=B45/s/[[$]:=B45\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{44\}=\([^= ]*\)[^ ]*/\3/
/=B46/s/[[$]:=B46\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{45\}=\([^= ]*\)[^ ]*/\3/
/=B47/s/[[$]:=B47\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{46\}=\([^= ]*\)[^ ]*/\3/
/=B48/s/[[$]:=B48\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{47\}=\([^= ]*\)[^ ]*/\3/
/=B49/s/[[$]:=B49\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{48\}=\([^= ]*\)[^ ]*/\3/
}
/=B5/{
/=B50/s/[[$]:=B50\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{49\}=\([^= ]*\)[^ ]*/\3/
/=B51/s/[[$]:=B51\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{50\}=\([^= ]*\)[^ ]*/\3/
/=B52/s/[[$]:=B52\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{51\}=\([^= ]*\)[^ ]*/\3/
/=B53/s/[[$]:=B53\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{52\}=\([^= ]*\)[^ ]*/\3/
/=B54/s/[[$]:=B54\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{53\}=\([^= ]*\)[^ ]*/\3/
/=B55/s/[[$]:=B55\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{54\}=\([^= ]*\)[^ ]*/\3/
/=B56/s/[[$]:=B56\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{55\}=\([^= ]*\)[^ ]*/\3/
/=B57/s/[[$]:=B57\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{56\}=\([^= ]*\)[^ ]*/\3/
/=B58/s/[[$]:=B58\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{57\}=\([^= ]*\)[^ ]*/\3/
/=B59/s/[[$]:=B59\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{58\}=\([^= ]*\)[^ ]*/\3/
}
/=B6/{
/=B60/s/[[$]:=B60\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{59\}=\([^= ]*\)[^ ]*/\3/
/=B61/s/[[$]:=B61\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{60\}=\([^= ]*\)[^ ]*/\3/
/=B62/s/[[$]:=B62\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{61\}=\([^= ]*\)[^ ]*/\3/
/=B63/s/[[$]:=B63\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{62\}=\([^= ]*\)[^ ]*/\3/
/=B64/s/[[$]:=B64\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{63\}=\([^= ]*\)[^ ]*/\3/
/=B65/s/[[$]:=B65\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{64\}=\([^= ]*\)[^ ]*/\3/
/=B66/s/[[$]:=B66\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{65\}=\([^= ]*\)[^ ]*/\3/
/=B67/s/[[$]:=B67\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{66\}=\([^= ]*\)[^ ]*/\3/
/=B68/s/[[$]:=B68\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{67\}=\([^= ]*\)[^ ]*/\3/
/=B69/s/[[$]:=B69\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{68\}=\([^= ]*\)[^ ]*/\3/
}
/=B7/{
/=B70/s/[[$]:=B70\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{69\}=\([^= ]*\)[^ ]*/\3/
/=B71/s/[[$]:=B71\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{70\}=\([^= ]*\)[^ ]*/\3/
/=B72/s/[[$]:=B72\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{71\}=\([^= ]*\)[^ ]*/\3/
/=B73/s/[[$]:=B73\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{72\}=\([^= ]*\)[^ ]*/\3/
/=B74/s/[[$]:=B74\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{73\}=\([^= ]*\)[^ ]*/\3/
/=B75/s/[[$]:=B75\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{74\}=\([^= ]*\)[^ ]*/\3/
/=B76/s/[[$]:=B76\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{75\}=\([^= ]*\)[^ ]*/\3/
/=B77/s/[[$]:=B77\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{76\}=\([^= ]*\)[^ ]*/\3/
/=B78/s/[[$]:=B78\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{77\}=\([^= ]*\)[^ ]*/\3/
/=B79/s/[[$]:=B79\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{78\}=\([^= ]*\)[^ ]*/\3/
}
/=B8/{
/=B80/s/[[$]:=B80\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{79\}=\([^= ]*\)[^ ]*/\3/
/=B81/s/[[$]:=B81\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{80\}=\([^= ]*\)[^ ]*/\3/
/=B82/s/[[$]:=B82\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{81\}=\([^= ]*\)[^ ]*/\3/
/=B83/s/[[$]:=B83\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{82\}=\([^= ]*\)[^ ]*/\3/
/=B84/s/[[$]:=B84\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{83\}=\([^= ]*\)[^ ]*/\3/
/=B85/s/[[$]:=B85\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{84\}=\([^= ]*\)[^ ]*/\3/
/=B86/s/[[$]:=B86\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{85\}=\([^= ]*\)[^ ]*/\3/
/=B87/s/[[$]:=B87\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{86\}=\([^= ]*\)[^ ]*/\3/
/=B88/s/[[$]:=B88\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{87\}=\([^= ]*\)[^ ]*/\3/
/=B89/s/[[$]:=B89\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{88\}=\([^= ]*\)[^ ]*/\3/
}
/=B9/{
/=B90/s/[[$]:=B90\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{89\}=\([^= ]*\)[^ ]*/\3/
/=B91/s/[[$]:=B91\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{90\}=\([^= ]*\)[^ ]*/\3/
/=B92/s/[[$]:=B92\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{91\}=\([^= ]*\)[^ ]*/\3/
/=B93/s/[[$]:=B93\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{92\}=\([^= ]*\)[^ ]*/\3/
/=B94/s/[[$]:=B94\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{93\}=\([^= ]*\)[^ ]*/\3/
/=B95/s/[[$]:=B95\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{94\}=\([^= ]*\)[^ ]*/\3/
/=B96/s/[[$]:=B96\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{95\}=\([^= ]*\)[^ ]*/\3/
/=B97/s/[[$]:=B97\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{96\}=\([^= ]*\)[^ ]*/\3/
/=B98/s/[[$]:=B98\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{97\}=\([^= ]*\)[^ ]*/\3/
/=B99/s/[[$]:=B99\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{98\}=\([^= ]*\)[^ ]*/\3/
}
//{
s/.*/REJECT: a bound variable without a binder/
b end
}
b yk
}
/[0-9]/{
/0/{
/00/s/00\([^]*\)\(\\[^= ]*\)\{0,1\}/\2\1\2/
/01/s/01\([^]*\)\(\\[^= ]*\)\{0,1\}/\2=#\1\2/
/02/s/02\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{1\}\)/\2=#\3\1\2\3/
/03/s/03\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{2\}\)/\2=#\3\1\2\3/
/04/s/04\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{3\}\)/\2=#\3\1\2\3/
/05/s/05\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{4\}\)/\2=#\3\1\2\3/
/06/s/06\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{5\}\)/\2=#\3\1\2\3/
/07/s/07\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{6\}\)/\2=#\3\1\2\3/
/08/s/08\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{7\}\)/\2=#\3\1\2\3/
/09/s/09\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{8\}\)/\2=#\3\1\2\3/
}
/1/{
/10/s/10\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{9\}\)/\2=#\3\1\2\3/
/11/s/11\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{10\}\)/\2=#\3\1\2\3/
/12/s/12\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{11\}\)/\2=#\3\1\2\3/
/13/s/13\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{12\}\)/\2=#\3\1\2\3/
/14/s/14\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{13\}\)/\2=#\3\1\2\3/
/15/s/15\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{14\}\)/\2=#\3\1\2\3/
/16/s/16\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{15\}\)/\2=#\3\1\2\3/
/17/s/17\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{16\}\)/\2=#\3\1\2\3/
/18/s/18\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{17\}\)/\2=#\3\1\2\3/
/19/s/19\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{18\}\)/\2=#\3\1\2\3/
}
/2/{
/20/s/20\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{19\}\)/\2=#\3\1\2\3/
/21/s/21\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{20\}\)/\2=#\3\1\2\3/
/22/s/22\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{21\}\)/\2=#\3\1\2\3/
/23/s/23\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{22\}\)/\2=#\3\1\2\3/
/24/s/24\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{23\}\)/\2=#\3\1\2\3/
/25/s/25\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{24\}\)/\2=#\3\1\2\3/
/26/s/26\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{25\}\)/\2=#\3\1\2\3/
/27/s/27\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{26\}\)/\2=#\3\1\2\3/
/28/s/28\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{27\}\)/\2=#\3\1\2\3/
/29/s/29\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{28\}\)/\2=#\3\1\2\3/
}
/3/{
/30/s/30\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{29\}\)/\2=#\3\1\2\3/
/31/s/31\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{30\}\)/\2=#\3\1\2\3/
/32/s/32\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{31\}\)/\2=#\3\1\2\3/
/33/s/33\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{32\}\)/\2=#\3\1\2\3/
/34/s/34\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{33\}\)/\2=#\3\1\2\3/
/35/s/35\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{34\}\)/\2=#\3\1\2\3/
/36/s/36\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{35\}\)/\2=#\3\1\2\3/
/37/s/37\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{36\}\)/\2=#\3\1\2\3/
/38/s/38\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{37\}\)/\2=#\3\1\2\3/
/39/s/39\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{38\}\)/\2=#\3\1\2\3/
}
/4/{
/40/s/40\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{39\}\)/\2=#\3\1\2\3/
/41/s/41\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{40\}\)/\2=#\3\1\2\3/
/42/s/42\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{41\}\)/\2=#\3\1\2\3/
/43/s/43\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{42\}\)/\2=#\3\1\2\3/
/44/s/44\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{43\}\)/\2=#\3\1\2\3/
/45/s/45\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{44\}\)/\2=#\3\1\2\3/
/46/s/46\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{45\}\)/\2=#\3\1\2\3/
/47/s/47\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{46\}\)/\2=#\3\1\2\3/
/48/s/48\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{47\}\)/\2=#\3\1\2\3/
/49/s/49\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{48\}\)/\2=#\3\1\2\3/
}
/5/{
/50/s/50\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{49\}\)/\2=#\3\1\2\3/
/51/s/51\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{50\}\)/\2=#\3\1\2\3/
/52/s/52\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{51\}\)/\2=#\3\1\2\3/
/53/s/53\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{52\}\)/\2=#\3\1\2\3/
/54/s/54\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{53\}\)/\2=#\3\1\2\3/
/55/s/55\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{54\}\)/\2=#\3\1\2\3/
/56/s/56\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{55\}\)/\2=#\3\1\2\3/
/57/s/57\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{56\}\)/\2=#\3\1\2\3/
/58/s/58\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{57\}\)/\2=#\3\1\2\3/
/59/s/59\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{58\}\)/\2=#\3\1\2\3/
}
/6/{
/60/s/60\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{59\}\)/\2=#\3\1\2\3/
/61/s/61\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{60\}\)/\2=#\3\1\2\3/
/62/s/62\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{61\}\)/\2=#\3\1\2\3/
/63/s/63\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{62\}\)/\2=#\3\1\2\3/
/64/s/64\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{63\}\)/\2=#\3\1\2\3/
/65/s/65\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{64\}\)/\2=#\3\1\2\3/
/66/s/66\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{65\}\)/\2=#\3\1\2\3/
/67/s/67\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{66\}\)/\2=#\3\1\2\3/
/68/s/68\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{67\}\)/\2=#\3\1\2\3/
/69/s/69\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{68\}\)/\2=#\3\1\2\3/
}
/7/{
/70/s/70\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{69\}\)/\2=#\3\1\2\3/
/71/s/71\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{70\}\)/\2=#\3\1\2\3/
/72/s/72\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{71\}\)/\2=#\3\1\2\3/
/73/s/73\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{72\}\)/\2=#\3\1\2\3/
/74/s/74\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{73\}\)/\2=#\3\1\2\3/
/75/s/75\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{74\}\)/\2=#\3\1\2\3/
/76/s/76\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{75\}\)/\2=#\3\1\2\3/
/77/s/77\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{76\}\)/\2=#\3\1\2\3/
/78/s/78\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{77\}\)/\2=#\3\1\2\3/
/79/s/79\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{78\}\)/\2=#\3\1\2\3/
}
/8/{
/80/s/80\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{79\}\)/\2=#\3\1\2\3/
/81/s/81\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{80\}\)/\2=#\3\1\2\3/
/82/s/82\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{81\}\)/\2=#\3\1\2\3/
/83/s/83\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{82\}\)/\2=#\3\1\2\3/
/84/s/84\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{83\}\)/\2=#\3\1\2\3/
/85/s/85\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{84\}\)/\2=#\3\1\2\3/
/86/s/86\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{85\}\)/\2=#\3\1\2\3/
/87/s/87\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{86\}\)/\2=#\3\1\2\3/
/88/s/88\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{87\}\)/\2=#\3\1\2\3/
/89/s/89\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{88\}\)/\2=#\3\1\2\3/
}
/9/{
/90/s/90\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{89\}\)/\2=#\3\1\2\3/
/91/s/91\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{90\}\)/\2=#\3\1\2\3/
/92/s/92\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{91\}\)/\2=#\3\1\2\3/
/93/s/93\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{92\}\)/\2=#\3\1\2\3/
/94/s/94\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{93\}\)/\2=#\3\1\2\3/
/95/s/95\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{94\}\)/\2=#\3\1\2\3/
/96/s/96\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{95\}\)/\2=#\3\1\2\3/
/97/s/97\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{96\}\)/\2=#\3\1\2\3/
/98/s/98\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{97\}\)/\2=#\3\1\2\3/
/99/s/99\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{98\}\)/\2=#\3\1\2\3/
}
}
/[0-9]/{
:yr
/0/{
/00/{
s/00\([^]*\)\(\\[^= ]*\)\{0,1\}/\2\1\2/
t yr
b yf
}
/01/{
s/01\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{1\}\)/\2\1\2/
t yr
b yf
}
/02/{
s/02\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{2\}\)/\2\1\2/
t yr
b yf
}
/03/{
s/03\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{3\}\)/\2\1\2/
t yr
b yf
}
/04/{
s/04\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{4\}\)/\2\1\2/
t yr
b yf
}
/05/{
s/05\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{5\}\)/\2\1\2/
t yr
b yf
}
/06/{
s/06\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{6\}\)/\2\1\2/
t yr
b yf
}
/07/{
s/07\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{7\}\)/\2\1\2/
t yr
b yf
}
/08/{
s/08\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{8\}\)/\2\1\2/
t yr
b yf
}
/09/{
s/09\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{9\}\)/\2\1\2/
t yr
b yf
}
}
/1/{
/10/{
s/10\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{10\}\)/\2\1\2/
t yr
b yf
}
/11/{
s/11\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{11\}\)/\2\1\2/
t yr
b yf
}
/12/{
s/12\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{12\}\)/\2\1\2/
t yr
b yf
}
/13/{
s/13\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{13\}\)/\2\1\2/
t yr
b yf
}
/14/{
s/14\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{14\}\)/\2\1\2/
t yr
b yf
}
/15/{
s/15\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{15\}\)/\2\1\2/
t yr
b yf
}
/16/{
s/16\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{16\}\)/\2\1\2/
t yr
b yf
}
/17/{
s/17\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{17\}\)/\2\1\2/
t yr
b yf
}
/18/{
s/18\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{18\}\)/\2\1\2/
t yr
b yf
}
/19/{
s/19\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{19\}\)/\2\1\2/
t yr
b yf
}
}
/2/{
/20/{
s/20\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{20\}\)/\2\1\2/
t yr
b yf
}
/21/{
s/21\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{21\}\)/\2\1\2/
t yr
b yf
}
/22/{
s/22\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{22\}\)/\2\1\2/
t yr
b yf
}
/23/{
s/23\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{23\}\)/\2\1\2/
t yr
b yf
}
/24/{
s/24\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{24\}\)/\2\1\2/
t yr
b yf
}
/25/{
s/25\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{25\}\)/\2\1\2/
t yr
b yf
}
/26/{
s/26\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{26\}\)/\2\1\2/
t yr
b yf
}
/27/{
s/27\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{27\}\)/\2\1\2/
t yr
b yf
}
/28/{
s/28\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{28\}\)/\2\1\2/
t yr
b yf
}
/29/{
s/29\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{29\}\)/\2\1\2/
t yr
b yf
}
}
/3/{
/30/{
s/30\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{30\}\)/\2\1\2/
t yr
b yf
}
/31/{
s/31\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{31\}\)/\2\1\2/
t yr
b yf
}
/32/{
s/32\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{32\}\)/\2\1\2/
t yr
b yf
}
/33/{
s/33\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{33\}\)/\2\1\2/
t yr
b yf
}
/34/{
s/34\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{34\}\)/\2\1\2/
t yr
b yf
}
/35/{
s/35\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{35\}\)/\2\1\2/
t yr
b yf
}
/36/{
s/36\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{36\}\)/\2\1\2/
t yr
b yf
}
/37/{
s/37\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{37\}\)/\2\1\2/
t yr
b yf
}
/38/{
s/38\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{38\}\)/\2\1\2/
t yr
b yf
}
/39/{
s/39\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{39\}\)/\2\1\2/
t yr
b yf
}
}
/4/{
/40/{
s/40\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{40\}\)/\2\1\2/
t yr
b yf
}
/41/{
s/41\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{41\}\)/\2\1\2/
t yr
b yf
}
/42/{
s/42\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{42\}\)/\2\1\2/
t yr
b yf
}
/43/{
s/43\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{43\}\)/\2\1\2/
t yr
b yf
}
/44/{
s/44\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{44\}\)/\2\1\2/
t yr
b yf
}
/45/{
s/45\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{45\}\)/\2\1\2/
t yr
b yf
}
/46/{
s/46\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{46\}\)/\2\1\2/
t yr
b yf
}
/47/{
s/47\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{47\}\)/\2\1\2/
t yr
b yf
}
/48/{
s/48\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{48\}\)/\2\1\2/
t yr
b yf
}
/49/{
s/49\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{49\}\)/\2\1\2/
t yr
b yf
}
}
/5/{
/50/{
s/50\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{50\}\)/\2\1\2/
t yr
b yf
}
/51/{
s/51\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{51\}\)/\2\1\2/
t yr
b yf
}
/52/{
s/52\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{52\}\)/\2\1\2/
t yr
b yf
}
/53/{
s/53\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{53\}\)/\2\1\2/
t yr
b yf
}
/54/{
s/54\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{54\}\)/\2\1\2/
t yr
b yf
}
/55/{
s/55\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{55\}\)/\2\1\2/
t yr
b yf
}
/56/{
s/56\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{56\}\)/\2\1\2/
t yr
b yf
}
/57/{
s/57\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{57\}\)/\2\1\2/
t yr
b yf
}
/58/{
s/58\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{58\}\)/\2\1\2/
t yr
b yf
}
/59/{
s/59\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{59\}\)/\2\1\2/
t yr
b yf
}
}
/6/{
/60/{
s/60\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{60\}\)/\2\1\2/
t yr
b yf
}
/61/{
s/61\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{61\}\)/\2\1\2/
t yr
b yf
}
/62/{
s/62\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{62\}\)/\2\1\2/
t yr
b yf
}
/63/{
s/63\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{63\}\)/\2\1\2/
t yr
b yf
}
/64/{
s/64\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{64\}\)/\2\1\2/
t yr
b yf
}
/65/{
s/65\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{65\}\)/\2\1\2/
t yr
b yf
}
/66/{
s/66\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{66\}\)/\2\1\2/
t yr
b yf
}
/67/{
s/67\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{67\}\)/\2\1\2/
t yr
b yf
}
/68/{
s/68\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{68\}\)/\2\1\2/
t yr
b yf
}
/69/{
s/69\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{69\}\)/\2\1\2/
t yr
b yf
}
}
/7/{
/70/{
s/70\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{70\}\)/\2\1\2/
t yr
b yf
}
/71/{
s/71\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{71\}\)/\2\1\2/
t yr
b yf
}
/72/{
s/72\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{72\}\)/\2\1\2/
t yr
b yf
}
/73/{
s/73\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{73\}\)/\2\1\2/
t yr
b yf
}
/74/{
s/74\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{74\}\)/\2\1\2/
t yr
b yf
}
/75/{
s/75\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{75\}\)/\2\1\2/
t yr
b yf
}
/76/{
s/76\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{76\}\)/\2\1\2/
t yr
b yf
}
/77/{
s/77\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{77\}\)/\2\1\2/
t yr
b yf
}
/78/{
s/78\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{78\}\)/\2\1\2/
t yr
b yf
}
/79/{
s/79\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{79\}\)/\2\1\2/
t yr
b yf
}
}
/8/{
/80/{
s/80\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{80\}\)/\2\1\2/
t yr
b yf
}
/81/{
s/81\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{81\}\)/\2\1\2/
t yr
b yf
}
/82/{
s/82\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{82\}\)/\2\1\2/
t yr
b yf
}
/83/{
s/83\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{83\}\)/\2\1\2/
t yr
b yf
}
/84/{
s/84\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{84\}\)/\2\1\2/
t yr
b yf
}
/85/{
s/85\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{85\}\)/\2\1\2/
t yr
b yf
}
/86/{
s/86\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{86\}\)/\2\1\2/
t yr
b yf
}
/87/{
s/87\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{87\}\)/\2\1\2/
t yr
b yf
}
/88/{
s/88\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{88\}\)/\2\1\2/
t yr
b yf
}
/89/{
s/89\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{89\}\)/\2\1\2/
t yr
b yf
}
}
/9/{
/90/{
s/90\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{90\}\)/\2\1\2/
t yr
b yf
}
/91/{
s/91\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{91\}\)/\2\1\2/
t yr
b yf
}
/92/{
s/92\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{92\}\)/\2\1\2/
t yr
b yf
}
/93/{
s/93\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{93\}\)/\2\1\2/
t yr
b yf
}
/94/{
s/94\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{94\}\)/\2\1\2/
t yr
b yf
}
/95/{
s/95\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{95\}\)/\2\1\2/
t yr
b yf
}
/96/{
s/96\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{96\}\)/\2\1\2/
t yr
b yf
}
/97/{
s/97\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{97\}\)/\2\1\2/
t yr
b yf
}
/98/{
s/98\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{98\}\)/\2\1\2/
t yr
b yf
}
/99/{
s/99\([^]*\)\(\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)\{99\}\)/\2\1\2/
t yr
b yf
}
}
}
# the other values a child keeps, each by its place among the node's
//{
:yx
/0/{
/01/{
s/01\([^]*\)\(\\[^= ]*\)\{0,1\}\(=[^= ]*\)/\3\1\2\3/
t yx
b yf
}
/02/{
s/02\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{1\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/03/{
s/03\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{2\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/04/{
s/04\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{3\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/05/{
s/05\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{4\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/06/{
s/06\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{5\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/07/{
s/07\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{6\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/08/{
s/08\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{7\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/09/{
s/09\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{8\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/1/{
/10/{
s/10\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{9\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/11/{
s/11\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{10\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/12/{
s/12\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{11\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/13/{
s/13\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{12\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/14/{
s/14\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{13\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/15/{
s/15\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{14\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/16/{
s/16\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{15\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/17/{
s/17\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{16\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/18/{
s/18\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{17\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/19/{
s/19\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{18\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/2/{
/20/{
s/20\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{19\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/21/{
s/21\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{20\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/22/{
s/22\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{21\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/23/{
s/23\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{22\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/24/{
s/24\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{23\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/25/{
s/25\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{24\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/26/{
s/26\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{25\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/27/{
s/27\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{26\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/28/{
s/28\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{27\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/29/{
s/29\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{28\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/3/{
/30/{
s/30\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{29\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/31/{
s/31\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{30\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/32/{
s/32\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{31\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/33/{
s/33\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{32\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/34/{
s/34\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{33\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/35/{
s/35\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{34\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/36/{
s/36\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{35\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/37/{
s/37\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{36\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/38/{
s/38\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{37\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/39/{
s/39\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{38\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/4/{
/40/{
s/40\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{39\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/41/{
s/41\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{40\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/42/{
s/42\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{41\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/43/{
s/43\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{42\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/44/{
s/44\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{43\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/45/{
s/45\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{44\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/46/{
s/46\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{45\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/47/{
s/47\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{46\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/48/{
s/48\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{47\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/49/{
s/49\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{48\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/5/{
/50/{
s/50\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{49\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/51/{
s/51\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{50\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/52/{
s/52\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{51\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/53/{
s/53\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{52\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/54/{
s/54\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{53\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/55/{
s/55\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{54\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/56/{
s/56\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{55\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/57/{
s/57\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{56\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/58/{
s/58\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{57\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/59/{
s/59\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{58\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/6/{
/60/{
s/60\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{59\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/61/{
s/61\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{60\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/62/{
s/62\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{61\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/63/{
s/63\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{62\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/64/{
s/64\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{63\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/65/{
s/65\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{64\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/66/{
s/66\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{65\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/67/{
s/67\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{66\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/68/{
s/68\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{67\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/69/{
s/69\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{68\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/7/{
/70/{
s/70\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{69\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/71/{
s/71\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{70\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/72/{
s/72\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{71\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/73/{
s/73\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{72\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/74/{
s/74\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{73\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/75/{
s/75\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{74\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/76/{
s/76\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{75\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/77/{
s/77\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{76\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/78/{
s/78\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{77\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/79/{
s/79\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{78\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/8/{
/80/{
s/80\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{79\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/81/{
s/81\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{80\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/82/{
s/82\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{81\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/83/{
s/83\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{82\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/84/{
s/84\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{83\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/85/{
s/85\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{84\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/86/{
s/86\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{85\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/87/{
s/87\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{86\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/88/{
s/88\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{87\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/89/{
s/89\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{88\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
/9/{
/90/{
s/90\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{89\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/91/{
s/91\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{90\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/92/{
s/92\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{91\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/93/{
s/93\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{92\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/94/{
s/94\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{93\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/95/{
s/95\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{94\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/96/{
s/96\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{95\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/97/{
s/97\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{96\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/98/{
s/98\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{97\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
/99/{
s/99\([^]*\)\(\\[^= ]*\)\{0,1\}\(\(=[^= ]*\)\{98\}\)\(=[^= ]*\)/\5\1\2\3\5/
t yx
b yf
}
}
# a child that is a bound variable ( before its place, gennodes.sed) has
# its one value now: the value itself stands there and no closure of it,
# unless it is a variable still bound (#), which keeps the closure
//{
s/\[:[0-9]*\{0,1\}=\([^#= ][^= ]*\)/\1/g
:yy
s/\(=#[^]*\)\(\\[^= ]*\)\{0,1\}/\2\1\2/
t yy
}
}
# the body of a binder: the bound variables among its values move up
/[^]*/{
/[^ ]*=#/{
:y4
s/\([^ ]*=\)#/\1%i/
t y4
:y5
s/\([^ ]*=\)%/\1#/
t y5
}
s///
}
:yf
/[]/{
/[][0-9]/s/.*/REJECT: a bound variable without a binder/
s/.*[]{.*/REJECT: more than 99 values in a closure are not supported/
b end
}
s/[[$]:=//
s/ ;[^ ]* / /
:yk
t yl
:yl
/~wh|/b Kp7768
/~wD|/b Kp7744
/~ex|/{
s/~ex|/~=/
t topr
b topr
}
/~ty|/b Kp7479
/~ti|/b Kp7469
b top
# a leaf: without universe parameters it stands for itself; with them it
# goes through pu or ui, under the frame that asked
:yp
t yq
:yq
# (pK|LEAF ;k|PARAMS|TYPE or ..;u|..: a constant with what the environment
# answers for it, written by check (leafenv.sed).  Its type is the answer's
# type at the constant's levels; with k the answer has no definition and no
# recursor, and under wh the constant, with what it is applied to, is the
# value as it stands (not a name that a rule of wh spells out: Nat.succ and
# the others).  Elsewhere it is a leaf like any other.)
/pK|/{
/~w[hD]|[(A ]*[[$]:pK|Nat./!{
s/~w[hD]|\([(A ]*\)[[$]:pK|\([^;']*\);k[^]*[^ ]* /~=\1\2/
t ypk
s/~w[hD]|\([(A ]*\)[[$]:pK|\([^;]*\);k[^]*\\\([^\\= ]*\)\\\([^= ]*\) \([^;]*\);/~ui|\3|\4|\2;wk|\1|\5;/
t Kp7569
s/~w[hD]|\([(A ]*\)[[$]:pK|\([^;]*\);k[^]* \([^;]*\);/~pu|\2;wk|\1|\3;/
t Kp7075
}
s/~t[iy]|[[$]:pK|\([^ :;']*\)\([^ ;']*\) ;.|\([^|]*\)|\([^]*\)[^ ]* ;/~ui|\3|\2|\4;/
t Kp7569
s/~t[iy]|[[$]:pK|\([^;]*\);.|\([^]*\)\\\([^\\= ]*\)\\\([^= ]*\) ;/~ui|\3|\4|\1;tX|\2;/
t Kp7569
s/~t[iy]|[[$]:pK|\([^;]*\);.|\([^]*\) ;/~pu|\1;tX|\2;/
t Kp7075
s/pK|\([^;]*;\)[^]*/pl|\1/
t yq
}
s/[[$]:pl|\([^;']*\);[^ ]* /\1/
t yk
s/~ex|[[$]:pl|\([^;]*\);\\\([^\\= ]*\)\\\([^= ]*\) ;/~ui|\2|\3|\1;/
t Kp7569
s/~ex|[[$]:pl|\([^;]*\); ;/~pu|\1;/
t Kp7075
s/~\(w[hD]\)|\([(A ]*\)[[$]:pl|\([^;]*\);\\\([^\\= ]*\)\\\([^= ]*\) \([^;]*\);/~ui|\4|\5|\3;wx|\1|\2|\6;/
t Kp7569
s/~\(w[hD]\)|\([(A ]*\)[[$]:pl|\([^;]*\); \([^;]*\);/~pu|\3;wx|\1|\2|\4;/
t Kp7075
s/~t\([iy]\)|[[$]:pl|\([^;]*\);\\\([^\\= ]*\)\\\([^= ]*\) ;/~ui|\3|\4|\2;tx|\1;/
t Kp7569
s/~t\([iy]\)|[[$]:pl|\([^;]*\); ;/~pu|\2;tx|\1;/
t Kp7075
s/.*/REJECT: a leaf that cannot be opened/
b end
:ypk
t topr
b topr
:lkr
x
s/\n{U .*//
x
/~=[^;]*;wx|/b rwx
b top
:dres
/~ex|-/{
/~ex|-[0-9]*0 ;/{
/~ex|-[0-9]*00 ;/b v00
/~ex|-[0-9]*10 ;/b v10
/~ex|-[0-9]*20 ;/b v20
/~ex|-[0-9]*30 ;/b v30
/~ex|-[0-9]*40 ;/b v40
/~ex|-[0-9]*50 ;/b v50
/~ex|-[0-9]*60 ;/b v60
/~ex|-[0-9]*70 ;/b v70
/~ex|-[0-9]*80 ;/b v80
/~ex|-[0-9]*90 ;/b v90
}
/~ex|-[0-9]*1 ;/{
/~ex|-[0-9]*01 ;/b v01
/~ex|-[0-9]*11 ;/b v11
/~ex|-[0-9]*21 ;/b v21
/~ex|-[0-9]*31 ;/b v31
/~ex|-[0-9]*41 ;/b v41
/~ex|-[0-9]*51 ;/b v51
/~ex|-[0-9]*61 ;/b v61
/~ex|-[0-9]*71 ;/b v71
/~ex|-[0-9]*81 ;/b v81
/~ex|-[0-9]*91 ;/b v91
}
/~ex|-[0-9]*2 ;/{
/~ex|-[0-9]*02 ;/b v02
/~ex|-[0-9]*12 ;/b v12
/~ex|-[0-9]*22 ;/b v22
/~ex|-[0-9]*32 ;/b v32
/~ex|-[0-9]*42 ;/b v42
/~ex|-[0-9]*52 ;/b v52
/~ex|-[0-9]*62 ;/b v62
/~ex|-[0-9]*72 ;/b v72
/~ex|-[0-9]*82 ;/b v82
/~ex|-[0-9]*92 ;/b v92
}
/~ex|-[0-9]*3 ;/{
/~ex|-[0-9]*03 ;/b v03
/~ex|-[0-9]*13 ;/b v13
/~ex|-[0-9]*23 ;/b v23
/~ex|-[0-9]*33 ;/b v33
/~ex|-[0-9]*43 ;/b v43
/~ex|-[0-9]*53 ;/b v53
/~ex|-[0-9]*63 ;/b v63
/~ex|-[0-9]*73 ;/b v73
/~ex|-[0-9]*83 ;/b v83
/~ex|-[0-9]*93 ;/b v93
}
/~ex|-[0-9]*4 ;/{
/~ex|-[0-9]*04 ;/b v04
/~ex|-[0-9]*14 ;/b v14
/~ex|-[0-9]*24 ;/b v24
/~ex|-[0-9]*34 ;/b v34
/~ex|-[0-9]*44 ;/b v44
/~ex|-[0-9]*54 ;/b v54
/~ex|-[0-9]*64 ;/b v64
/~ex|-[0-9]*74 ;/b v74
/~ex|-[0-9]*84 ;/b v84
/~ex|-[0-9]*94 ;/b v94
}
/~ex|-[0-9]*5 ;/{
/~ex|-[0-9]*05 ;/b v05
/~ex|-[0-9]*15 ;/b v15
/~ex|-[0-9]*25 ;/b v25
/~ex|-[0-9]*35 ;/b v35
/~ex|-[0-9]*45 ;/b v45
/~ex|-[0-9]*55 ;/b v55
/~ex|-[0-9]*65 ;/b v65
/~ex|-[0-9]*75 ;/b v75
/~ex|-[0-9]*85 ;/b v85
/~ex|-[0-9]*95 ;/b v95
}
/~ex|-[0-9]*6 ;/{
/~ex|-[0-9]*06 ;/b v06
/~ex|-[0-9]*16 ;/b v16
/~ex|-[0-9]*26 ;/b v26
/~ex|-[0-9]*36 ;/b v36
/~ex|-[0-9]*46 ;/b v46
/~ex|-[0-9]*56 ;/b v56
/~ex|-[0-9]*66 ;/b v66
/~ex|-[0-9]*76 ;/b v76
/~ex|-[0-9]*86 ;/b v86
/~ex|-[0-9]*96 ;/b v96
}
/~ex|-[0-9]*7 ;/{
/~ex|-[0-9]*07 ;/b v07
/~ex|-[0-9]*17 ;/b v17
/~ex|-[0-9]*27 ;/b v27
/~ex|-[0-9]*37 ;/b v37
/~ex|-[0-9]*47 ;/b v47
/~ex|-[0-9]*57 ;/b v57
/~ex|-[0-9]*67 ;/b v67
/~ex|-[0-9]*77 ;/b v77
/~ex|-[0-9]*87 ;/b v87
/~ex|-[0-9]*97 ;/b v97
}
/~ex|-[0-9]*8 ;/{
/~ex|-[0-9]*08 ;/b v08
/~ex|-[0-9]*18 ;/b v18
/~ex|-[0-9]*28 ;/b v28
/~ex|-[0-9]*38 ;/b v38
/~ex|-[0-9]*48 ;/b v48
/~ex|-[0-9]*58 ;/b v58
/~ex|-[0-9]*68 ;/b v68
/~ex|-[0-9]*78 ;/b v78
/~ex|-[0-9]*88 ;/b v88
/~ex|-[0-9]*98 ;/b v98
}
/~ex|-[0-9]*9 ;/{
/~ex|-[0-9]*09 ;/b v09
/~ex|-[0-9]*19 ;/b v19
/~ex|-[0-9]*29 ;/b v29
/~ex|-[0-9]*39 ;/b v39
/~ex|-[0-9]*49 ;/b v49
/~ex|-[0-9]*59 ;/b v59
/~ex|-[0-9]*69 ;/b v69
/~ex|-[0-9]*79 ;/b v79
/~ex|-[0-9]*89 ;/b v89
/~ex|-[0-9]*99 ;/b v99
}
b vvar
}
/~ty|@/{
/~ty|@[0-9]*0 ;/{
/~ty|@[0-9]*00 ;/b x00
/~ty|@[0-9]*10 ;/b x10
/~ty|@[0-9]*20 ;/b x20
/~ty|@[0-9]*30 ;/b x30
/~ty|@[0-9]*40 ;/b x40
/~ty|@[0-9]*50 ;/b x50
/~ty|@[0-9]*60 ;/b x60
/~ty|@[0-9]*70 ;/b x70
/~ty|@[0-9]*80 ;/b x80
/~ty|@[0-9]*90 ;/b x90
}
/~ty|@[0-9]*1 ;/{
/~ty|@[0-9]*01 ;/b x01
/~ty|@[0-9]*11 ;/b x11
/~ty|@[0-9]*21 ;/b x21
/~ty|@[0-9]*31 ;/b x31
/~ty|@[0-9]*41 ;/b x41
/~ty|@[0-9]*51 ;/b x51
/~ty|@[0-9]*61 ;/b x61
/~ty|@[0-9]*71 ;/b x71
/~ty|@[0-9]*81 ;/b x81
/~ty|@[0-9]*91 ;/b x91
}
/~ty|@[0-9]*2 ;/{
/~ty|@[0-9]*02 ;/b x02
/~ty|@[0-9]*12 ;/b x12
/~ty|@[0-9]*22 ;/b x22
/~ty|@[0-9]*32 ;/b x32
/~ty|@[0-9]*42 ;/b x42
/~ty|@[0-9]*52 ;/b x52
/~ty|@[0-9]*62 ;/b x62
/~ty|@[0-9]*72 ;/b x72
/~ty|@[0-9]*82 ;/b x82
/~ty|@[0-9]*92 ;/b x92
}
/~ty|@[0-9]*3 ;/{
/~ty|@[0-9]*03 ;/b x03
/~ty|@[0-9]*13 ;/b x13
/~ty|@[0-9]*23 ;/b x23
/~ty|@[0-9]*33 ;/b x33
/~ty|@[0-9]*43 ;/b x43
/~ty|@[0-9]*53 ;/b x53
/~ty|@[0-9]*63 ;/b x63
/~ty|@[0-9]*73 ;/b x73
/~ty|@[0-9]*83 ;/b x83
/~ty|@[0-9]*93 ;/b x93
}
/~ty|@[0-9]*4 ;/{
/~ty|@[0-9]*04 ;/b x04
/~ty|@[0-9]*14 ;/b x14
/~ty|@[0-9]*24 ;/b x24
/~ty|@[0-9]*34 ;/b x34
/~ty|@[0-9]*44 ;/b x44
/~ty|@[0-9]*54 ;/b x54
/~ty|@[0-9]*64 ;/b x64
/~ty|@[0-9]*74 ;/b x74
/~ty|@[0-9]*84 ;/b x84
/~ty|@[0-9]*94 ;/b x94
}
/~ty|@[0-9]*5 ;/{
/~ty|@[0-9]*05 ;/b x05
/~ty|@[0-9]*15 ;/b x15
/~ty|@[0-9]*25 ;/b x25
/~ty|@[0-9]*35 ;/b x35
/~ty|@[0-9]*45 ;/b x45
/~ty|@[0-9]*55 ;/b x55
/~ty|@[0-9]*65 ;/b x65
/~ty|@[0-9]*75 ;/b x75
/~ty|@[0-9]*85 ;/b x85
/~ty|@[0-9]*95 ;/b x95
}
/~ty|@[0-9]*6 ;/{
/~ty|@[0-9]*06 ;/b x06
/~ty|@[0-9]*16 ;/b x16
/~ty|@[0-9]*26 ;/b x26
/~ty|@[0-9]*36 ;/b x36
/~ty|@[0-9]*46 ;/b x46
/~ty|@[0-9]*56 ;/b x56
/~ty|@[0-9]*66 ;/b x66
/~ty|@[0-9]*76 ;/b x76
/~ty|@[0-9]*86 ;/b x86
/~ty|@[0-9]*96 ;/b x96
}
/~ty|@[0-9]*7 ;/{
/~ty|@[0-9]*07 ;/b x07
/~ty|@[0-9]*17 ;/b x17
/~ty|@[0-9]*27 ;/b x27
/~ty|@[0-9]*37 ;/b x37
/~ty|@[0-9]*47 ;/b x47
/~ty|@[0-9]*57 ;/b x57
/~ty|@[0-9]*67 ;/b x67
/~ty|@[0-9]*77 ;/b x77
/~ty|@[0-9]*87 ;/b x87
/~ty|@[0-9]*97 ;/b x97
}
/~ty|@[0-9]*8 ;/{
/~ty|@[0-9]*08 ;/b x08
/~ty|@[0-9]*18 ;/b x18
/~ty|@[0-9]*28 ;/b x28
/~ty|@[0-9]*38 ;/b x38
/~ty|@[0-9]*48 ;/b x48
/~ty|@[0-9]*58 ;/b x58
/~ty|@[0-9]*68 ;/b x68
/~ty|@[0-9]*78 ;/b x78
/~ty|@[0-9]*88 ;/b x88
/~ty|@[0-9]*98 ;/b x98
}
/~ty|@[0-9]*9 ;/{
/~ty|@[0-9]*09 ;/b x09
/~ty|@[0-9]*19 ;/b x19
/~ty|@[0-9]*29 ;/b x29
/~ty|@[0-9]*39 ;/b x39
/~ty|@[0-9]*49 ;/b x49
/~ty|@[0-9]*59 ;/b x59
/~ty|@[0-9]*69 ;/b x69
/~ty|@[0-9]*79 ;/b x79
/~ty|@[0-9]*89 ;/b x89
/~ty|@[0-9]*99 ;/b x99
}
b xvar
}
s/.*/REJECT: unknown variable or named value/
b end
:v00
H
g
s/^[^]*//
s/{v -\([0-9]*00\)|/\1|/g
b vver
:v10
H
g
s/^[^]*//
s/{v -\([0-9]*10\)|/\1|/g
b vver
:v20
H
g
s/^[^]*//
s/{v -\([0-9]*20\)|/\1|/g
b vver
:v30
H
g
s/^[^]*//
s/{v -\([0-9]*30\)|/\1|/g
b vver
:v40
H
g
s/^[^]*//
s/{v -\([0-9]*40\)|/\1|/g
b vver
:v50
H
g
s/^[^]*//
s/{v -\([0-9]*50\)|/\1|/g
b vver
:v60
H
g
s/^[^]*//
s/{v -\([0-9]*60\)|/\1|/g
b vver
:v70
H
g
s/^[^]*//
s/{v -\([0-9]*70\)|/\1|/g
b vver
:v80
H
g
s/^[^]*//
s/{v -\([0-9]*80\)|/\1|/g
b vver
:v90
H
g
s/^[^]*//
s/{v -\([0-9]*90\)|/\1|/g
b vver
:v01
H
g
s/^[^]*//
s/{v -\([0-9]*01\)|/\1|/g
b vver
:v11
H
g
s/^[^]*//
s/{v -\([0-9]*11\)|/\1|/g
b vver
:v21
H
g
s/^[^]*//
s/{v -\([0-9]*21\)|/\1|/g
b vver
:v31
H
g
s/^[^]*//
s/{v -\([0-9]*31\)|/\1|/g
b vver
:v41
H
g
s/^[^]*//
s/{v -\([0-9]*41\)|/\1|/g
b vver
:v51
H
g
s/^[^]*//
s/{v -\([0-9]*51\)|/\1|/g
b vver
:v61
H
g
s/^[^]*//
s/{v -\([0-9]*61\)|/\1|/g
b vver
:v71
H
g
s/^[^]*//
s/{v -\([0-9]*71\)|/\1|/g
b vver
:v81
H
g
s/^[^]*//
s/{v -\([0-9]*81\)|/\1|/g
b vver
:v91
H
g
s/^[^]*//
s/{v -\([0-9]*91\)|/\1|/g
b vver
:v02
H
g
s/^[^]*//
s/{v -\([0-9]*02\)|/\1|/g
b vver
:v12
H
g
s/^[^]*//
s/{v -\([0-9]*12\)|/\1|/g
b vver
:v22
H
g
s/^[^]*//
s/{v -\([0-9]*22\)|/\1|/g
b vver
:v32
H
g
s/^[^]*//
s/{v -\([0-9]*32\)|/\1|/g
b vver
:v42
H
g
s/^[^]*//
s/{v -\([0-9]*42\)|/\1|/g
b vver
:v52
H
g
s/^[^]*//
s/{v -\([0-9]*52\)|/\1|/g
b vver
:v62
H
g
s/^[^]*//
s/{v -\([0-9]*62\)|/\1|/g
b vver
:v72
H
g
s/^[^]*//
s/{v -\([0-9]*72\)|/\1|/g
b vver
:v82
H
g
s/^[^]*//
s/{v -\([0-9]*82\)|/\1|/g
b vver
:v92
H
g
s/^[^]*//
s/{v -\([0-9]*92\)|/\1|/g
b vver
:v03
H
g
s/^[^]*//
s/{v -\([0-9]*03\)|/\1|/g
b vver
:v13
H
g
s/^[^]*//
s/{v -\([0-9]*13\)|/\1|/g
b vver
:v23
H
g
s/^[^]*//
s/{v -\([0-9]*23\)|/\1|/g
b vver
:v33
H
g
s/^[^]*//
s/{v -\([0-9]*33\)|/\1|/g
b vver
:v43
H
g
s/^[^]*//
s/{v -\([0-9]*43\)|/\1|/g
b vver
:v53
H
g
s/^[^]*//
s/{v -\([0-9]*53\)|/\1|/g
b vver
:v63
H
g
s/^[^]*//
s/{v -\([0-9]*63\)|/\1|/g
b vver
:v73
H
g
s/^[^]*//
s/{v -\([0-9]*73\)|/\1|/g
b vver
:v83
H
g
s/^[^]*//
s/{v -\([0-9]*83\)|/\1|/g
b vver
:v93
H
g
s/^[^]*//
s/{v -\([0-9]*93\)|/\1|/g
b vver
:v04
H
g
s/^[^]*//
s/{v -\([0-9]*04\)|/\1|/g
b vver
:v14
H
g
s/^[^]*//
s/{v -\([0-9]*14\)|/\1|/g
b vver
:v24
H
g
s/^[^]*//
s/{v -\([0-9]*24\)|/\1|/g
b vver
:v34
H
g
s/^[^]*//
s/{v -\([0-9]*34\)|/\1|/g
b vver
:v44
H
g
s/^[^]*//
s/{v -\([0-9]*44\)|/\1|/g
b vver
:v54
H
g
s/^[^]*//
s/{v -\([0-9]*54\)|/\1|/g
b vver
:v64
H
g
s/^[^]*//
s/{v -\([0-9]*64\)|/\1|/g
b vver
:v74
H
g
s/^[^]*//
s/{v -\([0-9]*74\)|/\1|/g
b vver
:v84
H
g
s/^[^]*//
s/{v -\([0-9]*84\)|/\1|/g
b vver
:v94
H
g
s/^[^]*//
s/{v -\([0-9]*94\)|/\1|/g
b vver
:v05
H
g
s/^[^]*//
s/{v -\([0-9]*05\)|/\1|/g
b vver
:v15
H
g
s/^[^]*//
s/{v -\([0-9]*15\)|/\1|/g
b vver
:v25
H
g
s/^[^]*//
s/{v -\([0-9]*25\)|/\1|/g
b vver
:v35
H
g
s/^[^]*//
s/{v -\([0-9]*35\)|/\1|/g
b vver
:v45
H
g
s/^[^]*//
s/{v -\([0-9]*45\)|/\1|/g
b vver
:v55
H
g
s/^[^]*//
s/{v -\([0-9]*55\)|/\1|/g
b vver
:v65
H
g
s/^[^]*//
s/{v -\([0-9]*65\)|/\1|/g
b vver
:v75
H
g
s/^[^]*//
s/{v -\([0-9]*75\)|/\1|/g
b vver
:v85
H
g
s/^[^]*//
s/{v -\([0-9]*85\)|/\1|/g
b vver
:v95
H
g
s/^[^]*//
s/{v -\([0-9]*95\)|/\1|/g
b vver
:v06
H
g
s/^[^]*//
s/{v -\([0-9]*06\)|/\1|/g
b vver
:v16
H
g
s/^[^]*//
s/{v -\([0-9]*16\)|/\1|/g
b vver
:v26
H
g
s/^[^]*//
s/{v -\([0-9]*26\)|/\1|/g
b vver
:v36
H
g
s/^[^]*//
s/{v -\([0-9]*36\)|/\1|/g
b vver
:v46
H
g
s/^[^]*//
s/{v -\([0-9]*46\)|/\1|/g
b vver
:v56
H
g
s/^[^]*//
s/{v -\([0-9]*56\)|/\1|/g
b vver
:v66
H
g
s/^[^]*//
s/{v -\([0-9]*66\)|/\1|/g
b vver
:v76
H
g
s/^[^]*//
s/{v -\([0-9]*76\)|/\1|/g
b vver
:v86
H
g
s/^[^]*//
s/{v -\([0-9]*86\)|/\1|/g
b vver
:v96
H
g
s/^[^]*//
s/{v -\([0-9]*96\)|/\1|/g
b vver
:v07
H
g
s/^[^]*//
s/{v -\([0-9]*07\)|/\1|/g
b vver
:v17
H
g
s/^[^]*//
s/{v -\([0-9]*17\)|/\1|/g
b vver
:v27
H
g
s/^[^]*//
s/{v -\([0-9]*27\)|/\1|/g
b vver
:v37
H
g
s/^[^]*//
s/{v -\([0-9]*37\)|/\1|/g
b vver
:v47
H
g
s/^[^]*//
s/{v -\([0-9]*47\)|/\1|/g
b vver
:v57
H
g
s/^[^]*//
s/{v -\([0-9]*57\)|/\1|/g
b vver
:v67
H
g
s/^[^]*//
s/{v -\([0-9]*67\)|/\1|/g
b vver
:v77
H
g
s/^[^]*//
s/{v -\([0-9]*77\)|/\1|/g
b vver
:v87
H
g
s/^[^]*//
s/{v -\([0-9]*87\)|/\1|/g
b vver
:v97
H
g
s/^[^]*//
s/{v -\([0-9]*97\)|/\1|/g
b vver
:v08
H
g
s/^[^]*//
s/{v -\([0-9]*08\)|/\1|/g
b vver
:v18
H
g
s/^[^]*//
s/{v -\([0-9]*18\)|/\1|/g
b vver
:v28
H
g
s/^[^]*//
s/{v -\([0-9]*28\)|/\1|/g
b vver
:v38
H
g
s/^[^]*//
s/{v -\([0-9]*38\)|/\1|/g
b vver
:v48
H
g
s/^[^]*//
s/{v -\([0-9]*48\)|/\1|/g
b vver
:v58
H
g
s/^[^]*//
s/{v -\([0-9]*58\)|/\1|/g
b vver
:v68
H
g
s/^[^]*//
s/{v -\([0-9]*68\)|/\1|/g
b vver
:v78
H
g
s/^[^]*//
s/{v -\([0-9]*78\)|/\1|/g
b vver
:v88
H
g
s/^[^]*//
s/{v -\([0-9]*88\)|/\1|/g
b vver
:v98
H
g
s/^[^]*//
s/{v -\([0-9]*98\)|/\1|/g
b vver
:v09
H
g
s/^[^]*//
s/{v -\([0-9]*09\)|/\1|/g
b vver
:v19
H
g
s/^[^]*//
s/{v -\([0-9]*19\)|/\1|/g
b vver
:v29
H
g
s/^[^]*//
s/{v -\([0-9]*29\)|/\1|/g
b vver
:v39
H
g
s/^[^]*//
s/{v -\([0-9]*39\)|/\1|/g
b vver
:v49
H
g
s/^[^]*//
s/{v -\([0-9]*49\)|/\1|/g
b vver
:v59
H
g
s/^[^]*//
s/{v -\([0-9]*59\)|/\1|/g
b vver
:v69
H
g
s/^[^]*//
s/{v -\([0-9]*69\)|/\1|/g
b vver
:v79
H
g
s/^[^]*//
s/{v -\([0-9]*79\)|/\1|/g
b vver
:v89
H
g
s/^[^]*//
s/{v -\([0-9]*89\)|/\1|/g
b vver
:v99
H
g
s/^[^]*//
s/{v -\([0-9]*99\)|/\1|/g
b vver
:vvar
H
g
s/^[^]*//
:vver
s/{[vxT] [^}]*}//g
/^[^]*[^]*\n/b one
:vv1
t vv2
:vv2
s/^.*\([0-9]*\)|\([^}]*\)}.*\n\([^~]*~\)ex|-\1 ;/\3=\2;/
t lkr
s/.*/REJECT: unknown variable or named value/
b end
:x00
H
g
s/^[^]*//
s/{x @\([0-9]*00\)|/\1|/g
b xver
:x10
H
g
s/^[^]*//
s/{x @\([0-9]*10\)|/\1|/g
b xver
:x20
H
g
s/^[^]*//
s/{x @\([0-9]*20\)|/\1|/g
b xver
:x30
H
g
s/^[^]*//
s/{x @\([0-9]*30\)|/\1|/g
b xver
:x40
H
g
s/^[^]*//
s/{x @\([0-9]*40\)|/\1|/g
b xver
:x50
H
g
s/^[^]*//
s/{x @\([0-9]*50\)|/\1|/g
b xver
:x60
H
g
s/^[^]*//
s/{x @\([0-9]*60\)|/\1|/g
b xver
:x70
H
g
s/^[^]*//
s/{x @\([0-9]*70\)|/\1|/g
b xver
:x80
H
g
s/^[^]*//
s/{x @\([0-9]*80\)|/\1|/g
b xver
:x90
H
g
s/^[^]*//
s/{x @\([0-9]*90\)|/\1|/g
b xver
:x01
H
g
s/^[^]*//
s/{x @\([0-9]*01\)|/\1|/g
b xver
:x11
H
g
s/^[^]*//
s/{x @\([0-9]*11\)|/\1|/g
b xver
:x21
H
g
s/^[^]*//
s/{x @\([0-9]*21\)|/\1|/g
b xver
:x31
H
g
s/^[^]*//
s/{x @\([0-9]*31\)|/\1|/g
b xver
:x41
H
g
s/^[^]*//
s/{x @\([0-9]*41\)|/\1|/g
b xver
:x51
H
g
s/^[^]*//
s/{x @\([0-9]*51\)|/\1|/g
b xver
:x61
H
g
s/^[^]*//
s/{x @\([0-9]*61\)|/\1|/g
b xver
:x71
H
g
s/^[^]*//
s/{x @\([0-9]*71\)|/\1|/g
b xver
:x81
H
g
s/^[^]*//
s/{x @\([0-9]*81\)|/\1|/g
b xver
:x91
H
g
s/^[^]*//
s/{x @\([0-9]*91\)|/\1|/g
b xver
:x02
H
g
s/^[^]*//
s/{x @\([0-9]*02\)|/\1|/g
b xver
:x12
H
g
s/^[^]*//
s/{x @\([0-9]*12\)|/\1|/g
b xver
:x22
H
g
s/^[^]*//
s/{x @\([0-9]*22\)|/\1|/g
b xver
:x32
H
g
s/^[^]*//
s/{x @\([0-9]*32\)|/\1|/g
b xver
:x42
H
g
s/^[^]*//
s/{x @\([0-9]*42\)|/\1|/g
b xver
:x52
H
g
s/^[^]*//
s/{x @\([0-9]*52\)|/\1|/g
b xver
:x62
H
g
s/^[^]*//
s/{x @\([0-9]*62\)|/\1|/g
b xver
:x72
H
g
s/^[^]*//
s/{x @\([0-9]*72\)|/\1|/g
b xver
:x82
H
g
s/^[^]*//
s/{x @\([0-9]*82\)|/\1|/g
b xver
:x92
H
g
s/^[^]*//
s/{x @\([0-9]*92\)|/\1|/g
b xver
:x03
H
g
s/^[^]*//
s/{x @\([0-9]*03\)|/\1|/g
b xver
:x13
H
g
s/^[^]*//
s/{x @\([0-9]*13\)|/\1|/g
b xver
:x23
H
g
s/^[^]*//
s/{x @\([0-9]*23\)|/\1|/g
b xver
:x33
H
g
s/^[^]*//
s/{x @\([0-9]*33\)|/\1|/g
b xver
:x43
H
g
s/^[^]*//
s/{x @\([0-9]*43\)|/\1|/g
b xver
:x53
H
g
s/^[^]*//
s/{x @\([0-9]*53\)|/\1|/g
b xver
:x63
H
g
s/^[^]*//
s/{x @\([0-9]*63\)|/\1|/g
b xver
:x73
H
g
s/^[^]*//
s/{x @\([0-9]*73\)|/\1|/g
b xver
:x83
H
g
s/^[^]*//
s/{x @\([0-9]*83\)|/\1|/g
b xver
:x93
H
g
s/^[^]*//
s/{x @\([0-9]*93\)|/\1|/g
b xver
:x04
H
g
s/^[^]*//
s/{x @\([0-9]*04\)|/\1|/g
b xver
:x14
H
g
s/^[^]*//
s/{x @\([0-9]*14\)|/\1|/g
b xver
:x24
H
g
s/^[^]*//
s/{x @\([0-9]*24\)|/\1|/g
b xver
:x34
H
g
s/^[^]*//
s/{x @\([0-9]*34\)|/\1|/g
b xver
:x44
H
g
s/^[^]*//
s/{x @\([0-9]*44\)|/\1|/g
b xver
:x54
H
g
s/^[^]*//
s/{x @\([0-9]*54\)|/\1|/g
b xver
:x64
H
g
s/^[^]*//
s/{x @\([0-9]*64\)|/\1|/g
b xver
:x74
H
g
s/^[^]*//
s/{x @\([0-9]*74\)|/\1|/g
b xver
:x84
H
g
s/^[^]*//
s/{x @\([0-9]*84\)|/\1|/g
b xver
:x94
H
g
s/^[^]*//
s/{x @\([0-9]*94\)|/\1|/g
b xver
:x05
H
g
s/^[^]*//
s/{x @\([0-9]*05\)|/\1|/g
b xver
:x15
H
g
s/^[^]*//
s/{x @\([0-9]*15\)|/\1|/g
b xver
:x25
H
g
s/^[^]*//
s/{x @\([0-9]*25\)|/\1|/g
b xver
:x35
H
g
s/^[^]*//
s/{x @\([0-9]*35\)|/\1|/g
b xver
:x45
H
g
s/^[^]*//
s/{x @\([0-9]*45\)|/\1|/g
b xver
:x55
H
g
s/^[^]*//
s/{x @\([0-9]*55\)|/\1|/g
b xver
:x65
H
g
s/^[^]*//
s/{x @\([0-9]*65\)|/\1|/g
b xver
:x75
H
g
s/^[^]*//
s/{x @\([0-9]*75\)|/\1|/g
b xver
:x85
H
g
s/^[^]*//
s/{x @\([0-9]*85\)|/\1|/g
b xver
:x95
H
g
s/^[^]*//
s/{x @\([0-9]*95\)|/\1|/g
b xver
:x06
H
g
s/^[^]*//
s/{x @\([0-9]*06\)|/\1|/g
b xver
:x16
H
g
s/^[^]*//
s/{x @\([0-9]*16\)|/\1|/g
b xver
:x26
H
g
s/^[^]*//
s/{x @\([0-9]*26\)|/\1|/g
b xver
:x36
H
g
s/^[^]*//
s/{x @\([0-9]*36\)|/\1|/g
b xver
:x46
H
g
s/^[^]*//
s/{x @\([0-9]*46\)|/\1|/g
b xver
:x56
H
g
s/^[^]*//
s/{x @\([0-9]*56\)|/\1|/g
b xver
:x66
H
g
s/^[^]*//
s/{x @\([0-9]*66\)|/\1|/g
b xver
:x76
H
g
s/^[^]*//
s/{x @\([0-9]*76\)|/\1|/g
b xver
:x86
H
g
s/^[^]*//
s/{x @\([0-9]*86\)|/\1|/g
b xver
:x96
H
g
s/^[^]*//
s/{x @\([0-9]*96\)|/\1|/g
b xver
:x07
H
g
s/^[^]*//
s/{x @\([0-9]*07\)|/\1|/g
b xver
:x17
H
g
s/^[^]*//
s/{x @\([0-9]*17\)|/\1|/g
b xver
:x27
H
g
s/^[^]*//
s/{x @\([0-9]*27\)|/\1|/g
b xver
:x37
H
g
s/^[^]*//
s/{x @\([0-9]*37\)|/\1|/g
b xver
:x47
H
g
s/^[^]*//
s/{x @\([0-9]*47\)|/\1|/g
b xver
:x57
H
g
s/^[^]*//
s/{x @\([0-9]*57\)|/\1|/g
b xver
:x67
H
g
s/^[^]*//
s/{x @\([0-9]*67\)|/\1|/g
b xver
:x77
H
g
s/^[^]*//
s/{x @\([0-9]*77\)|/\1|/g
b xver
:x87
H
g
s/^[^]*//
s/{x @\([0-9]*87\)|/\1|/g
b xver
:x97
H
g
s/^[^]*//
s/{x @\([0-9]*97\)|/\1|/g
b xver
:x08
H
g
s/^[^]*//
s/{x @\([0-9]*08\)|/\1|/g
b xver
:x18
H
g
s/^[^]*//
s/{x @\([0-9]*18\)|/\1|/g
b xver
:x28
H
g
s/^[^]*//
s/{x @\([0-9]*28\)|/\1|/g
b xver
:x38
H
g
s/^[^]*//
s/{x @\([0-9]*38\)|/\1|/g
b xver
:x48
H
g
s/^[^]*//
s/{x @\([0-9]*48\)|/\1|/g
b xver
:x58
H
g
s/^[^]*//
s/{x @\([0-9]*58\)|/\1|/g
b xver
:x68
H
g
s/^[^]*//
s/{x @\([0-9]*68\)|/\1|/g
b xver
:x78
H
g
s/^[^]*//
s/{x @\([0-9]*78\)|/\1|/g
b xver
:x88
H
g
s/^[^]*//
s/{x @\([0-9]*88\)|/\1|/g
b xver
:x98
H
g
s/^[^]*//
s/{x @\([0-9]*98\)|/\1|/g
b xver
:x09
H
g
s/^[^]*//
s/{x @\([0-9]*09\)|/\1|/g
b xver
:x19
H
g
s/^[^]*//
s/{x @\([0-9]*19\)|/\1|/g
b xver
:x29
H
g
s/^[^]*//
s/{x @\([0-9]*29\)|/\1|/g
b xver
:x39
H
g
s/^[^]*//
s/{x @\([0-9]*39\)|/\1|/g
b xver
:x49
H
g
s/^[^]*//
s/{x @\([0-9]*49\)|/\1|/g
b xver
:x59
H
g
s/^[^]*//
s/{x @\([0-9]*59\)|/\1|/g
b xver
:x69
H
g
s/^[^]*//
s/{x @\([0-9]*69\)|/\1|/g
b xver
:x79
H
g
s/^[^]*//
s/{x @\([0-9]*79\)|/\1|/g
b xver
:x89
H
g
s/^[^]*//
s/{x @\([0-9]*89\)|/\1|/g
b xver
:x99
H
g
s/^[^]*//
s/{x @\([0-9]*99\)|/\1|/g
b xver
:xvar
H
g
s/^[^]*//
:xver
s/{[vxT] [^}]*}//g
/^[^]*[^]*\n/b one
:xv1
t xv2
:xv2
s/^.*\([0-9]*\)|\([^}]*\)}.*\n\([^~]*~\)ty|@\1 ;/\3=\2;/
t lkr
s/.*/REJECT: unknown variable or named value/
b end
# one entry left whose number ends in the two digits of the key: when both
# have four digits and the first two are the same, it is the key's (no
# backreference: the first digit, then the second); any other goes back to
# the comparison of the whole numbers
:one
s/^[^]*//
/^0[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.0[0-9][0-9][0-9] ;/b one2
/^1[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.1[0-9][0-9][0-9] ;/b one2
/^2[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.2[0-9][0-9][0-9] ;/b one2
/^3[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.3[0-9][0-9][0-9] ;/b one2
/^4[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.4[0-9][0-9][0-9] ;/b one2
/^5[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.5[0-9][0-9][0-9] ;/b one2
/^6[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.6[0-9][0-9][0-9] ;/b one2
/^7[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.7[0-9][0-9][0-9] ;/b one2
/^8[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.8[0-9][0-9][0-9] ;/b one2
/^9[0-9][0-9][0-9]|[^~]*\n[^~]*~..|.9[0-9][0-9][0-9] ;/b one2
b oneno
:one2
/^[0-9]0[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]0[0-9][0-9] ;/b oneok
/^[0-9]1[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]1[0-9][0-9] ;/b oneok
/^[0-9]2[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]2[0-9][0-9] ;/b oneok
/^[0-9]3[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]3[0-9][0-9] ;/b oneok
/^[0-9]4[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]4[0-9][0-9] ;/b oneok
/^[0-9]5[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]5[0-9][0-9] ;/b oneok
/^[0-9]6[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]6[0-9][0-9] ;/b oneok
/^[0-9]7[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]7[0-9][0-9] ;/b oneok
/^[0-9]8[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]8[0-9][0-9] ;/b oneok
/^[0-9]9[0-9][0-9]|[^~]*\n[^~]*~..|.[0-9]9[0-9][0-9] ;/b oneok
b oneno
:oneok
t one3
:one3
s/^[0-9]*|\([^}]*\)}[^~]*\n\([^~]*~\)..|.[0-9]* ;/\2=\1;/
t lkr
:oneno
s/^//
/\n[^~]*~ex|/b vv1
b xv1
:end
/^REJECT/b fin
/~REJECT/b fin
/~ACCEPT /b fin
//!{
G
s/\n//
s/\(\n\)/\1/
h
s/.*//
x
s/^[^]*//
x
b top
}
:fin
s/^[^~]*~//
s/.*//
