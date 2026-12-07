# Sedno reader: one declaration in S-expression syntax -> a kernel task line.
#   axiom NAME : TYPE
#   def NAME : TYPE := VALUE
#   theorem NAME : TYPE := VALUE
#   recursor NAME K : TYPE        (K = number of arguments before the major)
#   iota RECURSOR CTOR := RHS     (RHS takes those K arguments, then the fields)
# Terms: (sort N) (app F A) (lam T B) (pi T B) (let T V B) #N Name, N one digit.
# Output: decl|KIND|NAME|TYPE|VALUE;  in the kernel's Polish notation.

# one space between tokens, '(' glued to its keyword, ')' a token of its own
s/(/ (/g
s/)/ ) /g
s/[ 	][ 	]*/ /g
s/^ //
s/ $//
s/( */(/g

# grammar check on a copy: fold innermost well-formed groups into the atom T
h
:fold
s/(sort [0-9] )/T/
t fold
s/(app [^ ()][^ ()]* [^ ()][^ ()]* )/T/
t fold
s/(lam [^ ()][^ ()]* [^ ()][^ ()]* )/T/
t fold
s/(pi [^ ()][^ ()]* [^ ()][^ ()]* )/T/
t fold
s/(let [^ ()][^ ()]* [^ ()][^ ()]* [^ ()][^ ()]* )/T/
t fold
/#[0-9][0-9]/b bad
/^axiom [A-Za-z_][A-Za-z0-9_.']* : [^ ()][^ ()]*$/b good
/^recursor [A-Za-z_][A-Za-z0-9_.']* [0-9] : [^ ()][^ ()]*$/b good
/^def [A-Za-z_][A-Za-z0-9_.']* : [^ ()][^ ()]* := [^ ()][^ ()]*$/b good
/^theorem [A-Za-z_][A-Za-z0-9_.']* : [^ ()][^ ()]* := [^ ()][^ ()]*$/b good
/^iota [A-Za-z_][A-Za-z0-9_.']* [A-Za-z_][A-Za-z0-9_.']* := [^ ()][^ ()]*$/b good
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
s/(sort \([0-9]\) )/!\1/g
s/ )//g
# digits to unary: #3 -> #iii, !2 -> !++  (each step peels one off)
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
s/!\(+*\)9/!\1+8/g
s/!\(+*\)8/!\1+7/g
s/!\(+*\)7/!\1+6/g
s/!\(+*\)6/!\1+5/g
s/!\(+*\)5/!\1+4/g
s/!\(+*\)4/!\1+3/g
s/!\(+*\)3/!\1+2/g
s/!\(+*\)2/!\1+1/g
s/!\(+*\)1/!\1+0/g
s/!\(+*\)0/!\1/g

# fields; every token of a term ends with a space
s/^axiom \([^ ]*\) : \(.*\)$/decl|axiom|\1|\2 |;/
s/^def \([^ ]*\) : \(.*\) := \(.*\)$/decl|def|\1|\2 |\3 ;/
s/^theorem \([^ ]*\) : \(.*\) := \(.*\)$/decl|theorem|\1|\2 |\3 ;/
s/^iota \([^ ]*\) \([^ ]*\) := \(.*\)$/decl|iota|\1|\2|\3 ;/
# recursor: K becomes K copies of '(A ' (the spine before the major premise)
s/^recursor \([^ ]*\) \([0-9]\) : \(.*\)$/decl|recursor|\1|\3 |#\2;/
s/#\(i*\)9;$/#\1i8;/
s/#\(i*\)8;$/#\1i7;/
s/#\(i*\)7;$/#\1i6;/
s/#\(i*\)6;$/#\1i5;/
s/#\(i*\)5;$/#\1i4;/
s/#\(i*\)4;$/#\1i3;/
s/#\(i*\)3;$/#\1i2;/
s/#\(i*\)2;$/#\1i1;/
s/#\(i*\)1;$/#\1i0;/
s/#\(i*\)0;$/#\1;/
:spine
s/|\(\((A \)*\)#i\(i*\);$/|\1(A #\3;/
t spine
s/|\(\((A \)*\)#;$/|\1;/
