# Sedno 2 dispatcher, fast layout, on the keyed items: after dispfastb.sed.
# Where a rule goes when it has fired.  NEXT is read anew off the rule as it
# stands now (one s command, no flags, a replacement that begins with ~): the
# tag it leaves in front, = for a result.  And the frames it adds or takes
# away: the ';' of the replacement against the ';' of the pattern, when the
# pattern can match a ';' nowhere else (no '.', no set that lets ';' in, no
# ';' inside a group or under a star; no & in the replacement).  The item
# gets one more line, which the glue reads:
#   #@d0  the number of frames stays: the rule goes straight on
#   #@d+  more frames: by the test that the window is not too long
#   #@d-  fewer (or not known, before a look-up or a walk): by the test that
#         the window still holds frames enough
# A rule whose frames are not known goes back to :top, as every rule did.
# (Only a step into a look-up or a walk went straight to its list before:
# those five still do when frames are added.)
/^It/!b
s/^\(It[^]*[^]*[^]*\)[^]*/\1/
//b
/^It[^]*[^]*[^]*\(\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}\)\{0,1\}s\/[^/\\]*\(\\.[^/\\]*\)*\/~[^/\\]*\(\\.[^/\\]*\)*\/$/!b
h
s/^It[^]*[^]*[^]*\(\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}\)\{0,1\}s\/\([^/\\]*\(\\.[^/\\]*\)*\)\/\([^/\\]*\(\\.[^/\\]*\)*\)\/$/\3\5/
# the pattern as tokens: ( ) groups, ; itself, * a repetition, S what may
# match a ';', c anything else
:tk
/^[^]*/b tkd
s/\\(/(/
t tk
s/\\)/)/
t tk
s/\\{[0-9,]*\\}/*/
t tk
s/\\./c/
t tk
/\[/{
s/\[^\]\{0,1\}[^];]*;[^]]*\]/c/
t tk
s/\[^\]\{0,1\}[^]]*\]/S/
t tk
s/\[\]\{0,1\}[^];]*;[^]]*\]/S/
t tk
:rg
s/\(\[[^]]*\)0-9/\10/
t rg
s/\(\[[^]]*\)a-z/\1a/
t rg
s/\(\[[^]]*\)A-Z/\1A/
t rg
s/\[\]\{0,1\}-\{0,1\}[^]-]*-\{0,1\}\]/c/
t tk
s/\[\]\{0,1\}[^]]*\]/S/
t tk
}
s/\./S/
t tk
s/\*/*/
t tk
s/;/;/
t tk
s/[$^]//
t tk
s/[^]/c/
t tk
:tkd
s///
/^[^]*S/b unk
/^[^]*;\*/b unk
:gr
s/([c*]*)/c/
t gr
/^[^]*(/b unk
/.*&/b unk
/.*\\n/b unk
s/[^;]//g
s/^\(;*\)\1$/0/
s/^\(;*\);;*\1$/-/
s/^\(;*\)\1;;*$/+/
b known
:unk
s/.*/?/
:known
G
s/^\(.\)\n\(.*\)$/\2#@d\1/
s/^\(It[^]*[^]*[^]*\)\(\(\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}\)\{0,1\}s\/[^/\\]*\(\\.[^/\\]*\)*\/~=\)/\1=\2/
s/^\(It[^]*[^]*[^]*\)\(\(\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}\)\{0,1\}s\/[^/\\]*\(\\.[^/\\]*\)*\/~\([^=F\\&][^\\&][|;]\)\)/\1\6\2/
/^It[^]*[^]*[^]*[esup][xncui]|/{
/^It[^]*[^]*[^]*ex|/b five
/^It[^]*[^]*[^]*en|/b five
/^It[^]*[^]*[^]*sc|/b five
/^It[^]*[^]*[^]*ui|/b five
/^It[^]*[^]*[^]*pu|/b five
}
/#@d?$/{
s/#@d?$//
s/^\(It[^]*[^]*[^]*\)[^]*/\1/
}
b
:five
s/#@d?$/#@d-/
s/#@d+$/#@d0/
