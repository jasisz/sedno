# Sedno 2 dispatcher, step 6 (-n, on the classes): the tree of addresses
# at :top that finds the list of a frame: by kind, then the first tag
# character, then the second, each time halving the characters left.
# (^Z K stands for the front of a frame of kind K, ^E KXY for a label:
# step 7.)
s/^\(.\)\(.\)\(.\)$/\1\2\3/
H
$!d
x
y/\n//
# one line a kind (the lines are parted by ^^ here, not by newlines):  K, then for each first character  X ^D Y^C Y^C .. ^B
:m1
s/\(\(.\)\(.\)[^]*\)\2\3/\1/
t m1
:m2
s/\(\(.\)[^]*\)\2/\1/
t m2
s/^//
s/^\(.\)\([^]*\)\(.\)\([^]*\)\(.\)\([^]*\)$/\/0=\/b topr\/0F\/b topf1\1\2b O\1:topr1\3\4b O\3:topf1\5\6b O\5/
# the lines are printed from the front; a line that begins with ^P is a
# list still to be halved
:lp
/^$/d
/^/!{
h
s/.*//
p
g
s/^[^]*//
b lp
}
/^1.[^]*/{
s/^1\(.\)\(.\)\([^]*\)/\/\1\2\/!b O\12\1\2\3/
b lp
}
/^1/{
s/^\(1.\)\([^]*\)/\1\2/
:h1
/^[^]*[^]*[^]*/{
s/^\([^]*\)\([^]*\)/\1\2/
s/^\([^]*[]\)\([^]*\)/\1\2/
b h1
}
s/^\([^]*\)/\1/
s/^1\(.\)\([^]*\)\([^]*\)/\/\1[\2]\/{1\1\2}1\1\3/
:c1
s/^\(\/.\[[^]]*\)[^]*/\1/
t c1
s/^\(\/.\)\[\(.\)\]/\1\2/
b lp
}
/^2.../{
s/^2\(.\)\(.\)\(.\)/\/\1\2\3\/b \1\2\3b O\1/
b lp
}
s/^\(2..\)\([^]*\)/\1\2/
:h2
/^[^]*[^]*[^]*/{
s/^\([^]*\)\([^]*\)/\1\2/
s/^\([^]*[]\)\([^]*\)/\1\2/
b h2
}
s/^\([^]*\)/\1/
s/^2\(.\)\(.\)\([^]*\)\([^]*\)/\/\1\2[\3]\/{2\1\2\3}2\1\2\4/
:c2
s/^\(\/..\[[^]]*\)/\1/
t c2
s/^\(\/..\)\[\(.\)\]/\1\2/
b lp
