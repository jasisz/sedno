# Sedno 2 converter: a table line  N17 TEXT  (or L17 TEXT) as a rule for
# resolve.sed:  17 s/^N17;/TEXT;/ ^A t rd   (input of trie.sed)
s/[\\&/]/\\&/g
s/^\([NL]\)\([0-9]*\) \(.*\)$/\2 s\/^\1\2;\/\3;\/t rd/
