# One-off development helper: turns Sedno 1's kernel.sed into Sedno 2's.
# (Not part of the checker; kept for the record of what changed.)
import re,sys
src=open('kernel.sed','rb').read().decode('latin-1').split('\n')
NC=r'[^ (!#@|;:$[&+"%?-][^ |;:]*'   # a constant's name (no levels)
def find(prefix,start=0):
    hits=[i for i in range(start,len(src)) if src[i].startswith(prefix)]
    assert len(hits)==1, (prefix,len(hits))
    return hits[0]
def rep(prefix,new):          # replace the rule line + its 't top'
    i=find(prefix); assert src[i+1]=='t top',(prefix,src[i+1])
    src[i:i+2]=new.strip('\n').split('\n')
def before(prefix,new):
    i=find(prefix); src[i:i]=new.strip('\n').split('\n')
def after(prefix,new):        # after the rule and its 't top'
    i=find(prefix); assert src[i+1] in('t top','t scan'),(prefix,src[i+1]); src[i+2:i+2]=new.strip('\n').split('\n')
def R(*rules):                # rules -> text with 't top' after each
    return '\n'.join(r+'\nt top' for r in rules)

# ---- header: no environment line; one task per input line
i=find('1{'); assert src[i:i+4]==['1{','h','d','}'] and src[i+4]==':top'
src[i:i+5]=['x','s/.*//','x',':top',
 '# every declaration notes its universe parameters as {U :u:v}',
 '/^decl|/{','/{U /!s/^\\(decl|[a-z]*|[^|;]*|\\([^|;]*\\)|.*\\)$/\\1{U \\2}/','}',
 '# a term that is not one token is named before it is put in for a variable:',
 '# -iii stands for it, {v -iii|TERM} keeps it (so closures hold only atoms)',
 r's/^sc|in|n||\(([^|;]*\)||\([^;]*\);\([^~]*\)~@\(i*\)~\(.*\)$/sc|in|n||-\4 ||\2;\3~@\4i~\5{v -\4|\1}/','t top',
 '# ex|TOKEN ;  one level of a node: returns =TERM; whose children are tokens',
 r's/^ex|\(-i*\) ;\(.*{v \1|\([^}]*\)}.*\)$/=\3;\2/','t top',
 '/^ex|/{','s/^/\x04/','H','s/^\x04//','s/;.*/;/',':xs','#@NODES@',':xd',
 '# a body under a new binder: the bound variables among its values move up',
 ':x1',r's/\('+'\x06'+r'[^ ]*=\)#/\1%i/','t x1',
 ':x2',r's/\('+'\x06'+r'[^ ]*=\)%/\1#/','t x2','s/\x06//g',
 '# a child keeps as many values as it has loose variables: {iii}',
 ':x3',r's/\(\[[^ {]*\){i\(i*\)}\(=[^= ]*\)/\1\3{\2}/','t x3',r's/{}[^ ]* / /g',
 '/^ex|/s/^ex|\\([^;]*\\);/REJECT: unknown node \\1/',
 'G','/^REJECT/s/\\n.*//','s/^\\([^;]*;\\)\\n[^\x04]*\x04[^;]*;/\\1/','x','s/\\n\x04.*//','x','b top','}',
 '# en|NAME;  the environment entries declared with NAME: returns F{..}{..};',
 '/^en|/{','s/^/\x04/','H','s/^\x04//','s/;.*/;/','#@ENV@',':nd',
 's/^en|[^;]*;/F;/',
 'G','s/^\\([^;]*;\\)\\n[^\x04]*\x04[^;]*;/\\1/','x','s/\\n\x04.*//','x','b top','}',
 '# fx|OUT|IN;  IN with every token spelled out as a tree: returns =TREE;',
 r's/^fx|\([^|;]*\)|\([^$[|;-][^$[|;-]*\)/fx|\1\2|/','t top',
 r's/^fx|\([^|;]*\)|\(\$[A-Za-z_][^ ]* \)/fx|\1\2|/','t top',
 r's/^fx|\([^|;]*\)|\([$[-][^ ]*\) \([^;]*\);/ex|\2 ;fy|\1|\3;/','t top',
 r's/^=\([^;]*\);fy|\([^|;]*\)|\([^;]*\);/fx|\2|\1\3;/','t top',
 r's/^fx|\([^|;]*\)|;/=\1;/','t top',
 r's/^=\([^|;]*\);fx;/fx||\1;/','t top',
 '# pu|LEAF;  a leaf of the declaration itself: its universe parameters must',
 '# be declared ({U}); returns =LEAF;',
 r"s/^\(pu|[^;']*\)'\([^']*\)'\(.*{U [^}]*:\2[:}]\)/\1^\2^\3/",'t top',
 r"s/^pu|[^;']*'\([^']*\)'.*/REJECT: undeclared universe parameter \1/",'t top',
 '/^pu|/{',r's/^pu|\([^;]*\);/=\1;/',"y/^/'/",'b top','}',
]
# ---- scanner: closures and references
after('s/^sc|ck|n\\([nbu]*\\)|\\([^|]*\\)|\\([^|]*\\)|\\([^|;]*\\)|\\("[0-9u,.]* \\)', '\n'.join([
 r's/^sc|ck|n\([nbu]*\)|\([^|]*\)|\([^|]*\)|\([^|;]*\)|\(\$:\{0,1\}[0-9][0-9]* \)/sc|ck|\1|\2|\3|\4\5|/','t scan']))
