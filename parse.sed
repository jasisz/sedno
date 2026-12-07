# Sedno reader: one declaration in S-expression syntax -> a kernel task line.
#   axiom NAME.{u v} : TYPE              (.{...} universe parameters, optional)
#   def NAME.{u} : TYPE := VALUE
#   theorem NAME.{u} : TYPE := VALUE
#   recursor NAME.{u} K P : TYPE         (K arguments before the major premise,
#                                         P parameters of the constructors)
#   iota RECURSOR CTOR := RHS
# Terms: (sort L) (const N L..) (app F A) (lam T B) (pi T B) (let T V B) #N Name
# Levels: N (a digit), u, (succ L), (max L L), (imax L L).
# Output: decl|KIND|NAME|:u:v|TYPE|VALUE;  in the kernel's Polish notation.

# one space between tokens, '(' glued to its keyword, ')' a token of its own
s/(/ (/g
s/)/ ) /g
s/[ 	][ 	]*/ /g
s/^ //
s/ $//
s/( */(/g

# universe parameters NAME.{u v} -> NAME {:u:v}; none -> {}
/^iota /!{
s/^\([a-z]*\) \([A-Za-z_][A-Za-z0-9_.]*\)\.{\([^}]*\)}/\1 \2 {\3}/
/^[a-z]* [^ ]* {/!s/^\([a-z]*\) \([^ ]*\)/\1 \2 {}/
s/{ *\([^ }]\)/{ \1/
s/ *}/}/
:params
s/{\([^ }]*\) /{\1:/
t params
}
# recursor counts K P -> #K #P (numbers are made unary further down)
s/^\(recursor [^ ]* {[^}]*}\) \([0-9]\) \([0-9]\) :/\1 #\2 #\3 :/

# levels: numerals 1..9 -> s<..s<0>..>
:num
s/\([ <]\)9\([ >]\)/\1s<8>\2/g
s/\([ <]\)8\([ >]\)/\1s<7>\2/g
s/\([ <]\)7\([ >]\)/\1s<6>\2/g
s/\([ <]\)6\([ >]\)/\1s<5>\2/g
s/\([ <]\)5\([ >]\)/\1s<4>\2/g
s/\([ <]\)4\([ >]\)/\1s<3>\2/g
s/\([ <]\)3\([ >]\)/\1s<2>\2/g
s/\([ <]\)2\([ >]\)/\1s<1>\2/g
s/\([ <]\)1\([ >]\)/\1s<0>\2/g
t num
# levels, innermost first: a parameter name becomes 'u', then each level
# group becomes one compact token: s<L> m<L,L> i<L,L>; (sort L) -> !L and
# (const N L1 L2) -> N:L1:L2
:level
s/(\(sort\) \([A-Za-z_][A-Za-z0-9_.]*\) )/(\1 '\2' )/
t level
s/(\(succ\) \([A-Za-z_][A-Za-z0-9_.]*\) )/(\1 '\2' )/
t level
s/(\(i*max\) \([A-Za-z_][A-Za-z0-9_.]*\) /(\1 '\2' /
t level
s/(\(i*max\) \([^ ()]*\) \([A-Za-z_][A-Za-z0-9_.]*\) )/(\1 \2 '\3' )/
t level
s/(succ \([^ ()]*\) )/s<\1>/
t level
s/(max \([^ ()]*\) \([^ ()]*\) )/m<\1,\2>/
t level
s/(imax \([^ ()]*\) \([^ ()]*\) )/i<\1,\2>/
t level
s/(sort \([^ ()]*\) )/!\1/
t level
s/(const \([^ ()]*\) \([A-Za-z_][A-Za-z0-9_.]*\) /(const \1:'\2' /
t level
s/(const \([^ ()]*\) \([^ ()][^ ()]*\) /(const \1:\2 /
t level
s/(const \([^ ()]*\) )/\1/
t level

# grammar check on a copy: fold innermost well-formed groups into the atom T
h
:fold
s/(app [^ ()][^ ()]* [^ ()][^ ()]* )/T/
t fold
s/(lam [^ ()][^ ()]* [^ ()][^ ()]* )/T/
t fold
s/(pi [^ ()][^ ()]* [^ ()][^ ()]* )/T/
t fold
s/(let [^ ()][^ ()]* [^ ()][^ ()]* [^ ()][^ ()]* )/T/
t fold
/#[0-9][0-9]/b bad
/^axiom [A-Za-z_][A-Za-z0-9_.]* {[^}]*} : [^ ()][^ ()]*$/b good
/^recursor [A-Za-z_][A-Za-z0-9_.]* {[^}]*} #[0-9] #[0-9] : [^ ()][^ ()]*$/b good
/^def [A-Za-z_][A-Za-z0-9_.]* {[^}]*} : [^ ()][^ ()]* := [^ ()][^ ()]*$/b good
/^theorem [A-Za-z_][A-Za-z0-9_.]* {[^}]*} : [^ ()][^ ()]* := [^ ()][^ ()]*$/b good
/^iota [A-Za-z_][A-Za-z0-9_.]* [A-Za-z_][A-Za-z0-9_.]* := [^ ()][^ ()]*$/b good
:bad
s/^[^ ]* \([^ ]*\).*/decl|bad|\1|/
b

:good
g
# keywords become node tokens; closing parentheses carry nothing in Polish form
s/(app /(A /g
s/(lam /(L /g
s/(pi /(P /g
s/(let /(Z /g
s/ )//g
# bound variables to unary: #3 -> #iii  (each step peels one off)
s/#\(i*\)9/#\1i8/g
s/#\(i*\)8/#\1i7/g
s/#\(i*\)7/#\1i6/g
s/#\(i*\)6/#\1i5/g
s/#\(i*\)5/#\1i4/g
s/#\(i*\)4/#\1i3/g
s/#\(i*\)3/#\1i2/g
s/#\(i*\)2/#\1i1/g
s/#\(i*\)1/#\1i0/g
s/#\(i*\)0/#\1/g

# fields; every token of a term ends with a space
s/^axiom \([^ ]*\) {\([^}]*\)} : \(.*\)$/decl|axiom|\1|\2|\3 |;/
s/^def \([^ ]*\) {\([^}]*\)} : \(.*\) := \(.*\)$/decl|def|\1|\2|\3 |\4 ;/
s/^theorem \([^ ]*\) {\([^}]*\)} : \(.*\) := \(.*\)$/decl|theorem|\1|\2|\3 |\4 ;/
s/^iota \([^ ]*\) \([^ ]*\) := \(.*\)$/decl|iota|\1|\2|\3 ;/
# recursor: the counts become runs of '(A ' (spines to take off)
s/^recursor \([^ ]*\) {\([^}]*\)} \(#i*\) \(#i*\) : \(.*\)$/decl|recursor|\1|\2|\5 |\3|\4;/
:spine
s/|\(\((A \)*\)#i\(i*\);$/|\1(A #\3;/
t spine
s/|\(\((A \)*\)#;$/|\1;/
s/|\(\((A \)*\)#i\(i*\)|\([^|]*\);$/|\1(A #\3|\4;/
t spine
s/|\(\((A \)*\)#|\([^|]*\);$/|\1|\3;/
