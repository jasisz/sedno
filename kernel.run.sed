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
t top0
:top0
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
/^=/b topr
/^F/b topf
/^[!LSXadefghijk]/{
/^[!LSXad]/{
/^[!LS]/{
/^!/{
/^!/!b Op
/^!K/b Kp214b
b Op
}
/^L/{
/^L/!b Op
/^L4/b Kp4c34
b Op
}
/^S/!b Op
/^S1/b Kp5331
b Op
}
/^X/{
/^X/!b Op
/^X|/b Kp587c
b Op
}
/^a/{
/^a/!b Op
/^ap/b Kp6170
b Op
}
/^d/!b Op
/^d[NO]/{
/^dN/{
/^dN/b Kp644e
b Op
}
/^dO/b Kp644f
b Op
}
/^dc/{
/^dc/b Kp6463
b Op
}
/^de/{
/^de/b Kp6465
b Op
}
/^du/b Kp6475
b Op
}
/^[efg]/{
/^e/{
/^e/!b Op
/^e[dn]/{
/^ed/{
/^ed/b Kp6564
b Op
}
/^en/b Kp656e
b Op
}
/^eq/{
/^eq/b Kp6571
b Op
}
/^ew/{
/^ew/b Kp6577
b Op
}
/^ex/b Kp6578
b Op
}
/^f/{
/^f/!b Op
/^fl/{
/^fl/b Kp666c
b Op
}
/^fx/b Kp6678
b Op
}
/^g/!b Op
/^gc/{
/^gc/b Kp6763
b Op
}
/^gm/{
/^gm/b Kp676d
b Op
}
/^gt/b Kp6774
b Op
}
/^[hi]/{
/^h/{
/^h/!b Op
/^ha/{
/^ha/b Kp6861
b Op
}
/^hc/b Kp6863
b Op
}
/^i/!b Op
/^i[ae]/{
/^ia/{
/^ia/b Kp6961
b Op
}
/^ie/b Kp6965
b Op
}
/^ij/{
/^ij/b Kp696a
b Op
}
/^im/{
/^im/b Kp696d
b Op
}
/^ip/b Kp6970
b Op
}
/^j/{
/^j/!b Op
/^j[ad]/{
/^ja/{
/^ja/b Kp6a61
b Op
}
/^jd/b Kp6a64
b Op
}
/^jv/{
/^jv/b Kp6a76
b Op
}
/^jx/b Kp6a78
b Op
}
/^k/!b Op
/^k[37CDE]/{
/^k[37]/{
/^k3/{
/^k3/b Kp6b33
b Op
}
/^k7/b Kp6b37
b Op
}
/^kC/{
/^kC/b Kp6b43
b Op
}
/^kD/{
/^kD/b Kp6b44
b Op
}
/^kE/b Kp6b45
b Op
}
/^k[FK]/{
/^kF/{
/^kF/b Kp6b46
b Op
}
/^kK/b Kp6b4b
b Op
}
/^kn/{
/^kn/b Kp6b6e
b Op
}
/^ks/{
/^ks/b Kp6b73
b Op
}
/^kt/b Kp6b74
b Op
}
/^[lmnopqr]/{
/^[lmn]/{
/^l/{
/^l/!b Op
/^l[bdefq]/{
/^l[bd]/{
/^lb/{
/^lb/b Kp6c62
b Op
}
/^ld/b Kp6c64
b Op
}
/^le/{
/^le/b Kp6c65
b Op
}
/^lf/{
/^lf/b Kp6c66
b Op
}
/^lq/b Kp6c71
b Op
}
/^l[sw]/{
/^ls/{
/^ls/b Kp6c73
b Op
}
/^lw/b Kp6c77
b Op
}
/^lx/{
/^lx/b Kp6c78
b Op
}
/^ly/{
/^ly/b Kp6c79
b Op
}
/^lz/b Kp6c7a
b Op
}
/^m/{
/^m/!b Op
/^mk/b Kp6d6b
b Op
}
/^n/!b Op
/^nN/{
/^nN/b Kp6e4e
b Op
}
/^nm/{
/^nm/b Kp6e6d
b Op
}
/^nz/b Kp6e7a
b Op
}
/^[op]/{
/^o/{
/^o/!b Op
/^oc/{
/^oc/b Kp6f63
b Op
}
/^ok/{
/^ok/b Kp6f6b
b Op
}
/^op/b Kp6f70
b Op
}
/^p/!b Op
/^p[cj]/{
/^pc/{
/^pc/b Kp7063
b Op
}
/^pj/b Kp706a
b Op
}
/^po/{
/^po/b Kp706f
b Op
}
/^pu/{
/^pu/b Kp7075
b Op
}
/^px/b Kp7078
b Op
}
/^q/{
/^q/!b Op
/^q[abcegi]/{
/^q[abc]/{
/^qa/{
/^qa/b Kp7161
b Op
}
/^qb/{
/^qb/b Kp7162
b Op
}
/^qc/b Kp7163
b Op
}
/^qe/{
/^qe/b Kp7165
b Op
}
/^qg/{
/^qg/b Kp7167
b Op
}
/^qi/b Kp7169
b Op
}
/^q[kmn]/{
/^qk/{
/^qk/b Kp716b
b Op
}
/^qm/{
/^qm/b Kp716d
b Op
}
/^qn/b Kp716e
b Op
}
/^q[ou]/{
/^qo/{
/^qo/b Kp716f
b Op
}
/^qu/b Kp7175
b Op
}
/^qv/{
/^qv/b Kp7176
b Op
}
/^qy/b Kp7179
b Op
}
/^r/!b Op
/^rs/b Kp7273
b Op
}
/^[stu]/{
/^s/{
/^s/!b Op
/^sc/{
/^sc/b Kp7363
b Op
}
/^sv/b Kp7376
b Op
}
/^t/{
/^t/!b Op
/^ti/{
/^ti/b Kp7469
b Op
}
/^tw/{
/^tw/b Kp7477
b Op
}
/^ty/b Kp7479
b Op
}
/^u/!b Op
/^ui/b Kp7569
b Op
}
/^[vw]/{
/^v/{
/^v/!b Op
/^v[0567ACHRX]/{
/^v[0567]/{
/^v[05]/{
/^v0/{
/^v0/b Kp7630
b Op
}
/^v5/b Kp7635
b Op
}
/^v6/{
/^v6/b Kp7636
b Op
}
/^v7/b Kp7637
b Op
}
/^v[AC]/{
/^vA/{
/^vA/b Kp7641
b Op
}
/^vC/b Kp7643
b Op
}
/^vH/{
/^vH/b Kp7648
b Op
}
/^vR/{
/^vR/b Kp7652
b Op
}
/^vX/b Kp7658
b Op
}
/^v[fgikm]/{
/^v[fg]/{
/^vf/{
/^vf/b Kp7666
b Op
}
/^vg/b Kp7667
b Op
}
/^vi/{
/^vi/b Kp7669
b Op
}
/^vk/{
/^vk/b Kp766b
b Op
}
/^vm/b Kp766d
b Op
}
/^v[no]/{
/^vn/{
/^vn/b Kp766e
b Op
}
/^vo/b Kp766f
b Op
}
/^vt/{
/^vt/b Kp7674
b Op
}
/^vw/{
/^vw/b Kp7677
b Op
}
/^vy/b Kp7679
b Op
}
/^w/!b Op
/^w[03]/{
/^w0/{
/^w0/b Kp7730
b Op
}
/^w3/b Kp7733
b Op
}
/^wD/{
/^wD/b Kp7744
b Op
}
/^wh/b Kp7768
b Op
}
/^x/{
/^x/!b Op
/^x[apq]/{
/^xa/{
/^xa/b Kp7861
b Op
}
/^xp/{
/^xp/b Kp7870
b Op
}
/^xq/b Kp7871
b Op
}
/^xs/{
/^xs/b Kp7873
b Op
}
/^xt/{
/^xt/b Kp7874
b Op
}
/^xv/b Kp7876
b Op
}
/^y/!b Op
/^y3/{
/^y3/b Kp7933
b Op
}
/^y8/b Kp7938
b Op
b Op
:topr
/^=[^;]*;[LSbdefghijkl]/{
/^=[^;]*;[LSbdef]/{
/^=[^;]*;[LSb]/{
/^=[^;]*;L/{
/^=[^;]*;L/!b Or
/^=[^;]*;L[015]/{
/^=[^;]*;L0/{
/^=[^;]*;L0/b Kr4c30
b Or
}
/^=[^;]*;L1/{
/^=[^;]*;L1/b Kr4c31
b Or
}
/^=[^;]*;L5/b Kr4c35
b Or
}
/^=[^;]*;L[67]/{
/^=[^;]*;L6/{
/^=[^;]*;L6/b Kr4c36
b Or
}
/^=[^;]*;L7/b Kr4c37
b Or
}
/^=[^;]*;L8/{
/^=[^;]*;L8/b Kr4c38
b Or
}
/^=[^;]*;L9/b Kr4c39
b Or
}
/^=[^;]*;S/{
/^=[^;]*;S/!b Or
/^=[^;]*;S3/{
/^=[^;]*;S3/b Kr5333
b Or
}
/^=[^;]*;S4/{
/^=[^;]*;S4/b Kr5334
b Or
}
/^=[^;]*;S5/b Kr5335
b Or
}
/^=[^;]*;b/!b Or
/^=[^;]*;b[ab]/{
/^=[^;]*;ba/{
/^=[^;]*;ba/b Kr6261
b Or
}
/^=[^;]*;bb/b Kr6262
b Or
}
/^=[^;]*;bt/{
/^=[^;]*;bt/b Kr6274
b Or
}
/^=[^;]*;bw/b Kr6277
b Or
}
/^=[^;]*;d/{
/^=[^;]*;d/!b Or
/^=[^;]*;d[Mpqr]/{
/^=[^;]*;d[Mp]/{
/^=[^;]*;dM/{
/^=[^;]*;dM/b Kr644d
b Or
}
/^=[^;]*;dp/b Kr6470
b Or
}
/^=[^;]*;dq/{
/^=[^;]*;dq/b Kr6471
b Or
}
/^=[^;]*;dr/b Kr6472
b Or
}
/^=[^;]*;d[st]/{
/^=[^;]*;ds/{
/^=[^;]*;ds/b Kr6473
b Or
}
/^=[^;]*;dt/b Kr6474
b Or
}
/^=[^;]*;dv/{
/^=[^;]*;dv/b Kr6476
b Or
}
/^=[^;]*;dw/b Kr6477
b Or
}
/^=[^;]*;e/{
/^=[^;]*;e/!b Or
/^=[^;]*;e[12abcfg]/{
/^=[^;]*;e[12a]/{
/^=[^;]*;e1/{
/^=[^;]*;e1/b Kr6531
b Or
}
/^=[^;]*;e2/{
/^=[^;]*;e2/b Kr6532
b Or
}
/^=[^;]*;ea/b Kr6561
b Or
}
/^=[^;]*;e[bc]/{
/^=[^;]*;eb/{
/^=[^;]*;eb/b Kr6562
b Or
}
/^=[^;]*;ec/b Kr6563
b Or
}
/^=[^;]*;ef/{
/^=[^;]*;ef/b Kr6566
b Or
}
/^=[^;]*;eg/b Kr6567
b Or
}
/^=[^;]*;e[hijk]/{
/^=[^;]*;e[hi]/{
/^=[^;]*;eh/{
/^=[^;]*;eh/b Kr6568
b Or
}
/^=[^;]*;ei/b Kr6569
b Or
}
/^=[^;]*;ej/{
/^=[^;]*;ej/b Kr656a
b Or
}
/^=[^;]*;ek/b Kr656b
b Or
}
/^=[^;]*;e[ln]/{
/^=[^;]*;el/{
/^=[^;]*;el/b Kr656c
b Or
}
/^=[^;]*;en/b Kr656e
b Or
}
/^=[^;]*;ex/{
/^=[^;]*;ex/b Kr6578
b Or
}
/^=[^;]*;ey/b Kr6579
b Or
}
/^=[^;]*;f/!b Or
/^=[^;]*;f[uv]/{
/^=[^;]*;fu/{
/^=[^;]*;fu/b Kr6675
b Or
}
/^=[^;]*;fv/b Kr6676
b Or
}
/^=[^;]*;fx/{
/^=[^;]*;fx/b Kr6678
b Or
}
/^=[^;]*;fy/b Kr6679
b Or
}
/^=[^;]*;[ghi]/{
/^=[^;]*;g/{
/^=[^;]*;g/!b Or
/^=[^;]*;g[cu]/{
/^=[^;]*;gc/{
/^=[^;]*;gc/b Kr6763
b Or
}
/^=[^;]*;gu/b Kr6775
b Or
}
/^=[^;]*;gv/{
/^=[^;]*;gv/b Kr6776
b Or
}
/^=[^;]*;gw/b Kr6777
b Or
}
/^=[^;]*;h/{
/^=[^;]*;h/!b Or
/^=[^;]*;h[bde]/{
/^=[^;]*;hb/{
/^=[^;]*;hb/b Kr6862
b Or
}
/^=[^;]*;hd/{
/^=[^;]*;hd/b Kr6864
b Or
}
/^=[^;]*;he/b Kr6865
b Or
}
/^=[^;]*;hf/{
/^=[^;]*;hf/b Kr6866
b Or
}
/^=[^;]*;hg/{
/^=[^;]*;hg/b Kr6867
b Or
}
/^=[^;]*;hh/b Kr6868
b Or
}
/^=[^;]*;i/!b Or
/^=[^;]*;i[bcd]/{
/^=[^;]*;ib/{
/^=[^;]*;ib/b Kr6962
b Or
}
/^=[^;]*;ic/{
/^=[^;]*;ic/b Kr6963
b Or
}
/^=[^;]*;id/b Kr6964
b Or
}
/^=[^;]*;if/{
/^=[^;]*;if/b Kr6966
b Or
}
/^=[^;]*;ik/{
/^=[^;]*;ik/b Kr696b
b Or
}
/^=[^;]*;iq/b Kr6971
b Or
}
/^=[^;]*;j/{
/^=[^;]*;j/!b Or
/^=[^;]*;j[bc]/{
/^=[^;]*;jb/{
/^=[^;]*;jb/b Kr6a62
b Or
}
/^=[^;]*;jc/b Kr6a63
b Or
}
/^=[^;]*;jw/{
/^=[^;]*;jw/b Kr6a77
b Or
}
/^=[^;]*;jy/{
/^=[^;]*;jy/b Kr6a79
b Or
}
/^=[^;]*;jz/b Kr6a7a
b Or
}
/^=[^;]*;k/{
/^=[^;]*;k/!b Or
/^=[^;]*;k[1245]/{
/^=[^;]*;k[12]/{
/^=[^;]*;k1/{
/^=[^;]*;k1/b Kr6b31
b Or
}
/^=[^;]*;k2/b Kr6b32
b Or
}
/^=[^;]*;k4/{
/^=[^;]*;k4/b Kr6b34
b Or
}
/^=[^;]*;k5/b Kr6b35
b Or
}
/^=[^;]*;k[6A]/{
/^=[^;]*;k6/{
/^=[^;]*;k6/b Kr6b36
b Or
}
/^=[^;]*;kA/b Kr6b41
b Or
}
/^=[^;]*;kv/{
/^=[^;]*;kv/b Kr6b76
b Or
}
/^=[^;]*;kw/b Kr6b77
b Or
}
/^=[^;]*;l/!b Or
/^=[^;]*;l[124]/{
/^=[^;]*;l1/{
/^=[^;]*;l1/b Kr6c31
b Or
}
/^=[^;]*;l2/{
/^=[^;]*;l2/b Kr6c32
b Or
}
/^=[^;]*;l4/b Kr6c34
b Or
}
/^=[^;]*;l5/{
/^=[^;]*;l5/b Kr6c35
b Or
}
/^=[^;]*;lg/{
/^=[^;]*;lg/b Kr6c67
b Or
}
/^=[^;]*;lh/b Kr6c68
b Or
}
/^=[^;]*;[mnopqr]/{
/^=[^;]*;[mno]/{
/^=[^;]*;m/{
/^=[^;]*;m/!b Or
/^=[^;]*;ml/b Kr6d6c
b Or
}
/^=[^;]*;n/{
/^=[^;]*;n/!b Or
/^=[^;]*;nd/b Kr6e64
b Or
}
/^=[^;]*;o/!b Or
/^=[^;]*;oq/{
/^=[^;]*;oq/b Kr6f71
b Or
}
/^=[^;]*;or/b Kr6f72
b Or
}
/^=[^;]*;p/{
/^=[^;]*;p/!b Or
/^=[^;]*;p[abcde]/{
/^=[^;]*;p[ab]/{
/^=[^;]*;pa/{
/^=[^;]*;pa/b Kr7061
b Or
}
/^=[^;]*;pb/b Kr7062
b Or
}
/^=[^;]*;pc/{
/^=[^;]*;pc/b Kr7063
b Or
}
/^=[^;]*;pd/{
/^=[^;]*;pd/b Kr7064
b Or
}
/^=[^;]*;pe/b Kr7065
b Or
}
/^=[^;]*;p[fq]/{
/^=[^;]*;pf/{
/^=[^;]*;pf/b Kr7066
b Or
}
/^=[^;]*;pq/b Kr7071
b Or
}
/^=[^;]*;pw/{
/^=[^;]*;pw/b Kr7077
b Or
}
/^=[^;]*;py/{
/^=[^;]*;py/b Kr7079
b Or
}
/^=[^;]*;pz/b Kr707a
b Or
}
/^=[^;]*;q/{
/^=[^;]*;q/!b Or
/^=[^;]*;q[dfgjpq]/{
/^=[^;]*;q[dfg]/{
/^=[^;]*;qd/{
/^=[^;]*;qd/b Kr7164
b Or
}
/^=[^;]*;qf/{
/^=[^;]*;qf/b Kr7166
b Or
}
/^=[^;]*;qg/b Kr7167
b Or
}
/^=[^;]*;qj/{
/^=[^;]*;qj/b Kr716a
b Or
}
/^=[^;]*;qp/{
/^=[^;]*;qp/b Kr7170
b Or
}
/^=[^;]*;qq/b Kr7171
b Or
}
/^=[^;]*;q[rst]/{
/^=[^;]*;qr/{
/^=[^;]*;qr/b Kr7172
b Or
}
/^=[^;]*;qs/{
/^=[^;]*;qs/b Kr7173
b Or
}
/^=[^;]*;qt/b Kr7174
b Or
}
/^=[^;]*;qw/{
/^=[^;]*;qw/b Kr7177
b Or
}
/^=[^;]*;qx/{
/^=[^;]*;qx/b Kr7178
b Or
}
/^=[^;]*;qz/b Kr717a
b Or
}
/^=[^;]*;r/!b Or
/^=[^;]*;ru/b Kr7275
b Or
}
/^=[^;]*;[stv]/{
/^=[^;]*;s/{
/^=[^;]*;s/!b Or
/^=[^;]*;sC/{
/^=[^;]*;sC/b Kr7343
b Or
}
/^=[^;]*;sm/{
/^=[^;]*;sm/b Kr736d
b Or
}
/^=[^;]*;sn/b Kr736e
b Or
}
/^=[^;]*;t/{
/^=[^;]*;t/!b Or
/^=[^;]*;t[123456789abcd]/{
/^=[^;]*;t[123456]/{
/^=[^;]*;t[123]/{
/^=[^;]*;t1/{
/^=[^;]*;t1/b Kr7431
b Or
}
/^=[^;]*;t2/{
/^=[^;]*;t2/b Kr7432
b Or
}
/^=[^;]*;t3/b Kr7433
b Or
}
/^=[^;]*;t4/{
/^=[^;]*;t4/b Kr7434
b Or
}
/^=[^;]*;t5/{
/^=[^;]*;t5/b Kr7435
b Or
}
/^=[^;]*;t6/b Kr7436
b Or
}
/^=[^;]*;t[789]/{
/^=[^;]*;t7/{
/^=[^;]*;t7/b Kr7437
b Or
}
/^=[^;]*;t8/{
/^=[^;]*;t8/b Kr7438
b Or
}
/^=[^;]*;t9/b Kr7439
b Or
}
/^=[^;]*;t[ab]/{
/^=[^;]*;ta/{
/^=[^;]*;ta/b Kr7461
b Or
}
/^=[^;]*;tb/b Kr7462
b Or
}
/^=[^;]*;tc/{
/^=[^;]*;tc/b Kr7463
b Or
}
/^=[^;]*;td/b Kr7464
b Or
}
/^=[^;]*;t[efgjklm]/{
/^=[^;]*;t[efg]/{
/^=[^;]*;te/{
/^=[^;]*;te/b Kr7465
b Or
}
/^=[^;]*;tf/{
/^=[^;]*;tf/b Kr7466
b Or
}
/^=[^;]*;tg/b Kr7467
b Or
}
/^=[^;]*;t[jk]/{
/^=[^;]*;tj/{
/^=[^;]*;tj/b Kr746a
b Or
}
/^=[^;]*;tk/b Kr746b
b Or
}
/^=[^;]*;tl/{
/^=[^;]*;tl/b Kr746c
b Or
}
/^=[^;]*;tm/b Kr746d
b Or
}
/^=[^;]*;t[nop]/{
/^=[^;]*;tn/{
/^=[^;]*;tn/b Kr746e
b Or
}
/^=[^;]*;to/{
/^=[^;]*;to/b Kr746f
b Or
}
/^=[^;]*;tp/b Kr7470
b Or
}
/^=[^;]*;t[qu]/{
/^=[^;]*;tq/{
/^=[^;]*;tq/b Kr7471
b Or
}
/^=[^;]*;tu/b Kr7475
b Or
}
/^=[^;]*;tv/{
/^=[^;]*;tv/b Kr7476
b Or
}
/^=[^;]*;tx/b Kr7478
b Or
}
/^=[^;]*;v/!b Or
/^=[^;]*;v[34BDEFGIJKP]/{
/^=[^;]*;v[34BDE]/{
/^=[^;]*;v[34]/{
/^=[^;]*;v3/{
/^=[^;]*;v3/b Kr7633
b Or
}
/^=[^;]*;v4/b Kr7634
b Or
}
/^=[^;]*;vB/{
/^=[^;]*;vB/b Kr7642
b Or
}
/^=[^;]*;vD/{
/^=[^;]*;vD/b Kr7644
b Or
}
/^=[^;]*;vE/b Kr7645
b Or
}
/^=[^;]*;v[FGI]/{
/^=[^;]*;vF/{
/^=[^;]*;vF/b Kr7646
b Or
}
/^=[^;]*;vG/{
/^=[^;]*;vG/b Kr7647
b Or
}
/^=[^;]*;vI/b Kr7649
b Or
}
/^=[^;]*;vJ/{
/^=[^;]*;vJ/b Kr764a
b Or
}
/^=[^;]*;vK/{
/^=[^;]*;vK/b Kr764b
b Or
}
/^=[^;]*;vP/b Kr7650
b Or
}
/^=[^;]*;v[QSTUYd]/{
/^=[^;]*;v[QST]/{
/^=[^;]*;vQ/{
/^=[^;]*;vQ/b Kr7651
b Or
}
/^=[^;]*;vS/{
/^=[^;]*;vS/b Kr7653
b Or
}
/^=[^;]*;vT/b Kr7654
b Or
}
/^=[^;]*;vU/{
/^=[^;]*;vU/b Kr7655
b Or
}
/^=[^;]*;vY/{
/^=[^;]*;vY/b Kr7659
b Or
}
/^=[^;]*;vd/b Kr7664
b Or
}
/^=[^;]*;v[elp]/{
/^=[^;]*;ve/{
/^=[^;]*;ve/b Kr7665
b Or
}
/^=[^;]*;vl/{
/^=[^;]*;vl/b Kr766c
b Or
}
/^=[^;]*;vp/b Kr7670
b Or
}
/^=[^;]*;vq/{
/^=[^;]*;vq/b Kr7671
b Or
}
/^=[^;]*;vu/{
/^=[^;]*;vu/b Kr7675
b Or
}
/^=[^;]*;vz/b Kr767a
b Or
}
/^=[^;]*;[wx]/{
/^=[^;]*;w/{
/^=[^;]*;w/!b Or
/^=[^;]*;w[12]/{
/^=[^;]*;w1/{
/^=[^;]*;w1/b Kr7731
b Or
}
/^=[^;]*;w2/b Kr7732
b Or
}
/^=[^;]*;w4/{
/^=[^;]*;w4/b Kr7734
b Or
}
/^=[^;]*;w5/{
/^=[^;]*;w5/b Kr7735
b Or
}
/^=[^;]*;wx/b Kr7778
b Or
}
/^=[^;]*;x/!b Or
/^=[^;]*;x[bcu]/{
/^=[^;]*;xb/{
/^=[^;]*;xb/b Kr7862
b Or
}
/^=[^;]*;xc/{
/^=[^;]*;xc/b Kr7863
b Or
}
/^=[^;]*;xu/b Kr7875
b Or
}
/^=[^;]*;xw/{
/^=[^;]*;xw/b Kr7877
b Or
}
/^=[^;]*;xx/{
/^=[^;]*;xx/b Kr7878
b Or
}
/^=[^;]*;xy/b Kr7879
b Or
}
/^=[^;]*;y/{
/^=[^;]*;y/!b Or
/^=[^;]*;y[01245679]/{
/^=[^;]*;y[0124]/{
/^=[^;]*;y[01]/{
/^=[^;]*;y0/{
/^=[^;]*;y0/b Kr7930
b Or
}
/^=[^;]*;y1/b Kr7931
b Or
}
/^=[^;]*;y2/{
/^=[^;]*;y2/b Kr7932
b Or
}
/^=[^;]*;y4/b Kr7934
b Or
}
/^=[^;]*;y[56]/{
/^=[^;]*;y5/{
/^=[^;]*;y5/b Kr7935
b Or
}
/^=[^;]*;y6/b Kr7936
b Or
}
/^=[^;]*;y7/{
/^=[^;]*;y7/b Kr7937
b Or
}
/^=[^;]*;y9/b Kr7939
b Or
}
/^=[^;]*;y[abcd]/{
/^=[^;]*;y[ab]/{
/^=[^;]*;ya/{
/^=[^;]*;ya/b Kr7961
b Or
}
/^=[^;]*;yb/b Kr7962
b Or
}
/^=[^;]*;yc/{
/^=[^;]*;yc/b Kr7963
b Or
}
/^=[^;]*;yd/b Kr7964
b Or
}
/^=[^;]*;y[eg]/{
/^=[^;]*;ye/{
/^=[^;]*;ye/b Kr7965
b Or
}
/^=[^;]*;yg/b Kr7967
b Or
}
/^=[^;]*;yh/{
/^=[^;]*;yh/b Kr7968
b Or
}
/^=[^;]*;yi/{
/^=[^;]*;yi/b Kr7969
b Or
}
/^=[^;]*;yj/b Kr796a
b Or
}
/^=[^;]*;z/!b Or
/^=[^;]*;z[abcd]/{
/^=[^;]*;z[ab]/{
/^=[^;]*;za/{
/^=[^;]*;za/b Kr7a61
b Or
}
/^=[^;]*;zb/b Kr7a62
b Or
}
/^=[^;]*;zc/{
/^=[^;]*;zc/b Kr7a63
b Or
}
/^=[^;]*;zd/b Kr7a64
b Or
}
/^=[^;]*;z[ef]/{
/^=[^;]*;ze/{
/^=[^;]*;ze/b Kr7a65
b Or
}
/^=[^;]*;zf/b Kr7a66
b Or
}
/^=[^;]*;zg/{
/^=[^;]*;zg/b Kr7a67
b Or
}
/^=[^;]*;zt/{
/^=[^;]*;zt/b Kr7a74
b Or
}
/^=[^;]*;zv/b Kr7a76
b Or
b Or
:topf
/^F[^;]*;[diln]/{
/^F[^;]*;[di]/{
/^F[^;]*;d/{
/^F[^;]*;d/!b Of
/^F[^;]*;dc/{
/^F[^;]*;dc/b Kf6463
b Of
}
/^F[^;]*;de/{
/^F[^;]*;de/b Kf6465
b Of
}
/^F[^;]*;du/b Kf6475
b Of
}
/^F[^;]*;i/!b Of
/^F[^;]*;ie/{
/^F[^;]*;ie/b Kf6965
b Of
}
/^F[^;]*;ip/b Kf6970
b Of
}
/^F[^;]*;l/{
/^F[^;]*;l/!b Of
/^F[^;]*;la/{
/^F[^;]*;la/b Kf6c61
b Of
}
/^F[^;]*;lc/b Kf6c63
b Of
}
/^F[^;]*;n/!b Of
/^F[^;]*;nM/{
/^F[^;]*;nM/b Kf6e4d
b Of
}
/^F[^;]*;nR/b Kf6e52
b Of
}
/^F[^;]*;[tv]/{
/^F[^;]*;t/{
/^F[^;]*;t/!b Of
/^F[^;]*;ty/b Kf7479
b Of
}
/^F[^;]*;v/!b Of
/^F[^;]*;v[12]/{
/^F[^;]*;v1/{
/^F[^;]*;v1/b Kf7631
b Of
}
/^F[^;]*;v2/b Kf7632
b Of
}
/^F[^;]*;vL/{
/^F[^;]*;vL/b Kf764c
b Of
}
/^F[^;]*;vW/{
/^F[^;]*;vW/b Kf7657
b Of
}
/^F[^;]*;vx/b Kf7678
b Of
}
/^F[^;]*;w/{
/^F[^;]*;w/!b Of
/^F[^;]*;wD/{
/^F[^;]*;wD/b Kf7744
b Of
}
/^F[^;]*;wh/b Kf7768
b Of
}
/^F[^;]*;x/{
/^F[^;]*;x/!b Of
/^F[^;]*;xp/{
/^F[^;]*;xp/b Kf7870
b Of
}
/^F[^;]*;xq/b Kf7871
b Of
}
/^F[^;]*;y/!b Of
/^F[^;]*;y3/b Kf7933
b Of
b Of
:Kp214b
s/^!K|[^;]*;//
t top
b end
:Kp4c34
s/^L4|\(N[^|]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\2;L5|\1|\3;/
t Kp7363
b end
:Kp5331
s/^S1|\([0-9][0-9]*\)\.\{0,1\}\([0-9u,.]*\)|\([^|;]*\);/S1|\2|\3(A (A (A List.cons:0 Char (A Char.ofNat +\1 ;/
t Kp5331
s/^S1||\([^|;]*\);/=(A String.ofList \1(A List.nil:0 Char ;/
t topr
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
b end
:Kp587c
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
b end
:Kp6170
s/^ap|\([^|]*\)|[^ |;]* \([^|;]*\)|/ap|\1(A |\2|/
t Kp6170
s/^ap|\([^|;]*\)||\([^|;]*\)|\([^|;]*\);/=\1\2\3;/
t topr
b end
:Kp644e
s/^dN|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|#\(i*\);\(.*\)$/vm|\3|;vA|\1|\2|\3|#\4;\5{_5 0}/
t Kp766d
b end
:Kp644f
s/^dO|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|#\(i*\);/pc|\2|\3;nm|\3|;qy|\3;qa|\2|\4|\3;qc||\3;qe;qm;qo|\3;qb|\3;gm|\3||;gt|\3;ja|\3;ks;kK|\3;/
t Kp7063
b end
:Kp6463
s/^dcl|[a-z]*|[^|;]*|[^|;]*:\([^:|;]*\)\(:[^:|;]*\)*:\1[:|].*/REJECT: universe parameter \1 twice/
t top
s/^dcl|quot|/en|Eq;&/
t Kp656e
s/^dcl|inductive|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/fx||\3;dM|\1|\2|/
t Kp6678
s/^dcl|axiom|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|;/pc|\2|\3;sc|ck|n||||\3;dr;ty|\3;ds;ok|{a \1|\2|\3|};/
t Kp7063
s/^dcl|def|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{d \1|\2|\3|\4};/
t Kp7063
s/^dcl|theorem|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;dp;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
t Kp7063
s/^dcl|opaque|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/pc|\2|\3\4;sc|ck|n||||\3;dr;sc|ck|n||||\4;dr;ty|\3;ds;ty|\4;dv|\3;ok|{t \1|\2|\3|\4};/
t Kp7063
b end
:Kp6465
/^decl|/{
/{U /!s/^\(decl|[a-z]*|[^|;]*|\([^|;]*\)|.*\)$/\1{U \2}/
}
s/^decl|bad|\([^|;]*\)|.*/REJECT: malformed declaration \1/
t top
s/^decl|same|\([^|;]*\)|/en|\1;&/
t Kp656e
/{Q}/s/^decl|\([a-z]\)/dcl|\1/
t top
s/^decl|\([a-z]*\)|\([^|;]*\)|/en|\2;&/
t Kp656e
b end
:Kp6475
s/^du|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/en|\3;du|\1\3\4/
t Kp656e
b end
:Kp6564
s/^ed|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\5 ||\1;ef|\5 |\2;gc|\5 ;\4~\5i~\6{x \5|\3}/
t top
b end
:Kp656e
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
b end
:Kp6571
s/^eq|\([^|;]*\)|\1;//
t top
s/^eq|\([^|;]*\)|\([^|;]*\);/wh|\1;nd;l1|\2;/
t Kp7768
b end
:Kp6577
s/^ew|\([^|;]*\)|\1;//
t top
s/^ew|!\([^ |;]*\) |!\([^ |;]*\) ;/le|\1|\2;le|\2|\1;/
t Kp6c65
s/^ew|\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\) |\1\(:[^ |;]*\) ;/lq|\2|\3;/
t Kp6c71
s/^ew|(\([LP]\) \([^|;]*\)|(\1 \([^|;]*\);/sc|sp|n||||\2;eb|\3;/
t Kp7363
s/^ew|+0 |Nat.zero ;//
t top
s/^ew|Nat.zero |+0 ;//
t top
s/^ew|+\([1-9][0-9]*\) |\([^+][^|;]*\);/NS|\1|1;L0;ey|\2;/
t top
s/^ew|\([^+][^|;]*\)|+\([1-9][0-9]*\) ;/NS|\2|1;L0;ey|\1;/
t top
s/^ew|"\([0-9u,.]*\) |\([^"][^|;]*\);/S1|\1|;ex|\2;/
t Kp5331
s/^ew|\([^"][^|;]*\)|"\([0-9u,.]*\) ;/S1|\2|;ex|\1;/
t Kp5331
s/^ew|(J \([^ ]* %i* \)\([^|;]*\)|(J \1\([^|;]*\);/eq|\2|\3;/
t Kp6571
s/^ew|(L \([^|;]*\)|\([^(][^|;]*\);/sc|sp|n||||\1;en|\2;/
t Kp7363
s/^ew|(L \([^|;]*\)|\(([AJ] [^|;]*\);/sc|sp|n||||\1;en|\2;/
t Kp7363
s/^ew|\([^(][^|;]*\)|(L \([^|;]*\);/sc|sp|n||||\2;en|\1;/
t Kp7363
s/^ew|\(([AJ] [^|;]*\)|(L \([^|;]*\);/sc|sp|n||||\2;en|\1;/
t Kp7363
s/^ew|(A \([^|;]*\)|(A \([^|;]*\);/sc|sp|n||||\1;ea|\2;!K|xs|(A \1|(A \2;/
t Kp7363
s/^ew|\([^|;]*\)|\([^|;]*\);/xs|\1|\2;/
t Kp7873
b end
:Kp6578
s/^ex|\(-[0-9]*\) ;\(.*{v \1|\([^}]*\)}.*\)$/=\3;\2/
t topr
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
b end
:Kp666c
s/^fl|\([^|;]*\)|\(@[0-9]*\) \([^|;]*\);\(.*{x \2|\([^}]*\)}.*\)$/ty|\5;fu|\2;po|\2||\5;fl|\1|\3;\4/
t Kp7479
s/^fl|[^|;]*|;//
t top
b end
:Kp6678
s/^fx|\([^|;]*\)|\([^$[|;-][^$[|;-]*\)/fx|\1\2|/
t Kp6678
s/^fx|\([^|;]*\)|\(\$[A-Za-z_][^ ]* \)/fx|\1\2|/
t Kp6678
s/^fx|\([^|;]*\)|\([$[-][^ ]*\) \([^;]*\);/ex|\2 ;fy|\1|\3;/
t Kp6578
s/^fx|\([^|;]*\)|;/=\1;/
t topr
b end
:Kp6763
s/^gc|\(@[0-9]*\) ;\(.*\){x \1|.*$/\2/
t top
s/^gc|[^;]*;//
t top
b end
:Kp676d
s/^gm|&\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_m \1|\([^}]*\)}.*\)$/gm|\2|\3\6 |\4;\5/
t Kp676d
s/^gm|\$\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_k \1|\([^|}]*\)|.*\)$/gm|\2|\3|\4\6;\5/
t Kp676d
s/^gm||\([^|;]*\)|\([^|;]*\);\(.*{_p \([^}]*\)}.*\)$/\3{_H \4\1\2}/
t top
b end
:Kp6774
s/^gt|&\([^ ]*\) [^&$|;]*\([^|;]*\);\(.*{_A \1|\([^}]*\)}.*{_m \1|\([^}]*\)}.*\)$/ap||\4|\5 |\4;gu|\1;gt|\2;\3/
t Kp6170
s/^gt|\$[^ ]* [^&$|;]*\([^|;]*\);/gt|\1;/
t Kp6774
s/^gt|;//
t top
b end
:Kp6861
s/^ha|\([^|;]*\)|\(@[0-9]*\) \([^|;]*\)|\([^|;]*\);\(.*{_r \2|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\7|\2 |\7;hb|\1|\3|\4|\6|\7|\8;\5/
t Kp6170
s/^ha|\([^|;]*\)|@[0-9]* \([^|;]*\)|\([^|;]*\);/ha|\1|\2|\3;/
t Kp6861
s/^ha|\([^|;]*\)||\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_c \1|[^|}]*|\([^|}]*\)|.*\)$/ap||\5\6|\1\4 |\5\6;hf|\1|\2;\3/
t Kp6170
b end
:Kp6863
s/^hc|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_A \4|\([^}]*\)}.*{_m \4|\([^}]*\)}.*\)$/ap||\8|\9 |\6;hd|\1|\2|\3|\5;\7/
t Kp6170
b end
:Kp6961
s/^ia|(A \([^|]*\)|(A \([^|]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\5;ib|\1|\2|\3|\4|\6;/
t Kp7363
s/^ia|(A \([^|]*\)||\([^|]*\)|\([^|]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\4;ic|\1|\2|\3|\5;/
t Kp7363
s/^ia|[^;]*|\([^|;]*\);/=\1;/
t topr
b end
:Kp6965
s/^ie|[^;]*;id|\([^:|;]*\)/en|\1;&/
t Kp656e
b end
:Kp696a
/^ij|/{
:ijl
s/^\(ij|\(i*\)\([^ |;]* \)*\)\2 \([^|;]*\)|\([^|;]*\)|/\1\5\4|\5|/
t ijl
s/^ij|i\(ii*[^|;]*\)|[^|;]*|/im|\1|/
s/^ij|i\([^|;]*\)|[^|;]*||\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
s/^ij|.*/REJECT: an iota rule and its arguments do not fit/
b top
}
b end
:Kp696d
s/^im|\([^|;]*\)|\([^ (|;][^ |;]* \)\([^|;]*\)|/ij|\1|\2|\3|/
t Kp696a
s/^im|\([^|;]*\)|\(([^|;]*\)|/sc|sp|n||||\2;ik|\1|/
t Kp7363
b end
:Kp6970
s/^ip|(A \([^|]*\)|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\3;iq|\1|\2|\4|\5;/
t Kp7363
s/^ip||[^;]*;ix|[^;]*;id|\([^:|;]*\)/en|\1;&/
t Kp656e
b end
:Kp6a61
s/^ja|&[^ ]* [^&$|;]*\([^|;]*\);/ja|\1;/
t Kp6a61
s/^ja|\$\([^ ]*\) [^&$|;]*\([^|;]*\);\(.*{_c \1|[^|}]*|\([^|}]*\)|.*\)$/jv|\1|\4|;ja|\2;\3/
t Kp6a76
s/^ja|;//
t top
b end
:Kp6a64
s/^jd|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_y \1|\([^}]*\)}.*{_c \2|[^|}]*|\([^|}]*\)|.*{_H \([^}]*\)}.*\)$/mk|L|\7\5\6|\3;jc|\2;\4/
t Kp6d6b
b end
:Kp6a76
s/^jv|\([^|;]*\)|\(@[0-9]*\) \([^|;]*\)|\([^|;]*\);\(.*{_r \2|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\7|\2 |\7;jw|\1|\3|\4|\6|\7|\8;\5/
t Kp6170
s/^jv|\([^|;]*\)|@[0-9]* \([^|;]*\)|\([^|;]*\);/jv|\1|\2|\3;/
t Kp6a76
s/^jv|\([^|;]*\)||\([^|;]*\);\(.*{_c \1|[^|}]*|\([^|}]*\)|.*{_k \1|\([^|}]*\)|\([^}]*\)}.*\)$/ap||\4\6|\5|\4\2;jb|\1;\3/
t Kp6170
b end
:Kp6a78
s/^jx|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_W \([^}]*\)}.*{_H \([^}]*\)}.*{_G \1|\([^}]*\)}.*\)$/ap||\7|\1.rec\5 |\6\3;jy|\2;\4/
t Kp6170
b end
:Kp6b33
s/^k3|(A \([^|]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\2;k4|\1|\3|\4|\5|\6;/
t Kp7363
s/^k3||[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ap||\3|\2|\1;k5|\4;/
t Kp6170
b end
:Kp6b37
s/^k7|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\)|\3|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/k3|\7|\5||\6\4 |\7|\8;/
t Kp6b33
s/^k7|[^;]*;/X|the major premise has another type;/
t top
b end
:Kp6b43
s/^kC|[^|;]*|&\([^ ]*\) \([^&$|;]*\)\([^|;]*\)|\([^&;]*\)&\([^;]*\);\(.*{_s \([^}]*\)}.*\)$/kD|\1|\3|\4{a \1|\7|\2|}{I \1}\&\5;\6/
t Kp6b44
s/^kC|\([^|;]*\)|\$\([^ ]*\) \([^&$|;]*\)\([^|;]*\)|\([^&;]*\)&\([^;]*\);\(.*{_s \([^}]*\)}.*{_Q \2|\([^}]*\)}.*\)$/kC|\1|\4|\5{a \2|\8|\3|}{C \2|\1}{j \1|\2}\&\6{r \1.rec|\2|\9};\7/
t Kp6b43
s/^kC|[^|;]*||\([^&;]*\)&\([^;]*\);/kE|\1\2;/
t Kp6b45
b end
:Kp6b44
s/^kD|\([^|;]*\)|\([^|;]*\)|\([^&;]*\)&\([^;]*\);\(.*{_R \([^}]*\)}.*{_Y \1|\([^}]*\)}.*{_P \1|\([^}]*\)}.*{_Z \([^}]*\)}.*\)$/kC|\1|\2|\3\&\4{a \1.rec|\6|\7|}{R \1.rec|\8|\9}{i \1|\9|};\5/
t Kp6b43
b end
:Kp6b45
s/^kE|\([^;]*\);\(.*{_S \([^}]*\)}.*\)$/kF|\1{S \3};\2/
t Kp6b46
s/^kE|/kF|/
t Kp6b46
b end
:Kp6b46
s/^kF|\([^;]*\);\(.*{_K \([^}]*\)}.*\)$/vf|\1{K \3};\2/
t Kp7666
s/^kF|/vf|/
t Kp7666
b end
:Kp6b4b
s/^kK|\([^|;]*\);\(.*{_p \([^}]*\)}.*\)$/ap||\3||;kA|\1;\2/
t Kp6170
b end
:Kp6b6e
s/^kn;\(=[^;]*;\)\{0,1\}id|[^;]*|\([^|;]*\);/=\2;/
t topr
b end
:Kp6b73
s/^ks;\(.*{_y .*{_y .*\)$/\1/
t top
s/^ks;\(.*{_c .*{_c .*\)$/\1/
t top
s/^ks;\(.*{_u 0}.*{_c \([^|}]*\)|\([^|}]*\)||[^}]*}.*\)$/kt;\1{_K \3.rec|\3|\2}/
t Kp6b74
s/^ks;/kt;/
t Kp6b74
b end
:Kp6b74
s/^kt;\(.*{_r .*\)$/\1/
t top
s/^kt;\(.*{_p \([^}]*\)}.*{_y [^|}]*|}.*{_c \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|.*\)$/ap||\2||;kv|\5;ku|\4|\3;\1/
t Kp6170
s/^kt;//
t top
b end
:Kp6c62
s/^lb|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\);/en|\5;lc|\1|\2|\3;/
t Kp656e
s/^lb|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ld|\1||\2|\3;/
t Kp6c64
b end
:Kp6c64
s/^ld|||\([^;]*\);/ew|\1;/
t Kp6577
s/^ld|[0-9]*||\([^|;]*\)|\([^|;]*\);/du|\1;nd;l4|\2;/
t Kp6475
s/^ld||[0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l2|\1;/
t Kp6475
s/^ld|\([0-9]*\)1[0-9]*|\1[0][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)2[0-9]*|\1[01][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)3[0-9]*|\1[012][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)4[0-9]*|\1[0123][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)5[0-9]*|\1[01234][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)6[0-9]*|\1[012345][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)7[0-9]*|\1[0123456][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)8[0-9]*|\1[01234567][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)9[0-9]*|\1[012345678][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\2;nd;l4|\3;/
t Kp6475
s/^ld|\([0-9]*\)0[0-9]*|\1[123456789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|\([0-9]*\)1[0-9]*|\1[23456789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|\([0-9]*\)2[0-9]*|\1[3456789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|\([0-9]*\)3[0-9]*|\1[456789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|\([0-9]*\)4[0-9]*|\1[56789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|\([0-9]*\)5[0-9]*|\1[6789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|\([0-9]*\)6[0-9]*|\1[789][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|\([0-9]*\)7[0-9]*|\1[89][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|\([0-9]*\)8[0-9]*|\1[9][0-9]*|\([^|;]*\)|\([^|;]*\);/du|\3;nd;l2|\2;/
t Kp6475
s/^ld|[0-9]*|[0-9]*|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^|;]*\)|\(\((A \)*\3[: ][^|;]*\);/ls|\1|\4;!K|lf|\1|\4;/
t Kp6c73
s/^ld|[0-9]*|[0-9]*|\([^;]*\);/lf|\1;/
t Kp6c66
b end
:Kp6c65
s/^\(le[^;]*[|<,]\)0/\1[_]/
t top
s/^\(le[^;]*[|<,]\)\('[^']*'\)/\1[\2]/
t top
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
s/^le|\([^;]*i<\[[^]]*\],\[[^]+']*'\([^']*\)'[^;]*\);/lz|\2|\1;lx|\2|\1;/
t Kp6c7a
s/^le|\[_\(+*\)\]|\(\[[^]]*[^]+ ]\1[^]]*\]\);/le|[]|\2;/
t Kp6c65
s/^le|\[_\(+*\) \([^]]*\)\]|\(\[[^]]*[^]+ ]\1[^]]*\]\);/le|[\2]|\3;/
t Kp6c65
s/^le|\['\([^']*\)'\(+*\)\]|\(\[[^]]*'\1'\2[^]]*\]\);/le|[]|\3;/
t Kp6c65
s/^le|\['\([^']*\)'\(+*\) \([^]]*\)\]|\(\[[^]]*'\1'\2[^]]*\]\);/le|[\3]|\4;/
t Kp6c65
s/^le|\[\]|[^;]*;//
t top
s/^le|\([^|;]*\)|\([^;]*\);/X|universe level constraint fails, \1 <= \2;/
t top
b end
:Kp6c66
s/^lf|\([^|;]*\)|\([^|;]*\);/du|\1;nd;l5|\2;/
t Kp6475
b end
:Kp6c71
s/^lq|:\([^:|]*\)\([^|]*\)|:\([^:|]*\)\([^|;]*\);/le|\1|\3;le|\3|\1;lq|\2|\4;/
t Kp6c65
s/^lq||;//
t top
s/^lq|[^;]*;/X|wrong number of universe levels;/
t top
b end
:Kp6c73
s/^ls|\([^|;]*\)|\1;//
t top
s/^ls|\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\) |\1\(:[^ |;]*\) ;/lq|\2|\3;/
t Kp6c71
s/^ls|(A \([^|;]*\)|(A \([^|;]*\);/sc|sp|n||||\1;lg|\2;/
t Kp7363
s/^ls|\([^|;]*\)|\([^|;]*\);/X|`\1` and `\2` are not definitionally equal;/
t top
b end
:Kp6c77
s/^lw|\([^|;]*\)|\1;//
t top
s/^lw|\(\((A \)*\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[: ][^;]*\);/en|\3;la|\1;/
t Kp656e
s/^lw|\([^;]*\);/lb||\1;/
t Kp6c62
b end
:Kp6c78
s/^lx|\([^|]*\)|\([^;]*\)'\1'/lx|\1|\2"\1"+/
t Kp6c78
s/^lx|[^|]*|/ly|/
t Kp6c79
b end
:Kp6c79
s/^ly|\([^;]*\)"/ly|\1'/
t Kp6c79
s/^ly|/le|/
t Kp6c65
b end
:Kp6c7a
s/^lz|\([^|]*\)|\([^;]*\)'\1'/lz|\1|\2_/
t Kp6c7a
s/^lz|[^|]*|/le|/
t Kp6c65
b end
:Kp6d6b
s/^mk|\([PL]\)|\([^|;]*\)\(@[0-9]*\) |\([^|;]*\);\(.*{x \3|\([^}]*\)}.*\)$/sc|ab|n||\3 ||\4;ml|\1|\2|\6;\5/
t Kp7363
s/^mk|[PL]||\([^|;]*\);/=\1;/
t topr
b end
:Kp6e4e
s/^nN|[&$]\([^ ]*\) [^|;]*|[^|;]* \1 .*/REJECT: \1 declared twice/
t top
s/^nN|&\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^|;]*\);/nm|\2|\3 \1 \1.rec ;/
t Kp6e6d
s/^nN|\$\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^|;]*\);/nm|\2|\3 \1 ;/
t Kp6e6d
b end
:Kp6e6d
/{Q}/s/^nm|\([&$]\)/nN|\1/
t Kp6e4e
s/^nm|\([&$]\)\([^ ]*\) /en|\2;nM|\1\2 /
t Kp656e
s/^nm||[^;]*;//
t top
b end
:Kp6e7a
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
t topr
b end
:Kp6f63
s/^oc|\([^ |;]*\) \([^|;]*\)|\([^|;]*\);/oc|\1|\3;oc|\2|\3;/
t Kp6f63
s/^oc||[^;]*;//
t top
s/^oc|\([^|;]*\)|\([^|;]* \)\{0,1\}\1[ :].*/REJECT: \1 occurs where it may not/
t top
s/^oc|[^;]*;//
t top
b end
:Kp6f6b
s/^ok|\([^;]*\);.*/ACCEPT \1/
t top
b end
:Kp6f70
s/^op|\(@[0-9]*\) \([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\3;oq|\1|\2;/
t Kp7363
s/^op||\([^|;]*\);/=\1;/
t topr
s/^op|.*/REJECT: a declaration does not take the parameters of its inductive type/
t top
b end
:Kp7063
s/^pc|\([^|]*:\([^:|]*\)\)\(\(:[^|]*\)*\)|\([^;']*\)'\2'/pc|\1\3|\5/
t Kp7063
s/^pc|[^|]*|[^;']*;//
t top
s/^pc|[^|]*|[^;']*'\([^']*\)'.*/REJECT: undeclared universe parameter \1/
t top
b end
:Kp706a
s/^pj|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_y \1|\([^}]*\)}.*\)$/ap||\8\9|\1\7 |\8;pq|\2|\1|\3|\4|\5;\6/
t Kp6170
s/^pj|[^|;]*|\([^|;]*\)|[^|;]*|[^|;]*|\([^|;]*\);/oc|\1|\2;/
t Kp6f63
b end
:Kp706f
s/^po|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\3;fx;pw|\1|\2;/
t Kp7768
b end
:Kp7075
s/^\(pu|[^;']*\)'\([^']*\)'\(.*{U [^}]*:\2[:}]\)/\1^\2^\3/
t top
s/^pu|[^;']*'\([^']*\)'.*/REJECT: undeclared universe parameter \1/
t top
/^pu|/{
s/^pu|\([^;]*\);/=\1;/
y/^/'/
b top
}
b end
:Kp7078
s/^px|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\4;py|\1|\2|\3;/
t Kp7363
s/^px|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\)\([^ (!#@|;:][^ |;:]*\)\([^|;]*\);/pj|\6|\1|\2|\3|\4\6\7;/
t Kp706a
s/^px|\([^|;]*\)|[^|;]*|[^|;]*|\([^|;]*\);/oc|\1|\2;/
t Kp6f63
b end
:Kp7161
s/^qa|\([^|;]*\)|\([^|;]*\)|&\([^ ]*\) \([^&$|;]*\)\([^|;]*\);\(.*\)$/qv|\1|;qn|\&\3 \4\5|;tw|\2||\4;qt|\&\3 \4\5;\6{_s \1}/
t Kp7176
b end
:Kp7162
s/^qb|&[^ ]* [^&$|;]*\([^|;]*\);/qb|\1;/
t Kp7162
s/^qb|\$\([^ ]*\) [^&$|;]*\([^|;]*\);\(.*{_c \1|[^|}]*|\([^|}]*\)|.*\)$/ha|\1|\4|;qb|\2;\3/
t Kp6861
s/^qb|;//
t top
b end
:Kp7163
s/^qc|[^|;]*|&\([^ ]*\) [^&$|;]*\([^|;]*\);/qc|\1|\2;/
t Kp7163
s/^qc|\([^|;]*\)|\$\([^ ]*\) \([^&$|;]*\)\([^|;]*\);\(.*{_p \([^}]*\)}.*\)$/ty|\3;ds;op|\6|\3;qd|\1|\2;qc|\1|\4;\5/
t Kp7479
s/^qc|[^|;]*|;//
t top
b end
:Kp7165
s/^qe;\(.*{_u \([^}]*\)}.*\)$/nz|\2;qf;\1/
t Kp6e7a
b end
:Kp7167
s/^qg|\(@[0-9]*\) \([^|;]*\)|\([^|;]*\);\(.*{_z \1}.*\)$/qg|\2|\3;\4/
t Kp7167
s/^qg|\(@[0-9]*\) \([^|;]*\)|\(\([^|;]* \)\{0,1\}\1 [^|;]*\);/qg|\2|\3;/
t Kp7167
s/^qg||[^;]*;\(.*\)$/\1{_E L}/
t top
s/^qg|[^;]*;\(.*\)$/\1{_E S}/
t top
b end
:Kp7169
s/^qi||\([^|;]*\);/=\1;/
t topr
s/^qi|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\1;qj|\2;/
t Kp7363
b end
:Kp716b
s/^qk|\([^|;]*\);\(.*{_s [^}]*:\1[:}].*\)$/qk|\1_;\2/
t Kp716b
s/^qk|\([^|;]*\);\(.*{_s \([^}]*\)}.*{_v \([^}]*\)}.*\)$/\2{_R :\1\3}{_W :'\1'\4}{_S !'\1' }/
t top
b end
:Kp716d
s/^qm;\(.*{_E L}.*\)$/qk|r;\1/
t Kp716b
s/^qm;\(.*{_s \([^}]*\)}.*{_v \([^}]*\)}.*\)$/\1{_R \2}{_W \3}{_S !0 }/
t top
b end
:Kp716e
s/^qn|&\([^ ]*\) \([^&$|;]*\)\([^|;]*\)|\([^|;]*\);\(.*{_s \([^}]*\)}.*\)$/qn|\3|\4\1 ;\5{a \1|\6|\2|}/
t Kp716e
s/^qn|\$[^ ]* [^&$|;]*\([^|;]*\)|/qn|\1|/
t Kp716e
s/^qn||\([^|;]*\);\(.*\)$/\2{_N \1}/
t top
b end
:Kp716f
s/^qo|&\([^ ]*\) [^&$|;]*\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_y \1|\([^}]*\)}.*\)$/ap||\5\6|\1\4 |\5\6;qp|\1;qo|\2;\3/
t Kp6170
s/^qo|\$[^ ]* [^&$|;]*\([^|;]*\);/qo|\1;/
t Kp716f
s/^qo|;//
t top
b end
:Kp7175
s/^qu|&\([^ ]*\) \([^&$|;]*\)\([^|;]*\);\(.*{_p \([^}]*\)}.*\)$/op|\5|\2;qw|\1;qu|\3;\4/
t Kp6f70
s/^qu|\$[^ ]* [^&$|;]*\([^|;]*\);/qu|\1;/
t Kp7175
s/^qu|;//
t top
b end
:Kp7176
s/^qv|:\([^:|]*\)\([^|;]*\)|\([^;]*\);/qv|\2|\3:'\1';/
t Kp7176
s/^qv||\([^;]*\);\(.*\)$/\2{_v \1}/
t top
b end
:Kp7179
s/^qy|&[^ ]* \([^&$|;]*\)\([^|;]*\);/sc|ck|n||||\1;dr;ty|\1;ds;qy|\2;/
t Kp7363
s/^qy|\$[^ ]* \([^&$|;]*\)\([^|;]*\);/sc|ck|n||||\1;dr;qy|\2;/
t Kp7363
s/^qy|;//
t top
b end
:Kp7273
s/^rs|[^ |;]* \([^|;]*\)|\([^|;]*\);/sc|sp|n||||\2;ru|\1;/
t Kp7363
s/^rs||;//
t top
s/^rs|.*/REJECT: wrong number of indices/
t top
b end
:Kp7363
s/^sc|in|n||\([([][^|;]*\)||\([^;]*\);\([^~]*\)~@\([0-9]*\)~\(.*\)$/sc|in|n||-\4 ||\2;\3~@\4i~\5{v -\4|\1}/
t top
s/^sc|sp|n||||\([^ (|;][^ |;]* \)\([^|;]*\);/=\1|\2;/
t topr
s/^sc|in|n||\([^ (|;[][^ |;]*\) ||# ;/=\1 ;/
t topr
s/^sc|in|n||[^ (|;[][^ |;]* ||\([^ (|;#[][^ |;]* \);/=\1;/
t topr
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
b end
:Kp7376
s/^sv|:\([^:|]*\)\([^|;]*\)|\([^;]*\);/sv|\2|\3:'\1';/
t Kp7376
s/^sv||\([^;]*\);/=\1;/
t topr
b end
:Kp7469
s/^t\([iy]\)|\([$[-][^ ]*\) ;/ex|\2 ;tx|\1;/
t Kp6578
s/^\(t[iy]\)|(J \([^ ]*\) \(%i*\) \([^;]*\);/\1|\4;y1|\2|\3|\4;/
t top
s/^ti|\([^(]\)/ty|\1/
t Kp7479
s/^ti|(A \([^;]*\);/sc|sp|n||||\1;tj;/
t Kp7363
s/^ti|(L \([^;]*\);/sc|sp|n||||\1;t1;/
t Kp7363
s/^ti|(P \([^;]*\);/sc|sp|n||||\1;t3;/
t Kp7363
s/^ti|(Z \([^;]*\);/sc|sp|n||||\1;t7;/
t Kp7363
b end
:Kp7477
s/^tw|i\(i*\)|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\3;tf|\1|\2;/
t Kp7363
s/^tw|\*|\([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\2;tf|*|\1;/
t Kp7363
s/^tw|\**|\([^|;]*\)|\([^|;]*\);/=\1|\2;/
t topr
s/^tw|.*/REJECT: fewer binders than parameters/
t top
b end
:Kp7479
s/^t\([iy]\)|\([$[-][^ ]*\) ;/ex|\2 ;tx|\1;/
t Kp6578
s/^ty|!\([^ |;]*\) ;/=!s<\1> ;/
t topr
s/^ty|+[0-9][0-9]* ;/=Nat ;/
t topr
s/^ty|"[0-9u,.]* ;/=String ;/
t topr
s/^ty|\(@[0-9]*\) ;\(.*{x \1|\([^}]*\)}.*\)$/=\3;\2/
t topr
/{a /s/^ty|\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* ;\(.*{[adt] \1|\([^|}]*\)|\([^|}]*\)|.*\)$/ui|\4|\2|\5;\3/
t Kp7569
s/^ty|\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)* ;/en|\1;&/
t Kp656e
s/^ty|\([^ (|;][^ |;]*\) ;.*/REJECT: unknown constant \1/
t top
s/^ty|(A \([^;]*\);/sc|sp|n||||\1;ta;/
t Kp7363
s/^\(t[iy]\)|(J \([^ ]*\) \(%i*\) \([^;]*\);/\1|\4;y1|\2|\3|\4;/
t top
s/^ty|(L \([^;]*\);/sc|sp|n||||\1;tl;/
t Kp7363
s/^ty|(P \([^;]*\);/sc|sp|n||||\1;pa;/
t Kp7363
s/^ty|(Z \([^;]*\);/sc|sp|n||||\1;za;/
t Kp7363
b end
:Kp7569
s/^\(ui|[^|]*|[^|']*\)'/\1^/
t top
s/^\(ui|\([^|]*[^|]\)|\([^|]*\)|[^;]*[$[]:[0-9]*\)\([= ]\)/\1\\\2\\\3\4/
t top
s/^ui|:\([^:|]*\)\(\(:[^:|]*\)*\)|:\([^:|]*\)\(\(:[^:|]*\)*\)|\([^;]*\)'\1'/ui|:\1\2|:\4\5|\7\4/
t Kp7569
s/^ui|:[^:|]*\([^|]*\)|:[^:|]*\([^|]*\)|/ui|\1|\2|/
t Kp7569
/^ui|||/{
s/^ui|||\([^;]*\);/=\1;/
y/^/'/
b top
}
s/^ui|.*/REJECT: wrong number of universe levels/
t top
b end
:Kp7630
s/^\(v0|[^;]*[ |]\)\([^ |};:]*\)\.rec\([:| ][^;]*;.*{_7 \2|\([^|}]*\)|\)/\1\4\3/
t top
s/^\(v0|[^;]*\){[aIij] \([^|}]*\)\(|[^}]*\)\{0,1\}}\([^;]*;.*{_7 \2|\)/\1\4/
t top
s/^\(v0|[^;]*\){a \(\([^|}]*\)\.[^|}]*\)|[^}]*}{C \2|\3}\([^;]*;.*{_7 \3|\)/\1\4/
t top
s/^v0|\([^;]*{R \([^|}]*\)|[^|}]*|\)[^}]*\(}[^;]*;.*\){_7 \(\([^|}]*\)|\2|\([^|}]*\)|[^}]*\)}/vf|\1\6\3{_9 \4}/
t Kp7666
s/^v0|.*/REJECT: the recursor of an auxiliary type is missing/
t top
b end
:Kp7635
/^v5|\([^|;]* \)\{0,1\}\([^ (|;:][^ |;:]*\)\(:[^ |;]*\)\{0,1\} [^;]*;.*{_0 \([^}]* \)\{0,1\}\2 /s/^v5|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*|\([^|;]*\)|[^|;]*|\([^|;]*\);/vn|\4|\2|\5|\1|\3|\6;/
t Kp766e
s/^v5|[^|;]*|[^|;]*|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/vw|\1\2\3 |\4;/
t Kp7677
b end
:Kp7636
s/^\(v6|[^;]*;vj|[^;]*\)\( \((A \)*\)\([^;]*;.*{_3 \2}\)/\1 \4/
t top
s/^\(v6|[^;]*;vj|[^;]*\)\(|\((A \)*\)\([^;]*;.*{_4 \2}\)/\1|\4/
t top
s/^v6|[^;]*;vj|[^;]*.*/REJECT: an auxiliary type is left in a nested inductive declaration/
t top
s/^v6|\([^|;]*\)|\([^|;]*\)|\(:[^ ]*\) \([^;]*\);vj|\([^;]*;.*{_v \3}.*{_2 \([^}]*\)}.*{_9 \1|[^|}]*|[^|}]*|[^|}]*|\([^}]*\)}.*\)$/vk|\6|\7|\4;vj|\1|\2|\5/
t Kp766b
s/^v6|\([^|;]*\)|\([^|;]*\)| \([^;]*\);vj|\([^;]*;.*{_v }.*{_2 \([^}]*\)}.*{_9 \1|[^|}]*|[^|}]*|[^|}]*|\([^}]*\)}.*\)$/vk|\5|\6|\3;vj|\1|\2|\4/
t Kp766b
s/^v6|.*/REJECT: an auxiliary type is used at other levels/
t top
b end
:Kp7637
s/^\(v7|.*\){_9 [^}]*}/\1/
t top
s/^v7|/vf|/
t Kp7666
b end
:Kp7641
s/^vA|\([^|;]*\)|\([^|;]*\)|\(&[^ ]* \([^&$|;]*\)[^|;]*\)|#\(i*\);/qv|\2|;tw|\5||\4;vB|\1|\2|\3|#\5;/
t Kp7176
b end
:Kp7643
s/^vC|\([^|;]*\)|\(&[^ ]* [^&$|;]*\)\([^|;]*\);/vC|\1\2|\3;/
t Kp7643
s/^vC|\([^|;]*\)|\$\([^ ]*\) \([^&$|;]*\)\([^|;]*\);\(.*{_2 \([^}]*\)}.*\)$/vo|\6|\3;vD|\1|\2|\3|\4;\5/
t Kp766f
s/^vC|\([^|;]*\)|;vZ|\([^|;]*\)|\([^|;]*\)|\(#i*\);/dO|\2|\3|\1|\4;/
t Kp644f
s/^vC|.*/REJECT: malformed inductive declaration/
t top
b end
:Kp7648
s/^vH|\([^|;]*\)|\([^|;]*\);\(.*\){_8 \([^}]*\)}\(.*\)$/vC|\1|\2\4;\3\5/
t Kp7643
s/^vH|/vC|/
t Kp7643
b end
:Kp7652
s/^vR|\([^|;]*\)|\([^|;]*\)|/en|\2;vW|\1|\2|/
t Kp656e
b end
:Kp7658
s/^vX|\([^|;]*\)|\([^|;]*\)|/en|\2;v1|\1|\2|/
t Kp656e
b end
:Kp7666
s/^vf|\([^;]*\);\(.*\){_6 \([^}]*\)}\(.*\)$/v0|\1;\2\4{_7 \3}/
t Kp7630
/{_9 /s/^vf|/vg|/
t Kp7667
/{_5 [1-9]/s/^vf|[^;]*\._n[0-9][^;]*;.*/REJECT: an auxiliary type is left in a nested inductive declaration/
t top
/{_5 [1-9]/s/^vf|[^;]*{a \([^|}]*\)|[^;]*{a \1|.*/REJECT: \1 is declared twice/
t top
s/^\(vf|[^;]*{i [^|}]*|[^|}]*|\)\(}[^;]*;.*{_1}\)/\1m\2/
t top
s/^vf|/ok|/
t Kp6f6b
b end
:Kp7667
s/^\(vg|[^;]*|\)[^ |};:(]*\._n[0-9][0-9]*\.\([^|}]*|\)/\1\2/
t top
s/^vg|\([^;]*[ |]\)\([^ |};:(]*\._n[0-9][0-9]*\)\([: ][^|};]*\)\([^;]*\);/v6|\2||\3;vj|\1\4;/
t Kp7636
s/^vg|\([^;]*[ |]\)\([^ |};:(]*\._n[0-9][0-9]*\)\.\([^ |};:]*\)\([: ][^|};]*\)\([^;]*\);/v6|\2|\3|\4;vj|\1\5;/
t Kp7636
s/^vg|/v7|/
t Kp7637
b end
:Kp7669
s/^vi|\([^|;][^|;]*\)|(P \([^;]*\);/sc|sp|n||||\1;vI|\2;/
t Kp7363
s/^vi||\([^|;]*\);/fx||\1;/
t Kp6678
s/^vi|.*/REJECT: malformed nested inductive declaration/
t top
b end
:Kp766b
s/^vk|\(@[0-9]*\) \([^|;]*\)|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\4;vl|\1|\2|\3;/
t Kp7363
s/^vk||\([^|;]*\)|\([^|;]*\);vj|\([^|;]*\)||\([^;]*\)\([^;]*\);\(.*{_9 \3|[^|}]*|\([^|}]*\)|\([^|}]*\)|.*\)$/vg|\4\7\8 \1\2\5;\6/
t Kp7667
s/^vk||\([^|;]*\)|\([^|;]*\);vj|\([^|;]*\)|\([^|;]*\)|\([^;]*\)\([^;]*\);\(.*{_9 \3|[^|}]*|\([^|}]*\)|[^:|}]*\([^|}]*\)|.*\)$/vg|\5\8\4\9 \1\2\6;\7/
t Kp7667
b end
:Kp766d
s/^vm|&\([^ ]*\) [^&$|;]*\([^|;]*\)|\([^;]*\);/vm|\2|\3\1 ;/
t Kp766d
s/^vm|\$[^ ]* [^&$|;]*\([^|;]*\)|/vm|\1|/
t Kp766d
s/^vm||\([^ ;]* [^ ;][^;]*\);\(.*\)$/\2{_0 \1}{_1}/
t top
s/^vm||\([^;]*\);\(.*\)$/\2{_0 \1}/
t top
s/^vm|.*/REJECT: malformed inductive declaration/
t top
b end
:Kp766e
s/^vn|[^|;]*|[^|;]*|[^|;]*|[^|;]*#.*/REJECT: the parameters of a nested inductive type contain local variables/
t top
s/^vn|[^|;]*|[^|;]*|[^|;]*|[^|;]*([LPZ] .*/REJECT: a binder in the parameters of a nested inductive type is not supported/
t top
s/^vn|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;\(.*{_6 \([^|}]*\)|[^|}]*|[^|}]*|\3|\4}.*\)$/vt|\1|\2|\7|\5;\6/
t Kp7674
s/^vn|\([^|;]*|[^|;]*|\([^|;]*\)|\([^|;]*\)|[^|;]*|\([^|;]*\)\);\(.*\){_5 \([0-9]*\)}/Na|\6|1;vK|\2|\3|\4;vn|\1;\5/
t top
b end
:Kp766f
s/^vo|\(@[0-9]*\) \([^|;]*\)|(P \([^;]*\);/sc|sp|n||||\3;vp|\1|\2;/
t Kp7363
s/^vo||\([^|;]*\);/=\1;/
t topr
s/^vo|.*/REJECT: a declaration does not take the parameters of its inductive type/
t top
b end
:Kp7674
s/^vt|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_v \([^}]*\)}.*{_2 \([^}]*\)}.*\)$/ap||\7|\3\6 |\7;vu|\1\2|\4;\5/
t Kp6170
b end
:Kp7677
s/^vw|\([^|;]*\)|\(\([^ (|;][^ |;]* \)\{1,\}\)/vw|\1\2|/
t Kp7677
s/^vw|\([^|;]*\)|\(([LPZJ] \)/vw|\1\2|/
t Kp7677
s/^vw|\([^|;]*\)|\(\((A \)\{1,\}\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)\{0,1\} \)\([^;]*;.*{_0 \([^}]* \)\{0,1\}\4 \)/vw|\1\2|\6/
t Kp7677
s/^vw|\([^|;]*\)|\(\((A \)\{1,\}\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\(:[^ |;]*\)\{0,1\} \([^;]*\);/en|\4;vx|\1|\2|\4|\5|\6;/
t Kp656e
s/^vw|\([^|;]*\)|\(\((A \)\{1,\}\)/vw|\1\2|/
t Kp7677
s/^vw|\([^|;]*\)|;/=\1;/
t topr
s/^vw|.*/REJECT: malformed term in an inductive declaration/
t top
b end
:Kp7679
s/^vy|(A \([^|;]*\)|(A \([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\4;vY|\1|\2|\3;/
t Kp7363
s/^vy||\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/=\1|\2|\3;/
t topr
s/^vy|[^;]*;vz|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/vw|\1\2\3\4 |\5;/
t Kp7677
b end
:Kp7730
s/^w0;\(.*\){w [^}]*}\(.*\)$/\1\2/
t top
s/^w0;//
t top
b end
:Kp7733
s/^\(w3|[^|;]*\)%i/\1(A %/
t top
s/^w3|\([^|;]*\)%|/w3|\1|/
t Kp7733
s/^w3|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\2;w4|\1|\3;/
t Kp7363
s/^w3||\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/sc|sp|n||||\1;w5|\2|\3;/
t Kp7363
b end
:Kp7744
s/^\(w[hD]\)|\(\((A \)*\)\([$[-][^ ]*\) \([^;]*\);/ex|\4 ;wx|\1|\2|\5;/
t Kp6578
s/^\(w[hD]|\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/en|\3;\1\3\4/
t Kp656e
s/^w[hD]|\([^;]*\);/=\1;/
t topr
b end
:Kp7768
s/^\(w[hD]\)|\(\((A \)*\)\([$[-][^ ]*\) \([^;]*\);/ex|\4 ;wx|\1|\2|\5;/
t Kp6578
s/^wh|(A Nat.succ \([^;]*\);/wh|\1;L1|(A Nat.succ \1;/
t Kp7768
s/^wh|(A (A Nat.add \([^;]*\);/L4|Na|\1|(A (A Nat.add \1;/
t Kp4c34
s/^wh|(A (A Nat.sub \([^;]*\);/L4|NS|\1|(A (A Nat.sub \1;/
t Kp4c34
s/^wh|(A (A Nat.mul \([^;]*\);/L4|Nm|\1|(A (A Nat.mul \1;/
t Kp4c34
s/^wh|(A (A Nat.div \([^;]*\);/L4|Nd|\1|(A (A Nat.div \1;/
t Kp4c34
s/^wh|(A (A Nat.mod \([^;]*\);/L4|Nr|\1|(A (A Nat.mod \1;/
t Kp4c34
s/^wh|(A (A Nat.gcd \([^;]*\);/L4|Ng|\1|(A (A Nat.gcd \1;/
t Kp4c34
s/^wh|(A (A Nat.beq \([^;]*\);/L4|Nq|\1|(A (A Nat.beq \1;/
t Kp4c34
s/^wh|(A (A Nat.ble \([^;]*\);/L4|Ne|\1|(A (A Nat.ble \1;/
t Kp4c34
s/^wh|(A (A Nat.land \([^;]*\);/L4|Nwa|\1|(A (A Nat.land \1;/
t Kp4c34
s/^wh|(A (A Nat.lor \([^;]*\);/L4|Nwo|\1|(A (A Nat.lor \1;/
t Kp4c34
s/^wh|(A (A Nat.xor \([^;]*\);/L4|Nwx|\1|(A (A Nat.xor \1;/
t Kp4c34
s/^wh|(A (A Nat.shiftLeft \([^;]*\);/L4|NL|\1|(A (A Nat.shiftLeft \1;/
t Kp4c34
s/^wh|(A (A Nat.shiftRight \([^;]*\);/L4|NR|\1|(A (A Nat.shiftRight \1;/
t Kp4c34
s/^wh|(A (A Nat.pow \([^;]*\);/L4|Np|\1|(A (A Nat.pow \1;/
t Kp4c34
s/^wh|(A Nat.log2 \([^;]*\);/wh|\1;L9|(A Nat.log2 \1;/
t Kp7768
s/^wh|\(\((A \)*\)(A (L [^ (|;]* \(\[[^ =|;]*\)=#\(\(=[^ #=|;]*\)*\) \([^ ([|;#][^ |;]*\) /wh|\1\3=\6\4 /
t Kp7768
s/^wh|\(\((A \)*\)(A (L [^ (|;]* # \([^ (|;#][^ |;]* \)/wh|\1\3/
t Kp7768
s/^wh|\(\((A \)*\)(A (L [^ (|;]* \([^ ([|;#][^ |;]* \)[^ (|;]* /wh|\1\3/
t Kp7768
s/^wh|\(\((A \)*\)(A (L \([^;]*\);/sc|sp|n||||\3;bt|\1;/
t Kp7363
s/^wh|\(\((A \)*\)(Z \([^;]*\);/sc|sp|n||||\3;zt|\1;/
t Kp7363
s/^\(w[hD]|\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ]\)/en|\3;\1\3\4/
t Kp656e
s/^wh|\(\((A \)*\)(J \([^ ]*\) \(%i*\) \([^;]*\);/sc|sp|n||||\5;w1|\1|\3|\4;/
t Kp7363
s/^w[hD]|\([^;]*\);/=\1;/
t topr
b end
:Kp7861
s/^xa|\([^|;]*\)|\([^|;]*\);/ti|\1;xb|\1|\2;/
t Kp7469
b end
:Kp7870
s/^xp|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([^|;]*\)|/en|\3;&/
t Kp656e
s/^xp|/xq|/
t Kp7871
b end
:Kp7871
s/^xq|\([^|;]*\)|\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([^|;]*\);/en|\4;&/
t Kp656e
s/^xq|/xa|/
t Kp7861
b end
:Kp7873
s/^xs|\([^|;]*\)|\([^|;]*\);/ti|\1;ei|\1|\2;/
t Kp7469
b end
:Kp7874
s/^xt|\([^|;]*\)|\1\([^ (!#@|;:][^ |;:]*\)\(:[^ |;]*\)* \([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ti|\1\2\3 \4;xu|\5;xv|\7|\4|\5|\6|%;/
t Kp7469
s/^xt|[^|;]*|\([^|;]*\)|\([^|;]*\)|[^;]*;/xa|\1|\2;/
t Kp7861
b end
:Kp7876
s/^xv|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\2;xx|\1|\3;/
t Kp7363
s/^xv|||[^;]*;//
t top
s/^xv||\([^|;]*\)|\([^;]*\);/sc|sp|n||||\1;xy|\2;/
t Kp7363
b end
:Kp7933
s/^y3|\([^|;]*\)|/en|\1;&/
t Kp656e
b end
:Kp7938
s/^y8|\([^|;]*\)|\([^;]*\);/wh|\1;y2|\2;/
t Kp7768
b end
:Kr4c30
s/^=\([0-9][0-9]*\);L0;/=(A Nat.succ +\1 ;/
t topr
b end
:Kr4c31
s/^=+\([0-9]*\) ;L1|[^;]*;/Na|\1|1;L8;/
t top
s/^=Nat\.zero ;L1|[^;]*;/=+1 ;/
t topr
s/^=[^;]*;L1|\([^;]*\);/=\1;/
t topr
b end
:Kr4c35
s/^=\([^|;]*\)|\([^|;]*\);L5|\([^|;]*\)|\([^|;]*\);/wh|\1;L6|\3|\2|\4;/
t Kp7768
b end
:Kr4c36
s/^=Nat\.zero ;L6|/=+0 ;L6|/
t topr
s/^=+\([0-9]*\) ;L6|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\3;L7|\2|\1|\4;/
t Kp7768
s/^=[^;]*;L6|[^|;]*|[^|;]*|\([^|;]*\);/wD|\1;/
t Kp7744
b end
:Kr4c37
s/^=Nat\.zero ;L7|/=+0 ;L7|/
t topr
s/^=+\([0-9]*\) ;L7|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/\2|\3|\1;L8;/
t top
s/^=[^;]*;L7|[^|;]*|[^|;]*|\([^|;]*\);/wD|\1;/
t Kp7744
b end
:Kr4c38
s/^=\([0-9][0-9]*\);L8;/=+\1 ;/
t topr
s/^=T;L8;/=Bool.true ;/
t topr
s/^=F;L8;/=Bool.false ;/
t topr
b end
:Kr4c39
s/^=+\([0-9]*\) ;L9|[^;]*;/NO|\1;L8;/
t top
s/^=Nat\.zero ;L9|[^;]*;/=+0 ;/
t topr
s/^=[^;]*;L9|\([^;]*\);/wD|\1;/
t Kp7744
b end
:Kr5333
s/^=\([0-9]*\);S3|,\([0-9]*\)\([^|;]*\)|/Nm|\1|64;S4|\2|\3|/
t top
s/^=\([0-9]*\);S3||\([^|;]*\)|/S1|\1.\2|/
t Kp5331
b end
:Kr5334
s/^=\([0-9]*\);S4|\([0-9]*\)|/NS|\2|128;S5|\1|/
t top
b end
:Kr5335
s/^=\([0-9]*\);S5|\([0-9]*\)|/Na|\2|\1;S3|/
t top
b end
:Kr6261
s/^=\([^|;]*\)|\([^|;]*\);ba|\([^|;]*\)|\([^|;]*\);/sc|in|n||\1||\4;bw|\3|\2;/
t Kp7363
b end
:Kr6262
s/^=\([^|;]*\)|\([^|;]*\);bb|\([^|;]*\);/sc|sp|n||||\2;ba|\3|\1;/
t Kp7363
b end
:Kr6274
s/^=[^|;]*|\([^|;]*\);bt|\([^|;]*\);/sc|sp|n||||\1;bb|\2;/
t Kp7363
b end
:Kr6277
s/^=\([^|;]*\);bw|\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
t Kp7768
b end
:Kr644d
s/^=\([^|;]*\);dM|\([^|;]*\)|\([^|;]*\)|/dN|\2|\3|\1|/
t Kp644e
b end
:Kr6470
s/^=\([^|;]*\);dp;/wh|\1;dq;/
t Kp7768
b end
:Kr6471
s/^=!\([^ |;]*\) ;dq;/le|\1|0;/
t Kp6c65
s/^=\([^|;]*\);dq;.*/REJECT: a theorem must state a proposition, its type is `\1`/
t top
b end
:Kr6472
s/^=[^;]*;dr;//
t top
b end
:Kr6473
s/^=\([^|;]*\);ds;/wh|\1;dt;/
t Kp7768
b end
:Kr6474
s/^=![^ |;]* ;dt;//
t top
s/^=\([^|;]*\);dt;.*/REJECT: type expected, got `\1`/
t top
b end
:Kr6476
s/^=\([^|;]*\);dv|\([^|;]*\);/eq|\1|\2;/
t Kp6571
b end
:Kr6477
s/^=\([^|;]*\);dw|\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
t Kp7768
b end
:Kr6531
s/^=\([^|;]*\);e1|\([^|;]*\);/wh|\2;e2|\1;/
t Kp7768
b end
:Kr6532
s/^=\([^|;]*\);e2|\([^|;]*\);/ew|\2|\1;/
t Kp6577
b end
:Kr6561
s/^=\([^|;]*\)|\([^|;]*\);ea|\([^|;]*\);/sc|sp|n||||\3;eh|\1|\2;/
t Kp7363
b end
:Kr6562
s/^=\([^|;]*\)|\([^|;]*\);eb|\([^|;]*\);/sc|sp|n||||\3;ec|\1|\2;/
t Kp7363
b end
:Kr6563
s/^=\([^|;]*\)|\([^|;]*\);ec|\([^|;]*\)|\([^|;]*\);/eq|\3|\1;ed|\4|\2|\3;/
t Kp6571
b end
:Kr6566
s/^=\([^|;]*\);ef|\([^|;]*\)|\([^|;]*\);/sc|in|n||\2||\3;eg|\1;/
t Kp7363
b end
:Kr6567
s/^=\([^|;]*\);eg|\([^|;]*\);/eq|\2|\1;/
t Kp6571
b end
:Kr6568
s/^=\([^|;]*\)|\([^|;]*\);eh|\([^|;]*\)|\([^|;]*\);/eq|\3|\1;eq|\4|\2;/
t Kp6571
b end
:Kr6569
s/^=!\([^;]*\);ei|\([^|;]*\)|\([^|;]*\);/xp|\2|\3;/
t Kp7870
s/^=\([^|;]*\);ei|\([^|;]*\)|\([^|;]*\);/ti|\1;ej|\1|\2|\3;/
t Kp7469
b end
:Kr656a
s/^=\([^|;]*\);ej|/wh|\1;ek|/
t Kp7768
b end
:Kr656b
s/^=!0 ;ek|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ti|\3;el|\1;/
t Kp7469
s/^=[^;]*;ek|[^|;]*|\([^|;]*\)|\([^|;]*\);/xp|\1|\2;/
t Kp7870
b end
:Kr656c
s/^=\([^|;]*\);el|\([^|;]*\);/eq|\2|\1;/
t Kp6571
b end
:Kr656e
s/^=\([^|;]*\)|\([^|;]*\);en|\([^|;]*\);/eq|(L \1\2|(L \1(A \3# ;/
t Kp6571
b end
:Kr6578
s/^=\([^|;]*\);ex|\([^|;]*\);/eq|\1|\2;/
t Kp6571
b end
:Kr6579
s/^=\([^|;]*\);ey|\([^|;]*\);/ew|\1|\2;/
t Kp6577
b end
:Kr6675
s/^=\([^|;]*\);fu|/wh|\1;fv|/
t Kp7768
b end
:Kr6676
s/^=!0 ;fv|\([^|;]*\);\(.*\)$/\2{_z \1}/
t top
s/^=![^ |;]* ;fv|[^|;]*;\(.*{_u 0}.*\)$/\1/
t top
s/^=!\([^ |;]*\) ;fv|[^|;]*;\(.*{_u \([^}]*\)}.*\)$/le|\1|\3;\2/
t Kp6c65
b end
:Kr6678
s/^=\([^|;]*\);fx;/fx||\1;/
t Kp6678
b end
:Kr6679
s/^=\([^;]*\);fy|\([^|;]*\)|\([^;]*\);/fx|\2|\1\3;/
t Kp6678
b end
:Kr6763
s/^\(=[^;]*;\)gc|\(@[0-9]*\) ;\(.*\){x \2|.*$/\1\3/
t top
s/^\(=[^;]*;\)gc|[^;]*;/\1/
t top
b end
:Kr6775
s/^=\([^|;]*\);gu|\([^|;]*\);\(.*{_A \2|\([^}]*\)}.*{_H \([^}]*\)}.*\)$/mk|P|\5\4|\1;gv|\2;\3{_G \2|\5\4}/
t Kp6d6b
b end
:Kr6776
s/^=\([^|;]*\);gv|\([^|;]*\);\(.*{_G \2|\([^}]*\)}.*\)$/ap||\4||;gw|\2;\3{_Y \2|\1}/
t Kp6170
b end
:Kr6777
s/^=(A \([^|;]*\);gw|\([^|;]*\);\(.*\)$/\3{_P \2|\1}/
t top
b end
:Kr6862
s/^=\([^|;]*\);hb|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/hc|\2|\3|\4|\5|\6|\7\1;/
t Kp6863
b end
:Kr6864
s/^=\([^|;]*\);hd|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/mk|P|\5|\1;he|\2|\3|\4;/
t Kp6d6b
b end
:Kr6865
s/^=\([^|;]*\);he|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/ha|\2|\3|\4\6 ;\5~\6i~\7{x \6|\1}/
t top
b end
:Kr6866
s/^=\([^|;]*\);hf|\([^|;]*\)|\([^|;]*\);\(.*{_c \2|\([^|}]*\)|[^|}]*|\([^}]*\)}.*{_A \5|\([^}]*\)}.*{_m \5|\([^}]*\)}.*\)$/ap||\7|\8 |\6\1;hg|\2|\3;\4/
t Kp6170
b end
:Kr6867
s/^=\([^|;]*\);hg|\([^|;]*\)|\([^|;]*\);\(.*{_c \2|[^|}]*|\([^|}]*\)|.*\)$/mk|P|\5\3|\1;hh|\2|\3;\4/
t Kp6d6b
b end
:Kr6868
s/^=\([^|;]*\);hh|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/\4~\5i~\6{x \5|\1}{_k \2|\5 |\3}/
t top
b end
:Kr6962
s/^=\([^|;]*\)|\([^|;]*\);ib|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ia|\3|\4|\5|\6\1|\2|\7;/
t Kp6961
b end
:Kr6963
s/^=\([^|;]*\)|\([^|;]*\);ic|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\1;id|\4|\3|\5|\2|\6;/
t Kp7768
b end
:Kr6964
s/^=+0 ;id|/=Nat.zero ;id|/
t topr
s/^=+\([0-9]*\) ;id|/NS|\1|1;L0;id|/
t top
s/^="\([0-9u,.]*\) ;id|/S1|\1|;id|/
t Kp5331
s/^=\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)\([: ][^;]*\);id|\([^:|;]*\)/en|\5|\3;&/
t Kp656e
s/^=\([^;]*\);id|\([^:|;]*\)/en|\2;&/
t Kp656e
b end
:Kr6966
s/^=\(i*\)\([^|;]*\);if|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);id|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/im|\1\2|\7\4|\6|\8;/
t Kp696d
s/^=\([^|;]*\);if|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);id|[^|;]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|[^|;]*;/wh|\5\4\2\1\6\3\7;/
t Kp7768
b end
:Kr696b
s/^=\([^|;]*\)|\([^|;]*\);ik|\([^|;]*\)|/ij|\3|\1|\2|/
t Kp696a
b end
:Kr6971
s/^=[^|;]*|\([^|;]*\);iq|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ip|\2|\3|\1|\4|\5;/
t Kp6970
b end
:Kr6a62
s/^=\([^|;]*\);jb|\([^|;]*\);\(.*{_c \2|\([^|}]*\)|.*\)$/jd|\4|\2|\1;\3/
t Kp6a64
b end
:Kr6a63
s/^=\([^|;]*\);jc|\([^|;]*\);\(.*\)$/\3{_Q \2|\1}/
t top
b end
:Kr6a77
s/^=\([^|;]*\);jw|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/jx|\5|\6|\7\1;jz|\2|\3|\4;/
t Kp6a78
b end
:Kr6a79
s/^=\([^|;]*\);jy|\([^|;]*\);/mk|L|\2|\1;/
t Kp6d6b
b end
:Kr6a7a
s/^=\([^|;]*\);jz|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/jv|\2|\3|\4\1;/
t Kp6a76
b end
:Kr6b31
s/^=\([^|;]*\);k1|/wh|\1;k2|/
t Kp7768
b end
:Kr6b32
s/^=\([^|;]*\);k2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/k7|\1|\2|\3|\4|\1;/
t Kp6b37
b end
:Kr6b34
s/^=\([^|;]*\)|\([^|;]*\);k4|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/k3|\3|\2|\4\1|\5|\6|\7;/
t Kp6b33
b end
:Kr6b35
s/^=\([^|;]*\);k5|\([^|;]*\);/ti|\1;k6|\1|\2;/
t Kp7469
b end
:Kr6b36
s/^=\([^|;]*\);k6|\([^|;]*\)|\([^|;]*\);!K|kn;/eq|\1|\3;!K|kn;=\2;/
t Kp6571
b end
:Kr6b41
s/^=\([^|;]*\);kA|\([^|;]*\);\(.*\)$/kC||\2|\&;\3{_Z \1}/
t Kp6b43
b end
:Kr6b76
s/^=\([^|;]*\);kv|\([^|;]*\);/ap||\2||;kw|\1;/
t Kp6170
b end
:Kr6b77
s/^=\([^|;]*\);kw|\([^|;]*\);ku|\([^|;]*\)|\([^|;]*\);\(.*\)$/\5{_S \3|\4|\2|\1}/
t top
b end
:Kr6c31
s/^=\([^|;]*\);l1|\([^|;]*\);/wh|\2;nd;l2|\1;/
t Kp7768
b end
:Kr6c32
s/^=\([^|;]*\);l2|\([^|;]*\);/lw|\2|\1;/
t Kp6c77
b end
:Kr6c34
s/^=\([^|;]*\);l4|\([^|;]*\);/lw|\1|\2;/
t Kp6c77
b end
:Kr6c35
s/^=\([^|;]*\);l5|\([^|;]*\);/du|\2;nd;l2|\1;/
t Kp6475
b end
:Kr6c67
s/^=\([^|;]*\)|\([^|;]*\);lg|\([^|;]*\);/sc|sp|n||||\3;lh|\1|\2;/
t Kp7363
b end
:Kr6c68
s/^=\([^|;]*\)|\([^|;]*\);lh|\([^|;]*\)|\([^|;]*\);/ls|\3|\1;eq|\4|\2;/
t Kp6c73
b end
:Kr6d6c
s/^=\([^|;]*\);ml|\([PL]\)|\([^|;]*\)|\([^|;]*\);/mk|\2|\3|(\2 \4\1;/
t Kp6d6b
b end
:Kr6e64
s/^\(=[^;]*;\)nd;/\1/
t top
b end
:Kr6f71
s/^=\([^|;]*\)|\([^|;]*\);oq|\([^|;]*\)|\([^|;]*\);\(.*{x \3|\([^}]*\)}.*\)$/eq|\1|\6;sc|in|n||\3 ||\2;or|\4;\5/
t Kp6571
b end
:Kr6f72
s/^=\([^|;]*\);or|\([^|;]*\);/op|\2|\1;/
t Kp6f70
b end
:Kr7061
s/^=\([^|;]*\)|\([^|;]*\);pa;/ty|\1;pb|\1|\2;/
t Kp7479
b end
:Kr7062
s/^=\([^|;]*\);pb|/wh|\1;pc|/
t Kp7768
b end
:Kr7063
s/^=!\([^ |;]*\) ;pc|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\5 ||\3;pd|\1;gc|\5 ;\4~\5i~\6{x \5|\2}/
t top
s/^=\([^|;]*\);pc|.*/REJECT: type expected, got `\1`/
t top
b end
:Kr7064
s/^=\([^|;]*\);pd|/ty|\1;pe|/
t Kp7479
b end
:Kr7065
s/^=\([^|;]*\);pe|/wh|\1;pf|/
t Kp7768
b end
:Kr7066
s/^=!\([^ |;]*\) ;pf|\([^|;]*\);/=!i<\2,\1> ;/
t topr
s/^=\([^|;]*\);pf|.*/REJECT: type expected, got `\1`/
t top
b end
:Kr7071
s/^=\([^|;]*\);pq|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\1\([^|;]*\);\(.*{_y \3|\([^}]*\)}.*\)$/oc|\2|\6;rs|\8|\6;\7{_r \4|\3|\5|\6}/
t Kp6f63
s/^=[^;]*;pq|.*/REJECT: non-positive occurrence of an inductive type/
t top
b end
:Kr7077
s/^=\([^|;]*\);pw|\([^|;]*\)|\([^|;]*\);\(.*{_N \([^}]*\)}.*\)$/px|\5|\2|\3|\1;\4/
t Kp7078
b end
:Kr7079
s/^=\([^|;]*\)|\([^|;]*\);py|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/oc|\3|\1;sc|in|n||\7 ||\2;pz|\4|\5\7 ;\6~\7i~\8{x \7|\1}/
t top
b end
:Kr707a
s/^=\([^|;]*\);pz|\([^|;]*\)|\([^|;]*\);/po|\2|\3|\1;/
t Kp706f
b end
:Kr7164
s/^=\([^|;]*\);qd|\([^|;]*\)|\([^|;]*\);/tw|*||\1;qs|\2|\3;/
t Kp7477
b end
:Kr7166
s/^=N;qf;\(.*\)$/\1{_E L}/
t top
s/^=Z;qf;\(.*{_y [^}]*}.*{_y .*\)$/\1{_E S}/
t top
s/^=Z;qf;\(.*{_c [^}]*}.*{_c .*\)$/\1{_E S}/
t top
s/^=Z;qf;\(.*{_c [^|}]*|[^|}]*|\([^|}]*\)|\([^}]*\)}.*\)$/qi|\3|;qg|\2;\1/
t Kp7169
s/^=Z;qf;\(.*\)$/\1{_E L}/
t top
b end
:Kr7167
s/^=\([^|;]*\);qg|\([^|;]*\);/qg|\2|\1;/
t Kp7167
b end
:Kr716a
s/^=\(@[0-9]* \)|\([^|;]*\);qj|\([^|;]*\);/qi|\2|\3\1;/
t Kp7169
s/^=[^|;]*|\([^|;]*\);qj|\([^|;]*\);/qi|\1|\2;/
t Kp7169
b end
:Kr7170
s/^=\([^|;]*\);qp|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*{_y \2|\([^}]*\)}.*{_S \([^}]*\)}.*\)$/mk|P|\6\4 |\7;qq|\2;\3~\4i~\5{x \4|\1}{_T \2|\4}{_A \2|\6\4 }/
t top
b end
:Kr7171
s/^=\([^|;]*\);qq|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/\3~\4i~\5{x \4|\1}{_m \2|\4}/
t top
b end
:Kr7172
s/^=\([^|;]*\);qr|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\1\([^|;]*\);\(.*{_N \([^}]*\)}.*{_y \2|\([^}]*\)}.*\)$/oc|\7|\5;rs|\8|\5;fl|\3|\4;\6{_c \3|\2|\4|\5}/
t Kp6f63
s/^=[^;]*;qr|[^|;]*|\([^|;]*\)|.*/REJECT: constructor \1 must return its type applied to the parameters/
t top
b end
:Kr7173
s/^=\([^|;]*\)|\([^|;]*\);qs|\([^|;]*\)|\([^|;]*\);\(.*{_v \([^}]*\)}.*{_p \([^}]*\)}.*{_y \3|\([^}]*\)}.*\)$/ap||\7\8|\3\6 |\7;qr|\3|\4|\1|\2;\5/
t Kp6170
b end
:Kr7174
s/^=\([^|;]*\)|[^|;]*;qt|\([^|;]*\);\(.*\)$/qu|\2;\3{_p \1}/
t Kp7175
b end
:Kr7177
s/^=\([^|;]*\);qw|\([^|;]*\);/tw|*||\1;qx|\2;/
t Kp7477
b end
:Kr7178
s/^=\([^|;]*\)|\([^|;]*\);qx|\([^|;]*\);/wh|\2;qz|\3|\1;/
t Kp7768
b end
:Kr717a
s/^=!\([^ |;]*\) ;qz|\([^|;]*\)|\([^|;]*\);\(.*{_u \([^}]*\)}.*\)$/le|\1|\5;le|\5|\1;\4{_y \2|\3}/
t Kp6c65
s/^=!\([^ |;]*\) ;qz|\([^|;]*\)|\([^|;]*\);\(.*\)$/\4{_y \2|\3}{_u \1}/
t top
s/^=\([^|;]*\);qz|.*/REJECT: an inductive type must end in a sort, not `\1`/
t top
b end
:Kr7275
s/^=[^|;]*|\([^|;]*\);ru|\([^|;]*\);/rs|\2|\1;/
t Kp7273
b end
:Kr7343
s/^=\([^;]*\);sC|\([^;]*|\)\([^|;]*\);/sc|\2\1\3;/
t Kp7363
b end
:Kr736d
s/^=\([^;]*\);sm|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ui|\2|\1|\3;sn|\4;/
t Kp7569
b end
:Kr736e
s/^=\([^|;]*\);sn|\([^|;]*\);/eq|\1|\2;ok|;/
t Kp6571
b end
:Kr7431
s/^=\([^|;]*\)|\([^|;]*\);t1;\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\4 ||\2;t2|\1|\4 ;\3~\4i~\5{x \4|\1}/
t top
b end
:Kr7432
s/^=\([^|;]*\);t2|\([^|;]*\)|\([^|;]*\);/ti|\1;tp|\2|\3;/
t Kp7469
b end
:Kr7433
s/^=\([^|;]*\)|\([^|;]*\);t3;/ti|\1;t4|\1|\2;/
t Kp7469
b end
:Kr7434
s/^=\([^|;]*\);t4|/wh|\1;t5|/
t Kp7768
b end
:Kr7435
s/^=!\([^ |;]*\) ;t5|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\5 ||\3;t6|\1;gc|\5 ;\4~\5i~\6{x \5|\2}/
t top
b end
:Kr7436
s/^=\([^|;]*\);t6|/ti|\1;pe|/
t Kp7469
b end
:Kr7437
s/^=[^|;]*|\([^|;]*\);t7;/sc|sp|n||||\1;t8;/
t Kp7363
b end
:Kr7438
s/^=\([^|;]*\)|\([^|;]*\);t8;/sc|in|n||\1||\2;t9;/
t Kp7363
b end
:Kr7439
s/^=\([^|;]*\);t9;/ti|\1;/
t Kp7469
b end
:Kr7461
s/^=\([^|;]*\)|\([^|;]*\);ta;/ty|\1;tb|\2;/
t Kp7479
b end
:Kr7462
s/^=\([^|;]*\);tb|/wh|\1;tc|/
t Kp7768
b end
:Kr7463
s/^=(P \([^|;]*\);tc|\([^|;]*\);/sc|sp|n||||\1;td|\2;/
t Kp7363
s/^=\([^|;]*\);tc|.*/REJECT: function expected, its type is `\1`/
t top
b end
:Kr7464
s/^=\([^|;]*\)|\([^|;]*\);td|\([^|;]*\);/ty|\3;te|\1|\2|\3;/
t Kp7479
b end
:Kr7465
s/^=\([^|;]*\);te|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/eq|\1|\2;sc|in|n||\4||\3;/
t Kp6571
b end
:Kr7466
s/^=\([^|;]*\)|\([^|;]*\);tf|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\6 ||\2;tg|\3|\4\6 ;\5~\6i~\7{x \6|\1}/
t top
b end
:Kr7467
s/^=\([^|;]*\);tg|\([^|;]*\)|\([^|;]*\);/tw|\2|\3|\1;/
t Kp7477
b end
:Kr746a
s/^=\([^|;]*\)|\([^|;]*\);tj;/ti|\1;tk|\2;/
t Kp7469
b end
:Kr746b
s/^=\([^|;]*\);tk|/wh|\1;tu|/
t Kp7768
b end
:Kr746c
s/^=\([^|;]*\)|\([^|;]*\);tl;/ty|\1;tm|\1|\2;/
t Kp7479
b end
:Kr746d
s/^=\([^|;]*\);tm|/wh|\1;tn|/
t Kp7768
b end
:Kr746e
s/^=![^ |;]* ;tn|\([^|;]*\)|\([^|;]*\);\([^~]*\)~\(@[0-9]*\)~\(.*\)$/sc|in|n||\4 ||\2;to|\1|\4 ;\3~\4i~\5{x \4|\1}/
t top
s/^=\([^|;]*\);tn|.*/REJECT: type expected, got `\1`/
t top
b end
:Kr746f
s/^=\([^|;]*\);to|\([^|;]*\)|\([^|;]*\);/ty|\1;tp|\2|\3;/
t Kp7479
b end
:Kr7470
s/^=\([^|;]*\);tp|\([^|;]*\)|\([^|;]*\);/sc|ab|n||\3||\1;tq|\2;gc|\3;/
t Kp7363
b end
:Kr7471
s/^=\([^|;]*\);tq|\([^|;]*\);/=(P \2\1;/
t topr
b end
:Kr7475
s/^=(P \([^|;]*\);tu|\([^|;]*\);/sc|sp|n||||\1;tv|\2;/
t Kp7363
b end
:Kr7476
s/^=[^|;]*|\([^|;]*\);tv|\([^|;]*\);/sc|in|n||\2||\1;/
t Kp7363
b end
:Kr7478
s/^=\([^;]*\);tx|\([iy]\);/t\2|\1;/
t top
b end
:Kr7633
s/^= \([^|;]*\);v3;\(.*\)$/\2{_3  \1}/
t top
b end
:Kr7634
s/^=&\([^|;]*\);v4;\(.*\)$/\2{_4 |\1}/
t top
b end
:Kr7642
s/^=\([^|;]*\)|[^|;]*;vB|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(#i*\);\(.*\)$/ap| |\1||;v3;ap|\&|\1||;v4;vC||\4;vZ|\2|\3|\5;\6{_2 \1}/
t Kp6170
b end
:Kr7644
s/^=\([^|;]*\);vD|/vw||\1;vE|/
t Kp7677
b end
:Kr7645
s/^=[^|;]*;v[Ee]|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vH|\1$\2 \3|\4;/
t Kp7648
b end
:Kr7646
s/^=\([^|;]*\);vF|\([^|;]*\)|\([^|;]*\)|[^|;]*|\([^|;]*\);\(.*{_2 \([^}]*\)}.*\)$/mk|P|\6|\1;vG|\2|\3|\4;\5/
t Kp6d6b
b end
:Kr7647
s/^=\([^|;]*\);vG|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vH|\2$\3 \1|\4;/
t Kp7648
b end
:Kr7649
s/^=\([^|;]*\)|\([^|;]*\);vI|\([^|;]*\);/sc|sp|n||||\3;vJ|\1|\2;/
t Kp7363
b end
:Kr764a
s/^=[^|;]*|\([^|;]*\);vJ|\([^|;]*\)|\([^|;]*\);/sc|in|n||\2||\1;vU|\3;/
t Kp7363
b end
:Kr764b
s/^=\([0-9]*\);vK|\(\([^:|;]*\)[^|;]*\)|\([^|;]*\)|\([^|;]*\);\(.*{_0 \([^ }]*\) .*\)$/en|\7.rec_\1;v2;en|\3;vL|\7._n\1|\2|\4;\6{_5 \1}{_6 \7._n\1|\7.rec_\1|\5|\2|\4}/
t Kp656e
b end
:Kr7650
s/^=\([^|;]*\);vP|\([^|;]*\);/fx||\1;vS|\2;/
t Kp6678
b end
:Kr7651
s/^=\([^|;]*\);vQ|\([^|;]*\);\(.*{_2 \([^}]*\)}.*\)$/mk|P|\4|\1;vT|\2;\3/
t Kp6d6b
b end
:Kr7653
s/^=\([^|;]*\);vS|\([^|;]*\);/vi|\2|\1;/
t Kp7669
b end
:Kr7654
s/^=\([^|;]*\);vT|\([^|;]*\);\(.*{_8 [^}]*\)}/\3\2 \1}/
t top
s/^=\([^|;]*\);vT|\([^|;]*\);\(.*\)$/\3{_8 \2 \1}/
t top
b end
:Kr7655
s/^=\([^|;]*\);vU|\([^|;]*\);/vi|\2|\1;/
t Kp7669
b end
:Kr7659
s/^=\([^|;]*\)|\([^|;]*\);vY|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vy|\3|\4|\5\1|\2;/
t Kp7679
b end
:Kr7664
s/^=\([^|;]*\);vd|/vw||\1;ve|/
t Kp7677
b end
:Kr7665
s/^=[^|;]*;v[Ee]|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vH|\1$\2 \3|\4;/
t Kp7648
b end
:Kr766c
s/^\(=\([^|;]*\)|[^|;]*;vl|\(@[0-9]*\)|[^|;]*|[^|;]*\)\3 /\1\2/
t top
s/^=[^|;]*|\([^|;]*\);vl|[^|;]*|\([^|;]*\)|\([^|;]*\);/vk|\2|\3|\1;/
t Kp766b
b end
:Kr7670
s/^=\([^|;]*\)|\([^|;]*\);vp|\(@[0-9]*\)|\([^|;]*\);\(.*{x \3|\1}.*\)$/sc|in|n||\3 ||\2;vq|\4;\5/
t Kp7363
s/^=[^|;]*|\([^|;]*\);vp|\(@[0-9]*\)|\([^|;]*\);vD|/sc|in|n||\2 ||\1;vq|\3;vd|/
t Kp7363
s/^=[^|;]*|\([^|;]*\);vp|\(@[0-9]*\)|\([^|;]*\);/sc|in|n||\2 ||\1;vq|\3;/
t Kp7363
b end
:Kr7671
s/^=\([^|;]*\);vq|\([^|;]*\);/vo|\2|\1;/
t Kp766f
b end
:Kr7675
s/^=[^|;]*;vu|[^|;]*|[^|;]*;ve|.*/REJECT: the parameters of a constructor with a nested occurrence differ from the type's/
t top
s/^=\([^|;]*\);vu|\([^|;]*\)|\([^|;]*\);v[EF]|/vw|\2\1|\3;vF|/
t Kp7677
b end
:Kr767a
s/^=\([^|;]*\)|\([^|;]*\)|\([^|;]*\);vz|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/v5|\2|\1|\3|\4|\5|\6\7|\8|\9;/
t Kp7635
b end
:Kr7731
s/^=\([^|;]*\)|\([^|;]*\);w1|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\1;w2|\3|\4|\5|\2;/
t Kp7768
b end
:Kr7732
s/^="\([0-9u,.]*\) ;w2|/S1|\1|;w2|/
t Kp5331
s/^=[^;]*;w2|[^|;]*|\([^|;]*\)|/en|\1;&/
t Kp656e
b end
:Kr7734
s/^=[^|;]*|\([^|;]*\);w4|\([^|;]*\)|\([^;]*\);/w3|\2|\1|\3;/
t Kp7733
b end
:Kr7735
s/^=\([^|;]*\)|[^|;]*;w5|\([^|;]*\)|\([^|;]*\);/wh|\2\1\3;/
t Kp7768
b end
:Kr7778
s/^=\([^;]*\);wx|\(w[hD]\)|\([^|;]*\)|\([^;]*\);/\2|\3\1\4;/
t top
b end
:Kr7862
s/^=\([^|;]*\);xb|/wh|\1;xc|/
t Kp7768
b end
:Kr7863
s/^=\(\((A \)*\)\([^ (!#@|;:$[&+"%?-][^ |;:]*\)[^|;]*;xc|/en|\3;&/
t Kp656e
s/^=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/X|`\1` and `\2` are not definitionally equal;/
t top
b end
:Kr7875
s/^=\([^|;]*\);xu|\([^|;]*\);/ti|\2;xw|\1;/
t Kp7469
b end
:Kr7877
s/^=\([^|;]*\);xw|\([^|;]*\);/eq|\2|\1;/
t Kp6571
b end
:Kr7878
s/^=[^|;]*|\([^|;]*\);xx|\([^|;]*\)|\([^;]*\);/xv|\2|\1|\3;/
t Kp7876
b end
:Kr7879
s/^=\([^|;]*\)|\([^|;]*\);xy|\([^|;]*\)|\([^|;]*\)|\(%i*\);/eq|\1|(J \4 \5 \3;xv||\2|\3|\4|\5i;/
t Kp6571
b end
:Kr7930
s/^=\([^|;]*\);y0|/wh|\1;y9|/
t Kp7768
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7931
s/^=\([^|;]*\);y1|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ti|\1;y0|\1|\2|\3|\4;/
t Kp7469
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7932
s/^=[^;]*;y2|\([^|;]*\)|/en|\1;&/
t Kp656e
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7934
s/^=\([^|;]*\);y4|(A \([^|;]*\)|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\3;y5|\1|\2|\4;/
t Kp7363
s/^=\([^|;]*\);y4||[^|;]*|\([^;]*\);/wh|\1;ya|\2|%;/
t Kp7768
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7935
s/^=\([^|;]*\)|\([^|;]*\);y5|\([^|;]*\)|\([^|;]*\)|\([^;]*\);/wh|\3;y6|\1|\4|\2|\5;/
t Kp7768
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7936
s/^=(P \([^|;]*\);y6|\([^|;]*\)|\([^;]*\);/sc|sp|n||||\1;y7|\2|\3;/
t Kp7363
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7937
s/^=[^|;]*|\([^|;]*\);y7|\([^|;]*\)|\([^;]*\);/sc|in|n||\2||\1;y4|\3;/
t Kp7363
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7939
s/^=!0 ;y9|\([^;]*\);/y8|\1|P;/
t Kp7938
s/^=[^;]*;y9|\([^;]*\);/y8|\1|N;/
t Kp7938
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7961
s/^=(P \([^|;]*\);ya|[^|;]*|\(%i*\)|[^|;]*|\([PN]\)|\2;/sc|sp|n||||\1;yb|\3;/
t Kp7363
s/^=(P \([^|;]*\);ya|\([^;]*\);/sc|sp|n||||\1;ye|\2;/
t Kp7363
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7962
s/^=\([^|;]*\)|[^|;]*;yb|N;/=\1;/
t topr
s/^=\([^|;]*\)|[^|;]*;yb|P;/ti|\1;yc|\1;/
t Kp7469
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7963
s/^=\([^|;]*\);yc|/wh|\1;yd|/
t Kp7768
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7964
s/^=!0 ;yd|\([^|;]*\);/=\1;/
t topr
s/^=[^;]*;yd|.*/REJECT: projection of a proposition to a non-proposition/
t top
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7965
s/^=\([^|;]*\)|\([^|;]*\);ye|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|N|\([^|;]*\);/sc|in|n||(J \3 \6 \5||\2;yg|\3|\4|\5|N|\6;/
t Kp7363
s/^=\([^|;]*\)|\([^|;]*\);ye|\([^;]*\);/ti|\1;yh|\2|\3;/
t Kp7469
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7967
s/^=\([^|;]*\);yg|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\(%i*\);/wh|\1;ya|\2|\3|\4|\5|\6i;/
t Kp7768
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7968
s/^=\([^|;]*\);yh|/wh|\1;yi|/
t Kp7768
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7969
s/^=!0 ;yi|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|P|\([^|;]*\);/sc|in|n||(J \2 \5 \4||\1;yg|\2|\3|\4|P|\5;/
t Kp7363
s/^=[^;]*;yi|\([^|;]*\)|\([^;]*\);/sc|in|n||? ||\1;yj|\2;/
t Kp7363
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr796a
s/^=[^;]*? [^;]*;yj|.*/REJECT: projection depends on a field that is not a proof/
t top
s/^=\([^|;]*\);yj|/=\1;yg|/
t topr
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Kr7a61
s/^=\([^|;]*\)|\([^|;]*\);za;/sc|sp|n||||\2;zc|\1;/
t Kp7363
b end
:Kr7a62
s/^=\([^|;]*\)|\([^|;]*\);zb|\([^|;]*\)|\([^|;]*\);/sc|in|n||\4||\1;bw|\3|\2;/
t Kp7363
b end
:Kr7a63
s/^=\([^|;]*\)|\([^|;]*\);zc|\([^|;]*\);/ty|\3;zd|\3|\1|\2;/
t Kp7479
b end
:Kr7a64
s/^=\([^|;]*\);zd|/wh|\1;ze|/
t Kp7768
b end
:Kr7a65
s/^=![^ |;]* ;ze|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ty|\2;zf|\1|\2|\3;/
t Kp7479
s/^=\([^|;]*\);ze|.*/REJECT: type expected, got `\1`/
t top
b end
:Kr7a66
s/^=\([^|;]*\);zf|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/eq|\1|\2;sc|in|n||\3||\4;zg;/
t Kp6571
b end
:Kr7a67
s/^=\([^|;]*\);zg;/ty|\1;/
t Kp7479
b end
:Kr7a74
s/^=[^|;]*|\([^|;]*\);zt|\([^|;]*\);/sc|sp|n||||\1;zv|\2;/
t Kp7363
b end
:Kr7a76
s/^=\([^|;]*\)|\([^|;]*\);zv|\([^|;]*\);/sc|sp|n||||\2;zb|\3|\1;/
t Kp7363
b end
:Kf6463
s/^F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*;dcl|quot|/en|Eq.refl;dcq|quot|/
t Kp656e
s/^F[^;]*{a Eq\.refl|:\([^:|]*\)|(P !'\1' (P # (A (A (A Eq:'\1' #i # # |}[^;]*;dcq|quot|[^;]*;/ok|{a Quot|:u|(P !'u' (P (P # (P #i !0 !'u' |}{a Quot.mk|:u|(P !'u' (P (P # (P #i !0 (P #i (A (A Quot:'u' #ii #i |}{a Quot.lift|:u:v|(P !'u' (P (P # (P #i !0 (P !'v' (P (P #ii #i (P (P #iii (P #iiii (P (A (A #iiii #i # (A (A (A Eq:'v' #iiii (A #iii #ii (A #iii #i (P (A (A Quot:'u' #iiii #iii #iii |}{a Quot.ind|:u|(P !'u' (P (P # (P #i !0 (P (P (A (A Quot:'u' #i # !0 (P (P #ii (A #i (A (A (A Quot.mk:'u' #iii #ii # (P (A (A Quot:'u' #iii #ii (A #ii # |}{R Quot.lift|(A (A (A (A (A |(A (A }{r Quot.lift|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (L !0 (A #ii # }{R Quot.ind|(A (A (A (A |(A (A }{r Quot.ind|Quot.mk|(L !0 (L !0 (L !0 (L !0 (L !0 (A #i # };/
t Kp6f6b
s/^F[^;]*;dc[lq]|quot|.*/REJECT: quotients need Lean's Eq and Eq.refl first/
t top
b end
:Kf6465
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;decl|same|\1|\([^|;]*\)|\([^|;]*\)|;/sv|\4|;sm|\2|\3|\5;/
t Kp7376
s/^F[^;]*;decl|same|\([^|;]*\)|.*/REJECT: \1 is not declared/
t top
s/^F[^;]*{[adtR] \([^|}]*\)|[^;]*;decl|[a-z]*|\1|.*/REJECT: \1 is already declared/
t top
s/^F[^;]*;decl|/dcl|/
t top
b end
:Kf6475
s/^F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;du|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ui|\2|\6|\3;dw|\4|\7;/
t Kp7569
b end
:Kf6965
s/^F[^;]*{R \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;ie|\([^;]*\);id|\1\([:|][^;]*\);/ip|\3|\4;ix|\2;id|\1\5;/
t Kp6970
b end
:Kf6970
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|[^;]*;ip||\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);ix|\([^|;]*\);id|\1\([:|][^;]*\);/ui|\2|\6|\5;if|\3|\4|\7;id|\1\8;/
t Kp7569
b end
:Kf6c61
s/^F[^;]*{h \([0-9]*\)}{d \([^|}]*\)|[^;]*;la|\(\((A \)*\2[: ][^;]*\);/lb|\1|\3;/
t Kp6c62
s/^F[^;]*{d \([^|}]*\)|[^;]*;la|\(\((A \)*\1[: ][^;]*\);/lb|000000|\2;/
t Kp6c62
s/^F[^;]*;la|\([^;]*\);/lb||\1;/
t Kp6c62
b end
:Kf6c63
s/^F[^;]*{h \([0-9]*\)}{d \([^|}]*\)|[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\2[: ][^|;]*\);/ld|\3|\1|\4|\5;/
t Kp6c64
s/^F[^;]*{d \([^|}]*\)|[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\(\((A \)*\1[: ][^|;]*\);/ld|\2|000000|\3|\4;/
t Kp6c64
s/^F[^;]*;lc|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/ld|\1||\2|\3;/
t Kp6c64
b end
:Kf6e4d
s/^F[^;]*{[adtR] \([^|}]*\)|[^;]*;nM|[&$]\1 .*/REJECT: \1 is already declared/
t top
s/^F[^;]*;nM|&\([^ ]*\) /en|\1.rec;nR|\&\1 /
t Kp656e
s/^F[^;]*;nM|\$/nN|$/
t Kp6e4e
b end
:Kf6e52
s/^F[^;]*{[adtR] \([^|}]*\)\.rec|[^;]*;nR|&\1 .*/REJECT: \1.rec is already declared/
t top
s/^F[^;]*;nR|/nN|/
t Kp6e4e
b end
:Kf7479
s/^F[^;]*{[adt] \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;ty|\1\(:[^ |;]*\)* ;/ui|\2|\4|\3;/
t Kp7569
s/^F[^;]*;ty|\([^ |;]*\) ;.*/REJECT: unknown constant \1/
t top
b end
:Kf7631
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|}[^;]*;v1|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/ui|\2|\5|\3;vP|\6;vQ|$\4.\1;/
t Kp7569
s/^F[^;]*;v1|.*/REJECT: malformed nested inductive declaration/
t top
b end
:Kf7632
s/^F;v2;//
t top
s/^F[^;]*;v2;.*/REJECT: the recursor of a nested inductive type is already declared/
t top
b end
:Kf764c
s/^F[^;]*{i [^|}]*|[^|}]*|m}[^;]*;vL|.*/REJECT: a nested occurrence of a mutual inductive type is not supported/
t top
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|}[^;]*;vL|\([^|;]*\)|\1\([^|;]*\)|\([^|;]*\);\(.*\){_0 \([^}]*\)}/ui|\2|\5|\3;vP|\6;vQ|\&\4;vR|\4|\1|\5|\6;\7{_0 \8\4 }/
t Kp7569
s/^F[^;]*;vL|.*/REJECT: malformed nested inductive declaration/
t top
b end
:Kf7657
s/^F\([^;]*\){j \([^|}]*\)|\([^|}]*\)}\([^;]*\);vW|\([^|;]*\)|\2|\([^|;]*\)|\([^|;]*\);/F\1\4;vW|\5|\2|\6|\7;vX|\5|\3|\6|\7;/
t top
s/^F[^;]*;vW|[^;]*;//
t top
b end
:Kf7678
s/^F[^;]*{i \([^|}]*\)|\([^|}]*\)|[^}]*}[^;]*;vx|\([^|;]*\)|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/vy|\2|\4||\6;vz|\3|\4|\1|\5|\6|\2;/
t Kp7679
s/^F[^;]*;vx|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/vw|\1\2\3\4 |\5;/
t Kp7677
b end
:Kf7744
s/^F[^;]*{d \([^|}]*\)|[^;]*;w[hD]|\(\((A \)*\1[: ][^;]*\);nd;/=\2;/
t topr
s/^F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;w[hD]|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ui|\2|\6|\3;dw|\4|\7;/
t Kp7569
s/^F[^;]*;w[hD]|\([^;]*\);/=\1;/
t topr
b end
:Kf7768
s/^F[^;]*{R \([^|}]*\)|\([^|}]*\)|[^;]*;wh|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ia|\3|\2|\1\5||\6|\3\1\5 \6;/
t Kp6961
s/^F[^;]*{d \([^|}]*\)|[^;]*;w[hD]|\(\((A \)*\1[: ][^;]*\);nd;/=\2;/
t topr
s/^F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;w[hD]|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ui|\2|\6|\3;dw|\4|\7;/
t Kp7569
s/^F[^;]*;w[hD]|\([^;]*\);/=\1;/
t topr
b end
:Kf7870
s/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xp|\(\((A \)*\)\2\([: ][^|;]*\)|\([^|;]*\);/xt|\3\4|\5\2\7|\8|\1|\3;/
t Kp7874
s/^F[^;]*;xp|/xq|/
t Kp7871
b end
:Kf7871
s/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xq|\([^|;]*\)|\(\((A \)*\)\2\([: ][^|;]*\);/xt|\3\4|\6\2\8|\5|\1|\3;/
t Kp7874
s/^F[^;]*;xq|/xa|/
t Kp7861
b end
:Kf7933
s/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;y3|\1|\([^|;]*\)|\([^;]*\);/ui|\2|\4|\3;y4|\5;/
t Kp7569
s/^F[^;]*;y3|.*/REJECT: a structure without its constructor/
t top
b end
:Op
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
b end
:Or
s/^=[^;]*;y[a-z]|.*/REJECT: projection of a field the structure does not have/
t top
b end
:Of
s/^F[^;]*{r \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;=\(\((A \)*\)\2\(:[^ |;]*\)* \([^|;]*\);id|\1\(:[^|;]*\)*|/ie|\4|\7|\3|\8;id|\1\8|/
t Kp6965
s/^F[^;]*{R \([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*{K \1|\([^|}]*\)|\([^}]*\)}[^;]*;=\([^;]*\);id|\1\([^;]*\);/ti|\5;k1|\3|\4|\2;!K|kn;id|\1\6;/
t Kp7469
s/^F[^;]*;=[^;]*;id|[^;]*|\([^|;]*\);/=\1;/
t topr
s/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\((A \)*\2\(:[^ |;]*\)* \([^|;]*\);w2|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/w3|\3\8|\6|\7|\9;/
t Kp7733
s/^F[^;]*;=\([^|;]*\);w2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/=\2(J \3 \4 \1\5;/
t topr
s/^F[^;]*{S \([^|}]*\)|[^|}]*|[^|}]*|}[^;]*;=\(\((A \)*\1[: ][^|;]*\);xc|\([^|;]*\)|\([^|;]*\);/ti|\5;xw|\2;/
t Kp7469
s/^F[^;]*;=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/X|`\1` and `\2` are not definitionally equal;/
t top
s/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\(\((A \)*\)\1\(:[^ |;]*\)* \([^|;]*\);y2|\1|\([^;]*\);/y3|\2|\6|\3|\7|\1|\8;/
t Kp7933
s/^F[^;]*;=[^;]*;y2|.*/REJECT: projection out of a term whose type is not a structure/
t top
b end
:end