before('s/^sc|\\([^c][a-z]\\)|n\\([nbu]*\\)|\\([^|]*\\)|\\([^|]*\\)|\\([^|;]*\\)|\\([^ (|;][^ |;]* \\)', '\n'.join([
 '# a closure [N=v=v: its values are atoms; instantiate and abstract work on them',
 r's/^\(sc|in|n[nbu]*|\(i*\)|\([^ |]*\) |[^|;]*|\[[^ ]*=\)#\2\([= ]\)/\1\3\4/','t scan',
 r's/^\(sc|in|n[nbu]*|\(i*\)|[^|]*|[^|;]*|\[[^ ]*=\)#\2i\(i*\)\([= ]\)/\1%\2\3\4/','t scan',
 r's/^\(sc|[a-z]*|[^|]*|[^|]*|[^|]*|[^|;]*|\[[^ ]*=\)%/\1#/','t scan',
 r's/^\(sc|ab|n[nbu]*|\(i*\)|\(@i*\) |[^|;]*|\[[^ ]*=\)\3\([= ]\)/\1#\2\4/','t scan']))
# ---- universe instantiation reaches into references lazily
after("s/^\\(ui|[^|]*|[^|']*\\)'/\\1^/", R(
 r's/^\(ui|\([^|]*[^|]\)|\([^|]*\)|[^;]*[$[]:[0-9]*\)\([= ]\)/\1\\\2\\\3\4/'))
# ---- whnf: expose the head; environment through F frames
before('s/^wh|(A Nat.succ \\(', R(
 r's/^\(w[hD]\)|\(\((A \)*\)\([$[-][^ ]*\) \([^;]*\);/ex|\4 ;wx|\1|\2|\5;/',
 r's/^=\([^;]*\);wx|\(w[hD]\)|\([^|;]*\)|\([^;]*\);/\2|\3\1\4;/'))
rep('s/^wh|\\(\\((A \\)*\\)\\([^ (!#@|;:][^ |;:]*\\)\\(:[^ |;]*\\)* \\([^;]*\\);\\(.*{R \\3|', 
 '# a constant at the head: its entries F..; then iota (R), delta (d), or stuck\n'+R(
 r's/^\(w[hD]|\((A \)*\)\('+NC+r'\)\([: ]\)/en|\3;\1\3\4/',
 r's/^F[^;]*{R \([^|}]*\)|\([^|}]*\)|[^;]*;wh|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ia|\3|\2|\1\5||\6|\3\1\5 \6;/',
 r's/^F[^;]*{d \([^|}]*\)|\([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*;w[hD]|\(\((A \)*\)\1\(:[^ |;]*\)* \([^;]*\);/ui|\2|\6|\3;dw|\4|\7;/',
 r's/^F[^;]*;w[hD]|\([^;]*\);/=\1;/'))
rep('s/^=\\(\\((A \\)*\\)\\([^ (!#@|;:][^ |;:]*\\)\\(:[^ |;]*\\)* \\([^|;]*\\);id|\\([^:|;]*\\)\\(:[^|;]*\\)*|\\(.*{r ', '# (the constructor rule is below, after the literals)')
rep('s/^ie|\\([^;]*\\);id|\\([^:|;]*\\)\\([:|][^;]*\\);\\(.*{R ', R(
 r's/^ie|[^;]*;id|\([^:|;]*\)/en|\1;&/',
 r's/^F[^;]*{R \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;ie|\([^;]*\);id|\1\([:|][^;]*\);/ip|\3|\4;ix|\2;id|\1\5;/'))
