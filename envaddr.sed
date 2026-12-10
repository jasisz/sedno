# Sedno 2: the addresses of the environment trie.  trie.sed nests the rules
# by the digits of their key (mkenv in sedno-export):  /^en|12/{ ; here such
# an address becomes the test of the name's last characters:
# /^[^;]*[class of 2][class of 1];/{  (a class: the characters whose byte
# value modulo 10 is that digit).  Below the three digits of a block come
# 1 and the digit of the name's first character in a split block, whose
# address is  /^en|[class of 5]/{ ; 0 0 in the others, which have no address
# there.  An address that mkenv marks with - (its block holds one thing,
# which tests the name as well) and the root (/^en|/{ : every rule asks for
# the ; behind the name) have none either.  An address that is none is
# dropped with its closing brace: the hold space keeps a d for each open
# block whose brace goes, a k for one whose brace stays.
/^}$/{
x
/^d/{
s/^d//
x
d
}
s/^k//
x
b
}
/^-/b none
s/^\/^en|\(\[0-9]\)*\[^0-9]\/{$/\/^en|\/{/
/^\/^en|\/{$/b none
/^\/^en|[0-9]*\/{$/!b
x
s/^/k/
x
s/^\/^en|\([0-9]*\)\/{$/\1/
/^[0-9][0-9][0-9][0-9]/{
s/^[0-9][0-9][0-9]\([0-9]*\)$/\1/
/^1[0-9]$/!b nonek
s/^1//
y/0123456789//
s//[(2<FPZdnx]/g
s//[)3=GQeoy[]/g
s//[*4>HRfpz]/g
s//[]!+5?ISgq{]/g
s//[",6@JThr|^]/g
s//[#7AKU_is}-]/g
s//[$.8BLV`jt~]/g
s//[%9CMWaku]/g
s//[\&0:DNXblv]/g
s//['1EOYcmw]/g
s/^\(.*\)$/\/^en|\1\/{/
b
}
:r
s/^\([0-9]\)\([0-9]*\)\(.*\)$/\2\1\3/
t r
s/^//
y/0123456789//
s//[(2<FPZdnx]/g
s//[)3=GQeoy[]/g
s//[*4>HRfpz]/g
s//[]!+5?ISgq{]/g
s//[",6@JThr|^]/g
s//[#7AKU_is}-]/g
s//[$.8BLV`jt~]/g
s//[%9CMWaku]/g
s//[\&0:DNXblv]/g
s//['1EOYcmw]/g
s/^\(.*\)$/\/^[^;]*\1;\/{/
b
:none
x
s/^/d/
x
d
:nonek
x
s/^k/d/
x
d
