# Sedno 2 dispatcher, fast layout, on the lists of step 5: the line that
# dispnext.sed left behind a rule and the label of its 't' become one jump.
#   #@d0, t LABEL  ->  t LABEL        (t top -> t topx: behind the window's tests)
#   #@d+, t LABEL  ->  t ULABEL       (by the test that the window is not too long)
#   #@d-, t LABEL  ->  t DLABEL       (by the test that it holds frames enough)
# A 't' also jumps for a rule before its own that fired and has no 't' of
# its own: the label is only right when no such rule can have fired, that
# is, when the flag is known to be down before the rule.  It is down behind
# a label, a 't' and a 'b'; an address with a 'b' leaves it as it is, and
# so does a block that ends in a 'b'; anything else may raise it.  A rule
# before which the flag may be up goes to :top, as every rule did.
# (the hold space: B if the line before was a 'b', the flag now and before
# the last line (S down, N not known), then the flag before each open block)
1{
x
s/^/-NN/
x
}
/^#@d[0+-]$/!{
x
s/^\(.\)\(.\)./\1\2\2/
x
/^b /{
x
s/^../BS/
x
b
}
/^t /b down
/^:/b down
/^\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}b /{
x
s/^./-/
x
b
}
/{$/{
x
s/^.\(.\)\(.\)\(.*\)$/-\1\2\1\3/
x
b
}
/^}$/{
x
/^B/!s/^..\(.\)./-N\1/
s/^B.\(.\)\(.\)/-\2\1/
x
b
}
x
s/^../-N/
x
b
:down
x
s/^../-S/
x
b
}
N
x
/^..S/!{
x
s/.*/t top/
x
}
s/^../-S/
x
s/^#@d0\nt top$/t topx/
s/^#@d0\n//
s/^#@d+\nt /t U/
s/^#@d-\nt /t D/
