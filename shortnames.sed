# Sedno 2 converter: the name table (N lines of raw.sed) with names written
# short, before gentab.sed: a name is _Z and the number of its line, so that
# a name in a term is a few characters long however long it is in Lean.
# Written as before, after the short name of what they stand in: a number,
# and the parts the kernel and the converter write themselves (the names of
# Nat, Bool, Char, Eq, List, Quot and String it computes with, and rec, rec_N
# and _nN, the recursors it names after their type).
# (_Z is no part of a Lean name: an export writes _ as _x95.)
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}[0-9][0-9]*$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}_n[0-9][0-9]*$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}rec_[0-9][0-9]*$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}Nat$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}Bool$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}Char$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}Eq$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}List$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}Quot$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}String$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}rec$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}zero$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}succ$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}add$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}sub$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}mul$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}div$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}mod$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}gcd$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}beq$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}ble$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}land$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}lor$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}xor$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}shiftLeft$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}shiftRight$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}pow$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}true$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}false$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}ofNat$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}refl$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}cons$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}nil$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}ind$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}lift$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}mk$/b
/^N[0-9]* \({N[0-9]*}\.\)\{0,1\}ofList$/b
s/^N\([0-9]*\) .*$/N\1 _Z\1/
