# With -n, read env1 followed by an initial window of nodes.lbr. Keep
# only two-field structures with two parameters. Find the two minor
# premises of a list brecOn by following the actual application edges.
# E1 must stand for the innermost binder. A different layout is a miss.
/^s\/\^en|/{
s/^s\/\^en|\([_A-Za-z0-9][A-Za-z0-9_]*\);\/F[^;]*{S \1|\1\.mk|(A (A |(A (A }[^;]*;\/$/@\1@/
t keep
d
}
/^decl|axiom|E1||# |;$/b keep
/^decl|axiom|E[0-9]*||[_A-Za-z0-9]*\.mk:'/!d
G
/\ndecl|axiom|E1||# |;/!d
s/^decl|axiom|E\([0-9]*\)||\([_A-Za-z0-9]*\)\.mk:'\([_A-Za-z0-9]*\)':m<s<'\([_A-Za-z0-9]*\)'>,'\3'> |;\n.*@\2@.*/N \2 \3 \4 \1/
t nil
s/^decl|axiom|E\([0-9]*\)||\([_A-Za-z0-9]*\)\.mk:'\([_A-Za-z0-9]*\)':m<m<s<0>,'\3'>,m<s<'\([_A-Za-z0-9]*\)'>,'\3'>> |;\n.*@\2@.*/C \2 \3 \4 \1/
t cons
d
:keep
H
d
# nil: mk A B (f unit) unit. Keep the two field nodes.
:nil
N
N
N
N
N
N
N
N
N
s/^\(N [^ ]* [^ ]* [^ ]*\) \([0-9]*\)\n[^\n]*\n[^\n]*\ndecl|axiom|E\([0-9]*\)||(A \$:\2{} \$:[0-9]*{ii} |;\ndecl|axiom|E\([0-9]*\)||(A \$:\3{ii} \$:[0-9]*{} |;\n[^\n]*\ndecl|axiom|E\([0-9]*\)||[_A-Za-z0-9.]*:[^ |;]* |;\ndecl|axiom|E\([0-9]*\)||(A \$:[0-9]*{ii} \$:\5{} |;\ndecl|axiom|E\([0-9]*\)||(A \$:\4{oii} \$:\6{ioi} |;\ndecl|axiom|E\([0-9]*\)||(A \$:\7{iii} \$:\5{} |;$/\1 \8 \6 \5/
t emit
d
# cons: fun h t ih => mk A B (f h t ih) ih. The types may use
# different nodes but the masks and the three lambdas must agree.
:cons
N
N
N
/\n.*{} \$:[0-9]*{iiii} |;$/!{
N
N
}
s/^\(C [^ ]* [^ ]* [^ ]*\) \([0-9]*\)\n.*decl|axiom|E\([0-9]*\)||(A \$:\2{} \$:[0-9]*{iiii} |;$/\1 \3/
t types
d
:types
N
N
N
N
N
N
s/^\(C [^ ]* [^ ]* [^ ]*\) \([0-9]*\)\n.*decl|axiom|E\([0-9]*\)||(A \$:\2{iiii} \$:[0-9]*{ioii} |;$/\1 \3/
t fields
d
:fields
N
N
N
N
N
N
N
s/^\(C [^ ]* [^ ]* [^ ]*\) \([0-9]*\)\n[^\n]*\ndecl|axiom|E\([0-9]*\)||(A \$:[0-9]*{oiiii} \$:1{i} |;\ndecl|axiom|E\([0-9]*\)||(A \$:\2{oiioii} \$:\3{iiiioi} |;\ndecl|axiom|E\([0-9]*\)||(A \$:\4{iiiiii} \$:1{i} |;\ndecl|axiom|E\([0-9]*\)||(L \$:[0-9]*{iooii} \$:\5{iiiiii} |;\ndecl|axiom|E\([0-9]*\)||(L \$:[0-9]*{oooi} \$:\6{iiiii} |;\ndecl|axiom|E\([0-9]*\)||(L \$:[0-9]*{ooi} \$:\7{iiii} |;$/\1 \8 \3/
t emit
d
# N/C structure universe1 universe2 branch first [second]
# Save this record after the structure set. Reuse it for each rule.
:emit
/^N /{
x
G
x
s/^N \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\)$/s\/~wh|\\[:\4\\(\\\\:\2:\3\\\\:[^ :=|;]*:[^ :=|;]*\\)=\\([^ =|;#]*\\)=[^ =|;#]*=\\([^ =|;#]*\\) ;w2|\\([(A ]*\\)|\1|%|\\([^|;]*\\);\/~wh|\\4[:\5\\1=\\2=\\3 \\5;\/\
t DKp7768/p
g
s/^.*\n//
s/^N \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\)$/s\/~wh|\\[:\4\\(\\\\:\2:\3\\\\:[^ :=|;]*:[^ :=|;]*\\)=[^ =|;#]*=[^ =|;#]*=[^ =|;#]* ;w2|\\([(A ]*\\)|\1|%i|\\([^|;]*\\);\/~wh|\\2$:\6\\1 \\3;\/\
t DKp7768/p
d
}
# cons.1 names the recursive call with sc, cons.2 enters it directly.
x
G
x
s/^C \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\)$/s\/~wh|(A (A (A \\[:\4\\(\\\\:\2:\3\\\\:[^ :=|;]*:[^ :=|;]*\\)=\\([^ =|;#]*\\)=[^ =|;#]*=\\([^ =|;#]*\\) \\([^ ([|;#][^ |;]*\\) \\([^ ([|;#][^ |;]*\\) \\((A (A (A (A (A [^;]*\\);w2|\\([(A ]*\\)|\1|%|\\([^|;]*\\);\/~sc|in|n||\\6||[:\5\\1=#=\\5=\\4=\\2=\\3 ;bw|\\7|\\8;\/\
t DKp7363/p
g
s/^.*\n//
s/^C \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\)$/s\/~wh|(A (A (A \\[:\4\\\\:\2:\3\\\\:[^ :=|;]*:[^ :=|;]*=[^ =|;#]*=[^ =|;#]*=[^ =|;#]* [^ (|;][^ |;]* [^ (|;][^ |;]* \\((A (A (A (A (A [^;]*\\);w2|\\([(A ]*\\)|\1|%i|\\([^|;]*\\);\/~wh|\\2\\1\\3;\/\
t DKp7768/p
# Name closures in h and t before placing them inside the field closure.
g
s/^.*\n//
s/^C \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\)$/s\/\\(~wh|(A (A (A \\[:\4\\\\:\2:\3\\\\:[^ :=|;]*:[^ :=|;]*=[^ =|;#]*=[^ =|;#]*=[^ =|;#]* \\)\\(\\[[^ |;]* \\)\\([^ (|;][^ |;]* (A (A (A (A (A [^;]*;w2|[(A ]*|\1|%|\\)\/\\1\\2\\3\/\
t nl1/p
g
s/^.*\n//
s/^C \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\) \([^ ]*\)$/s\/\\(~wh|(A (A (A \\[:\4\\\\:\2:\3\\\\:[^ :=|;]*:[^ :=|;]*=[^ =|;#]*=[^ =|;#]*=[^ =|;#]* [^ ([|;#][^ |;]* \\)\\(\\[[^ |;]* \\)\\((A (A (A (A (A [^;]*;w2|[(A ]*|\1|%|\\)\/\\1\\2\\3\/\
t nl1/p
