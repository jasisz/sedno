# dev tool (not on the path from export to verdict): an independent
# recomputation of the delta rules that gendelta.sed and genenv.sed write
# for an export.  dev/checkdelta.py DIR compares every  s/^en|N;[dw]...  rule of
# DIR/env0 with the rule computed here from DIR/nodes.parsed and DIR/entries0,
# and the loose ranges of DIR/nodes.lbr with those computed here.
import re,sys
d=sys.argv[1]
rd=lambda f:open(d+'/'+f,'rb').read().decode('latin-1').split('\n')
node={}
for l in rd('nodes.parsed'):
    m=re.match(r'^decl\|axiom\|E(\d+)\|\|(.*) \|;$',l)
    if m: node[int(m.group(1))]=m.group(2).split(' ')
lbr={}
def rng(i):
    if i in lbr: return lbr[i]
    t=node[i]
    if t[0] in('(A','(J'): r=max([rng(int(c[2:])) for c in t[1:] if c.startswith('$:')]+[0])
    elif t[0] in('(L','(P','(Z'):
        cs=[rng(int(c[2:])) for c in t[1:]]; r=max(cs[:-1]+[max(cs[-1]-1,0)])
    elif t[0].startswith('#'): r=len(t[0])
    else: r=0
    lbr[i]=r; return r
sys.setrecursionlimit(100000)
bad=0
for l in rd('nodes.lbr'):
    m=re.match(r'^decl\|axiom\|E(\d+)\|\|(.*) \|;$',l)
    if not m: continue
    for c,k in re.findall(r'\$:(\d+)\{(i*)\}',m.group(2)):
        if rng(int(c))!=len(k): bad+=1; print('range of node',c,'is',rng(int(c)),'not',len(k))
ATOM=r' \([^ ([|;#][^ |;]*\)'; ANY=r' \([^ (|;#][^ |;]*\)'
exp={}
for l in rd('entries0'):
    m=re.search(r'\{o (\d+)\}.*\{d ([^|}]*)\|([^|}]*)\|[^|}]*\|\$:(\d+) \}',l)
    if not m: continue
    o,name,ps,v=m.group(1),m.group(2),m.group(3),int(m.group(4))
    params=ps.split(':')[1:]; mm=len(params)
    if mm>8: continue
    n=0; cur=v
    while n<8-mm and node[cur][0]=='(L': cur=int(node[cur][2][2:]); n+=1
    lv={p:'\\%d'%(2+i) for i,p in enumerate(params)}
    arg=lambda k:'\\%d'%(1+mm+n-k)          # the variable of index k (0: the last argument)
    ann=('\\\\'+ps+'\\\\'+''.join(':\\%d'%(2+i) for i in range(mm))) if mm else ''
    inclo=set()
    def leaf(t): return re.sub(r"'([^']*)'",lambda q:lv.get(q.group(1),q.group(0)),t)
    def tok(i,resolve):
        t=node[i]
        if resolve and t[0].startswith('#'): return arg(len(t[0])-1)
        if resolve and not t[0].startswith('('): return leaf(t[0])
        r=rng(i)
        for k in range(r): inclo.add(k)
        return ('[:%d'%i if r else '$:%d'%i)+ann+''.join('='+arg(k) for k in range(r))
    args=[]
    while node[cur][0]=='(A':
        args.insert(0,tok(int(node[cur][2][2:]),True)); cur=int(node[cur][1][2:])
    t=node[cur]
    head=tok(cur,t[0].startswith('#') or not t[0].startswith('('))
    body='(A '*len(args)+' '.join([head]+args)+' '
    body=body.replace('/','\\/').replace('&','\\&')
    pat='s/^en|%s;[dw][uhD]|\\([(A ]*\\)%s%s%s%s /D{o %s}wh|\\1%s/'%(name.replace('.','\\.'),'(A '*n,name.replace('.','\\.'),
        ''.join(r':\([^ :|;]*\)' for _ in params),''.join(ATOM if (n-1-j) in inclo else ANY for j in range(n)),o,body)
    exp[name]=pat
got={}
for l in rd('env0'):
    m=re.match(r'^s/\^en\|(.*?);\[dw\]',l)
    if m: got[m.group(1).replace('\\.','.')]=l
for k in sorted(set(exp)|set(got)):
    if exp.get(k)!=got.get(k):
        bad+=1
        if bad<6: print('rule of',k,'\n expected',exp.get(k),'\n got     ',got.get(k))
print('%d rules, %d expected, %d differ'%(len(got),len(exp),bad))
sys.exit(1 if bad else 0)
