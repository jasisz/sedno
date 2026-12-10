# Sedno 2 converter: tries written in shares, glued into one (sedno-export,
# the pages of nodes and the environment).  Run with -n.  The input is files
# one behind the other, each after a line that says what it is (G and a
# letter):
#   A  a file copied as it stands
#   F  the first trie of a block: its lines but the last two
#   N  a trie after it: its lines but the first two and the last two
#   E  no file: the block ends with the two lines that close it, } and }
# (so the tries are put together as trie.sed writes them for all their
# lines at once: the first two lines open the block, the last two close it)
# Hold: the kind of the file and how many of its first lines are still to be
# printed (F) or dropped (N), or D and the last two lines read (they are
# printed when a third comes, and dropped at the next mark).
/^G[AFNE]$/{
/E$/{
s/.*/}\
}/
p
s/.*/A/
h
d
}
s/^G\(.\)$/\12/
h
d
}
x
/^A/{
x
p
d
}
/^F[12]/{
s/^F2/F1/
t f
s/^F1/D/
:f
x
p
d
}
/^N[12]/{
s/^N2/N1/
t n
s/^N1/D/
:n
x
d
}
G
/\n.*\n.*\n/{
s/^D\n//
P
s/^.*\n\(.*\n.*\)$/\1/
s/^/D\
/
}
h
d
