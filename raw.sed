# Sedno 2 converter, step 1: lean4export ndjson (format 3.x) -> raw lines.
# Run as  sed -n -f raw.sed FILE.ndjson .  It keeps nothing between lines:
# every record becomes one line (an inductive: several) that still names
# what it refers to by number:
#   N<i> name      L<i> level        the tables of names and levels, with
#                                    {N5} {L2} for their parts
#   axiom E<i> : TERM                a node of the term graph, one level:
#                                    its children are $:<j>
#   def NAME : $:<i> := $:<j> ...    the declarations, as in a .sk file
#   H NAME HEIGHT                    after each: its height (Lean's hint for
#                                    which definition to unfold first)
# resolve.sed (made from the N and L lines) fills in the names and levels.
1i\
L0 0
# a record written with spaces or tabs between its parts: they go (those
# inside a string stay), and the record is read as one written without
/[:,{][ 	]/{
s/^//
:ws
s/\([^" 	]\{1,\}\)/\1/
t ws
s/\("[^"\\]*\(\\.[^"\\]*\)*"\)/\1/
t ws
s/[ 	]\{1,\}//
t ws
s/$//
}
# isReflexive is not used.
/^{"inductive":/{
s/"isReflexive":[a-z]*,//g
s/,"isReflexive":[a-z]*}/}/g
}
# (the record as it stands now is kept: the end comes back for it)
:rd
h
# a string must be Unicode text, as Lean's strings are: a line with bytes that
# are not UTF-8, or with half a surrogate pair, is wrong.  What is good
# becomes a space (so that no two pieces meet); is anything left?
/[Ä-ˇ]/b utf
/\\u[dD][89a-fA-F]/!b text
:utf
s/[¬-ﬂ][Ä-ø]/ /g
s/‡[†-ø][Ä-ø]/ /g
s/[·-Ï][Ä-ø][Ä-ø]/ /g
s/Ì[Ä-ü][Ä-ø]/ /g
s/[Ó-Ô][Ä-ø][Ä-ø]/ /g
s/[ê-ø][Ä-ø][Ä-ø]/ /g
s/[Ò-Û][Ä-ø][Ä-ø][Ä-ø]/ /g
s/Ù[Ä-è][Ä-ø][Ä-ø]/ /g
s/\\\\/ /g
s/\\u[dD][89abAB][0-9a-fA-F][0-9a-fA-F]\\u[dD][c-fC-F][0-9a-fA-F][0-9a-fA-F]/ /g
/[Ä-ˇ]/b nouni
/\\u[dD][89a-fA-F]/b nouni
g
b text
:nouni
s/.*/-- a string that is not Unicode text/
p
d
:text
# names.  A string component is mangled: letters, digits and _ stay;
# ' ! ? and other ASCII signs become _q _b _k / _xNN; other bytes _uNNN.
# The mangling is one to one: a _ that would read as the start of such a
# sign (before q b k Q B x u d, or before a digit at the start of a
# component) is written _x95, and a digit at the start of a string
# component _dN (a numeric component is written as the number itself).
/^{"in":/{
s/^{"in":\([0-9]*\),"str":{"pre":0,"str":"\(.*\)"}}$/N\1 @M\2@/
s/^{"in":\([0-9]*\),"str":{"pre":\([0-9]*\),"str":"\(.*\)"}}$/N\1 {N\2}.@M\3@/
s/^{"in":\([0-9]*\),"num":{"i":\([0-9]*\),"pre":0}}$/N\1 _\2/
s/^{"in":\([0-9]*\),"num":{"i":\([0-9]*\),"pre":\([0-9]*\)}}$/N\1 {N\3}.\2/
/^{/b nr
s/@M\([0-9]\)/_d\1@M/
s/@M_\([0-9]\)/_x95@M\1/
:mangle
s/@M\([A-Za-z0-9][A-Za-z0-9]*\)/\1@M/
t mangle
s/@M_\([qbkQBxud]\)/_x95@M\1/
t mangle
s/@M_/_@M/
t mangle
s/@M@$//
t mdone
s/@M\\"/_Q@M/
t mangle
s/@M\\\\/_B@M/
t mangle
s/@M'/_q@M/
t mangle
s/@M!/_b@M/
t mangle
s/@M?/_k@M/
t mangle
s/@M /_x32@M/
t mangle
s/@M#/_x35@M/
t mangle
s/@M\$/_x36@M/
t mangle
s/@M%/_x37@M/
t mangle
s/@M\&/_x38@M/
t mangle
s/@M(/_x40@M/
t mangle
s/@M)/_x41@M/
t mangle
s/@M\*/_x42@M/
t mangle
s/@M+/_x43@M/
t mangle
s/@M,/_x44@M/
t mangle
s/@M-/_x45@M/
t mangle
s/@M\./_x46@M/
t mangle
s/@M\//_x47@M/
t mangle
s/@M:/_x58@M/
t mangle
s/@M;/_x59@M/
t mangle
s/@M</_x60@M/
t mangle
s/@M=/_x61@M/
t mangle
s/@M>/_x62@M/
t mangle
s/@M@/_x64@M/
t mangle
s/@M\[/_x91@M/
t mangle
s/@M\]/_x93@M/
t mangle
s/@M\^/_x94@M/
t mangle
s/@M`/_x96@M/
t mangle
s/@M{/_x123@M/
t mangle
s/@M|/_x124@M/
t mangle
s/@M}/_x125@M/
t mangle
s/@M~/_x126@M/
t mangle
s/@MÄ/_u128@M/
t mangle
s/@MÅ/_u129@M/
t mangle
s/@MÇ/_u130@M/
t mangle
s/@MÉ/_u131@M/
t mangle
s/@MÑ/_u132@M/
t mangle
s/@MÖ/_u133@M/
t mangle
s/@MÜ/_u134@M/
t mangle
s/@Má/_u135@M/
t mangle
s/@Mà/_u136@M/
t mangle
s/@Mâ/_u137@M/
t mangle
s/@Mä/_u138@M/
t mangle
s/@Mã/_u139@M/
t mangle
s/@Må/_u140@M/
t mangle
s/@Mç/_u141@M/
t mangle
s/@Mé/_u142@M/
t mangle
s/@Mè/_u143@M/
t mangle
s/@Mê/_u144@M/
t mangle
s/@Më/_u145@M/
t mangle
s/@Mí/_u146@M/
t mangle
s/@Mì/_u147@M/
t mangle
s/@Mî/_u148@M/
t mangle
s/@Mï/_u149@M/
t mangle
s/@Mñ/_u150@M/
t mangle
s/@Mó/_u151@M/
t mangle
s/@Mò/_u152@M/
t mangle
s/@Mô/_u153@M/
t mangle
s/@Mö/_u154@M/
t mangle
s/@Mõ/_u155@M/
t mangle
s/@Mú/_u156@M/
t mangle
s/@Mù/_u157@M/
t mangle
s/@Mû/_u158@M/
t mangle
s/@Mü/_u159@M/
t mangle
s/@M†/_u160@M/
t mangle
s/@M°/_u161@M/
t mangle
s/@M¢/_u162@M/
t mangle
s/@M£/_u163@M/
t mangle
s/@M§/_u164@M/
t mangle
s/@M•/_u165@M/
t mangle
s/@M¶/_u166@M/
t mangle
s/@Mß/_u167@M/
t mangle
s/@M®/_u168@M/
t mangle
s/@M©/_u169@M/
t mangle
s/@M™/_u170@M/
t mangle
s/@M´/_u171@M/
t mangle
s/@M¨/_u172@M/
t mangle
s/@M≠/_u173@M/
t mangle
s/@MÆ/_u174@M/
t mangle
s/@MØ/_u175@M/
t mangle
s/@M∞/_u176@M/
t mangle
s/@M±/_u177@M/
t mangle
s/@M≤/_u178@M/
t mangle
s/@M≥/_u179@M/
t mangle
s/@M¥/_u180@M/
t mangle
s/@Mµ/_u181@M/
t mangle
s/@M∂/_u182@M/
t mangle
s/@M∑/_u183@M/
t mangle
s/@M∏/_u184@M/
t mangle
s/@Mπ/_u185@M/
t mangle
s/@M∫/_u186@M/
t mangle
s/@Mª/_u187@M/
t mangle
s/@Mº/_u188@M/
t mangle
s/@MΩ/_u189@M/
t mangle
s/@Mæ/_u190@M/
t mangle
s/@Mø/_u191@M/
t mangle
s/@M¿/_u192@M/
t mangle
s/@M¡/_u193@M/
t mangle
s/@M¬/_u194@M/
t mangle
s/@M√/_u195@M/
t mangle
s/@Mƒ/_u196@M/
t mangle
s/@M≈/_u197@M/
t mangle
s/@M∆/_u198@M/
t mangle
s/@M«/_u199@M/
t mangle
s/@M»/_u200@M/
t mangle
s/@M…/_u201@M/
t mangle
s/@M /_u202@M/
t mangle
s/@MÀ/_u203@M/
t mangle
s/@MÃ/_u204@M/
t mangle
s/@MÕ/_u205@M/
t mangle
s/@MŒ/_u206@M/
t mangle
s/@Mœ/_u207@M/
t mangle
s/@M–/_u208@M/
t mangle
s/@M—/_u209@M/
t mangle
s/@M“/_u210@M/
t mangle
s/@M”/_u211@M/
t mangle
s/@M‘/_u212@M/
t mangle
s/@M’/_u213@M/
t mangle
s/@M÷/_u214@M/
t mangle
s/@M◊/_u215@M/
t mangle
s/@Mÿ/_u216@M/
t mangle
s/@MŸ/_u217@M/
t mangle
s/@M⁄/_u218@M/
t mangle
s/@M€/_u219@M/
t mangle
s/@M‹/_u220@M/
t mangle
s/@M›/_u221@M/
t mangle
s/@Mﬁ/_u222@M/
t mangle
s/@Mﬂ/_u223@M/
t mangle
s/@M‡/_u224@M/
t mangle
s/@M·/_u225@M/
t mangle
s/@M‚/_u226@M/
t mangle
s/@M„/_u227@M/
t mangle
s/@M‰/_u228@M/
t mangle
s/@MÂ/_u229@M/
t mangle
s/@MÊ/_u230@M/
t mangle
s/@MÁ/_u231@M/
t mangle
s/@MË/_u232@M/
t mangle
s/@MÈ/_u233@M/
t mangle
s/@MÍ/_u234@M/
t mangle
s/@MÎ/_u235@M/
t mangle
s/@MÏ/_u236@M/
t mangle
s/@MÌ/_u237@M/
t mangle
s/@MÓ/_u238@M/
t mangle
s/@MÔ/_u239@M/
t mangle
s/@M/_u240@M/
t mangle
s/@MÒ/_u241@M/
t mangle
s/@MÚ/_u242@M/
t mangle
s/@MÛ/_u243@M/
t mangle
s/@MÙ/_u244@M/
t mangle
s/@Mı/_u245@M/
t mangle
s/@Mˆ/_u246@M/
t mangle
s/@M˜/_u247@M/
t mangle
s/@M¯/_u248@M/
t mangle
s/@M˘/_u249@M/
t mangle
s/@M˙/_u250@M/
t mangle
s/@M˚/_u251@M/
t mangle
s/@M¸/_u252@M/
t mangle
s/@M˝/_u253@M/
t mangle
s/@M˛/_u254@M/
t mangle
s/@Mˇ/_u255@M/
t mangle
:mdone
/^N0* /d
b look
}
# levels
s/^{"il":\([0-9]*\),"succ":\([0-9]*\)}$/L\1 (succ {L\2})/
s/^{"il":\([0-9]*\),"max":\[\([0-9]*\),\([0-9]*\)\]}$/L\1 (max {L\2} {L\3})/
s/^{"il":\([0-9]*\),"imax":\[\([0-9]*\),\([0-9]*\)\]}$/L\1 (imax {L\2} {L\3})/
s/^{"il":\([0-9]*\),"param":\([0-9]*\)}$/L\1 {N\2}/
/^L/b look
# terms (binder names and binder info are dropped)
# (an index or a count is written in unary: one of more than six digits is
# not read, and the export is rejected as a whole)
s/^{"bvar":\([0-9]\{1,6\}\),"ie":\([0-9]*\)}$/E\2 #<\1/
/^E[0-9]* #</{
:bvar
s/#\(i*\)<\([0-9]\)/#\1\1\1\1\1\1\1\1\1\1\2</
s/0</</
s/1</i</
s/2</ii</
s/3</iii</
s/4</iiii</
s/5</iiiii</
s/6</iiiiii</
s/7</iiiiiii</
s/8</iiiiiiii</
s/9</iiiiiiiii</
/<[0-9]/b bvar
s/<$//
b look
}
s/^{"ie":\([0-9]*\),"sort":\([0-9]*\)}$/E\1 (sort {L\2})/
s/^{"const":{"name":\([0-9]*\),"us":\[\([0-9,]*\)\]},"ie":\([0-9]*\)}$/E\3 (const {N\1} @U\2@)/
/^E[0-9]* (const /{
:us
s/@U\([0-9][0-9]*\),*/{L\1} @U/
t us
s/ *@U@//
b look
}
s/^{"app":{"arg":\([0-9]*\),"fn":\([0-9]*\)},"ie":\([0-9]*\)}$/E\3 (app {E\2} {E\1})/
s/^{"forallE":{"binderInfo":"[a-zA-Z]*","body":\([0-9]*\),"name":[0-9]*,"type":\([0-9]*\)},"ie":\([0-9]*\)}$/E\3 (pi {E\2} {E\1})/
s/^{"ie":\([0-9]*\),"lam":{"binderInfo":"[a-zA-Z]*","body":\([0-9]*\),"name":[0-9]*,"type":\([0-9]*\)}}$/E\1 (lam {E\3} {E\2})/
s/^{"ie":\([0-9]*\),"letE":{"body":\([0-9]*\),"name":[0-9]*,"nondep":[a-z]*,"type":\([0-9]*\),"value":\([0-9]*\)}}$/E\1 (let {E\3} {E\4} {E\2})/
s/^{"ie":\([0-9]*\),"proj":{"idx":\([0-9]\{1,6\}\),"struct":\([0-9]*\),"typeName":\([0-9]*\)}}$/E\1 (proj {N\4} %<\2 {E\3})/
/^E[0-9]* (proj /{
:pidx
s/%\(i*\)<\([0-9]\)/%\1\1\1\1\1\1\1\1\1\1\2</
s/0</</
s/1</i</
s/2</ii</
s/3</iii</
s/4</iiii</
s/5</iiiii</
s/6</iiiiii</
s/7</iiiiiii</
s/8</iiiiiiii</
s/9</iiiiiiiii</
/<[0-9]/b pidx
s/< / /
b look
}
s/^{"ie":\([0-9]*\),"natVal":"\([0-9]*\)"}$/E\1 (lit \2)/
/^{"ie":[0-9]*,"strVal":/{
s/^{"ie":\([0-9]*\),"strVal":"\(.*\)"}$/E\1 (str "\2")/
s/{/\\o/g
s/}/\\c/g
b look
}
/^E/b look
# declarations
# Keep the package's declared universe. The kernel checks the entire
# type against the two admitted forms before installing the package.
s/^{"quot":{"kind":"type","levelParams":\[\([0-9]*\)\],"name":\([0-9]*\),"type":\([0-9]*\)}}$/quot {N\2}.{{N\1}} : {E\3}/
/^quot /b look
/^{"quot":{"kind":"ctor"/d
/^{"quot":{"kind":"lift"/d
/^{"quot":{"kind":"ind"/d
s/"hints":{"regular":\([0-9]*\)},\(.*\)$/\2@H\1@/
s/"hints":"abbrev",\(.*\)$/\1@H999999@/
s/"hints":"[a-z]*",\(.*\)$/\1@H0@/
s/"all":\[[0-9,]*\],//g
/"isUnsafe":true/d
/"safety":"[^s]/d
/"safety":"s[^a]/d
s/"isUnsafe":false,//g
s/"safety":"safe",//
s/^{"axiom":{"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"type":\([0-9]*\)}}$/axiom {N\2}@U\1@ : {E\3}H {N\2} 0/
s/^{"def":{"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"type":\([0-9]*\),"value":\([0-9]*\)}}@H\([0-9]*\)@$/def {N\2}@U\1@ : {E\3} := {E\4}H {N\2} \5/
s/^{"thm":{"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"type":\([0-9]*\),"value":\([0-9]*\)}}$/theorem {N\2}@U\1@ : {E\3} := {E\4}H {N\2} 0/
s/^{"opaque":{"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"type":\([0-9]*\),"value":\([0-9]*\)}}$/opaque {N\2}@U\1@ : {E\3} := {E\4}H {N\2} 0/
# an inductive block: the types &, each followed by its constructors $
/^{"inductive":/{
# ?ILKPE before each type (impredicative, large, K, projections, eta)
s/"hasEta":true,/hasEta=t,/g
s/"hasEta":false,/hasEta=f,/g
s/"hasLargeElim":true,/hasLargeElim=t,/g
s/"hasLargeElim":false,/hasLargeElim=f,/g
s/"hasProjections":true,/hasProjections=t,/g
s/"hasProjections":false,/hasProjections=f,/g
s/"isImpredicative":true,/isImpredicative=t,/g
s/"isImpredicative":false,/isImpredicative=f,/g
s/"isK":true,/isK=t,/g
s/"isK":false,/isK=f,/g
s/hasEta=\([tf]\),hasLargeElim=\([tf]\),hasProjections=\([tf]\),isImpredicative=\([tf]\),isK=\([tf]\),/?\4\2\5\3\1/g
# Recursor k agrees with the type (K requires a singleton block).
# A small recursor may not be supplied with computation rules.
/,"types":\[.*?[tf]f[tf][tf][tf]/{
/"rules":\[[^]]/s/.*/-- reduction rules without large elimination/
}
/,"types":\[.*?[tf][tf]t[tf][tf]/{
/"k":false/s/.*/-- recursor missing K/
}
/,"types":\[.*?[tf][tf]f[tf][tf]/{
/"k":true/s/.*/-- recursor marked K/
}
# each recursor Lean derived is checked against Sedno's: same NAME : TYPE
# (kept after @O, one per  line break)
s/,"recs":\[\(.*\)\],"types":\[\(.*\)\]}}$/,"types":[\2]}}@R\1/
:recs
s/@R,*{"k":[a-z]*,"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"numIndices":[0-9]*,"numMinors":[0-9]*,"numMotives":[0-9]*,"numParams":[0-9]*,"rules":\[[^]]*\],"type":\([0-9]*\)}\(.*\)$/@R\4same {N\2}@V\1@ : {E\3}/
t recs
:recv
s/@V\([0-9][0-9]*\),*\([0-9,]*\)@/ {N\1}@V\2@/
t recv
s/@V@//g
s/\(same {N[0-9]*}\) \({N[^:]*}\) :/\1.{\2} :/g
s/@R//
s/{"cidx":[0-9]*,"induct":\([0-9]*\),"levelParams":\[[0-9,]*\],"name":\([0-9]*\),"numFields":[0-9]*,"numParams":[0-9]*,"type":\([0-9]*\)},*/ $\1|{N\2}|{E\3}/g
s/{"ctors":\[[0-9,]*\],\(?[tf]\{5\}\)\{0,1\}"isRec":[a-z]*,"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"numIndices":[0-9]*,"numNested":\([0-9]*\),"numParams":\([0-9]\{1,6\}\),"type":\([0-9]*\)},*/ \&\3|\2|<\5|\4|{N\3}|\1{E\6}/g
s/^{"inductive":{"ctors":\[\(.*\)\],"types":\[\(.*\)\]}}\(.*\)$/@C\1@T\2@O\3/
# header from the first type: levels, parameter count (unary)
s/@T *&\([0-9]*\)|\([0-9,]*\)|<\([0-9]*\)|[0-9]*|\([^ @]*\)|\([^ @]*\)\(.*\)@O\([^]*\)/@T\6@O inductive \4@U\2@ #<\3 : \5@I\1\7/
:ipar
s/#\(i*\)<\([0-9]\)/#\1\1\1\1\1\1\1\1\1\1\2</
s/0</</
s/1</i</
s/2</ii</
s/3</iii</
s/4</iiii</
s/5</iiiii</
s/6</iiiiii</
s/7</iiiiiii</
s/8</iiiiiiii</
s/9</iiiiiiiii</
/#i*<[0-9]/b ipar
s/< / /
# constructors of the current type @I, then the next type (with)
:ictor
s/@C *\$\([0-9]*\)|\([^ @]*\)|\([^ @]*\)\(.*\)@I\1\(.*\)\{0,1\}$/@C\4 | \2 : \3@I\1\5/
t ictor
s/@T *&\([0-9]*\)|[0-9,]*|<[0-9]*|[0-9]*|\([^ @]*\)|\([^ @]*\)\(.*\)@I[0-9]*\(.*\)\{0,1\}$/@T\4 with \2 : \3@I\1\5/
t ictor
s/^@C *@T *@O \(.*\)@I[0-9]*/\1/
s/\(?[tf]\{5\}\){E/\1 {E/g
}
/@U/{
:lp
s/@U\([0-9][0-9]*\),*\([0-9,]*\)@/ {N\1}@U\2@/
t lp
s/@U@//
s/^\([a-z]*\) \({N[0-9]*}\) \({N[^:#]*}\) /\1 \2.{\3} /
}
/^[a-z]* {N/b look
/^-- /{
p
d
}
/^{"meta":/d
# A record that no rule above has read.  lean4export writes the keys of an
# object in order, and the rules read them so; a record written in another
# order is put in order (the rules below, from dev/genkeys.sh) and read once
# more.  One that is still not read is reported: the export is rejected.
:nr
g
/^{/{
#@KEYS
s/^//
s/$//
:kw
s/\([^]"{}[,]\{1,\}\)/\1/
t kw
s/\("[^"\\]*\(\\.[^"\\]*\)*"\)/\1/
t kw
s/\[\(.*\)$/[\1a/
t kw
s/\]\(.*\)a$/]\1/
t kw
s/,\(.*a\)$/,\1/
t kw
/a*\(oa*\)\{0\}$/s/{\(.*\)$/\1o/
t kw
/a*\(oa*\)\{0\}o$/{
s/}\(.*\)o$/\1/
t kw
s/,//
t kw
}
/a*\(oa*\)\{1\}$/s/{\(.*\)$/\1o/
t kw
/a*\(oa*\)\{1\}o$/{
s/}\(.*\)o$/\1/
t kw
s/,//
t kw
}
/a*\(oa*\)\{2\}$/s/{\(.*\)$/\1o/
t kw
/a*\(oa*\)\{2\}o$/{
s/}\(.*\)o$/\1/
t kw
s/,//
t kw
}
/a*\(oa*\)\{3\}$/s/{\(.*\)$/\1o/
t kw
/a*\(oa*\)\{3\}o$/{
s/}\(.*\)o$/\1/
t kw
s/,//
t kw
}
/a*\(oa*\)\{4\}$/s/{\(.*\)$/\1o/
t kw
/a*\(oa*\)\{4\}o$/{
s/}\(.*\)o$/\1/
t kw
s/,//
t kw
}
/a*\(oa*\)\{5\}$/s/{\(.*\)$/\1o/
t kw
/a*\(oa*\)\{5\}o$/{
s/}\(.*\)o$/\1/
t kw
s/,//
t kw
}
/a*\(oa*\)\{6\}$/s/{\(.*\)$/\1o/
t kw
/a*\(oa*\)\{6\}o$/{
s/}\(.*\)o$/\1/
t kw
s/,//
t kw
}
s/$//
s/\([]\)"all":/\110/g
s/\([]\)"app":/\111/g
s/\([]\)"arg":/\112/g
s/\([]\)"axiom":/\113/g
s/\([]\)"binderInfo":/\114/g
s/\([]\)"body":/\115/g
s/\([]\)"bvar":/\116/g
s/\([]\)"cidx":/\117/g
s/\([]\)"const":/\118/g
s/\([]\)"ctor":/\119/g
s/\([]\)"ctors":/\120/g
s/\([]\)"def":/\121/g
s/\([]\)"exporter":/\122/g
s/\([]\)"fn":/\123/g
s/\([]\)"forallE":/\124/g
s/\([]\)"format":/\125/g
s/\([]\)"githash":/\126/g
s/\([]\)"hasEta":/\127/g
s/\([]\)"hasLargeElim":/\128/g
s/\([]\)"hasProjections":/\129/g
s/\([]\)"hints":/\130/g
s/\([]\)"i":/\131/g
s/\([]\)"idx":/\132/g
s/\([]\)"ie":/\133/g
s/\([]\)"il":/\134/g
s/\([]\)"imax":/\135/g
s/\([]\)"in":/\136/g
s/\([]\)"induct":/\137/g
s/\([]\)"inductive":/\138/g
s/\([]\)"isImpredicative":/\139/g
s/\([]\)"isK":/\140/g
s/\([]\)"isRec":/\141/g
s/\([]\)"isReflexive":/\142/g
s/\([]\)"isUnsafe":/\143/g
s/\([]\)"k":/\144/g
s/\([]\)"kind":/\145/g
s/\([]\)"lam":/\146/g
s/\([]\)"lean":/\147/g
s/\([]\)"letE":/\148/g
s/\([]\)"levelParams":/\149/g
s/\([]\)"max":/\150/g
s/\([]\)"meta":/\151/g
s/\([]\)"name":/\152/g
s/\([]\)"natVal":/\153/g
s/\([]\)"nfields":/\154/g
s/\([]\)"nondep":/\155/g
s/\([]\)"num":/\156/g
s/\([]\)"numFields":/\157/g
s/\([]\)"numIndices":/\158/g
s/\([]\)"numMinors":/\159/g
s/\([]\)"numMotives":/\160/g
s/\([]\)"numNested":/\161/g
s/\([]\)"numParams":/\162/g
s/\([]\)"opaque":/\163/g
s/\([]\)"param":/\164/g
s/\([]\)"pre":/\165/g
s/\([]\)"proj":/\166/g
s/\([]\)"quot":/\167/g
s/\([]\)"recs":/\168/g
s/\([]\)"regular":/\169/g
s/\([]\)"rhs":/\170/g
s/\([]\)"rules":/\171/g
s/\([]\)"safety":/\172/g
s/\([]\)"sort":/\173/g
s/\([]\)"str":/\174/g
s/\([]\)"strVal":/\175/g
s/\([]\)"struct":/\176/g
s/\([]\)"succ":/\177/g
s/\([]\)"thm":/\178/g
s/\([]\)"type":/\179/g
s/\([]\)"typeName":/\180/g
s/\([]\)"types":/\181/g
s/\([]\)"us":/\182/g
s/\([]\)"value":/\183/g
s/\([]\)"version":/\184/g
:ks
s/\([]\)\([2-9][0-9][^]*\)\(1[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([3-9][0-9][^]*\)\(2[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([4-9][0-9][^]*\)\(3[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([5-9][0-9][^]*\)\(4[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([6-9][0-9][^]*\)\(5[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([7-9][0-9][^]*\)\(6[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([8-9][0-9][^]*\)\(7[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([9-9][0-9][^]*\)\(8[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\(\([0-9]\)[1-9][^]*\)\(\30[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[2-9][^]*\)\(\31[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[3-9][^]*\)\(\32[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[4-9][^]*\)\(\33[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[5-9][^]*\)\(\34[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[6-9][^]*\)\(\35[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[7-9][^]*\)\(\36[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[8-9][^]*\)\(\37[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[9-9][^]*\)\(\38[^]*\)/\1\4\2/
t ks
s/\([]\)\([2-9][0-9][^]*\)\(1[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([3-9][0-9][^]*\)\(2[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([4-9][0-9][^]*\)\(3[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([5-9][0-9][^]*\)\(4[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([6-9][0-9][^]*\)\(5[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([7-9][0-9][^]*\)\(6[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([8-9][0-9][^]*\)\(7[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([9-9][0-9][^]*\)\(8[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\(\([0-9]\)[1-9][^]*\)\(\30[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[2-9][^]*\)\(\31[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[3-9][^]*\)\(\32[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[4-9][^]*\)\(\33[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[5-9][^]*\)\(\34[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[6-9][^]*\)\(\35[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[7-9][^]*\)\(\36[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[8-9][^]*\)\(\37[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[9-9][^]*\)\(\38[^]*\)/\1\4\2/
t ks
s/\([]\)\([2-9][0-9][^]*\)\(1[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([3-9][0-9][^]*\)\(2[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([4-9][0-9][^]*\)\(3[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([5-9][0-9][^]*\)\(4[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([6-9][0-9][^]*\)\(5[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([7-9][0-9][^]*\)\(6[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([8-9][0-9][^]*\)\(7[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([9-9][0-9][^]*\)\(8[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\(\([0-9]\)[1-9][^]*\)\(\30[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[2-9][^]*\)\(\31[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[3-9][^]*\)\(\32[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[4-9][^]*\)\(\33[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[5-9][^]*\)\(\34[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[6-9][^]*\)\(\35[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[7-9][^]*\)\(\36[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[8-9][^]*\)\(\37[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[9-9][^]*\)\(\38[^]*\)/\1\4\2/
t ks
s/\([]\)\([2-9][0-9][^]*\)\(1[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([3-9][0-9][^]*\)\(2[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([4-9][0-9][^]*\)\(3[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([5-9][0-9][^]*\)\(4[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([6-9][0-9][^]*\)\(5[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([7-9][0-9][^]*\)\(6[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([8-9][0-9][^]*\)\(7[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([9-9][0-9][^]*\)\(8[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\(\([0-9]\)[1-9][^]*\)\(\30[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[2-9][^]*\)\(\31[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[3-9][^]*\)\(\32[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[4-9][^]*\)\(\33[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[5-9][^]*\)\(\34[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[6-9][^]*\)\(\35[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[7-9][^]*\)\(\36[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[8-9][^]*\)\(\37[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[9-9][^]*\)\(\38[^]*\)/\1\4\2/
t ks
s/\([]\)\([2-9][0-9][^]*\)\(1[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([3-9][0-9][^]*\)\(2[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([4-9][0-9][^]*\)\(3[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([5-9][0-9][^]*\)\(4[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([6-9][0-9][^]*\)\(5[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([7-9][0-9][^]*\)\(6[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([8-9][0-9][^]*\)\(7[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([9-9][0-9][^]*\)\(8[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\(\([0-9]\)[1-9][^]*\)\(\30[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[2-9][^]*\)\(\31[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[3-9][^]*\)\(\32[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[4-9][^]*\)\(\33[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[5-9][^]*\)\(\34[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[6-9][^]*\)\(\35[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[7-9][^]*\)\(\36[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[8-9][^]*\)\(\37[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[9-9][^]*\)\(\38[^]*\)/\1\4\2/
t ks
s/\([]\)\([2-9][0-9][^]*\)\(1[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([3-9][0-9][^]*\)\(2[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([4-9][0-9][^]*\)\(3[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([5-9][0-9][^]*\)\(4[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([6-9][0-9][^]*\)\(5[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([7-9][0-9][^]*\)\(6[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([8-9][0-9][^]*\)\(7[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([9-9][0-9][^]*\)\(8[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\(\([0-9]\)[1-9][^]*\)\(\30[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[2-9][^]*\)\(\31[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[3-9][^]*\)\(\32[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[4-9][^]*\)\(\33[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[5-9][^]*\)\(\34[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[6-9][^]*\)\(\35[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[7-9][^]*\)\(\36[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[8-9][^]*\)\(\37[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[9-9][^]*\)\(\38[^]*\)/\1\4\2/
t ks
s/\([]\)\([2-9][0-9][^]*\)\(1[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([3-9][0-9][^]*\)\(2[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([4-9][0-9][^]*\)\(3[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([5-9][0-9][^]*\)\(4[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([6-9][0-9][^]*\)\(5[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([7-9][0-9][^]*\)\(6[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([8-9][0-9][^]*\)\(7[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\([9-9][0-9][^]*\)\(8[0-9][^]*\)/\1\3\2/
t ks
s/\([]\)\(\([0-9]\)[1-9][^]*\)\(\30[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[2-9][^]*\)\(\31[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[3-9][^]*\)\(\32[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[4-9][^]*\)\(\33[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[5-9][^]*\)\(\34[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[6-9][^]*\)\(\35[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[7-9][^]*\)\(\36[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[8-9][^]*\)\(\37[^]*\)/\1\4\2/
t ks
s/\([]\)\(\([0-9]\)[9-9][^]*\)\(\38[^]*\)/\1\4\2/
t ks
s/\([]\)10/\1"all":/g
s/\([]\)11/\1"app":/g
s/\([]\)12/\1"arg":/g
s/\([]\)13/\1"axiom":/g
s/\([]\)14/\1"binderInfo":/g
s/\([]\)15/\1"body":/g
s/\([]\)16/\1"bvar":/g
s/\([]\)17/\1"cidx":/g
s/\([]\)18/\1"const":/g
s/\([]\)19/\1"ctor":/g
s/\([]\)20/\1"ctors":/g
s/\([]\)21/\1"def":/g
s/\([]\)22/\1"exporter":/g
s/\([]\)23/\1"fn":/g
s/\([]\)24/\1"forallE":/g
s/\([]\)25/\1"format":/g
s/\([]\)26/\1"githash":/g
s/\([]\)27/\1"hasEta":/g
s/\([]\)28/\1"hasLargeElim":/g
s/\([]\)29/\1"hasProjections":/g
s/\([]\)30/\1"hints":/g
s/\([]\)31/\1"i":/g
s/\([]\)32/\1"idx":/g
s/\([]\)33/\1"ie":/g
s/\([]\)34/\1"il":/g
s/\([]\)35/\1"imax":/g
s/\([]\)36/\1"in":/g
s/\([]\)37/\1"induct":/g
s/\([]\)38/\1"inductive":/g
s/\([]\)39/\1"isImpredicative":/g
s/\([]\)40/\1"isK":/g
s/\([]\)41/\1"isRec":/g
s/\([]\)42/\1"isReflexive":/g
s/\([]\)43/\1"isUnsafe":/g
s/\([]\)44/\1"k":/g
s/\([]\)45/\1"kind":/g
s/\([]\)46/\1"lam":/g
s/\([]\)47/\1"lean":/g
s/\([]\)48/\1"letE":/g
s/\([]\)49/\1"levelParams":/g
s/\([]\)50/\1"max":/g
s/\([]\)51/\1"meta":/g
s/\([]\)52/\1"name":/g
s/\([]\)53/\1"natVal":/g
s/\([]\)54/\1"nfields":/g
s/\([]\)55/\1"nondep":/g
s/\([]\)56/\1"num":/g
s/\([]\)57/\1"numFields":/g
s/\([]\)58/\1"numIndices":/g
s/\([]\)59/\1"numMinors":/g
s/\([]\)60/\1"numMotives":/g
s/\([]\)61/\1"numNested":/g
s/\([]\)62/\1"numParams":/g
s/\([]\)63/\1"opaque":/g
s/\([]\)64/\1"param":/g
s/\([]\)65/\1"pre":/g
s/\([]\)66/\1"proj":/g
s/\([]\)67/\1"quot":/g
s/\([]\)68/\1"recs":/g
s/\([]\)69/\1"regular":/g
s/\([]\)70/\1"rhs":/g
s/\([]\)71/\1"rules":/g
s/\([]\)72/\1"safety":/g
s/\([]\)73/\1"sort":/g
s/\([]\)74/\1"str":/g
s/\([]\)75/\1"strVal":/g
s/\([]\)76/\1"struct":/g
s/\([]\)77/\1"succ":/g
s/\([]\)78/\1"thm":/g
s/\([]\)79/\1"type":/g
s/\([]\)80/\1"typeName":/g
s/\([]\)81/\1"types":/g
s/\([]\)82/\1"us":/g
s/\([]\)83/\1"value":/g
s/\([]\)84/\1"version":/g
y//{{{{{{{,,,,,,,}}}}}}}/
#@keys
G
/^\(.*\)\n\1$/!{
s/\n.*//
b rd
}
s/\n.*//
}
s/^{"\([A-Za-z]*\)".*/-- a record that is not read: \1/
/^-- /!s/.*/-- a record that is not read/
p
d

:look
s/{E\([0-9]*\)}/$:\1/g
s/^E\([0-9]*\) /axiom E\1 : /
y//\n/
p
d
