# Sedno 2 converter: delta as one compiled rule per definition.  Input: the
# entries of the definitions and axioms (entries0), one declaration a line;
# output: the same, and after {d N|PS|T|$:V } the record {D N|PS|DEPTH|BODY}
# from which genenv.sed writes N's rule (see there).  The value V is walked
# through the pages of nodes (put in at the mark by sedno-export), as the
# kernel's ex opens them:
#   1. down the leading lambdas, at most eight less the number of universe
#      parameters (a sed rule has nine groups); the body of the n-th uses
#      the innermost k of the n variables;
#   2. down the head of the body while it is an application: the term
#      (A (A HEAD ARG ARG , each argument the token of its node with the
#      values it uses; HEAD is a variable, a leaf (constant, sort, literal)
#      or the token of a node of another kind.
# Variables are written  and i's (the innermost i), and  marks
# in a node token the place of the levels.  A value that does not fit (too
# many parameters, an unknown node, a variable without a binder) gets no
# record: it is unfolded by the kernel's general rules.
/{d [^|}]*|[^|}]*|[^|}]*|\$:[0-9]* }/!b
h
# ex|NODE;1 ^A lambdas ^A budget ^A values used ^A node
s/.*{d [^|}]*|\([^|}]*\)|[^|}]*|\$:\([0-9]*\) }.*/ex|\2;1iiiiiiii\2\1/
:bp
s/^\(ex|[0-9]*;1\)i\(i*[0-9]*\):[^:]*/\1\2/
t bp
/:/{
g
b
}
s/$//
:look
t lk
:lk
#@NODES@
:xd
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
//!{
g
b
}
t x0
:x0
/1/{
# a lambda, and a group is left for its argument: on to its body.  The
# values are kept as a mask over the variables so far (innermost first):
# the body's choice {..} is among its own variable and the values here
s/^=(L \[:[0-9]*{[oi]*} \[:\([0-9]*\){\([oi]\{0,1\}\)\([oi]*\)} ;1\(i*\)i\(i*\)\([oi]*\)[0-9]*$/ex|\1;1\4i\5\2\3\6\1/
t l0
b nl
:l0
s//o/
:lm
s/\([oi]\)\([oi]*\)i/\1\2/
t lm
s/\([oi]*\)[oi]/o\1/
t lm
/[oi]/{
g
b
}
s///
b look
:nl
# the body: 2 ^A values ^A spine ^A arguments ^A node ^A lambdas
s/1\(i*\)i*\([oi]*\)\([0-9]*\)$/2\2\3\1/
:gv
s/\(i*\)i/=\1i\1i/
t gv
s/\(i*\)o/\1i/
t gv
s/i*//
}
t x1
:x1
# 3: an argument's node is looked at: a variable is its value, a leaf is
# itself; any other stays a token.  3 ^A values ^A before ^B token ^C after
/3/{
:b3
s/^=B{ii\(i*\)}3=[^=]*/=B{i\1}3/
t b3
/^=B{/{
s/^=B{i}3=\([^=]*\)[^]*\(.*\)[^]*\(.*\)$/\2\1 \3/
t r3
g
b
}
s/^pl|\([^;]*\);3[^]*\(.*\)[^]*\(.*\)$/\2\1\3/
t r3
s/^[^]*3[^]*\(.*\)\([^]*\)\(.*\)$/\1\2\3/
t r3
g
b
}
# an application: the argument is a token, the head is opened next; each
# keeps the first values of the list, as many as it uses
/^=(A [^]*2/{
s/^=(A \[:\([0-9]*\)\({[oi]*}\) \[:\([0-9]*\)\({[oi]*}\) ;2\([^]*\)/[:\1\5\2 [:\3\5\4 2/
:c3
s/\(=[^= {]*\)\([^ {]*\){i/\1\2{/
t c3
s/=[^= {]*\([^ {]*\){o/\1{/
t c3
/{[oi]/{
g
b
}
s/[^ {]*{}//g
t c4
:c4
s/^\[:\([0-9]*\)\([^ ]*\) \[:\([0-9]*\)\([^ ]*\) 2\([^]*\)\([^]*\)[0-9]*/ex|\1;2\2(A \5[:\3\4 \6\1/
t look
g
b
}
# a bound variable: its value, counted from the innermost
/^=B{[^]*2/{
:bv
s/^=B{ii\(i*\)}2=[^=]*/=B{i\1}2/
t bv
s/^=B{i}2=\([^=]*\)[^]*\([^]*\)\([^]*\)[0-9]*\(i*\)$/\4\2\1 \3/
t fin
g
b
}
# a leaf
s/^pl|\([^;]*\);2[^]*\([^]*\)\([^]*\)[0-9]*\(i*\)$/\4\2\1\3/
t fin
# a node of another kind: its token
s/^=[^]*2\([^]*\)\([^]*\)\([^]*\)\([0-9]*\)\(i*\)$/\5\2[:\4\1 \3/
t fin
g
b
:fin
s/^\(i*\)/\1/
:r3
s/\([^ ]* \)/\1/
t r3
/$/!{
s/^\(.*\)\([[$]:\([0-9]*\)\([^ ]*\) \)\(.*\)$/ex|\3;3\4\1\2\5/
b look
}
s/$//
s/\[\(:[0-9]*\) /$\1 /g
G
s/^\(i*\)\(.*\)\n\(.*{d \([^|}]*\)|\([^|}]*\)|[^}]*}\)\(.*\)$/\3{D \4|\5|\1|\2}\6/