rep('s/^ip||\\([^|;]*\\)|\\([^|;]*\\)|\\([^|;]*\\)|\\([^|;]*\\);ix|', R(
 r's/^ip||[^;]*;ix|[^;]*;id|\([^:|;]*\)/en|\1;&/',
 r's/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|[^;]*;ip||\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);ix|\([^|;]*\);id|\1\([:|][^;]*\);/ui|\2|\6|\5;if|\3|\4|\7;id|\1\8;/'))
rep('s/^=\\([^;]*\\);id|\\([^:|;]*\\)\\([^;]*\\);\\(.*{K ', 
 '# the major premise is in whnf: the recursor\'s entries, then the rule of\n# its constructor (r), K-like reduction (K), or stuck\n'+R(
 r's/^=\([^;]*\);id|\([^:|;]*\)/en|\2;&/',
 r's/^F[^;]*{r \([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;=\(\((A \)*\)\2\(:[^ |;]*\)* \([^|;]*\);id|\1\(:[^|;]*\)*|/ie|\4|\7|\3|\8;id|\1\8|/',
 r's/^F[^;]*{R \([^|}]*\)|[^|}]*|\([^}]*\)}[^;]*{K \1|\([^|}]*\)|\([^}]*\)}[^;]*;=\([^;]*\);id|\1\([^;]*\);/ti|\5;k1|\3|\4|\2;!K|kn;id|\1\6;/',
 r's/^F[^;]*;=[^;]*;id|[^;]*|\([^|;]*\);/=\1;/'))
rep('s/^=\\([^|;]*\\);k2|\\([^|;]*\\)|\\([^|;]*\\);/k7|', R(
 r's/^=\([^|;]*\);k2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/k7|\1|\2|\3|\4|\1;/'))
rep('s/^k7|\\(\\((A \\)*\\)\\([^ (!#@|;:][^ |;:]*\\)\\(:[^ |;]*\\)* \\([^|;]*\\)|\\3|', R(
 r's/^k7|\(\((A \)*\)\('+NC+r'\)\(:[^ |;]*\)* \([^|;]*\)|\3|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/k3|\7|\5||\6\4 |\7|\8;/'))
rep('s/^=[^;]*;id|[^;]*|\\([^|;]*\\);/=\\1;/', '# (stuck: above, with the F frame)')
# projections
rep('s/^=\\((A \\)*\\([^ (!#@|;:][^ |;:]*\\)[^ |;]* \\([^|;]*\\);w2|', R(
 r's/^=[^;]*;w2|[^|;]*|\([^|;]*\)|/en|\1;&/',
 r's/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\((A \)*\2\(:[^ |;]*\)* \([^|;]*\);w2|\([^|;]*\)|\1|\([^|;]*\)|\([^|;]*\);/w3|\3\8|\6|\7|\9;/',
 r's/^F[^;]*;=\([^|;]*\);w2|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/=\2(J \3 \4 \1\5;/'))
rep('s/^=\\([^|;]*\\);w2|\\([^|;]*\\)|\\([^|;]*\\)|\\([^|;]*\\)|\\([^|;]*\\);/=\\2(J', '# (stuck projection: above)')
rep('s/^w[hD]|\\(\\((A \\)*\\)\\([^ (!#@|;:][^ |;:]*\\)\\(:[^ |;]*\\)* \\([^;]*\\);\\(.*{d ', '# (delta: above, with iota)')
# defeq: structure eta and unit-like
rep('s/^xp|\\(\\((A \\)*\\)\\([^ (!#@|;:][^ |;:]*\\)\\([^|;]*\\)|\\([^|;]*\\);\\(.*{S ', R(
 r's/^xp|\(\((A \)*\)\('+NC+r'\)\([^|;]*\)|/en|\3;&/',
 r's/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xp|\(\((A \)*\)\2\([: ][^|;]*\)|\([^|;]*\);/xt|\3\4|\5\2\7|\8|\1|\3;/',
 r's/^F[^;]*;xp|/xq|/',
 r's/^xp|/xq|/'))
