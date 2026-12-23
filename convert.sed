# Sedno converter: lean4export ndjson (format 3.x) -> Sedno declarations.
# Run as  sed -n -f convert.sed FILE.ndjson  : one record per line, in order.
# The hold space is a table of what was read so far, one entry per line:
#   N<i> name   (Lean name, mangled to [A-Za-z0-9_] components joined by .)
#   L<i> level  (Sedno level syntax)      E<i> term  (Sedno term syntax)
# A record becomes its entry with placeholders {N5} {L2} {E17} for the parts
# it refers to; :look replaces each placeholder by its entry (the table is
# appended with G, searched, then cut off again).  Declarations are printed;
# everything else goes into the table.  Binder names are not needed.
1{
s/.*/L0 0/
h
d
}

# names.  A string component is mangled: letters, digits and _ stay;
# ' ! ? and other ASCII signs become _q _b _k / _xNN; other bytes _uNNN.
/^{"in":/{
s/^{"in":\([0-9]*\),"str":{"pre":0,"str":"\(.*\)"}}$/N\1 @M\2@/
s/^{"in":\([0-9]*\),"str":{"pre":\([0-9]*\),"str":"\(.*\)"}}$/N\1 {N\2}.@M\3@/
s/^{"in":\([0-9]*\),"num":{"i":\([0-9]*\),"pre":0}}$/N\1 _\2/
s/^{"in":\([0-9]*\),"num":{"i":\([0-9]*\),"pre":\([0-9]*\)}}$/N\1 {N\3}.\2/
:mangle
s/@M\([A-Za-z0-9_][A-Za-z0-9_]*\)/\1@M/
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
s/"hints":{[^}]*},//
s/"hints":"[a-z]*",//
s/"all":\[[0-9,]*\],//g
/"isUnsafe":true/d
/"safety":"[^s]/d
/"safety":"s[^a]/d
s/"isUnsafe":false,//g
s/"safety":"safe",//
s/^{"axiom":{"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"type":\([0-9]*\)}}$/axiom {N\2}@U\1@ : {E\3}/
s/^{"def":{"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"type":\([0-9]*\),"value":\([0-9]*\)}}$/def {N\2}@U\1@ : {E\3} := {E\4}/
s/^{"thm":{"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"type":\([0-9]*\),"value":\([0-9]*\)}}$/theorem {N\2}@U\1@ : {E\3} := {E\4}/
s/^{"opaque":{"levelParams":\[\([0-9,]*\)\],"name":\([0-9]*\),"type":\([0-9]*\),"value":\([0-9]*\)}}$/opaque {N\2}@U\1@ : {E\3} := {E\4}/
# an inductive block: the types &, each followed by its constructors $
# isReflexive is not used.
/^{"inductive":/{
s/"isReflexive":[a-z]*,//g
s/,"isReflexive":[a-z]*}/}/g
}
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
# Keep the format at the front of the table. Check within a mutual
# block and across declarations. Emit a failing .sk declaration on
# error, since the .sk reader ignores converter comments.
/?[tf]\{5\}/{
/"ctors":\[[0-9,]*\],"isRec":/b mixed
x
/^P/b mixed
/^F/!s/^/F/
x
b fmt
}
x
/^F/b mixed
/^P/!s/^/P/
x
b fmt
:mixed
s/.*/invalid mixed_inductive_formats/p
q
:fmt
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
/^-- /{
s/^-- /invalid /p
q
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
# nested types are not supported
/@T.*&[0-9]*|[0-9,]*|<[0-9]*|[1-9]/{
s/@C.*&\([0-9]*\)|.*/-- nested inductive {N\1} not supported/
b look
}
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
/<[0-9]/b ipar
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
/^-- /p
d

:look
# replace each placeholder by its table entry.  Entries are kept as
# \x01NAME TEXT\x02 (the control bytes \x01 and \x02 never occur in them)
G
:find
s/^\([^]*\){\([NLE][0-9]*\)}\(.*\)\2 \([^]*\)/\1\4\3\2 \4/
t find
s/\n.*//
/{[NLE][0-9]*}/s/^/-- missing entry: /
/^[NLE][0-9]* /!y//\n/
/^[NLE][0-9]* /{
s/^//
s/$//
H
d
}
p
d
