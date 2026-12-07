# dev tool: puts skip guards into kernel.sed.  A run of top-level rules that
# all act on frames starting with a few known characters gets, in front,
#   #@G n  (regenerated lines until #@g n)  ...  :gN after the run
# so a line they cannot match jumps over them.  --check only verifies that
# every rule between a guard and its label is covered by the guard's sets.
import re,sys
sys.path.insert(0,'dev'); from keys import key
src=open('kernel.sed','rb').read().decode('latin-1').split('\n')
# strip old guards
out=[];skip=False
for l in src:
    if l.startswith('#@G '): skip=True; continue
    if l.startswith('#@g '): skip=False; continue
    if skip: continue
    if re.match(r'^:g[0-9]+$',l): continue
    out.append(l)
src=out
# top-level items: (start,end,key) ; depth tracking
items=[];depth=0;i=0;start=src.index(':top')
i=start+1
while i<len(src):
    l=src[i]
    if depth==0:
        if l.startswith('s/'):
            m=re.match(r'^s/((?:[^/\\]|\\.)*)/',l); items.append([i,i,key(m.group(1))])
        elif l.startswith('/'):
            m=re.match(r'^/((?:[^/\\]|\\.)*)/(.*)$',l); k=key(m.group(1))
            if m.group(2).strip()=='{': depth=1; items.append([i,None,k])
            else: items.append([i,i,k if m.group(2).startswith('s/') or m.group(2).startswith('b') else '?'])
        elif l.startswith('#') or l=='' or l in('t top','b top'): pass
        else: items.append([i,i,'?'])
    else:
        if l.rstrip().endswith('{') and not l.startswith('s/'): depth+=1
        if l=='}':
            depth-=1
            if depth==0: items[-1][1]=i
    i+=1
# runs
runs=[];cur=[]
def flush():
    global cur
    if len(cur)>=5: runs.append(cur)
    cur=[]
MAX=4
for it in items:
    if it[2]=='?' or it[2]=='' : flush(); continue
    ks=set(x[2] for x in cur)|{it[2]}
    firsts=set(k[-1] for k in ks)
    if len(firsts)>MAX: flush()
    cur.append(it)
flush()
ins={};lab={}
for n,r in enumerate(runs):
    ks=set(x[2] for x in r)
    c1=''.join(sorted(k for k in ks if len(k)==1)); ce=''.join(sorted(k[1] for k in ks if k[0]=='=' and len(k)==2)); cf=''.join(sorted(k[1] for k in ks if k[0]=='F' and len(k)==2))
    g=['#@G %d'%n]
    g+=['/^[=F]/!{','/^[%s]/!b g%d'%(c1,n),'}'] if c1 else ['/^[=F]/!b g%d'%n]
    g+=['/^=/{','/^=[^;]*;[%s]/!b g%d'%(ce,n),'}'] if ce else ['/^=/b g%d'%n]
    g+=['/^F/{','/^F[^;]*;[%s]/!b g%d'%(cf,n),'}'] if cf else ['/^F/b g%d'%n]
    g+=['#@g %d'%n]
    ins[r[0][0]]=g
    e=r[-1][1]
    # label goes after the rule's "t top" if present
    if e+1<len(src) and src[e+1] in('t top','b top'): e+=1
    lab[e]=':g%d'%n
res=[]
for i,l in enumerate(src):
    if i in ins:
        # keep comment lines directly above with the rule: insert guard before the rule itself
        res+=ins[i]
    res.append(l)
    if i in lab: res.append(lab[i])
open('kernel.sed','wb').write('\n'.join(res).encode('latin-1'))
print(len(runs),'guards over',sum(len(r) for r in runs),'of',len(items),'rules')
