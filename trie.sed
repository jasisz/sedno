# Sedno: a table as a trie of sed rules (sed writes sed).  Run with -n.
# Input: first line  "P ADDR"  (the regex before the id in a request), then
# lines  "ID RULES"  with ids ascending (RULES: sed commands, ^A between
# lines).  Output: the rules inside nested blocks, one per digit of the id:
#   /^ADDR[0-9][0-9][0-9][^0-9]/{     ids of three digits
#   /^ADDR1/{  /^ADDR12/{  rules of 120..129  }}
# so a lookup costs a few failing addresses per digit, not a search.
# Hold: ADDR ^A PREVIOUS ID.  Line: OUT ^B PREV ^B ID ^B ADDR ^B RULES, where
# PREV and ID are split as COMMON ^C REST.  (^A ^B ^C ^D: bytes 01..04.)
1{
/^P /{
s/^P //
s/$//
h
d
}
}
G
s/^\([0-9]*\) \(.*\)\n\(.*\)\([0-9]*\)$/\4\1\3\2/
h
s/^[0-9]*\([0-9]*\)\([^]*\).*/\2\1/
x
s/^\([0-9]*\)\([0-9]*\).*/&#\1=\2/
:len
s/#[0-9]\([0-9]*\)=[0-9]\([0-9]*\)$/#\1=\2/
t len
/#=$/{
s/#=$//
s/^\([0-9]*\)\([0-9]*\)\1\([0-9]*\)/\1\2\1\3/
b close
}
s/#[0-9]*=[0-9]*$//
s/^\([0-9]*\)\([0-9]*\)/x\1\2/
s/$/#L/
:close
t cl
:cl
s/^\([^]*\)\([0-9]*\)[0-9x]\([0-9x]\)/\1}\2\3/
t cl
/#L$/{
s/^\([^]*\)\([^]*\)\([0-9]*\)\([0-9]*\)\([^]*\)\(.*\)#L$/\1\/^\5\3\4[^0-9]\/{\2\3\4\5\6/
:dg
s/\(\(\[0-9]\)*\)[0-9]\([0-9]*\)/\1\3/
s/\(\(\[0-9]\)*\)/\1[0-9]/
t dg
s/\(\(\[0-9]\)*\)/\1/
}
:op
s/^\([^]*\)\([^]*\)\([0-9]*\)\([0-9]\)\([0-9][0-9]*\)\([^]*\)/\1\/^\6\3\4\/{\2\3\4\5\6/
t op
s/^\([^]*\).*\([^]*\)$/\1\2/
y//\n/
p
${
g
s/.*//
s/[0-9]/}/g
s/$//
y//\n/
p
}
