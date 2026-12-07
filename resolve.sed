# Sedno 2 converter, step 2: fills in names and levels.  The tables are
# rules (put in at the two marks by sedno-export, made by gentab.sed and
# trie.sed from the N and L lines of raw.sed): a placeholder {N5} is moved
# to the front as  N5;  , replaced by its rule, and put back; again until
# none is left.  (^A marks where it stood.)
:r
/{[NL][0-9]*}/!b
s/^\(.*\){\([NL][0-9]*\)}/\2;\1/
t l
:l
#@N@
#@L@
s/^[NL][0-9]*;.*/-- missing name or level/
:rd
s/^\([^;]*\);\(.*\)/\2\1/
b r
