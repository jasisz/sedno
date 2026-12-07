# Sedno 2 dispatcher, step 4 (on the classes): sed writes sed.  The script
# written here goes over the keyed items (-n) and prints each item once for
# every class whose list it belongs to, as
#   1KXY ^O label ^O item      (2K: the list for the other tags of kind K)
# with the item's NEXT made the label to go to.  A stable sort by the first
# field then gives the lists.  (^EKXY stands for a label: step 7.)
1i\
/^I/!d
/^0/{
s/^0\(.\)\(.\)$/s\/^\\(It[^]*[^]*[^]*\\)\1\2[|;]\/\\10\1\2\/\
&/
P
s/^.*\n//
}
s/^\(.\)\(.\)\(.\)$/\/^I.[\1][^]*[\2][^]*[^]*[\3][^]*\/{\
s\/^\/1\1\2\3\1\2\3\/\
p\
s\/^[^]*[^]*\/\/\
}/
H
$!d
x
s/^\n//
i\
s/^\\(It[^]*[^]*[^]*\\)[^][^][^]/\\1top/\
s/^\\(It[^]*[^]*[^]*\\)=/\\1topr/\
s/^\\(It[^]*[^]*[^]*\\)/\\1top/
a\
/^I./b o0\
/^I.0/b o0\
/^I.0[^]*/b o0\
b n0\
:o0\
s/^/20Op/\
p\
s/^[^]*[^]*//\
:n0\
/^I./b o1\
/^I.=/b o1\
/^I.=[^]*/b o1\
b n1\
:o1\
s/^/2=Or/\
p\
s/^[^]*[^]*//\
:n1\
/^I./b o2\
/^I.F/b o2\
/^I.F[^]*/b o2\
b\
:o2\
s/^/2FOf/\
p
