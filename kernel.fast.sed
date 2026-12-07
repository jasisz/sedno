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
s/.*//
x
s/$//
:top
t top0
:top0
# the counter of names is a decimal number of fixed width; a rule that takes
# a name leaves an i after it: one more
//!{
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/!b split
}
/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/b split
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
/~S1/b Kp5331
b Op
}
/~X/{
/~X/!b Op
/~X|/b Kp587c
b Op
}
/~a/!b Op
/~ap/b Kp6170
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
/~ia/{
/~ia/b Kp6961
b Op
}
/~ie/{
/~ie/b Kp6965
b Op
}
/~ip/b Kp6970
b Op
}
/~k/!b Op
/~k3/{
/~k3/b Kp6b33
b Op
}
/~k7/{
/~k7/b Kp6b37
b Op
}
/~kn/b Kp6b6e
b Op
}
/~[lmnop]/{
/~[lm]/{
/~l/{
/~l/!b Op
/~l[bdefq]/{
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
/~lf/{
/~lf/b Kp6c66
b Op
}
/~lq/b Kp6c71
b Op
}
/~l[sw]/{
/~ls/{
/~ls/b Kp6c73
b Op
}
/~lw/b Kp6c77
b Op
}
/~lx/{
/~lx/b Kp6c78
b Op
}
/~ly/{
/~ly/b Kp6c79
b Op
}
/~lz/b Kp6c7a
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
/~sv/b Kp7376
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
/~x[apq]/{
/~xa/{
/~xa/b Kp7861
b Op
}
/~xp/{
/~xp/b Kp7870
b Op
}
/~xq/b Kp7871
b Op
}
/~xs/{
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
/~=[^;]*;[LSbdefgik]/{
/~=[^;]*;[LSbd]/{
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
/~=[^;]*;L[67]/{
/~=[^;]*;L6/{
/~=[^;]*;L6/b Kr4c36
b Or
}
/~=[^;]*;L7/b Kr4c37
b Or
}
/~=[^;]*;L8/{
/~=[^;]*;L8/b Kr4c38
b Or
}
/~=[^;]*;L9/b Kr4c39
b Or
}
/~=[^;]*;S/!b Or
/~=[^;]*;S3/{
/~=[^;]*;S3/b Kr5333
b Or
}
/~=[^;]*;S4/{
/~=[^;]*;S4/b Kr5334
b Or
}
/~=[^;]*;S5/b Kr5335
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
/~=[^;]*;d/!b Or
/~=[^;]*;d[Mpqr]/{
/~=[^;]*;d[Mp]/{
/~=[^;]*;dM/{
/~=[^;]*;dM/b Kr644d
b Or
}
/~=[^;]*;dp/b Kr6470
b Or
}
/~=[^;]*;dq/{
/~=[^;]*;dq/b Kr6471
b Or
}
/~=[^;]*;dr/b Kr6472
b Or
}
/~=[^;]*;d[st]/{
/~=[^;]*;ds/{
/~=[^;]*;ds/b Kr6473
b Or
}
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
/~=[^;]*;[ef]/{
/~=[^;]*;e/{
/~=[^;]*;e/!b Or
/~=[^;]*;e[12abcfg]/{
/~=[^;]*;e[12a]/{
/~=[^;]*;e1/{
/~=[^;]*;e1/b Kr6531
b Or
}
/~=[^;]*;e2/{
/~=[^;]*;e2/b Kr6532
b Or
}
/~=[^;]*;ea/b Kr6561
b Or
}
/~=[^;]*;e[bc]/{
/~=[^;]*;eb/{
/~=[^;]*;eb/b Kr6562
b Or
}
/~=[^;]*;ec/b Kr6563
b Or
}
/~=[^;]*;ef/{
/~=[^;]*;ef/b Kr6566
b Or
}
/~=[^;]*;eg/b Kr6567
b Or
}
/~=[^;]*;e[hijk]/{
/~=[^;]*;e[hi]/{
/~=[^;]*;eh/{
/~=[^;]*;eh/b Kr6568
b Or
}
/~=[^;]*;ei/b Kr6569
b Or
}
/~=[^;]*;ej/{
/~=[^;]*;ej/b Kr656a
b Or
}
/~=[^;]*;ek/b Kr656b
b Or
}
/~=[^;]*;e[ln]/{
/~=[^;]*;el/{
/~=[^;]*;el/b Kr656c
b Or
}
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
/~=[^;]*;f/!b Or
/~=[^;]*;fx/{
/~=[^;]*;fx/b Kr6678
b Or
}
/~=[^;]*;fy/b Kr6679
b Or
}
/~=[^;]*;g/{
/~=[^;]*;g/!b Or
/~=[^;]*;gc/b Kr6763
b Or
}
/~=[^;]*;i/{
/~=[^;]*;i/!b Or
/~=[^;]*;i[bc]/{
/~=[^;]*;ib/{
/~=[^;]*;ib/b Kr6962
b Or
}
/~=[^;]*;ic/b Kr6963
b Or
}
/~=[^;]*;id/{
/~=[^;]*;id/b Kr6964
b Or
}
/~=[^;]*;if/{
/~=[^;]*;if/b Kr6966
b Or
}
/~=[^;]*;iq/b Kr6971
b Or
}
/~=[^;]*;k/!b Or
/~=[^;]*;k[12]/{
/~=[^;]*;k1/{
/~=[^;]*;k1/b Kr6b31
b Or
}
/~=[^;]*;k2/b Kr6b32
b Or
}
/~=[^;]*;k4/{
/~=[^;]*;k4/b Kr6b34
b Or
}
/~=[^;]*;k5/{
/~=[^;]*;k5/b Kr6b35
b Or
}
/~=[^;]*;k6/b Kr6b36
b Or
}
/~=[^;]*;[lmnps]/{
/~=[^;]*;[lm]/{
/~=[^;]*;l/{
/~=[^;]*;l/!b Or
/~=[^;]*;l[124]/{
/~=[^;]*;l1/{
/~=[^;]*;l1/b Kr6c31
b Or
}
/~=[^;]*;l2/{
/~=[^;]*;l2/b Kr6c32
b Or
}
/~=[^;]*;l4/b Kr6c34
b Or
}
/~=[^;]*;l5/{
/~=[^;]*;l5/b Kr6c35
b Or
}
/~=[^;]*;lg/{
/~=[^;]*;lg/b Kr6c67
b Or
}
/~=[^;]*;lh/b Kr6c68
b Or
}
/~=[^;]*;m/!b Or
/~=[^;]*;ml/b Kr6d6c
b Or
}
/~=[^;]*;n/{
/~=[^;]*;n/!b Or
/~=[^;]*;nd/b Kr6e64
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
/~=[^;]*;sC/{
/~=[^;]*;sC/b Kr7343
b Or
}
/~=[^;]*;sm/{
/~=[^;]*;sm/b Kr736d
b Or
}
/~=[^;]*;sn/b Kr736e
b Or
}
/~=[^;]*;[tw]/{
/~=[^;]*;t/{
/~=[^;]*;t/!b Or
/~=[^;]*;t[123456789abcd]/{
/~=[^;]*;t[123456]/{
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
/~=[^;]*;t4/{
/~=[^;]*;t4/b Kr7434
b Or
}
/~=[^;]*;t5/{
/~=[^;]*;t5/b Kr7435
b Or
}
/~=[^;]*;t6/b Kr7436
b Or
}
/~=[^;]*;t[789]/{
/~=[^;]*;t7/{
/~=[^;]*;t7/b Kr7437
b Or
}
/~=[^;]*;t8/{
/~=[^;]*;t8/b Kr7438
b Or
}
/~=[^;]*;t9/b Kr7439
b Or
}
/~=[^;]*;t[ab]/{
/~=[^;]*;ta/{
/~=[^;]*;ta/b Kr7461
b Or
}
/~=[^;]*;tb/b Kr7462
b Or
}
/~=[^;]*;tc/{
/~=[^;]*;tc/b Kr7463
b Or
}
/~=[^;]*;td/b Kr7464
b Or
}
/~=[^;]*;t[efgjklm]/{
/~=[^;]*;t[efg]/{
/~=[^;]*;te/{
/~=[^;]*;te/b Kr7465
b Or
}
/~=[^;]*;tf/{
/~=[^;]*;tf/b Kr7466
b Or
}
/~=[^;]*;tg/b Kr7467
b Or
}
/~=[^;]*;t[jk]/{
/~=[^;]*;tj/{
/~=[^;]*;tj/b Kr746a
b Or
}
/~=[^;]*;tk/b Kr746b
b Or
}
/~=[^;]*;tl/{
/~=[^;]*;tl/b Kr746c
b Or
}
/~=[^;]*;tm/b Kr746d
b Or
}
/~=[^;]*;t[nop]/{
/~=[^;]*;tn/{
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
/~=[^;]*;w/!b Or
/~=[^;]*;w[12]/{
/~=[^;]*;w1/{
/~=[^;]*;w1/b Kr7731
b Or
}
/~=[^;]*;w2/b Kr7732
b Or
}
/~=[^;]*;w4/{
/~=[^;]*;w4/b Kr7734
b Or
}
/~=[^;]*;w5/{
/~=[^;]*;w5/b Kr7735
b Or
}
/~=[^;]*;wx/b Kr7778
b Or
}
/~=[^;]*;x/{
/~=[^;]*;x/!b Or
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
/~=[^;]*;y[01245679]/{
/~=[^;]*;y[0124]/{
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
/~=[^;]*;y4/b Kr7934
b Or
}
/~=[^;]*;y[56]/{
/~=[^;]*;y5/{
/~=[^;]*;y5/b Kr7935
b Or
}
/~=[^;]*;y6/b Kr7936
b Or
}
/~=[^;]*;y7/{
/~=[^;]*;y7/b Kr7937
b Or
}
/~=[^;]*;y9/b Kr7939
b Or
}
/~=[^;]*;y[abcd]/{
/~=[^;]*;y[ab]/{
/~=[^;]*;ya/{
/~=[^;]*;ya/b Kr7961
b Or
}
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
/~F[^;]*;[dil]/{
/~F[^;]*;d/{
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
/~F[^;]*;ie/{
/~F[^;]*;ie/b Kf6965
b Of
}
/~F[^;]*;ip/b Kf6970
b Of
}
/~F[^;]*;l/!b Of
/~F[^;]*;la/{
/~F[^;]*;la/b Kf6c61
b Of
}
/~F[^;]*;lc/b Kf6c63
b Of
}
/~F[^;]*;[tw]/{
/~F[^;]*;t/{
/~F[^;]*;t/!b Of
/~F[^;]*;ty/b Kf7479
b Of
}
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
t top
b end
:Kp4c34
s/~L4|\(N[^|]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\2;L5|\1|\3;/
t top
b end
:Kp5331
s/~S1|\([0-9][0-9]*\)\.\{0,1\}\([0-9u,.]*\)|\([^|;]*\);/~S1|\2|\3(A (A (A List.cons:0 Char (A Char.ofNat +\1 ;/
t top
s/~S1||\([^|;]*\);/~=(A String.ofList \1(A List.nil:0 Char ;/
t top
s/~S1|u\([0-9]*\),\([0-9]*\)\./~NS|\1|192;S3|,\2|/
t top
s/~S1|u\([0-9]*\),\([0-9]*\)|/~NS|\1|192;S3|,\2||/
t top
s/~S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\)\./~NS|\1|224;S3|,\2,\3|/
t top
s/~S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\)|/~NS|\1|224;S3|,\2,\3||/
t top
s/~S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\),\([0-9]*\)\./~NS|\1|240;S3|,\2,\3,\4|/
t top
s/~S1|u\([0-9]*\),\([0-9]*\),\([0-9]*\),\([0-9]*\)|/~NS|\1|240;S3|,\2,\3,\4||/
t top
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
t top
b end
:Kp6463
s/~dcl|[a-z]*|[^|;]*|[^|;]*:\([^:|;]*\)\(:[^:|;]*\)*:\1[:|].*/~REJECT: universe parameter \1 twice/
t top
s/~\(dcl|quot|\)/~en|Eq;\1/
t top
s/~dcl|inductive|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/~fx||\3;dM|\1|\2|/
t top
s/~dcl|axiom|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|;/~pc|\2|\3;sc|ck|n||||\3;dr;ty|\3;ds;ok|{a \1|\2|\3|};/
t top
s/~dcl|def|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{d \1|\2|\3|\4};/
t top
s/~dcl|theorem|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;dp;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
t top
s/~dcl|opaque|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
t top
b end
:Kp6465
s/~decl|bad|\([^|;]*\)|.*/~REJECT: malformed declaration \1/
t top
s/~\(decl|same|\([^|;]*\)|\)/~en|\2;\1/
t top
/{Q}/s/~decl|\([a-z]\)/~dcl|\1/
t top
s/~\(decl|\([a-z]*\)|\([^|;]*\)|\)/~en|\3;\1/
t top
b end
:Kp6475
s/~du|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/~en|\3;du|\1\3\4/
t top
b end
:Kp6564
s/\(@[0-9]*\)~ed|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/\1i~\4sc|in|n||\1 ||\2;ef|\1 |\3;gc|\1 ;/
t bindg
b end
:Kp656e
/~en|/{
H
s/^[^~]*{O \([0-9]*\)}[^~]*~/\1~/
s/;.*/;/
t ns
:ns
#@ENV@
s/~en|\([^|;]*\)|[^;]*;/~en|\1;/
t ns
:nd
/^[0-9]*~F{o /{
/^\([0-9]*\)1[0-9]*~F{o \1[0]/b no
/^\([0-9]*\)2[0-9]*~F{o \1[01]/b no
/^\([0-9]*\)3[0-9]*~F{o \1[012]/b no
/^\([0-9]*\)4[0-9]*~F{o \1[0123]/b no
/^\([0-9]*\)5[0-9]*~F{o \1[01234]/b no
/^\([0-9]*\)6[0-9]*~F{o \1[012345]/b no
/^\([0-9]*\)7[0-9]*~F{o \1[0123456]/b no
/^\([0-9]*\)8[0-9]*~F{o \1[01234567]/b no
/^\([0-9]*\)9[0-9]*~F{o \1[012345678]/b no
s/^[0-9]*~F[^;]*{[adt] \([^|}]*\)|.*/REJECT: \1 is used before it is declared/
:no
}
s/^[0-9]*~//
s/^en|[^;]*;$/F;/
b rst
}
b end
:Kp6571
s/~eq|\([^|;]*\)|\1;/~/
t top
s/~eq|\([^|;]*\)|\([^|;]*\);/~wh|\1;nd;l1|\2;/
t top
b end
:Kp6577
s/~ew|\([^|;]*\)|\1;/~/
t top
s/~ew|!\([^ |;]*\) |!\([^ |;]*\) ;/~le|\1|\2;le|\2|\1;/
t top
s/~ew|\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\) |\1\(:[^ |;]*\) ;/~lq|\2|\3;/
t top
s/~ew|(\([LP]\) \([^|;]*\)|(\1 \([^|;]*\);/~sc|sp|n||||\2;eb|\3;/
t top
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
t top
s/~ew|(L \([^|;]*\)|\(([AJ] [^|;]*\);/~sc|sp|n||||\1;en|\2;/
t top
s/~ew|\([^(][^|;]*\)|(L \([^|;]*\);/~sc|sp|n||||\2;en|\1;/
t top
s/~ew|\(([AJ] [^|;]*\)|(L \([^|;]*\);/~sc|sp|n||||\2;en|\1;/
t top
s/~ew|(A \([^|;]*\)|(A \([^|;]*\);/~sc|sp|n||||\1;ea|\2;!K|xs|(A \1|(A \2;/
t top
s/~ew|\([^|;]*\)|\([^|;]*\);/~xs|\1|\2;/
t top
b end
:Kp6578
/~ex|-/{
H
s/^[^~]*~//
s/;.*/;/
/^ex|-[0-9]*0 /{
/^ex|-[0-9]*00 /b v00
/^ex|-[0-9]*10 /b v10
/^ex|-[0-9]*20 /b v20
/^ex|-[0-9]*30 /b v30
/^ex|-[0-9]*40 /b v40
/^ex|-[0-9]*50 /b v50
/^ex|-[0-9]*60 /b v60
/^ex|-[0-9]*70 /b v70
/^ex|-[0-9]*80 /b v80
/^ex|-[0-9]*90 /b v90
}
/^ex|-[0-9]*1 /{
/^ex|-[0-9]*01 /b v01
/^ex|-[0-9]*11 /b v11
/^ex|-[0-9]*21 /b v21
/^ex|-[0-9]*31 /b v31
/^ex|-[0-9]*41 /b v41
/^ex|-[0-9]*51 /b v51
/^ex|-[0-9]*61 /b v61
/^ex|-[0-9]*71 /b v71
/^ex|-[0-9]*81 /b v81
/^ex|-[0-9]*91 /b v91
}
/^ex|-[0-9]*2 /{
/^ex|-[0-9]*02 /b v02
/^ex|-[0-9]*12 /b v12
/^ex|-[0-9]*22 /b v22
/^ex|-[0-9]*32 /b v32
/^ex|-[0-9]*42 /b v42
/^ex|-[0-9]*52 /b v52
/^ex|-[0-9]*62 /b v62
/^ex|-[0-9]*72 /b v72
/^ex|-[0-9]*82 /b v82
/^ex|-[0-9]*92 /b v92
}
/^ex|-[0-9]*3 /{
/^ex|-[0-9]*03 /b v03
/^ex|-[0-9]*13 /b v13
/^ex|-[0-9]*23 /b v23
/^ex|-[0-9]*33 /b v33
/^ex|-[0-9]*43 /b v43
/^ex|-[0-9]*53 /b v53
/^ex|-[0-9]*63 /b v63
/^ex|-[0-9]*73 /b v73
/^ex|-[0-9]*83 /b v83
/^ex|-[0-9]*93 /b v93
}
/^ex|-[0-9]*4 /{
/^ex|-[0-9]*04 /b v04
/^ex|-[0-9]*14 /b v14
/^ex|-[0-9]*24 /b v24
/^ex|-[0-9]*34 /b v34
/^ex|-[0-9]*44 /b v44
/^ex|-[0-9]*54 /b v54
/^ex|-[0-9]*64 /b v64
/^ex|-[0-9]*74 /b v74
/^ex|-[0-9]*84 /b v84
/^ex|-[0-9]*94 /b v94
}
/^ex|-[0-9]*5 /{
/^ex|-[0-9]*05 /b v05
/^ex|-[0-9]*15 /b v15
/^ex|-[0-9]*25 /b v25
/^ex|-[0-9]*35 /b v35
/^ex|-[0-9]*45 /b v45
/^ex|-[0-9]*55 /b v55
/^ex|-[0-9]*65 /b v65
/^ex|-[0-9]*75 /b v75
/^ex|-[0-9]*85 /b v85
/^ex|-[0-9]*95 /b v95
}
/^ex|-[0-9]*6 /{
/^ex|-[0-9]*06 /b v06
/^ex|-[0-9]*16 /b v16
/^ex|-[0-9]*26 /b v26
/^ex|-[0-9]*36 /b v36
/^ex|-[0-9]*46 /b v46
/^ex|-[0-9]*56 /b v56
/^ex|-[0-9]*66 /b v66
/^ex|-[0-9]*76 /b v76
/^ex|-[0-9]*86 /b v86
/^ex|-[0-9]*96 /b v96
}
/^ex|-[0-9]*7 /{
/^ex|-[0-9]*07 /b v07
/^ex|-[0-9]*17 /b v17
/^ex|-[0-9]*27 /b v27
/^ex|-[0-9]*37 /b v37
/^ex|-[0-9]*47 /b v47
/^ex|-[0-9]*57 /b v57
/^ex|-[0-9]*67 /b v67
/^ex|-[0-9]*77 /b v77
/^ex|-[0-9]*87 /b v87
/^ex|-[0-9]*97 /b v97
}
/^ex|-[0-9]*8 /{
/^ex|-[0-9]*08 /b v08
/^ex|-[0-9]*18 /b v18
/^ex|-[0-9]*28 /b v28
/^ex|-[0-9]*38 /b v38
/^ex|-[0-9]*48 /b v48
/^ex|-[0-9]*58 /b v58
/^ex|-[0-9]*68 /b v68
/^ex|-[0-9]*78 /b v78
/^ex|-[0-9]*88 /b v88
/^ex|-[0-9]*98 /b v98
}
/^ex|-[0-9]*9 /{
/^ex|-[0-9]*09 /b v09
/^ex|-[0-9]*19 /b v19
/^ex|-[0-9]*29 /b v29
/^ex|-[0-9]*39 /b v39
/^ex|-[0-9]*49 /b v49
/^ex|-[0-9]*59 /b v59
/^ex|-[0-9]*69 /b v69
/^ex|-[0-9]*79 /b v79
/^ex|-[0-9]*89 /b v89
/^ex|-[0-9]*99 /b v99
}
b vslow
}
/~ex|/{
H
s/^[^~]*~//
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
b rst
}
b end
:Kp6678
s/~fx|\([^|;]*\)|\([^$[|;-][^$[|;-]*\)/~fx|\1\2|/
t top
s/~fx|\([^|;]*\)|\(\$[A-Za-z_][^ ]* \)/~fx|\1\2|/
t top
s/~fx|\([^|;]*\)|\([$[-][^ ]*\) \([^;]*\);/~ex|\2 ;fy|\1|\3;/
t top
s/~fx|\([^|;]*\)|;/~=\1;/
t top
b end
:Kp6763
/~gc|/{
s/~gc|[^;]*;/~/
b gcut
}
s/~gc|[^;]*;/~/
t top
b end
:Kp6961
s/~ia|(A \([^|]*\)|(A \([^|]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\5;ib|\1|\2|\3|\4|\6;/
t top
s/~ia|(A \([^|]*\)||\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\4;ic|\1|\2|\3|\5;/
t top
s/~ia|[^;]*|\([^|;]*\);/~=\1;/
t top
b end
:Kp6965
s/~\(ie|[^;]*;id|\([^:|;]*\)\)/~en|\2;\1/
t top
b end
:Kp6970
s/~ip|(A \([^|]*\)|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\3;iq|\1|\2|\4|\5;/
t top
s/~\(ip||[^;]*;ix|[^;]*;id|\([^:|;]*\)\)/~en|\2;\1/
t top
b end
:Kp6b33
s/~k3|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\2;k4|\1|\3|\4|\5|\6;/
t top
s/~k3||[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ap||\3|\2|\1;k5|\4;/
t top
b end
:Kp6b37
s/~k7|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\)|\3|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~k3|\7|\5||\6\4 |\7|\8;/
t top
s/~k7|[^;]*;/~X|the major premise has another type;/
t top
b end
:Kp6b6e
s/~kn;\(=[^;]*;\)\{0,1\}id|[^;]*|\([^|;]*\);/~=\2;/
t top
b end
:Kp6c62
s/~lb|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\);/~en|\5;lc|\1|\2|\3;/
t top
s/~lb|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ld|\1||\2|\3;/
t top
b end
:Kp6c64
s/~ld|||\([^;]*\);/~ew|\1;/
t top
s/~ld|[0-9]*||\([^|;]*\)|\([^|;]*\);/~du|\1;nd;l4|\2;/
t top
s/~ld||[0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l2|\1;/
t top
s/~ld|\([0-9]*\)1[0-9]*|\1[0][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)2[0-9]*|\1[01][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)3[0-9]*|\1[012][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)4[0-9]*|\1[0123][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)5[0-9]*|\1[01234][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)6[0-9]*|\1[012345][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)7[0-9]*|\1[0123456][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)8[0-9]*|\1[01234567][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)9[0-9]*|\1[012345678][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\2;nd;l4|\3;/
t top
s/~ld|\([0-9]*\)0[0-9]*|\1[123456789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|\([0-9]*\)1[0-9]*|\1[23456789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|\([0-9]*\)2[0-9]*|\1[3456789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|\([0-9]*\)3[0-9]*|\1[456789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|\([0-9]*\)4[0-9]*|\1[56789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|\([0-9]*\)5[0-9]*|\1[6789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|\([0-9]*\)6[0-9]*|\1[789][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|\([0-9]*\)7[0-9]*|\1[89][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|\([0-9]*\)8[0-9]*|\1[9][0-9]*|\([^|;]*\)|\([^|;]*\);/~du|\3;nd;l2|\2;/
t top
s/~ld|[0-9]*|[0-9]*|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\)|\(\((A \)*\3[: ][^|;]*\);/~ls|\1|\4;!K|lf|\1|\4;/
t top
s/~ld|[0-9]*|[0-9]*|\([^;]*\);/~lf|\1;/
t top
b end
:Kp6c65
s/~\(le[^;]*[|<,]\)0/~\1[_]/
t top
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
s/~\(le|[^;]*\)i<\[\([^]]*\)\],\[\([^]]*+[^]]*\)\]>/~\1[\2 \3]/
t top
s/~\(le|[^;]*\)i<\[[^]]*\],\[_\( _\)*\]>/~\1[_]/
t top
s/~le|\([^;]*i<\[[^]]*\],\[[^]+']*'\([^']*\)'[^;]*\);/~lz|\2|\1;lx|\2|\1;/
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
t top
s/~le|\([^|;]*\)|\([^;]*\);/~X|universe level constraint fails, \1 <= \2;/
t top
b end
:Kp6c66
s/~lf|\([^|;]*\)|\([^|;]*\);/~du|\1;nd;l5|\2;/
t top
b end
:Kp6c71
s/~lq|:\([^:|]*\)\([^|]*\)|:\([^:|]*\)\([^|;]*\);/~le|\1|\3;le|\3|\1;lq|\2|\4;/
t top
s/~lq||;/~/
t top
s/~lq|[^;]*;/~X|wrong number of universe levels;/
t top
b end
:Kp6c73
s/~ls|\([^|;]*\)|\1;/~/
t top
s/~ls|\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\) |\1\(:[^ |;]*\) ;/~lq|\2|\3;/
t top
s/~ls|(A \([^|;]*\)|(A \([^|;]*\);/~sc|sp|n||||\1;lg|\2;/
t top
s/~ls|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
t top
b end
:Kp6c77
s/~lw|\([^|;]*\)|\1;/~/
t top
s/~lw|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^;]*\);/~en|\3;la|\1;/
t top
s/~lw|\([^;]*\);/~lb||\1;/
t top
b end
:Kp6c78
s/~lx|\([^|]*\)|\([^;]*\)'\1'/~lx|\1|\2"\1"+/
t top
s/~lx|[^|]*|/~ly|/
t top
b end
:Kp6c79
s/~ly|\([^;]*\)"/~ly|\1'/
t top
s/~ly|/~le|/
t top
b end
:Kp6c7a
s/~lz|\([^|]*\)|\([^;]*\)'\1'/~lz|\1|\2_/
t top
s/~lz|[^|]*|/~le|/
t top
b end
:Kp6d6b
s/~mk|[PL]||\([^|;]*\);/~=\1;/
t top
b end
:Kp6e7a
s/~\(nz|[^;]*\)'[^';]*'/~\1Z/
t top
s/~\(nz|[^;]*\)0/~\1Z/
t top
s/~\(nz|[^;]*\)s<[NZ]>/~\1N/
t top
s/~\(nz|[^;]*\)m<N,[NZ]>/~\1N/
t top
s/~\(nz|[^;]*\)m<Z,\([NZ]\)>/~\1\2/
t top
s/~\(nz|[^;]*\)i<[NZ],\([NZ]\)>/~\1\2/
t top
s/~nz|\([NZ]\);/~=\1;/
t top
b end
:Kp6f63
s/~oc|\([^ |;]*\) \([^|;]*\)|\([^|;]*\);/~oc|\1|\3;oc|\2|\3;/
t top
s/~oc||[^;]*;/~/
t top
s/~oc|\([^|;]*\)|\([^|;]* \)\{0,1\}\1[ :].*/~REJECT: \1 occurs where it may not/
t top
s/~oc|[^;]*;/~/
t top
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
t top
s/~pu|[^;']*'\([^']*\)'.*/~REJECT: undeclared universe parameter \1/
t top
/~pu|/{
s/~pu|\([^;]*\);/~=\1;/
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
s/\n[^~]*@\([0-9]*\)~/{v -\1|/
x
s/@\([0-9]*\)~[^]*/@\1i~sc|in|n||-\1 ||/
b cinc
}
/~sc|/{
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
b rst
}
b end
:Kp7376
s/~sv|:\([^:|]*\)\([^|;]*\)|\([^;]*\);/~sv|\2|\3:'\1';/
t top
s/~sv||\([^;]*\);/~=\1;/
t top
b end
:Kp7469
s/~t\([iy]\)|\([$[-][^ ]*\) ;/~ex|\2 ;tx|\1;/
t top
s/~\(t[iy]\)|(J \([^ ]*\) \(%i*\) \([^;]*\);/~\1|\4;y1|\2|\3|\4;/
t top
s/~ti|\([^(]\)/~ty|\1/
t top
s/~ti|(A \([^;]*\);/~sc|sp|n||||\1;tj;/
t top
s/~ti|(L \([^;]*\);/~sc|sp|n||||\1;t1;/
t top
s/~ti|(P \([^;]*\);/~sc|sp|n||||\1;t3;/
t top
s/~ti|(Z \([^;]*\);/~sc|sp|n||||\1;t7;/
t top
b end
:Kp7477
s/~tw|i\(i*\)|\([^|;]*\)|(P \([^;]*\);/~sc|sp|n||||\3;tf|\1|\2;/
t top
s/~tw|\*|\([^|;]*\)|(P \([^;]*\);/~sc|sp|n||||\2;tf|*|\1;/
t top
s/~tw|\**|\([^|;]*\)|\([^|;]*\);/~=\1|\2;/
t top
s/~tw|.*/~REJECT: fewer binders than parameters/
t top
b end
:Kp7479
s/~t\([iy]\)|\([$[-][^ ]*\) ;/~ex|\2 ;tx|\1;/
t top
s/~ty|!\([^ |;]*\) ;/~=!s<\1> ;/
t top
s/~ty|+[0-9][0-9]* ;/~=Nat ;/
t top
s/~ty|"[0-9u,.]* ;/~=String ;/
t top
/~ty|@/{
H
s/^[^~]*~//
s/;.*/;/
/^ty|@[0-9]*0 /{
/^ty|@[0-9]*00 /b x00
/^ty|@[0-9]*10 /b x10
/^ty|@[0-9]*20 /b x20
/^ty|@[0-9]*30 /b x30
/^ty|@[0-9]*40 /b x40
/^ty|@[0-9]*50 /b x50
/^ty|@[0-9]*60 /b x60
/^ty|@[0-9]*70 /b x70
/^ty|@[0-9]*80 /b x80
/^ty|@[0-9]*90 /b x90
}
/^ty|@[0-9]*1 /{
/^ty|@[0-9]*01 /b x01
/^ty|@[0-9]*11 /b x11
/^ty|@[0-9]*21 /b x21
/^ty|@[0-9]*31 /b x31
/^ty|@[0-9]*41 /b x41
/^ty|@[0-9]*51 /b x51
/^ty|@[0-9]*61 /b x61
/^ty|@[0-9]*71 /b x71
/^ty|@[0-9]*81 /b x81
/^ty|@[0-9]*91 /b x91
}
/^ty|@[0-9]*2 /{
/^ty|@[0-9]*02 /b x02
/^ty|@[0-9]*12 /b x12
/^ty|@[0-9]*22 /b x22
/^ty|@[0-9]*32 /b x32
/^ty|@[0-9]*42 /b x42
/^ty|@[0-9]*52 /b x52
/^ty|@[0-9]*62 /b x62
/^ty|@[0-9]*72 /b x72
/^ty|@[0-9]*82 /b x82
/^ty|@[0-9]*92 /b x92
}
/^ty|@[0-9]*3 /{
/^ty|@[0-9]*03 /b x03
/^ty|@[0-9]*13 /b x13
/^ty|@[0-9]*23 /b x23
/^ty|@[0-9]*33 /b x33
/^ty|@[0-9]*43 /b x43
/^ty|@[0-9]*53 /b x53
/^ty|@[0-9]*63 /b x63
/^ty|@[0-9]*73 /b x73
/^ty|@[0-9]*83 /b x83
/^ty|@[0-9]*93 /b x93
}
/^ty|@[0-9]*4 /{
/^ty|@[0-9]*04 /b x04
/^ty|@[0-9]*14 /b x14
/^ty|@[0-9]*24 /b x24
/^ty|@[0-9]*34 /b x34
/^ty|@[0-9]*44 /b x44
/^ty|@[0-9]*54 /b x54
/^ty|@[0-9]*64 /b x64
/^ty|@[0-9]*74 /b x74
/^ty|@[0-9]*84 /b x84
/^ty|@[0-9]*94 /b x94
}
/^ty|@[0-9]*5 /{
/^ty|@[0-9]*05 /b x05
/^ty|@[0-9]*15 /b x15
/^ty|@[0-9]*25 /b x25
/^ty|@[0-9]*35 /b x35
/^ty|@[0-9]*45 /b x45
/^ty|@[0-9]*55 /b x55
/^ty|@[0-9]*65 /b x65
/^ty|@[0-9]*75 /b x75
/^ty|@[0-9]*85 /b x85
/^ty|@[0-9]*95 /b x95
}
/^ty|@[0-9]*6 /{
/^ty|@[0-9]*06 /b x06
/^ty|@[0-9]*16 /b x16
/^ty|@[0-9]*26 /b x26
/^ty|@[0-9]*36 /b x36
/^ty|@[0-9]*46 /b x46
/^ty|@[0-9]*56 /b x56
/^ty|@[0-9]*66 /b x66
/^ty|@[0-9]*76 /b x76
/^ty|@[0-9]*86 /b x86
/^ty|@[0-9]*96 /b x96
}
/^ty|@[0-9]*7 /{
/^ty|@[0-9]*07 /b x07
/^ty|@[0-9]*17 /b x17
/^ty|@[0-9]*27 /b x27
/^ty|@[0-9]*37 /b x37
/^ty|@[0-9]*47 /b x47
/^ty|@[0-9]*57 /b x57
/^ty|@[0-9]*67 /b x67
/^ty|@[0-9]*77 /b x77
/^ty|@[0-9]*87 /b x87
/^ty|@[0-9]*97 /b x97
}
/^ty|@[0-9]*8 /{
/^ty|@[0-9]*08 /b x08
/^ty|@[0-9]*18 /b x18
/^ty|@[0-9]*28 /b x28
/^ty|@[0-9]*38 /b x38
/^ty|@[0-9]*48 /b x48
/^ty|@[0-9]*58 /b x58
/^ty|@[0-9]*68 /b x68
/^ty|@[0-9]*78 /b x78
/^ty|@[0-9]*88 /b x88
/^ty|@[0-9]*98 /b x98
}
/^ty|@[0-9]*9 /{
/^ty|@[0-9]*09 /b x09
/^ty|@[0-9]*19 /b x19
/^ty|@[0-9]*29 /b x29
/^ty|@[0-9]*39 /b x39
/^ty|@[0-9]*49 /b x49
/^ty|@[0-9]*59 /b x59
/^ty|@[0-9]*69 /b x69
/^ty|@[0-9]*79 /b x79
/^ty|@[0-9]*89 /b x89
/^ty|@[0-9]*99 /b x99
}
b xslow
}
s/~\(ty|\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)* ;\)/~en|\2;\1/
t top
s/~ty|\([^ (|;][^ |;]*\) ;.*/~REJECT: unknown constant \1/
t top
s/~ty|(A \([^;]*\);/~sc|sp|n||||\1;ta;/
t top
s/~\(t[iy]\)|(J \([^ ]*\) \(%i*\) \([^;]*\);/~\1|\4;y1|\2|\3|\4;/
t top
s/~ty|(L \([^;]*\);/~sc|sp|n||||\1;tl;/
t top
s/~ty|(P \([^;]*\);/~sc|sp|n||||\1;pa;/
t top
s/~ty|(Z \([^;]*\);/~sc|sp|n||||\1;za;/
t top
b end
:Kp7569
s/~\(ui|[^|]*|[^|']*\)'/~\1^/
t top
s/~\(ui|\([^|]*[^|]\)|\([^|]*\)|[^;]*[$[]:[0-9]*\)\([= ]\)/~\1\\\2\\\3\4/
t top
s/~ui|:\([^:|]*\)\(\(:[^:|]*\)*\)|:\([^:|]*\)\(\(:[^:|]*\)*\)|\([^;]*\)'\1'/~ui|:\1\2|:\4\5|\7\4/
t top
s/~ui|:[^:|]*\([^|]*\)|:[^:|]*\([^|]*\)|/~ui|\1|\2|/
t top
/~ui|||/{
s/~ui|||\([^;]*\);/~=\1;/
y/^/'/
b top
}
s/~ui|.*/~REJECT: wrong number of universe levels/
t top
b end
:Kp7733
s/~\(w3|[^|;]*\)%i/~\1(A %/
t top
s/~w3|\([^|;]*\)%|/~w3|\1|/
t top
s/~w3|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\2;w4|\1|\3;/
t top
s/~w3||\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~sc|sp|n||||\1;w5|\2|\3;/
t top
b end
:Kp7744
s/~\(w[hD]\)|\(\((A \)*\)\([$[-][^ ]*\) \([^;]*\);/~ex|\4 ;wx|\1|\2|\5;/
t top
s/~\(w[hD]|\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/~en|\3;\1\3\4/
t top
s/~w[hD]|\([^;]*\);/~=\1;/
t top
b end
:Kp7768
s/~\(w[hD]\)|\(\((A \)*\)\([$[-][^ ]*\) \([^;]*\);/~ex|\4 ;wx|\1|\2|\5;/
t top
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
s/~wh|(A Nat.log2 \([^;]*\);/~wh|\1;L9|(A Nat.log2 \1;/
t top
s/~wh|\(\((A \)*\)(A (L \([^;]*\);/~sc|sp|n||||\3;bt|\1;/
t top
s/~wh|\(\((A \)*\)(Z \([^;]*\);/~sc|sp|n||||\3;zt|\1;/
t top
s/~\(w[hD]|\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/~en|\3;\1\3\4/
t top
s/~wh|\(\((A \)*\)(J \([^ ]*\) \(%i*\) \([^;]*\);/~sc|sp|n||||\5;w1|\1|\3|\4;/
t top
s/~w[hD]|\([^;]*\);/~=\1;/
t top
b end
:Kp7861
s/~xa|\([^|;]*\)|\([^|;]*\);/~ti|\1;xb|\1|\2;/
t top
b end
:Kp7870
s/~\(xp|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([^|;]*\)|\)/~en|\4;\1/
t top
s/~xp|/~xq|/
t top
b end
:Kp7871
s/~\(xq|\([^|;]*\)|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([^|;]*\);\)/~en|\5;\1/
t top
s/~xq|/~xa|/
t top
b end
:Kp7873
s/~xs|\([^|;]*\)|\([^|;]*\);/~ti|\1;ei|\1|\2;/
t top
b end
:Kp7874
s/~xt|\([^|;]*\)|\1\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ti|\1\2\3 \4;xu|\5;xv|\7|\4|\5|\6|%;/
t top
s/~xt|[^|;]*|\([^|;]*\)|\([^|;]*\)|[^;]*;/~xa|\1|\2;/
t top
b end
:Kp7876
s/~xv|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\2;xx|\1|\3;/
t top
s/~xv|||[^;]*;/~/
t top
s/~xv||\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\1;xy|\2;/
t top
b end
:Kp7933
s/~\(y3|\([^|;]*\)|\)/~en|\2;\1/
t top
b end
:Kp7938
s/~y8|\([^|;]*\)|\([^;]*\);/~wh|\1;y2|\2;/
t top
b end
:Kr4c30
s/~=\([0-9][0-9]*\);L0;/~=(A Nat.succ +\1 ;/
t top
b end
:Kr4c31
s/~=+\([0-9]*\) ;L1|[^;]*;/~Na|\1|1;L8;/
t top
s/~=Nat\.zero ;L1|[^;]*;/~=+1 ;/
t top
s/~=[^;]*;L1|\([^;]*\);/~=\1;/
t top
b end
:Kr4c35
s/~=\([^|;]*\)|\([^|;]*\);L5|\([^|;]*\)|\([^|;]*\);/~wh|\1;L6|\3|\2|\4;/
t top
b end
:Kr4c36
s/~=Nat\.zero ;L6|/~=+0 ;L6|/
t top
s/~=+\([0-9]*\) ;L6|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~wh|\3;L7|\2|\1|\4;/
t top
s/~=[^;]*;L6|[^|;]*|[^|;]*|\([^|;]*\);/~wD|\1;/
t top
b end
:Kr4c37
s/~=Nat\.zero ;L7|/~=+0 ;L7|/
t top
s/~=+\([0-9]*\) ;L7|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~\2|\3|\1;L8;/
t top
s/~=[^;]*;L7|[^|;]*|[^|;]*|\([^|;]*\);/~wD|\1;/
t top
b end
:Kr4c38
s/~=\([0-9][0-9]*\);L8;/~=+\1 ;/
t top
s/~=T;L8;/~=Bool.true ;/
t top
s/~=F;L8;/~=Bool.false ;/
t top
b end
:Kr4c39
s/~=+\([0-9]*\) ;L9|[^;]*;/~NO|\1;L8;/
t top
s/~=Nat\.zero ;L9|[^;]*;/~=+0 ;/
t top
s/~=[^;]*;L9|\([^;]*\);/~wD|\1;/
t top
b end
:Kr5333
s/~=\([0-9]*\);S3|,\([0-9]*\)\([^|;]*\)|/~Nm|\1|64;S4|\2|\3|/
t top
s/~=\([0-9]*\);S3||\([^|;]*\)|/~S1|\1.\2|/
t top
b end
:Kr5334
s/~=\([0-9]*\);S4|\([0-9]*\)|/~NS|\2|128;S5|\1|/
t top
b end
:Kr5335
s/~=\([0-9]*\);S5|\([0-9]*\)|/~Na|\2|\1;S3|/
t top
b end
:Kr6261
s/~=\([^|;]*\)|\([^|;]*\);ba|\([^|;]*\)|\([^|;]*\);/~sc|in|n||\1||\4;bw|\3|\2;/
t top
b end
:Kr6262
s/~=\([^|;]*\)|\([^|;]*\);bb|\([^|;]*\);/~sc|sp|n||||\2;ba|\3|\1;/
t top
b end
:Kr6274
s/~=[^|;]*|\([^|;]*\);bt|\([^|;]*\);/~sc|sp|n||||\1;bb|\2;/
t top
b end
:Kr6277
s/~=\([^|;]*\);bw|\([^|;]*\)|\([^|;]*\);/~wh|\2\1\3;/
t top
b end
:Kr644d
s/~=\([^|;]*\);dM|\([^|;]*\)|\([^|;]*\)|/~dN|\2|\3|\1|/
t top
b end
:Kr6470
s/~=\([^|;]*\);dp;/~wh|\1;dq;/
t top
b end
:Kr6471
s/~=!\([^ |;]*\) ;dq;/~le|\1|0;/
t top
s/~=\([^|;]*\);dq;.*/~REJECT: a theorem must state a proposition, its type is `\1`/
t top
b end
:Kr6472
s/~=[^;]*;dr;/~/
t top
b end
:Kr6473
s/~=\([^|;]*\);ds;/~wh|\1;dt;/
t top
b end
:Kr6474
s/~=![^ |;]* ;dt;/~/
t top
s/~=\([^|;]*\);dt;.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr6476
s/~=\([^|;]*\);dv|\([^|;]*\);/~eq|\1|\2;/
t top
b end
:Kr6477
s/~=\([^|;]*\);dw|\([^|;]*\)|\([^|;]*\);/~wh|\2\1\3;/
t top
b end
:Kr6531
s/~=\([^|;]*\);e1|\([^|;]*\);/~wh|\2;e2|\1;/
t top
b end
:Kr6532
s/~=\([^|;]*\);e2|\([^|;]*\);/~ew|\2|\1;/
t top
b end
:Kr6561
s/~=\([^|;]*\)|\([^|;]*\);ea|\([^|;]*\);/~sc|sp|n||||\3;eh|\1|\2;/
t top
b end
:Kr6562
s/~=\([^|;]*\)|\([^|;]*\);eb|\([^|;]*\);/~sc|sp|n||||\3;ec|\1|\2;/
t top
b end
:Kr6563
s/~=\([^|;]*\)|\([^|;]*\);ec|\([^|;]*\)|\([^|;]*\);/~eq|\3|\1;ed|\4|\2|\3;/
t top
b end
:Kr6566
s/~=\([^|;]*\);ef|\([^|;]*\)|\([^|;]*\);/~sc|in|n||\2||\3;eg|\1;/
t top
b end
:Kr6567
s/~=\([^|;]*\);eg|\([^|;]*\);/~eq|\2|\1;/
t top
b end
:Kr6568
s/~=\([^|;]*\)|\([^|;]*\);eh|\([^|;]*\)|\([^|;]*\);/~eq|\3|\1;eq|\4|\2;/
t top
b end
:Kr6569
s/~=!\([^;]*\);ei|\([^|;]*\)|\([^|;]*\);/~xp|\2|\3;/
t top
s/~=\([^|;]*\);ei|\([^|;]*\)|\([^|;]*\);/~ti|\1;ej|\1|\2|\3;/
t top
b end
:Kr656a
s/~=\([^|;]*\);ej|/~wh|\1;ek|/
t top
b end
:Kr656b
s/~=!0 ;ek|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ti|\3;el|\1;/
t top
s/~=[^;]*;ek|[^|;]*|\([^|;]*\)|\([^|;]*\);/~xp|\1|\2;/
t top
b end
:Kr656c
s/~=\([^|;]*\);el|\([^|;]*\);/~eq|\2|\1;/
t top
b end
:Kr656e
s/~=\([^|;]*\)|\([^|;]*\);en|\([^|;]*\);/~eq|(L \1\2|(L \1(A \3# ;/
t top
b end
:Kr6578
s/~=\([^|;]*\);ex|\([^|;]*\);/~eq|\1|\2;/
t top
b end
:Kr6579
s/~=\([^|;]*\);ey|\([^|;]*\);/~ew|\1|\2;/
t top
b end
:Kr6678
s/~=\([^|;]*\);fx;/~fx||\1;/
t top
b end
:Kr6679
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
:Kr6962
s/~=\([^|;]*\)|\([^|;]*\);ib|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ia|\3|\4|\5|\6\1|\2|\7;/
t top
b end
:Kr6963
s/~=\([^|;]*\)|\([^|;]*\);ic|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~wh|\1;id|\4|\3|\5|\2|\6;/
t top
b end
:Kr6964
s/~=+0 ;id|/~=Nat.zero ;id|/
t top
s/~=+\([0-9]*\) ;id|/~NS|\1|1;L0;id|/
t top
s/~="\([0-9u,.]*\) ;id|/~S1|\1|;id|/
t top
s/~\(=\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ][^;]*\);id|\([^:|;]*\)\)/~en|\6|\4;\1/
t top
s/~\(=\([^;]*\);id|\([^:|;]*\)\)/~en|\3;\1/
t top
b end
:Kr6966
s/~=\([^|;]*\);if|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);id|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/~wh|\5\4\2\1\6\3\7;/
t top
b end
:Kr6971
s/~=[^|;]*|\([^|;]*\);iq|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ip|\2|\3|\1|\4|\5;/
t top
b end
:Kr6b31
s/~=\([^|;]*\);k1|/~wh|\1;k2|/
t top
b end
:Kr6b32
s/~=\([^|;]*\);k2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~k7|\1|\2|\3|\4|\1;/
t top
b end
:Kr6b34
s/~=\([^|;]*\)|\([^|;]*\);k4|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~k3|\3|\2|\4\1|\5|\6|\7;/
t top
b end
:Kr6b35
s/~=\([^|;]*\);k5|\([^|;]*\);/~ti|\1;k6|\1|\2;/
t top
b end
:Kr6b36
s/~=\([^|;]*\);k6|\([^|;]*\)|\([^|;]*\);!K|kn;/~eq|\1|\3;!K|kn;=\2;/
t top
b end
:Kr6c31
s/~=\([^|;]*\);l1|\([^|;]*\);/~wh|\2;nd;l2|\1;/
t top
b end
:Kr6c32
s/~=\([^|;]*\);l2|\([^|;]*\);/~lw|\2|\1;/
t top
b end
:Kr6c34
s/~=\([^|;]*\);l4|\([^|;]*\);/~lw|\1|\2;/
t top
b end
:Kr6c35
s/~=\([^|;]*\);l5|\([^|;]*\);/~du|\2;nd;l2|\1;/
t top
b end
:Kr6c67
s/~=\([^|;]*\)|\([^|;]*\);lg|\([^|;]*\);/~sc|sp|n||||\3;lh|\1|\2;/
t top
b end
:Kr6c68
s/~=\([^|;]*\)|\([^|;]*\);lh|\([^|;]*\)|\([^|;]*\);/~ls|\3|\1;eq|\4|\2;/
t top
b end
:Kr6d6c
s/~=\([^|;]*\);ml|\([PL]\)|\([^|;]*\)|\([^|;]*\);/~mk|\2|\3|(\2 \4\1;/
t top
b end
:Kr6e64
s/~\(=[^;]*;\)nd;/~\1/
t top
b end
:Kr7061
s/~=\([^|;]*\)|\([^|;]*\);pa;/~ty|\1;pb|\1|\2;/
t top
b end
:Kr7062
s/~=\([^|;]*\);pb|/~wh|\1;pc|/
t top
b end
:Kr7063
s/\(@[0-9]*\)~=!\([^ |;]*\) ;pc|\([^|;]*\)|\([^|;]*\);/\1i~\3sc|in|n||\1 ||\4;pd|\2;gc|\1 ;/
t bindg
s/~=\([^|;]*\);pc|.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr7064
s/~=\([^|;]*\);pd|/~ty|\1;pe|/
t top
b end
:Kr7065
s/~=\([^|;]*\);pe|/~wh|\1;pf|/
t top
b end
:Kr7066
s/~=!\([^ |;]*\) ;pf|\([^|;]*\);/~=!i<\2,\1> ;/
t top
s/~=\([^|;]*\);pf|.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr7343
s/~=\([^;]*\);sC|\([^;]*|\)\([^|;]*\);/~sc|\2\1\3;/
t top
b end
:Kr736d
s/~=\([^;]*\);sm|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ui|\2|\1|\3;sn|\4;/
t top
b end
:Kr736e
s/~=\([^|;]*\);sn|\([^|;]*\);/~eq|\1|\2;ok|;/
t top
b end
:Kr7431
s/\(@[0-9]*\)~=\([^|;]*\)|\([^|;]*\);t1;/\1i~\2sc|in|n||\1 ||\3;t2|\2|\1 ;/
t bind
b end
:Kr7432
s/~=\([^|;]*\);t2|\([^|;]*\)|\([^|;]*\);/~ti|\1;tp|\2|\3;/
t top
b end
:Kr7433
s/~=\([^|;]*\)|\([^|;]*\);t3;/~ti|\1;t4|\1|\2;/
t top
b end
:Kr7434
s/~=\([^|;]*\);t4|/~wh|\1;t5|/
t top
b end
:Kr7435
s/\(@[0-9]*\)~=!\([^ |;]*\) ;t5|\([^|;]*\)|\([^|;]*\);/\1i~\3sc|in|n||\1 ||\4;t6|\2;gc|\1 ;/
t bindg
b end
:Kr7436
s/~=\([^|;]*\);t6|/~ti|\1;pe|/
t top
b end
:Kr7437
s/~=[^|;]*|\([^|;]*\);t7;/~sc|sp|n||||\1;t8;/
t top
b end
:Kr7438
s/~=\([^|;]*\)|\([^|;]*\);t8;/~sc|in|n||\1||\2;t9;/
t top
b end
:Kr7439
s/~=\([^|;]*\);t9;/~ti|\1;/
t top
b end
:Kr7461
s/~=\([^|;]*\)|\([^|;]*\);ta;/~ty|\1;tb|\2;/
t top
b end
:Kr7462
s/~=\([^|;]*\);tb|/~wh|\1;tc|/
t top
b end
:Kr7463
s/~=(P \([^|;]*\);tc|\([^|;]*\);/~sc|sp|n||||\1;td|\2;/
t top
s/~=\([^|;]*\);tc|.*/~REJECT: function expected, its type is `\1`/
t top
b end
:Kr7464
s/~=\([^|;]*\)|\([^|;]*\);td|\([^|;]*\);/~ty|\3;te|\1|\2|\3;/
t top
b end
:Kr7465
s/~=\([^|;]*\);te|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~eq|\1|\2;sc|in|n||\4||\3;/
t top
b end
:Kr7466
s/\(@[0-9]*\)~=\([^|;]*\)|\([^|;]*\);tf|\([^|;]*\)|\([^|;]*\);/\1i~\2sc|in|n||\1 ||\3;tg|\4|\5\1 ;/
t bind
b end
:Kr7467
s/~=\([^|;]*\);tg|\([^|;]*\)|\([^|;]*\);/~tw|\2|\3|\1;/
t top
b end
:Kr746a
s/~=\([^|;]*\)|\([^|;]*\);tj;/~ti|\1;tk|\2;/
t top
b end
:Kr746b
s/~=\([^|;]*\);tk|/~wh|\1;tu|/
t top
b end
:Kr746c
s/~=\([^|;]*\)|\([^|;]*\);tl;/~ty|\1;tm|\1|\2;/
t top
b end
:Kr746d
s/~=\([^|;]*\);tm|/~wh|\1;tn|/
t top
b end
:Kr746e
s/\(@[0-9]*\)~=![^ |;]* ;tn|\([^|;]*\)|\([^|;]*\);/\1i~\2sc|in|n||\1 ||\3;to|\2|\1 ;/
t bindg
s/~=\([^|;]*\);tn|.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr746f
s/~=\([^|;]*\);to|\([^|;]*\)|\([^|;]*\);/~ty|\1;tp|\2|\3;/
t top
b end
:Kr7470
s/~=\([^|;]*\);tp|\([^|;]*\)|\([^|;]*\);/~sc|ab|n||\3||\1;tq|\2;gc|\3;/
t top
b end
:Kr7471
s/~=\([^|;]*\);tq|\([^|;]*\);/~=(P \2\1;/
t top
b end
:Kr7475
s/~=(P \([^|;]*\);tu|\([^|;]*\);/~sc|sp|n||||\1;tv|\2;/
t top
b end
:Kr7476
s/~=[^|;]*|\([^|;]*\);tv|\([^|;]*\);/~sc|in|n||\2||\1;/
t top
b end
:Kr7478
s/~=\([^;]*\);tx|\([iy]\);/~t\2|\1;/
t top
b end
:Kr7731
s/~=\([^|;]*\)|\([^|;]*\);w1|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~wh|\1;w2|\3|\4|\5|\2;/
t top
b end
:Kr7732
s/~="\([0-9u,.]*\) ;w2|/~S1|\1|;w2|/
t top
s/~\(=[^;]*;w2|[^|;]*|\([^|;]*\)|\)/~en|\2;\1/
t top
b end
:Kr7734
s/~=[^|;]*|\([^|;]*\);w4|\([^|;]*\)|\([^;]*\);/~w3|\2|\1|\3;/
t top
b end
:Kr7735
s/~=\([^|;]*\)|[^|;]*;w5|\([^|;]*\)|\([^|;]*\);/~wh|\2\1\3;/
t top
b end
:Kr7778
s/~=\([^;]*\);wx|\(w[hD]\)|\([^|;]*\)|\([^;]*\);/~\2|\3\1\4;/
t top
b end
:Kr7862
s/~=\([^|;]*\);xb|/~wh|\1;xc|/
t top
b end
:Kr7863
s/~\(=\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[^|;]*;xc|\)/~en|\4;\1/
t top
s/~=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
t top
b end
:Kr7875
s/~=\([^|;]*\);xu|\([^|;]*\);/~ti|\2;xw|\1;/
t top
b end
:Kr7877
s/~=\([^|;]*\);xw|\([^|;]*\);/~eq|\2|\1;/
t top
b end
:Kr7878
s/~=[^|;]*|\([^|;]*\);xx|\([^|;]*\)|\([^;]*\);/~xv|\2|\1|\3;/
t top
b end
:Kr7879
s/~=\([^|;]*\)|\([^|;]*\);xy|\([^|;]*\)|\([^|;]*\)|\(%i*\);/~eq|\1|(J \4 \5 \3;xv||\2|\3|\4|\5i;/
t top
b end
:Kr7930
s/~=\([^|;]*\);y0|/~wh|\1;y9|/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7931
s/~=\([^|;]*\);y1|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ti|\1;y0|\1|\2|\3|\4;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7932
s/~\(=[^;]*;y2|\([^|;]*\)|\)/~en|\2;\1/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7934
s/~=\([^|;]*\);y4|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\3;y5|\1|\2|\4;/
t top
s/~=\([^|;]*\);y4||[^|;]*|\([^;]*\);/~wh|\1;ya|\2|%;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7935
s/~=\([^|;]*\)|\([^|;]*\);y5|\([^|;]*\)|\([^|;]*\)|\([^;]*\);/~wh|\3;y6|\1|\4|\2|\5;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7936
s/~=(P \([^|;]*\);y6|\([^|;]*\)|\([^;]*\);/~sc|sp|n||||\1;y7|\2|\3;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7937
s/~=[^|;]*|\([^|;]*\);y7|\([^|;]*\)|\([^;]*\);/~sc|in|n||\2||\1;y4|\3;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7939
s/~=!0 ;y9|\([^;]*\);/~y8|\1|P;/
t top
s/~=[^;]*;y9|\([^;]*\);/~y8|\1|N;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7961
s/~=(P \([^|;]*\);ya|[^|;]*|\(%i*\)|[^|;]*|\([PN]\)|\2;/~sc|sp|n||||\1;yb|\3;/
t top
s/~=(P \([^|;]*\);ya|\([^;]*\);/~sc|sp|n||||\1;ye|\2;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7962
s/~=\([^|;]*\)|[^|;]*;yb|N;/~=\1;/
t top
s/~=\([^|;]*\)|[^|;]*;yb|P;/~ti|\1;yc|\1;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7963
s/~=\([^|;]*\);yc|/~wh|\1;yd|/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7964
s/~=!0 ;yd|\([^|;]*\);/~=\1;/
t top
s/~=[^;]*;yd|.*/~REJECT: projection of a proposition to a non-proposition/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7965
s/~=\([^|;]*\)|\([^|;]*\);ye|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|N|\([^|;]*\);/~sc|in|n||(J \3 \6 \5||\2;yg|\3|\4|\5|N|\6;/
t top
s/~=\([^|;]*\)|\([^|;]*\);ye|\([^;]*\);/~ti|\1;yh|\2|\3;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7967
s/~=\([^|;]*\);yg|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(%i*\);/~wh|\1;ya|\2|\3|\4|\5|\6i;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7968
s/~=\([^|;]*\);yh|/~wh|\1;yi|/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7969
s/~=!0 ;yi|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|P|\([^|;]*\);/~sc|in|n||(J \2 \5 \4||\1;yg|\2|\3|\4|P|\5;/
t top
s/~=[^;]*;yi|\([^|;]*\)|\([^;]*\);/~sc|in|n||? ||\1;yj|\2;/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr796a
s/~=[^;]*? [^;]*;yj|.*/~REJECT: projection depends on a field that is not a proof/
t top
s/~=\([^|;]*\);yj|/~=\1;yg|/
t top
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Kr7a61
s/~=\([^|;]*\)|\([^|;]*\);za;/~sc|sp|n||||\2;zc|\1;/
t top
b end
:Kr7a62
s/~=\([^|;]*\)|\([^|;]*\);zb|\([^|;]*\)|\([^|;]*\);/~sc|in|n||\4||\1;bw|\3|\2;/
t top
b end
:Kr7a63
s/~=\([^|;]*\)|\([^|;]*\);zc|\([^|;]*\);/~ty|\3;zd|\3|\1|\2;/
t top
b end
:Kr7a64
s/~=\([^|;]*\);zd|/~wh|\1;ze|/
t top
b end
:Kr7a65
s/~=![^ |;]* ;ze|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ty|\2;zf|\1|\2|\3;/
t top
s/~=\([^|;]*\);ze|.*/~REJECT: type expected, got `\1`/
t top
b end
:Kr7a66
s/~=\([^|;]*\);zf|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~eq|\1|\2;sc|in|n||\3||\4;zg;/
t top
b end
:Kr7a67
s/~=\([^|;]*\);zg;/~ty|\1;/
t top
b end
:Kr7a74
s/~=[^|;]*|\([^|;]*\);zt|\([^|;]*\);/~sc|sp|n||||\1;zv|\2;/
t top
b end
:Kr7a76
s/~=\([^|;]*\)|\([^|;]*\);zv|\([^|;]*\);/~sc|sp|n||||\2;zb|\3|\1;/
t top
b end
:Kf6463
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
s/~F[^;]*;dcl|quot|.*/~REJECT: quotients need Lean's Eq and Eq.refl first/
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
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf6475
s/~F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;du|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ui|\2|\6|\3;dw|\4|\7;/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf6965
s/~F[^;]*{R \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;ie|\([^;]*\);id|\1\([:|][^;]*\);/~ip|\3|\4;ix|\2;id|\1\5;/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf6970
s/~F[^;]*{a \([^|}]*\)|\([^|}]*\)|[^;]*;ip||\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);ix|\([^|;]*\);id|\1\([:|][^;]*\);/~ui|\2|\6|\5;if|\3|\4|\7;id|\1\8;/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf6c61
s/~F[^;]*{h \([0-9]*\)}{d \([^|}]*\)|[^;]*;la|\(\((A \)*\2[: ][^;]*\);/~lb|\1|\3;/
t top
s/~F[^;]*{d \([^|}]*\)|[^;]*;la|\(\((A \)*\1[: ][^;]*\);/~lb|000000|\2;/
t top
s/~F[^;]*;la|\([^;]*\);/~lb||\1;/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf6c63
s/~F[^;]*{h \([0-9]*\)}{d \([^|}]*\)|[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\2[: ][^|;]*\);/~ld|\3|\1|\4|\5;/
t top
s/~F[^;]*{d \([^|}]*\)|[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\1[: ][^|;]*\);/~ld|\2|000000|\3|\4;/
t top
s/~F[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~ld|\1||\2|\3;/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf7479
s/~F[^;]*{[adt] \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;ty|\1\(:[^ |;]*\)* ;/~ui|\2|\4|\3;/
t top
s/~F[^;]*;ty|\([^ |;]*\) ;.*/~REJECT: unknown constant \1/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf7744
s/~F[^;]*{d \([^|}]*\)|[^;]*;w[hD]|\(\((A \)*\1[: ][^;]*\);nd;/~=\2;/
t top
s/~F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;w[hD]|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ui|\2|\6|\3;dw|\4|\7;/
t top
s/~F[^;]*;w[hD]|\([^;]*\);/~=\1;/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf7768
s/~F[^;]*{R \([^|}]*\)|\([^|}]*\)|[^;]*;wh|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ia|\3|\2|\1\5||\6|\3\1\5 \6;/
t top
s/~F[^;]*{d \([^|}]*\)|[^;]*;w[hD]|\(\((A \)*\1[: ][^;]*\);nd;/~=\2;/
t top
s/~F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;w[hD]|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/~ui|\2|\6|\3;dw|\4|\7;/
t top
s/~F[^;]*;w[hD]|\([^;]*\);/~=\1;/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf7870
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xp|\(\((A \)*\)\2\([: ][^|;]*\)|\([^|;]*\);/~xt|\3\4|\5\2\7|\8|\1|\3;/
t top
s/~F[^;]*;xp|/~xq|/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf7871
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xq|\([^|;]*\)|\(\((A \)*\)\2\([: ][^|;]*\);/~xt|\3\4|\6\2\8|\5|\1|\3;/
t top
s/~F[^;]*;xq|/~xa|/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:Kf7933
s/~F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;y3|\1|\([^|;]*\)|\([^;]*\);/~ui|\2|\4|\3;y4|\5;/
t top
s/~F[^;]*;y3|.*/~REJECT: a structure without its constructor/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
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
b rst
}
b end
:Or
s/~=[^;]*;y[a-z]|.*/~REJECT: projection of a field the structure does not have/
t top
b end
:Of
s/~F[^;]*{r \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;=\(\((A \)*\)\2\(:[^ |;]*\)* \([^|;]*\);id|\1\(:[^|;]*\)*|/~ie|\4|\7|\3|\8;id|\1\8|/
t top
s/~F[^;]*{R \([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*{K \1|\([^|}]*\)|\([^}]*\)}[^;]*;=\([^;]*\);id|\1\([^;]*\);/~ti|\5;k1|\3|\4|\2;!K|kn;id|\1\6;/
t top
s/~F[^;]*;=[^;]*;id|[^;]*|\([^|;]*\);/~=\1;/
t top
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\((A \)*\2\(:[^ |;]*\)* \([^|;]*\);w2|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/~w3|\3\8|\6|\7|\9;/
t top
s/~F[^;]*;=\([^|;]*\);w2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/~=\2(J \3 \4 \1\5;/
t top
s/~F[^;]*{S \([^|}]*\)|[^|}]*|[^|}]*|}[^;]*;=\(\((A \)*\1[: ][^|;]*\);xc|\([^|;]*\)|\([^|;]*\);/~ti|\5;xw|\2;/
t top
s/~F[^;]*;=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/~X|`\1` and `\2` are not definitionally equal;/
t top
s/~F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\(\((A \)*\)\1\(:[^ |;]*\)* \([^|;]*\);y2|\1|\([^;]*\);/~y3|\2|\6|\3|\7|\1|\8;/
t top
s/~F[^;]*;=[^;]*;y2|.*/~REJECT: projection out of a term whose type is not a structure/
t top
s/~F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/~ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t top
b end
:cinc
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
b top
:bindg
s/~/~/
:bind
H
x
s/[^]*$/}/
s/\n[^~]*@\([0-9]*\)i~\(\{0,1\}\)/\2{x @\1|/
x
s/~\{0,1\}[^]*/~/
b cinc
:gcut
x
s/[^]*$//
x
b top
:split
/^REJECT/b fin
/~REJECT/b fin
/~ACCEPT /b fin
G
s/\n//
t sp1
:sp1
s/~[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;/&/
t sp2
s///
:sp2
h
s/.*//
x
s/^[^]*//
x
b top
:rst
/^REJECT/b end
G
s/\n.*\n//
s/^\([^]*\)\([^~]*~\)[^;]*;/\2\1/
x
s/\n.*//
x
b top
:v00
G
/{v -[0-9]*00|.*{v -[0-9]*00|/b vslow
s/{v -\([0-9]*00\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v10
G
/{v -[0-9]*10|.*{v -[0-9]*10|/b vslow
s/{v -\([0-9]*10\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v20
G
/{v -[0-9]*20|.*{v -[0-9]*20|/b vslow
s/{v -\([0-9]*20\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v30
G
/{v -[0-9]*30|.*{v -[0-9]*30|/b vslow
s/{v -\([0-9]*30\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v40
G
/{v -[0-9]*40|.*{v -[0-9]*40|/b vslow
s/{v -\([0-9]*40\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v50
G
/{v -[0-9]*50|.*{v -[0-9]*50|/b vslow
s/{v -\([0-9]*50\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v60
G
/{v -[0-9]*60|.*{v -[0-9]*60|/b vslow
s/{v -\([0-9]*60\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v70
G
/{v -[0-9]*70|.*{v -[0-9]*70|/b vslow
s/{v -\([0-9]*70\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v80
G
/{v -[0-9]*80|.*{v -[0-9]*80|/b vslow
s/{v -\([0-9]*80\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v90
G
/{v -[0-9]*90|.*{v -[0-9]*90|/b vslow
s/{v -\([0-9]*90\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v01
G
/{v -[0-9]*01|.*{v -[0-9]*01|/b vslow
s/{v -\([0-9]*01\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v11
G
/{v -[0-9]*11|.*{v -[0-9]*11|/b vslow
s/{v -\([0-9]*11\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v21
G
/{v -[0-9]*21|.*{v -[0-9]*21|/b vslow
s/{v -\([0-9]*21\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v31
G
/{v -[0-9]*31|.*{v -[0-9]*31|/b vslow
s/{v -\([0-9]*31\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v41
G
/{v -[0-9]*41|.*{v -[0-9]*41|/b vslow
s/{v -\([0-9]*41\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v51
G
/{v -[0-9]*51|.*{v -[0-9]*51|/b vslow
s/{v -\([0-9]*51\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v61
G
/{v -[0-9]*61|.*{v -[0-9]*61|/b vslow
s/{v -\([0-9]*61\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v71
G
/{v -[0-9]*71|.*{v -[0-9]*71|/b vslow
s/{v -\([0-9]*71\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v81
G
/{v -[0-9]*81|.*{v -[0-9]*81|/b vslow
s/{v -\([0-9]*81\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v91
G
/{v -[0-9]*91|.*{v -[0-9]*91|/b vslow
s/{v -\([0-9]*91\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v02
G
/{v -[0-9]*02|.*{v -[0-9]*02|/b vslow
s/{v -\([0-9]*02\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v12
G
/{v -[0-9]*12|.*{v -[0-9]*12|/b vslow
s/{v -\([0-9]*12\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v22
G
/{v -[0-9]*22|.*{v -[0-9]*22|/b vslow
s/{v -\([0-9]*22\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v32
G
/{v -[0-9]*32|.*{v -[0-9]*32|/b vslow
s/{v -\([0-9]*32\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v42
G
/{v -[0-9]*42|.*{v -[0-9]*42|/b vslow
s/{v -\([0-9]*42\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v52
G
/{v -[0-9]*52|.*{v -[0-9]*52|/b vslow
s/{v -\([0-9]*52\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v62
G
/{v -[0-9]*62|.*{v -[0-9]*62|/b vslow
s/{v -\([0-9]*62\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v72
G
/{v -[0-9]*72|.*{v -[0-9]*72|/b vslow
s/{v -\([0-9]*72\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v82
G
/{v -[0-9]*82|.*{v -[0-9]*82|/b vslow
s/{v -\([0-9]*82\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v92
G
/{v -[0-9]*92|.*{v -[0-9]*92|/b vslow
s/{v -\([0-9]*92\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v03
G
/{v -[0-9]*03|.*{v -[0-9]*03|/b vslow
s/{v -\([0-9]*03\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v13
G
/{v -[0-9]*13|.*{v -[0-9]*13|/b vslow
s/{v -\([0-9]*13\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v23
G
/{v -[0-9]*23|.*{v -[0-9]*23|/b vslow
s/{v -\([0-9]*23\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v33
G
/{v -[0-9]*33|.*{v -[0-9]*33|/b vslow
s/{v -\([0-9]*33\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v43
G
/{v -[0-9]*43|.*{v -[0-9]*43|/b vslow
s/{v -\([0-9]*43\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v53
G
/{v -[0-9]*53|.*{v -[0-9]*53|/b vslow
s/{v -\([0-9]*53\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v63
G
/{v -[0-9]*63|.*{v -[0-9]*63|/b vslow
s/{v -\([0-9]*63\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v73
G
/{v -[0-9]*73|.*{v -[0-9]*73|/b vslow
s/{v -\([0-9]*73\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v83
G
/{v -[0-9]*83|.*{v -[0-9]*83|/b vslow
s/{v -\([0-9]*83\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v93
G
/{v -[0-9]*93|.*{v -[0-9]*93|/b vslow
s/{v -\([0-9]*93\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v04
G
/{v -[0-9]*04|.*{v -[0-9]*04|/b vslow
s/{v -\([0-9]*04\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v14
G
/{v -[0-9]*14|.*{v -[0-9]*14|/b vslow
s/{v -\([0-9]*14\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v24
G
/{v -[0-9]*24|.*{v -[0-9]*24|/b vslow
s/{v -\([0-9]*24\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v34
G
/{v -[0-9]*34|.*{v -[0-9]*34|/b vslow
s/{v -\([0-9]*34\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v44
G
/{v -[0-9]*44|.*{v -[0-9]*44|/b vslow
s/{v -\([0-9]*44\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v54
G
/{v -[0-9]*54|.*{v -[0-9]*54|/b vslow
s/{v -\([0-9]*54\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v64
G
/{v -[0-9]*64|.*{v -[0-9]*64|/b vslow
s/{v -\([0-9]*64\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v74
G
/{v -[0-9]*74|.*{v -[0-9]*74|/b vslow
s/{v -\([0-9]*74\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v84
G
/{v -[0-9]*84|.*{v -[0-9]*84|/b vslow
s/{v -\([0-9]*84\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v94
G
/{v -[0-9]*94|.*{v -[0-9]*94|/b vslow
s/{v -\([0-9]*94\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v05
G
/{v -[0-9]*05|.*{v -[0-9]*05|/b vslow
s/{v -\([0-9]*05\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v15
G
/{v -[0-9]*15|.*{v -[0-9]*15|/b vslow
s/{v -\([0-9]*15\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v25
G
/{v -[0-9]*25|.*{v -[0-9]*25|/b vslow
s/{v -\([0-9]*25\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v35
G
/{v -[0-9]*35|.*{v -[0-9]*35|/b vslow
s/{v -\([0-9]*35\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v45
G
/{v -[0-9]*45|.*{v -[0-9]*45|/b vslow
s/{v -\([0-9]*45\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v55
G
/{v -[0-9]*55|.*{v -[0-9]*55|/b vslow
s/{v -\([0-9]*55\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v65
G
/{v -[0-9]*65|.*{v -[0-9]*65|/b vslow
s/{v -\([0-9]*65\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v75
G
/{v -[0-9]*75|.*{v -[0-9]*75|/b vslow
s/{v -\([0-9]*75\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v85
G
/{v -[0-9]*85|.*{v -[0-9]*85|/b vslow
s/{v -\([0-9]*85\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v95
G
/{v -[0-9]*95|.*{v -[0-9]*95|/b vslow
s/{v -\([0-9]*95\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v06
G
/{v -[0-9]*06|.*{v -[0-9]*06|/b vslow
s/{v -\([0-9]*06\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v16
G
/{v -[0-9]*16|.*{v -[0-9]*16|/b vslow
s/{v -\([0-9]*16\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v26
G
/{v -[0-9]*26|.*{v -[0-9]*26|/b vslow
s/{v -\([0-9]*26\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v36
G
/{v -[0-9]*36|.*{v -[0-9]*36|/b vslow
s/{v -\([0-9]*36\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v46
G
/{v -[0-9]*46|.*{v -[0-9]*46|/b vslow
s/{v -\([0-9]*46\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v56
G
/{v -[0-9]*56|.*{v -[0-9]*56|/b vslow
s/{v -\([0-9]*56\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v66
G
/{v -[0-9]*66|.*{v -[0-9]*66|/b vslow
s/{v -\([0-9]*66\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v76
G
/{v -[0-9]*76|.*{v -[0-9]*76|/b vslow
s/{v -\([0-9]*76\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v86
G
/{v -[0-9]*86|.*{v -[0-9]*86|/b vslow
s/{v -\([0-9]*86\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v96
G
/{v -[0-9]*96|.*{v -[0-9]*96|/b vslow
s/{v -\([0-9]*96\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v07
G
/{v -[0-9]*07|.*{v -[0-9]*07|/b vslow
s/{v -\([0-9]*07\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v17
G
/{v -[0-9]*17|.*{v -[0-9]*17|/b vslow
s/{v -\([0-9]*17\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v27
G
/{v -[0-9]*27|.*{v -[0-9]*27|/b vslow
s/{v -\([0-9]*27\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v37
G
/{v -[0-9]*37|.*{v -[0-9]*37|/b vslow
s/{v -\([0-9]*37\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v47
G
/{v -[0-9]*47|.*{v -[0-9]*47|/b vslow
s/{v -\([0-9]*47\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v57
G
/{v -[0-9]*57|.*{v -[0-9]*57|/b vslow
s/{v -\([0-9]*57\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v67
G
/{v -[0-9]*67|.*{v -[0-9]*67|/b vslow
s/{v -\([0-9]*67\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v77
G
/{v -[0-9]*77|.*{v -[0-9]*77|/b vslow
s/{v -\([0-9]*77\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v87
G
/{v -[0-9]*87|.*{v -[0-9]*87|/b vslow
s/{v -\([0-9]*87\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v97
G
/{v -[0-9]*97|.*{v -[0-9]*97|/b vslow
s/{v -\([0-9]*97\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v08
G
/{v -[0-9]*08|.*{v -[0-9]*08|/b vslow
s/{v -\([0-9]*08\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v18
G
/{v -[0-9]*18|.*{v -[0-9]*18|/b vslow
s/{v -\([0-9]*18\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v28
G
/{v -[0-9]*28|.*{v -[0-9]*28|/b vslow
s/{v -\([0-9]*28\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v38
G
/{v -[0-9]*38|.*{v -[0-9]*38|/b vslow
s/{v -\([0-9]*38\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v48
G
/{v -[0-9]*48|.*{v -[0-9]*48|/b vslow
s/{v -\([0-9]*48\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v58
G
/{v -[0-9]*58|.*{v -[0-9]*58|/b vslow
s/{v -\([0-9]*58\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v68
G
/{v -[0-9]*68|.*{v -[0-9]*68|/b vslow
s/{v -\([0-9]*68\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v78
G
/{v -[0-9]*78|.*{v -[0-9]*78|/b vslow
s/{v -\([0-9]*78\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v88
G
/{v -[0-9]*88|.*{v -[0-9]*88|/b vslow
s/{v -\([0-9]*88\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v98
G
/{v -[0-9]*98|.*{v -[0-9]*98|/b vslow
s/{v -\([0-9]*98\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v09
G
/{v -[0-9]*09|.*{v -[0-9]*09|/b vslow
s/{v -\([0-9]*09\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v19
G
/{v -[0-9]*19|.*{v -[0-9]*19|/b vslow
s/{v -\([0-9]*19\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v29
G
/{v -[0-9]*29|.*{v -[0-9]*29|/b vslow
s/{v -\([0-9]*29\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v39
G
/{v -[0-9]*39|.*{v -[0-9]*39|/b vslow
s/{v -\([0-9]*39\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v49
G
/{v -[0-9]*49|.*{v -[0-9]*49|/b vslow
s/{v -\([0-9]*49\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v59
G
/{v -[0-9]*59|.*{v -[0-9]*59|/b vslow
s/{v -\([0-9]*59\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v69
G
/{v -[0-9]*69|.*{v -[0-9]*69|/b vslow
s/{v -\([0-9]*69\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v79
G
/{v -[0-9]*79|.*{v -[0-9]*79|/b vslow
s/{v -\([0-9]*79\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v89
G
/{v -[0-9]*89|.*{v -[0-9]*89|/b vslow
s/{v -\([0-9]*89\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:v99
G
/{v -[0-9]*99|.*{v -[0-9]*99|/b vslow
s/{v -\([0-9]*99\)|/\1|/
s/\n.*/\n/
s/}.*//
b vver
:vver
t vv2
:vv2
s/^ex|-\([0-9]*\) ;\n\1|\(.*\)$/=\2;/
t rst
:vslow
g
s/^.*\n[^~]*~//
s/;.*/;/
G
t vs2
:vs2
s/^ex|-\([0-9]*\) ;\n.*{v -\1|\([^}]*\)}.*/=\2;/
t rst
s/.*/REJECT: unknown variable or named value/
b end
:x00
G
/{x @[0-9]*00|.*{x @[0-9]*00|/b xslow
s/{x @\([0-9]*00\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x10
G
/{x @[0-9]*10|.*{x @[0-9]*10|/b xslow
s/{x @\([0-9]*10\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x20
G
/{x @[0-9]*20|.*{x @[0-9]*20|/b xslow
s/{x @\([0-9]*20\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x30
G
/{x @[0-9]*30|.*{x @[0-9]*30|/b xslow
s/{x @\([0-9]*30\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x40
G
/{x @[0-9]*40|.*{x @[0-9]*40|/b xslow
s/{x @\([0-9]*40\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x50
G
/{x @[0-9]*50|.*{x @[0-9]*50|/b xslow
s/{x @\([0-9]*50\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x60
G
/{x @[0-9]*60|.*{x @[0-9]*60|/b xslow
s/{x @\([0-9]*60\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x70
G
/{x @[0-9]*70|.*{x @[0-9]*70|/b xslow
s/{x @\([0-9]*70\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x80
G
/{x @[0-9]*80|.*{x @[0-9]*80|/b xslow
s/{x @\([0-9]*80\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x90
G
/{x @[0-9]*90|.*{x @[0-9]*90|/b xslow
s/{x @\([0-9]*90\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x01
G
/{x @[0-9]*01|.*{x @[0-9]*01|/b xslow
s/{x @\([0-9]*01\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x11
G
/{x @[0-9]*11|.*{x @[0-9]*11|/b xslow
s/{x @\([0-9]*11\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x21
G
/{x @[0-9]*21|.*{x @[0-9]*21|/b xslow
s/{x @\([0-9]*21\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x31
G
/{x @[0-9]*31|.*{x @[0-9]*31|/b xslow
s/{x @\([0-9]*31\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x41
G
/{x @[0-9]*41|.*{x @[0-9]*41|/b xslow
s/{x @\([0-9]*41\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x51
G
/{x @[0-9]*51|.*{x @[0-9]*51|/b xslow
s/{x @\([0-9]*51\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x61
G
/{x @[0-9]*61|.*{x @[0-9]*61|/b xslow
s/{x @\([0-9]*61\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x71
G
/{x @[0-9]*71|.*{x @[0-9]*71|/b xslow
s/{x @\([0-9]*71\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x81
G
/{x @[0-9]*81|.*{x @[0-9]*81|/b xslow
s/{x @\([0-9]*81\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x91
G
/{x @[0-9]*91|.*{x @[0-9]*91|/b xslow
s/{x @\([0-9]*91\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x02
G
/{x @[0-9]*02|.*{x @[0-9]*02|/b xslow
s/{x @\([0-9]*02\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x12
G
/{x @[0-9]*12|.*{x @[0-9]*12|/b xslow
s/{x @\([0-9]*12\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x22
G
/{x @[0-9]*22|.*{x @[0-9]*22|/b xslow
s/{x @\([0-9]*22\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x32
G
/{x @[0-9]*32|.*{x @[0-9]*32|/b xslow
s/{x @\([0-9]*32\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x42
G
/{x @[0-9]*42|.*{x @[0-9]*42|/b xslow
s/{x @\([0-9]*42\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x52
G
/{x @[0-9]*52|.*{x @[0-9]*52|/b xslow
s/{x @\([0-9]*52\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x62
G
/{x @[0-9]*62|.*{x @[0-9]*62|/b xslow
s/{x @\([0-9]*62\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x72
G
/{x @[0-9]*72|.*{x @[0-9]*72|/b xslow
s/{x @\([0-9]*72\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x82
G
/{x @[0-9]*82|.*{x @[0-9]*82|/b xslow
s/{x @\([0-9]*82\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x92
G
/{x @[0-9]*92|.*{x @[0-9]*92|/b xslow
s/{x @\([0-9]*92\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x03
G
/{x @[0-9]*03|.*{x @[0-9]*03|/b xslow
s/{x @\([0-9]*03\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x13
G
/{x @[0-9]*13|.*{x @[0-9]*13|/b xslow
s/{x @\([0-9]*13\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x23
G
/{x @[0-9]*23|.*{x @[0-9]*23|/b xslow
s/{x @\([0-9]*23\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x33
G
/{x @[0-9]*33|.*{x @[0-9]*33|/b xslow
s/{x @\([0-9]*33\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x43
G
/{x @[0-9]*43|.*{x @[0-9]*43|/b xslow
s/{x @\([0-9]*43\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x53
G
/{x @[0-9]*53|.*{x @[0-9]*53|/b xslow
s/{x @\([0-9]*53\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x63
G
/{x @[0-9]*63|.*{x @[0-9]*63|/b xslow
s/{x @\([0-9]*63\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x73
G
/{x @[0-9]*73|.*{x @[0-9]*73|/b xslow
s/{x @\([0-9]*73\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x83
G
/{x @[0-9]*83|.*{x @[0-9]*83|/b xslow
s/{x @\([0-9]*83\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x93
G
/{x @[0-9]*93|.*{x @[0-9]*93|/b xslow
s/{x @\([0-9]*93\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x04
G
/{x @[0-9]*04|.*{x @[0-9]*04|/b xslow
s/{x @\([0-9]*04\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x14
G
/{x @[0-9]*14|.*{x @[0-9]*14|/b xslow
s/{x @\([0-9]*14\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x24
G
/{x @[0-9]*24|.*{x @[0-9]*24|/b xslow
s/{x @\([0-9]*24\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x34
G
/{x @[0-9]*34|.*{x @[0-9]*34|/b xslow
s/{x @\([0-9]*34\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x44
G
/{x @[0-9]*44|.*{x @[0-9]*44|/b xslow
s/{x @\([0-9]*44\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x54
G
/{x @[0-9]*54|.*{x @[0-9]*54|/b xslow
s/{x @\([0-9]*54\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x64
G
/{x @[0-9]*64|.*{x @[0-9]*64|/b xslow
s/{x @\([0-9]*64\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x74
G
/{x @[0-9]*74|.*{x @[0-9]*74|/b xslow
s/{x @\([0-9]*74\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x84
G
/{x @[0-9]*84|.*{x @[0-9]*84|/b xslow
s/{x @\([0-9]*84\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x94
G
/{x @[0-9]*94|.*{x @[0-9]*94|/b xslow
s/{x @\([0-9]*94\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x05
G
/{x @[0-9]*05|.*{x @[0-9]*05|/b xslow
s/{x @\([0-9]*05\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x15
G
/{x @[0-9]*15|.*{x @[0-9]*15|/b xslow
s/{x @\([0-9]*15\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x25
G
/{x @[0-9]*25|.*{x @[0-9]*25|/b xslow
s/{x @\([0-9]*25\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x35
G
/{x @[0-9]*35|.*{x @[0-9]*35|/b xslow
s/{x @\([0-9]*35\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x45
G
/{x @[0-9]*45|.*{x @[0-9]*45|/b xslow
s/{x @\([0-9]*45\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x55
G
/{x @[0-9]*55|.*{x @[0-9]*55|/b xslow
s/{x @\([0-9]*55\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x65
G
/{x @[0-9]*65|.*{x @[0-9]*65|/b xslow
s/{x @\([0-9]*65\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x75
G
/{x @[0-9]*75|.*{x @[0-9]*75|/b xslow
s/{x @\([0-9]*75\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x85
G
/{x @[0-9]*85|.*{x @[0-9]*85|/b xslow
s/{x @\([0-9]*85\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x95
G
/{x @[0-9]*95|.*{x @[0-9]*95|/b xslow
s/{x @\([0-9]*95\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x06
G
/{x @[0-9]*06|.*{x @[0-9]*06|/b xslow
s/{x @\([0-9]*06\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x16
G
/{x @[0-9]*16|.*{x @[0-9]*16|/b xslow
s/{x @\([0-9]*16\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x26
G
/{x @[0-9]*26|.*{x @[0-9]*26|/b xslow
s/{x @\([0-9]*26\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x36
G
/{x @[0-9]*36|.*{x @[0-9]*36|/b xslow
s/{x @\([0-9]*36\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x46
G
/{x @[0-9]*46|.*{x @[0-9]*46|/b xslow
s/{x @\([0-9]*46\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x56
G
/{x @[0-9]*56|.*{x @[0-9]*56|/b xslow
s/{x @\([0-9]*56\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x66
G
/{x @[0-9]*66|.*{x @[0-9]*66|/b xslow
s/{x @\([0-9]*66\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x76
G
/{x @[0-9]*76|.*{x @[0-9]*76|/b xslow
s/{x @\([0-9]*76\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x86
G
/{x @[0-9]*86|.*{x @[0-9]*86|/b xslow
s/{x @\([0-9]*86\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x96
G
/{x @[0-9]*96|.*{x @[0-9]*96|/b xslow
s/{x @\([0-9]*96\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x07
G
/{x @[0-9]*07|.*{x @[0-9]*07|/b xslow
s/{x @\([0-9]*07\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x17
G
/{x @[0-9]*17|.*{x @[0-9]*17|/b xslow
s/{x @\([0-9]*17\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x27
G
/{x @[0-9]*27|.*{x @[0-9]*27|/b xslow
s/{x @\([0-9]*27\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x37
G
/{x @[0-9]*37|.*{x @[0-9]*37|/b xslow
s/{x @\([0-9]*37\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x47
G
/{x @[0-9]*47|.*{x @[0-9]*47|/b xslow
s/{x @\([0-9]*47\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x57
G
/{x @[0-9]*57|.*{x @[0-9]*57|/b xslow
s/{x @\([0-9]*57\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x67
G
/{x @[0-9]*67|.*{x @[0-9]*67|/b xslow
s/{x @\([0-9]*67\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x77
G
/{x @[0-9]*77|.*{x @[0-9]*77|/b xslow
s/{x @\([0-9]*77\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x87
G
/{x @[0-9]*87|.*{x @[0-9]*87|/b xslow
s/{x @\([0-9]*87\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x97
G
/{x @[0-9]*97|.*{x @[0-9]*97|/b xslow
s/{x @\([0-9]*97\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x08
G
/{x @[0-9]*08|.*{x @[0-9]*08|/b xslow
s/{x @\([0-9]*08\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x18
G
/{x @[0-9]*18|.*{x @[0-9]*18|/b xslow
s/{x @\([0-9]*18\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x28
G
/{x @[0-9]*28|.*{x @[0-9]*28|/b xslow
s/{x @\([0-9]*28\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x38
G
/{x @[0-9]*38|.*{x @[0-9]*38|/b xslow
s/{x @\([0-9]*38\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x48
G
/{x @[0-9]*48|.*{x @[0-9]*48|/b xslow
s/{x @\([0-9]*48\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x58
G
/{x @[0-9]*58|.*{x @[0-9]*58|/b xslow
s/{x @\([0-9]*58\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x68
G
/{x @[0-9]*68|.*{x @[0-9]*68|/b xslow
s/{x @\([0-9]*68\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x78
G
/{x @[0-9]*78|.*{x @[0-9]*78|/b xslow
s/{x @\([0-9]*78\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x88
G
/{x @[0-9]*88|.*{x @[0-9]*88|/b xslow
s/{x @\([0-9]*88\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x98
G
/{x @[0-9]*98|.*{x @[0-9]*98|/b xslow
s/{x @\([0-9]*98\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x09
G
/{x @[0-9]*09|.*{x @[0-9]*09|/b xslow
s/{x @\([0-9]*09\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x19
G
/{x @[0-9]*19|.*{x @[0-9]*19|/b xslow
s/{x @\([0-9]*19\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x29
G
/{x @[0-9]*29|.*{x @[0-9]*29|/b xslow
s/{x @\([0-9]*29\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x39
G
/{x @[0-9]*39|.*{x @[0-9]*39|/b xslow
s/{x @\([0-9]*39\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x49
G
/{x @[0-9]*49|.*{x @[0-9]*49|/b xslow
s/{x @\([0-9]*49\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x59
G
/{x @[0-9]*59|.*{x @[0-9]*59|/b xslow
s/{x @\([0-9]*59\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x69
G
/{x @[0-9]*69|.*{x @[0-9]*69|/b xslow
s/{x @\([0-9]*69\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x79
G
/{x @[0-9]*79|.*{x @[0-9]*79|/b xslow
s/{x @\([0-9]*79\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x89
G
/{x @[0-9]*89|.*{x @[0-9]*89|/b xslow
s/{x @\([0-9]*89\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:x99
G
/{x @[0-9]*99|.*{x @[0-9]*99|/b xslow
s/{x @\([0-9]*99\)|/\1|/
s/\n.*/\n/
s/}.*//
b xver
:xver
t xv2
:xv2
s/^ty|@\([0-9]*\) ;\n\1|\(.*\)$/=\2;/
t rst
:xslow
g
s/^.*\n[^~]*~//
s/;.*/;/
G
t xs2
:xs2
s/^ty|@\([0-9]*\) ;\n.*{x @\1|\([^}]*\)}.*/=\2;/
t rst
s/.*/REJECT: unknown variable or named value/
b end
:end
/^REJECT/b fin
/~REJECT/b fin
/~ACCEPT /b fin
//!{
G
s/\n//
s///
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
