# Sedno 2: the addresses of the environment trie.  trie.sed nests the rules
# by the digits of their key:  /^en|12/{ ; here such an address becomes the
# test of the name's last characters:  /^[^;]*[class of 2][class of 1];/{
# (a class: the characters whose byte value modulo 10 is that digit).
s/^\/^en|\[0-9]\[0-9]\[0-9]\[0-9]\[^0-9]\/{$/\/^en|\/{/
/^\/^en|[0-9]*\/{$/!b
s/^\/^en|\([0-9]*\)\/{$/\1/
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