rep('s/^xp|\\([^|;]*\\)|\\(\\((A \\)*\\)\\([^ (!#@|;:][^ |;:]*\\)\\([^|;]*\\);\\(.*{S ', R(
 r's/^xq|\([^|;]*\)|\(\((A \)*\)\('+NC+r'\)\([^|;]*\);/en|\4;&/',
 r's/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|\([^}]*\)}[^;]*;xq|\([^|;]*\)|\(\((A \)*\)\2\([: ][^|;]*\);/xt|\3\4|\6\2\8|\5|\1|\3;/',
 r's/^F[^;]*;xq|/xa|/',
 r's/^xq|/xa|/'))
rep('s/^xp|\\([^|;]*\\)|\\([^|;]*\\);/xa|\\1|\\2;/', '# (no structure: xq goes on to xa)')
rep('s/^=\\(\\((A \\)*\\)\\([^ (!#@|;:][^ |;:]*\\)\\([^|;]*\\);xc|\\([^|;]*\\)|\\([^|;]*\\);\\(.*{S ', R(
 r's/^=\(\((A \)*\)\('+NC+r'\)[^|;]*;xc|/en|\3;&/',
 r's/^F[^;]*{S \([^|}]*\)|[^|}]*|[^|}]*|}[^;]*;=\(\((A \)*\1[: ][^|;]*\);xc|\([^|;]*\)|\([^|;]*\);/ti|\5;xw|\2;/',
 r's/^F[^;]*;=[^;]*;xc|\([^|;]*\)|\([^|;]*\);/X|`\1` and `\2` are not definitionally equal;/'))
# type inference
before('s/^ty|!\\([^ |;]*\\) ;/=!s<\\1> ;/', R(
 r's/^t\([iy]\)|\([$[-][^ ]*\) ;/ex|\2 ;tx|\1;/',
 r's/^=\([^;]*\);tx|\([iy]\);/t\2|\1;/'))
i=find('s/^ty|\\([^ (!#@|;:][^ |;:]*\\)\\(:[^ |;]*\\)* ;\\(.*{[adt] ')
src[i]='/{a /'+src[i]      # only types being declared live in the line
after('/{a /s/^ty|', R(
 r's/^ty|\('+NC+r'\)\(:[^ |;]*\)* ;/en|\1;&/',
 r's/^F[^;]*{[adt] \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;ty|\1\(:[^ |;]*\)* ;/ui|\2|\4|\3;/',
 r's/^F[^;]*;ty|\([^ |;]*\) ;.*/REJECT: unknown constant \1/'))
rep('s/^=\\(\\((A \\)*\\)\\([^ (!#@|;:][^ |;:]*\\)\\(:[^ |;]*\\)* \\([^|;]*\\);y2|\\3|', R(
 r's/^=[^;]*;y2|\([^|;]*\)|/en|\1;&/',
 r's/^F[^;]*{S \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;=\(\((A \)*\)\1\(:[^ |;]*\)* \([^|;]*\);y2|\1|\([^;]*\);/y3|\2|\6|\3|\7|\1|\8;/',
 r's/^F[^;]*;=[^;]*;y2|.*/REJECT: projection out of a term whose type is not a structure/'))
rep('s/^=[^;]*;y2|.*/REJECT', '# (not a structure: above)')
rep('s/^y3|\\([^|;]*\\)|\\([^|;]*\\)|\\([^;]*\\);\\(.*{a ', R(
 r's/^y3|\([^|;]*\)|/en|\1;&/',
 r's/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;y3|\1|\([^|;]*\)|\([^;]*\);/ui|\2|\4|\3;y4|\5;/',
 r's/^F[^;]*;y3|.*/REJECT: a structure without its constructor/'))
# declarations
rep('s/^decl|same|\\([^|;]*\\)|\\([^|;]*\\)|\\([^|;]*\\)|;\\(.*{a ', R(
 r's/^decl|same|\([^|;]*\)|/en|\1;&/',
 r's/^F[^;]*{a \([^|}]*\)|\([^|}]*\)|\([^|}]*\)|[^;]*;decl|same|\1|\([^|;]*\)|\([^|;]*\)|;/sv|\4|;sm|\2|\3|\5;/',
 r's/^F[^;]*;decl|same|\([^|;]*\)|.*/REJECT: \1 is not declared/'))
