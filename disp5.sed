# Sedno 2 dispatcher, step 5 (-n, on the sorted lines of step 4): the lists
# of rules, each under its label and closed by 'b end'; after an item that
# was followed by 't top', the jump to the list of the frame it leaves.
s/^[^]*//
G
/^\([^]*\).*\n\1$/!{
h
/\n$/!{
s/.*/b end/p
g
}
s/^\([^]*\).*/:\1/p
g
s/^\([^]*\).*/\1/
x
}
s/\n.*//
s/^[^]*//
s/^I.[^]*[^]*[^]*//
s/^I.[^]*[^]*[^]*\([^]*\)\(.*\)$/\2t \1/
y//\n/
p
${
s/.*/b end/p
}
