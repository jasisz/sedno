# Sedno 2: the key of an environment rule.  Input: the rules of genenv.sed
#   s/^en|NAME;/F..;/     and after each the line   t nd
# Output: KEY RULE ^A t nd, where KEY is five digits: of the text en|NAME the
# last four characters, last first, then the first character of NAME, each
# as its byte value modulo 10 (y does the table).  The block of a name is
# the one of its last three characters; mkenv in sedno-export splits the
# largest blocks by the first character and hands the keys to trie.sed.
# The kernel finds the block of a name by the same characters (envaddr.sed
# writes the addresses); inside the block the rule compares the whole name,
# so the key only has to be the same on both sides.  A name with a character
# the table lacks gets the key X: its rule goes behind the trie.
N
s/\n//
h
s/^s\/^\(en|[^;]*\);\[dw].*$/\1/
s/^s\/^\(en|.*\);\/F.*$/\1/
s/\\\././g
/[\\&\/]/b odd
s/^\(en|\(.\).*\)$/\1;\2/
s/^.*\(.\)\(.\)\(.\)\(.\);\(.\)$/\4\3\2\1\5/
y/!"#$%&'()*+,-.0123456789:<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvwxyz{|}~/3456789012345689012345678012345678901234567890123456789013456789012345678901234567890123456/
/^[0-9][0-9][0-9][0-9][0-9]$/!b odd
G
s/\n/ /
b
:odd
g
s/^/X /
