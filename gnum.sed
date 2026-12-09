# Sedno 2, check, GNU sed only: the flag M on every address that is plain
# text and lists of characters (no ^, $, ., no list that begins with ^, no
# backslash but before . * / \, none in a list).  Such an address matches the same texts
# with the flag and without it, whatever the pattern space holds; with it
# GNU sed takes the word of its fast matcher and does not match the address
# a second time with the slow one.  (\| is GNU's too: no other sed reads
# this file.)
s,^\(/\([^]/^$.\\[]\|\\[.*/\\]\|\[[^]^\\][^]\\]*\]\)\{1\,\}/\)\(!\{0\,1\}\({\|b \|s/\)\),\1M\3,
# The tests of the window (frames enough, frames too many: lists that begin
# with ^) get the flag too.  With it such a list does not match a newline;
# at these tests the pattern space holds none: the stack and the names,
# which a newline keeps apart, are in the hold space there, and every
# routine that fetches them cuts them off again before it goes to a list
# (docs/notes.md).
s,^\(/~\(\[^;\]\*;\)\{4\}/\)\(!b split\)$,\1M\3,
s,^\(/~\(\[^;\]\*;\)\{16\}/\)\(b split\)$,\1M\3,
