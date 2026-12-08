# Sedno 2: declared before used (step 2 of 3).  Run with -n on the parsed
# nodes.  Prints "NAME nK" for every name that the kernel may ask the
# environment for because of node K:
#   a constant and the type of a projection: its name;
#   a Nat literal, Nat.zero, Nat.succ and the functions that are computed on
#   literals: Nat, Nat.zero and Nat.succ (a literal's type asks for them, and
#   a literal met with a constructor is written with them); Nat.beq and
#   Nat.ble also Bool.true and Bool.false, their answers;
#   a String literal: what it is written out with, String.ofList, List.cons,
#   List.nil, Char, Char.ofNat and the three of Nat.
# A node of any other shape than the kernel reads prints BAD.
/^decl|axiom|E[0-9]\{1,9\}||([ALP] \$:[0-9]* \$:[0-9]* |;$/d
s/^decl|axiom|E\([0-9]*\)||\(.*\) |;$/00000000\1 \2/
t a
:bad
s/.*/BAD/p
d
:a
s/^0*\([0-9]\{9\} \)/\1/
/^[0-9]\{9\} /!b bad
/^[0-9]* ([ALP] \$:[0-9]* \$:[0-9]*$/d
/^[0-9]* (Z \$:[0-9]* \$:[0-9]* \$:[0-9]*$/d
/^[0-9]* #i*$/d
/^[0-9]* ![^ ]*$/d
/^[0-9]* (J [^ ]* %i* \$:[0-9]*$/{
s/^\([0-9]*\) (J \([^ ]*\) .*/\2 n\1/p
d
}
/^[0-9]* +[0-9][0-9]*$/{
s/^\([0-9]*\) .*/+ n\1/
b nat
}
/^[0-9]* "[0-9u,.]*$/{
s/^\([0-9]*\) .*/+ n\1/
b str
}
/^[0-9]* [^ (!#@|;:$[&+"%?-][^ |;:]*\(:[^ |;]*\)*$/!b bad
s/^\([0-9]*\) \([^ :]*\).*/\2 n\1/p
/^Nat\.zero /b nat
/^Nat\.succ /b nat
/^Nat\.add /b nat
/^Nat\.sub /b nat
/^Nat\.mul /b nat
/^Nat\.div /b nat
/^Nat\.mod /b nat
/^Nat\.gcd /b nat
/^Nat\.land /b nat
/^Nat\.lor /b nat
/^Nat\.xor /b nat
/^Nat\.shiftLeft /b nat
/^Nat\.shiftRight /b nat
/^Nat\.pow /b nat
/^Nat\.beq /b bool
/^Nat\.ble /b bool
d
:str
h
s/^[^ ]* \(.*\)/String.ofList \1\
List.cons \1\
List.nil \1\
Char \1\
Char.ofNat \1/p
g
b nat
:bool
h
s/^[^ ]* \(.*\)/Bool.true \1\
Bool.false \1/p
g
:nat
s/^[^ ]* \(.*\)/Nat \1\
Nat.zero \1\
Nat.succ \1/p
d
