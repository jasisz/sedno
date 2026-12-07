# Sedno: a table as a trie of sed rules (sed writes sed).  Run with -n.
# Input: first line  "P ADDR"  (the regex before the id in a request), then
# lines  "ID RULES"  with ids ascending (RULES: sed commands, ^A between
# lines).  Output: the rules inside nested blocks, one per digit of the id
# but the last:
#   /^ADDR[0-9][0-9][0-9][^0-9]/{     ids of three digits
#   /^ADDR/{  /^ADDR1/{  /^ADDR12/{  rules of 120..129  }}}
# so a lookup costs a few failing addresses per digit, not a search.
# With "Q ADDR" the innermost block is one command, a page: RULES are then
# records  D=TEXT^U\  (D the last digit) and the block becomes
#   s//\            the empty regex is the block's own address: ADDR12
#   0=TEXT^U\       so the line turns into  PAGE ^T D REST , from which
#   ^T/             the kernel takes record D (one regex per ten entries:
#   b xd            a regex costs sed kilobytes of memory)
# Hold: ADDR ^A MODE ^A PREVIOUS ID.  Line: OUT ^B PREV ^B ID ^B ADDR ^B MODE
# ^B RULES, where PREV and ID are split as COMMON ^C REST.
1{
/^[PQ] /{
s/^\([PQ]\) \(.*\)$/\2\1/
h
d
}
}
G
s/^\([0-9]*\) \(.*\)\n\(.*\)\([PQ]\)\([0-9]*\)$/\5\1\3\4\2/
h
s/^[0-9]*\([0-9]*\)\([^]*\)\([PQ]\).*/\2\3\1/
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
s/^\([0-9]*\)/\1/
s/^\([0-9][0-9]*\)\([0-9]*\)/xx\1\2/
s/$/#L/
:close
/^[0-9]*[0-9x][0-9x].*Q/s/^/\/b xd/
t cl
:cl
s/^\([^]*\)\([0-9]*\)[0-9x]\([0-9x]\)/\1}\2\3/
t cl
/#L$/{
s/^\([^]*\)\([^]*\)\([0-9]*\)\([0-9]*\)\([^]*\)\(.*\)#L$/\1\/^\5\3\4[^0-9]\/{\/^\5\/{\2\3\4\5\6/
:dg
s/\(\(\[0-9]\)*\)[0-9]\([0-9]*\)/\1\3/
s/\(\(\[0-9]\)*\)/\1[0-9]/
t dg
s/\(\(\[0-9]\)*\)/\1/
}
:op
s/^\([^]*\)\([^]*\)\([0-9]*\)\([0-9]\)\([0-9][0-9]*\)\([^]*\)/\1\/^\6\3\4\/{\2\3\4\5\6/
t op
/^[^].*Q/s/^\([^]*\)/\1s\/\/\\/
s/^\([^]*\).*\([^]*\)$/\1\2/
y//\n/
p
${
g
/Q/s/^/\/b xd/
s/[^]*[PQ]/}/
:end
s/[0-9]\([0-9]*\)$/}\1/
t end
s/$//
y//\n/
p
}
