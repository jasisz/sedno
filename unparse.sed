# Sedno printer: every `TERM` in a kernel message (Polish notation, unary
# indices, compact levels) is written back as an S-expression.

:next
# take the first `TERM` into a work area {SLOTS|OUT|IN}; n = a term to read,
# c = a ')' to write once the node before it is complete
s/`\([^`]*\)`/{n||\1}/
t walk
b numbers
:walk
s/{c\([nc]*\)|\([^|]*\)|/{\1|\2)|/
t walk
s/{n\([nc]*\)|\([^|]*\)|(A /{nnc\1|\2 (app|/
t walk
s/{n\([nc]*\)|\([^|]*\)|(L /{nnc\1|\2 (lam|/
t walk
s/{n\([nc]*\)|\([^|]*\)|(P /{nnc\1|\2 (pi|/
t walk
s/{n\([nc]*\)|\([^|]*\)|(Z /{nnnc\1|\2 (let|/
t walk
s/{n\([nc]*\)|\([^|]*\)|(J /{nnnc\1|\2 (proj|/
t walk
s/{n\([nc]*\)|\([^|]*\)|\([^ |}][^ |}]*\) /{\1|\2 \3|/
t walk
s/{|\([^|]*\)|}/\1/
t next
b next

:numbers
# unary to decimal (below 100): count tens as T, then name the digits
:tens
s/\([#@%]T*\)iiiiiiiiii/\1T/
t tens
s/\([#@%]T*\)i\{9\}/\19/g
s/\([#@%]T*\)i\{8\}/\18/g
s/\([#@%]T*\)i\{7\}/\17/g
s/\([#@%]T*\)i\{6\}/\16/g
s/\([#@%]T*\)i\{5\}/\15/g
s/\([#@%]T*\)i\{4\}/\14/g
s/\([#@%]T*\)i\{3\}/\13/g
s/\([#@%]T*\)i\{2\}/\12/g
s/\([#@%]T*\)i/\11/g
s/\([#@%]T*\)\([^0-9T]\)/\10\2/g
s/\([#@%]T*\)$/\10/
s/\([#@%]\)T\{9\}/\19/g
s/\([#@%]\)T\{8\}/\18/g
s/\([#@%]\)T\{7\}/\17/g
s/\([#@%]\)T\{6\}/\16/g
s/\([#@%]\)T\{5\}/\15/g
s/\([#@%]\)T\{4\}/\14/g
s/\([#@%]\)T\{3\}/\13/g
s/\([#@%]\)T\{2\}/\12/g
s/\([#@%]\)T/\11/g
s/@\([0-9][0-9]*\)/x\1/g
s/%\([0-9][0-9]*\)/\1/g
# literals: +123 -> (lit 123), "97.98 -> (str 97.98) (code points)
s/+\([0-9][0-9]*\)/(lit \1)/g
s/"\([0-9u,.]*\)/(str \1)/g
# sorts and constants with levels
s/!\([^ )]*\)/(sort \1)/g
s/\([A-Za-z_][A-Za-z0-9_.]*\):\([^ )]*\)/(const \1 \2)/g
:colon
s/(const \([^ )]*\) \([^:)]*\):/(const \1 \2 /
t colon
# levels, innermost first
:lev
s/s<0>/1/g
s/s<1>/2/g
s/s<2>/3/g
s/s<3>/4/g
s/s<4>/5/g
s/s<5>/6/g
s/s<6>/7/g
s/s<7>/8/g
s/s<8>/9/g
s/s<\([^<>]*\)>/(succ \1)/
t lev
s/m<\([^<>,]*\),\([^<>,]*\)>/(max \1 \2)/
t lev
s/i<\([^<>,]*\),\([^<>,]*\)>/(imax \1 \2)/
t lev
s/'\([^']*\)'/\1/g
s/  */ /g
s/ $//
