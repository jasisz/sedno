# Sedno 2 dispatcher, step 2: the key of each item (on the output of step 1).
#   I?^Htext  ->  I?^H KIND ^H SET1 ^H SET2 ^H NEXT ^H text
# KIND: 0 (the item acts on a frame XY..), = (on a result =..; and the frame
# XY behind it), F (on an answer F..; and the frame behind), ^K (unknown: the
# item goes into every list).  SET1, SET2: the characters X and Y may be, ^K
# for any.  NEXT (items with 't top' only, else ^K): the first three
# characters of the replacement if it begins with a frame tag, = if with a
# result, else empty.
# The key is read off the pattern: its leading tokens, groups opened, a
# repeated group as one token.  Whatever is not understood makes the key
# wider, never narrower.
/^I/!b
/^I.s\//{
s/^\(I.s\/\([^/\\]*\(\\.[^/\\]*\)*\)\/\)/\2\1/
b tk0
}
/^I.\/[^/\\]*\(\\.[^/\\]*\)*\/[^!]/{
s/^\(I.\/\([^/\\]*\(\\.[^/\\]*\)*\)\/\)/\2\1/
b tk0
}
:try2
/^I.\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}s\//{
s/^\(I.\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}s\/\([^/\\]*\(\\.[^/\\]*\)*\)\/\)/\32\1/
b tk0
}
s/^//
b keyed
:tk0
/^^/!b none
s/^^//
t tk
# tokens, each closed by ^S: lc (the character c), sCHARS (one of them),
# n (something that is never ';'), m^Z (a set without ';' that leaves ';'
# out by chance), u^Z (anything), ^W and ^Y (a group), * (the one before,
# repeated).  ^Z marks what may be ';'.
:tk
//b fold
s/\\(//
t tk
s/\\)//
t tk
s/\\{[0-9,]*\\}/*/
t tk
s/\*/*/
t tk
/\[/{
s/\[^\]\{0,1\}[^];]*;[^]]*\]/n/
t tk
s/\[^\]\{0,1\}[^]]*\]/m/
t tk
/\[.[^]]*-[^]]*[^]]\]/b rs
/\[\]\{0,1\}[^]]*\[[^]]*\]/b rs
/\[\]\{0,1\}[^]]*[-	-][^]]*\]/b rs
s/\[;\]/l;/
t tk
s/\[\(.\)\]/l\1/
t tk
s/\[\(\]\{0,1\}[^];]*;[^]]*\)\]/s\1/
t tk
s/\[\(\]\{0,1\}[^]]*\)\]/s\1/
t tk
b none
:rs
s/\[\]\{0,1\}[^];]*;[^]]*\]/u/
t tk
s/\[\]\{0,1\}[^]]*\]/n/
t tk
b none
}
s/\\[0-9]/n/
t tk
s/\\\([].*[^$/]\)/l\1/
t tk
s/\\./u/
t tk
s/[.$]/u/
t tk
s/;/l;/
t tk
s/[-	-]/n/
t tk
s/\(.\)/l\1/
t tk
:fold
s///
:fo
s/[^]*\*/n*/
t fo
s/[^]*\*/u*/
t fo
s/\([^]*\)/\1/
t fo
# the first token: one character, or one of a few
/^l[=F]\*/b none
/^l[=F]/{
s/^l\([=F]\)/\1/
t sk
# to the first ';' that is there for certain
:sk
/^.l;\*/b kn
/^.l;/{
s/^\(.\)l;/\1/
b two
}
s/^\(.\)l[^;]/\1/
t sk
s/^\(.\)s[^]*/\1/
t sk
s/^\(.\)n/\1/
t sk
s/^\(F\)m/\1/
t sk
s/^\(.\)\*/\1/
t sk
:kn
s/^\(.\)[^]*/\1/
b keyed0
}
/^l;/b none
/^l.\*/b none
/^s[^]*\*/b none
/^s[^]*[=F]/b none
/^[ls]/!b none
s/^/0/
:two
/^.[^]*\*/b kn
/^./b kn
s/^\(.\)l\(.\)\{0,1\}/\1\2/
t t2
s/^\(.\)s\([^]*\)\{0,1\}/\1\2/
t t2
s/^\(.\)[^]*/\1/
t t2
:t2
/[^]*\*/{
s/[^]*//
b keyed0
}
s///
t keyed0
s/l\(.\)\{0,1\}[^]*/\1/
t keyed0
s/s\([^]*\)\{0,1\}[^]*/\1/
t keyed0
s/[^]*//
:keyed0
# (a tag is letters, digits, ! | = here; another character: any)
s/^\(.\)[^]*[^A-Za-z0-9!|=][^]*/\1/
s/^\(.[^]*\)[^]*[^A-Za-z0-9!|=][^]*/\1/
b keyed
:none
s/^[^]*//
/^2/!{
/^I.\/[^/\\]*\(\\.[^/\\]*\)*\/s\//b try2
}
s/^2\{0,1\}//
:keyed
s/^\([^]*\)2\{0,1\}\(I.\)/\2\1/
/^I-/{
s/^\(I-[^]*[^]*[^]*\)/\1/
b
}
s/^\(It[^]*[^]*[^]*\)\(\(\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}\)\{0,1\}s\/[^/\\]*\(\\.[^/\\]*\)*\/\)\([^/\\]*\(\\.[^/\\]*\)*\)\//\1\6\2\6\//
t rp
s/^\(It[^]*[^]*[^]*\)/\1/
b
:rp
s/[^]*i~[^]*//
t
s/\([^=F\\&][^\\&][|;]\)[^]*/\1/
t
s/=[^]*/=/
t
s/[^]*//