rep('s/^decl|same|\\([^|;]*\\)|.*/REJECT', '# (not declared: above)')
rep('s/^decl|[a-z]*|\\([^|;]*\\)|.*{[adtR] \\1|.*/REJECT', 
 '# the name must be new ({Q}: the environment is the whole export, and the\n# order of its declarations is checked apart)\n'+
 '/{Q}/s/^decl|\\([a-z]\\)/dcl|\\1/\nt top\n'+R(
 r's/^decl|\([a-z]*\)|\([^|;]*\)|/en|\2;&/',
 r's/^F[^;]*{[adtR] \([^|}]*\)|[^;]*;decl|[a-z]*|\1|.*/REJECT: \1 is already declared/',
 r's/^F[^;]*;decl|/dcl|/'))
# ---- part 2: declarations, quotients, inductives
i=find('s/^decl|[a-z]*|[^|;]*|[^|;]*:\\([^:|;]*\\)\\(:[^:|;]*\\)*:\\1[:|].*/REJECT')
src[i]=src[i].replace('s/^decl|','s/^dcl|',1)
i=find('s/^decl|quot|[^;]*;\\(.*{a Eq|')
parts=src[i].split('/'); assert len(parts)==4 and parts[2].endswith(';\\1'),len(parts)
repl=parts[2][:-2]
assert src[i+1]=='t top'
src[i:i+2]=R(r's/^dcl|quot|/en|Eq;&/',
 r"s/^F[^;]*{a Eq|:\([^:|]*\)|(P !'\1' (P # (P #i !0 |}[^;]*{a Eq.refl|:\([^:|]*\)|(P !'\2' (P # (A (A (A Eq:'\2' #i # # |}[^;]*;dcl|quot|[^;]*;/"+repl+'/').split('\n')
i=find('s/^decl|quot|.*/REJECT'); src[i]=src[i].replace('s/^decl|quot|','s/^F[^;]*;dcl|quot|',1)
rep('s/^decl|inductive|/dN|/', R(
 r's/^dcl|inductive|\([^|;]*\)|\([^|;]*\)|\([^|;]*\)|/fx||\3;dM|\1|\2|/',
 r's/^=\([^|;]*\);dM|\([^|;]*\)|\([^|;]*\)|/dN|\2|\3|\1|/'))
for k in ('axiom','def','theorem','opaque'):
    i=find('s/^decl|'+k+'|'); src[i]=src[i].replace('s/^decl|','s/^dcl|',1)
rep('s/^nm|[&$]\\([^ ]*\\) [^;]*;.*{[adtR] \\1|.*/REJECT',
 '/{Q}/s/^nm|\\([&$]\\)/nN|\\1/\nt top\n'+R(
 r's/^nm|\([&$]\)\([^ ]*\) /en|\2;nM|\1\2 /',
 r's/^F[^;]*{[adtR] \([^|}]*\)|[^;]*;nM|[&$]\1 .*/REJECT: \1 is already declared/',
 r's/^F[^;]*;nM|&\([^ ]*\) /en|\1.rec;nR|\&\1 /',
 r's/^F[^;]*;nM|\$/nN|$/'))
rep('s/^nm|&\\([^ ]*\\) [^;]*;.*{[adtR] \\1\\.rec|.*/REJECT', R(
 r's/^F[^;]*{[adtR] \([^|}]*\)\.rec|[^;]*;nR|&\1 .*/REJECT: \1.rec is already declared/',
 r's/^F[^;]*;nR|/nN|/'))
for p in ('s/^nm|[&$]\\([^ ]*\\) [^|;]*|[^|;]* \\1 .*/REJECT','s/^nm|&\\([^ ]*\\) [^&$|;]*\\([^|;]*\\)|','s/^nm|\\$\\([^ ]*\\) [^&$|;]*\\([^|;]*\\)|'):
    i=find(p); src[i]=src[i].replace('s/^nm|','s/^nN|',1)
rep('s/^po|\\([^|;]*\\)|\\([^|;]*\\)|\\([^|;]*\\);/wh|', R(r's/^po|\([^|;]*\)|\([^|;]*\)|\([^|;]*\);/wh|\3;fx;pw|\1|\2;/'))
# anything left that still asks the hold-space environment?
left=[l for l in src if re.match(r'^s/[^/]*\.\*\{\[?[adtRrICSK]',l) or (l.startswith('s/') and re.search(r'\(\.\*\{\[?[adtRrSK]\]? ',l.split('/')[1]))]
for l in left: print('LEFT:',l[:150])
open('kernel.sed','wb').write('\n'.join(src).encode('latin-1'))
print('ok',len(src))
