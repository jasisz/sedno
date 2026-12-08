# Sedno 2, check, GNU sed only: the flag M on every address that is plain
# text and lists of characters (no ^, $, ., no list that begins with ^, no
# backslash but before . * / \, none in a list).  Such an address matches the same texts
# with the flag and without it, whatever the pattern space holds; with it
# GNU sed takes the word of its fast matcher and does not match the address
# a second time with the slow one.  (\| is GNU's too: no other sed reads
# this file.)
s,^\(/\([^]/^$.\\[]\|\\[.*/\\]\|\[[^]^\\][^]\\]*\]\)\{1\,\}/\)\(!\{0\,1\}\({\|b \|s/\)\),\1M\3,
