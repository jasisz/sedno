# Sedno 2 dispatcher, step 3 (-n, on the keyed items): the classes, one a
# line as KXY: every kind with every pair of tag characters that an item
# names outright.  (sort -u follows.)
/^I.[0=F][^][^]*[^][^]*/!d
s/^I.\(.\)\([^]*\)\([^]*\).*/\1\2\3\3/
:a
h
s/^\(.\)\(.\)[^]*\(.\).*/\1\2\3/p
g
t b
:b
s/^\(.[^]*\).\([^]\)/\1\2/
t a
s/^\(.\).\([^][^]*\)[^]*\(.*\)$/\1\2\3\3/
t a
d
