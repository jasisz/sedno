# Sedno 2: no name may be declared twice.  Run with -n on the sorted names
# (sort only puts equal names next to each other; sed compares them).
$!N
/^\(.*\)\n\1$/{
s/^\(.*\)\n.*/REJECT: \1 is declared twice/
p
q
}
D
