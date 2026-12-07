# Sedno 2: the entries of a definition, theorem, opaque or axiom, straight
# from its task line (the kernel makes the same entry when it accepts it;
# here the whole export is the environment from the start, and {o N}, the
# place of the declaration in the export, keeps uses after declarations).
/^decl|inductive|/d
/^decl|same|/d
/^decl|quot|/d
s/^decl|axiom|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|;.*{O \([0-9]*\)}.*/{o \4}{a \1|\2|\3|}/
s/^decl|def|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);.*{O \([0-9]*\)}.*/{o \5}{d \1|\2|\3|\4}/
s/^decl|[to][a-z]*|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);.*{O \([0-9]*\)}.*/{o \5}{t \1|\2|\3|\4}/
