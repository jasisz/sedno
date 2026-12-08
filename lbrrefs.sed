# Sedno 2 converter, for step 3 (lbr.sed): the numbers of the nodes that a
# run's nodes refer to, one a line, as eight digits (longer ones as they
# are).  Run with -n.  sedno-export sorts them and joins them with the
# records of earlier runs: a run is given the pages of the nodes it refers
# to, not of all the nodes before it.
/[$]:/!d
s/[^$]*[$]:\([0-9]*\)/\1\
/g
s/\(.*\)\n.*/\1/
s/^/0000000/
s/\n/&0000000/g
s/0*\([0-9]\{8\}\)\n/\1\
/g
s/0*\([0-9]\{8\}\)$/\1/
p
