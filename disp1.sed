# Sedno 2 dispatcher, step 1 (run with -n on kernel.sed): the rules after
# :top as items, one line each.  Out:
#   H line        before :top
#   P line        between :top and the counter block;  C line  the counter block
#   Mi, Md        where the inductives and the declarations begin
#   It^Htext      an item followed by 't top';  I-^Htext  another item
# (a block's lines are joined by ^L).  The old skip guards are dropped.
/^#@G /,/^#@g /d
/^:g[0-9][0-9]*$/d
1,/^:top$/{
/^:top$/d
s/^/H/p
d
}
x
/^$/s/^/P/
x
G
/\nP$/{
s/\nP$//
/^\/i~\/{$/{
s/^/C/p
s/.*/C/
h
d
}
s/^/P/p
d
}
/\nC$/{
s/\nC$//
s/^/C/p
/^C}$/{
s/.*/I/
h
}
d
}
/\nI$/{
s/\nI$//
/^# -.*inductives/{
s/.*/Mi/p
d
}
/^# -.*declarations/{
s/.*/Md/p
d
}
/^#/d
/^$/d
/^\/[^/\\]*\(\\.[^/\\]*\)*\/!\{0,1\}{$/{
s/^/B{/
h
d
}
/^s\//b one
/^\/[^/\\]*\(\\.[^/\\]*\)*\//b one
s/^/E unexpected top-level line: /p
d
:one
$!N
/\nt top$/{
s/\nt top$//
s/^/It/p
d
}
/\n/!{
s/^/I-/p
d
}
s/^/I-/
P
s/^I-//
D
}
# inside a block: B, a { for each open block, ^K, the lines so far
s/^\(.*\)\n\(B{*.*\)$/\2\1/
/[^]*{$/{
/s\/[^]*$/!s/^B/B{/
}
/}$/s/^B{/B/
/^B/{
s/^B/I-/p
s/.*/I/
h
d
}
h
d
