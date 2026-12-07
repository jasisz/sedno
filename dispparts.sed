# Sedno 2 dispatcher, fast layout (-n, on fast.parts after displook.sed):
# sed writes sed.  For each part '#@ REGEX' with its lines, a rule that gives
# the item whose first line matches REGEX these lines instead of its own
# (the item's own lines stay behind ^N until the '#@<' lines are filled in);
# for '#@- REGEX' a rule that drops the item.  Ends at the first '#@@'.
/^#@@ /b fl
/^#@- /b fl
/^#@ /b fl
s/[\\/&]/\\&/g
H
d
:fl
x
/^#@ /{
y/\n//
s/^#@ \([^]*\)\(.*\)$/\/^I.[^]*[^]*[^]*[^]*\1\/{\
s\/^I.\\([^]*[^]*[^]*\\)[^]*\\(.*\\)$\/I-\\1\2\\2\/\
b sl\
}/p
}
x
/^#@@ /q
/^#@- /{
s/^#@- \(.*\)$/\/^I.[^]*[^]*[^]*[^]*\1\/d/p
s/.*//
x
d
}
h
d
