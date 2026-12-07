# dev tool: kernel.sed -> kernel.run.sed.  The same rules, laid out so that a
# step tries only rules that can match: for each frame tag (the two characters
# of the frame acted on; after a result =..; or an answer F..; the tag of the
# frame behind) the rules for it, in the order of kernel.sed, under a label;
# at :top a tree of addresses finds the label; a rule whose replacement begins
# with a literal tag jumps straight to that tag's rules.
# It changes how fast the rules run, never what they do.
import re,sys
src=open('kernel.sed','rb').read().decode('latin-1').split('\n')
# strip the old skip guards
out=[];skip=False
for l in src:
    if l.startswith('#@G '): skip=True; continue
    if l.startswith('#@g '): skip=False; continue
    if skip or re.match(r'^:g[0-9]+$',l): continue
    out.append(l)
src=out
top=src.index(':top')
def toks(p):
    """pattern -> leading tokens ('one'|'rep', (charset or None, neg, body)); a group that is
    repeated is one 'rep' token: (None,True,';') if nothing in it can be ';', else unknown"""
    i=0;res=[]
    while i<len(p):
        c=p[i]
        if p.startswith('\\(',i):
            d=1;j=i+2
            while d:
                if p.startswith('\\(',j): d+=1; j+=2
                elif p.startswith('\\)',j): d-=1; j+=2
                elif p[j]=='\\': j+=2
                elif p[j]=='[':
                    j+=1
                    if p[j]=='^': j+=1
                    if p[j]==']': j+=1
                    while p[j]!=']': j+=1
                    j+=1
                else: j+=1
            inner=toks(p[i+2:j-2])
            if j<len(p) and (p[j]=='*' or p.startswith('\\{',j)):
                safe=all((s is not None and ';' not in s) or (s is None and neg and ';' in b) for q,(s,neg,b) in inner)
                res.append(('rep',(None,True,';') if safe else (None,False,'')))
                i=j+1 if p[j]=='*' else p.index('\\}',j)+2
            else:
                res+=inner; i=j
            continue
        if c=='[':
            j=i+1; neg=False
            if p[j]=='^': neg=True; j+=1
            st=j
            if p[j]==']': j+=1
            while p[j]!=']': j+=1
            body=p[st:j]; i=j+1
            s=None if (neg or '-' in body[1:-1] or '[' in body) else set(body)
            item=(s,neg,body)
            if s is None and not neg and ';' not in body: item=(None,True,';')   # ranges of letters and digits: never ';'
        elif c=='\\':
            item=({p[i+1]},False,'') if p[i+1] in '.*[]^$/' else ((None,True,';') if p[i+1].isdigit() else (None,False,'')); i+=2   # a backreference repeats a group, which holds no ';'
        elif c in '.*$': item=(None,False,''); i+=1
        else: item=({c},False,''); i+=1
        if i<len(p) and (p[i]=='*' or p.startswith('\\{',i)):
            res.append(('rep',item))
            if p[i]=='*': i+=1
            else: i=p.index('\\}',i)+2
        else: res.append(('one',item))
    return res
def key(pat):
    """(kind, set1, set2): kind '', '=', 'F' or None (unknown); sets None = any"""
    if not pat.startswith('^'): return (None,None,None)
    t=toks(pat[1:])
    if not t or t[0][0]!='one' or t[0][1][0] is None: return (None,None,None)
    f=t[0][1][0]
    def two(ts):
        r=[]
        for q,(s,neg,b) in ts[:2]:
            if q!='one': return r+[None]*(2-len(r))
            r.append(s)
        return r+[None]*(2-len(r))
    if f<={'=','F'} and len(f)==1:
        kind=list(f)[0]
        # skip to the first literal ';'
        for n in range(1,len(t)):
            q,(s,neg,b)=t[n]
            if q=='one' and s=={';'}: a,b2=two(t[n+1:]); return (kind,a,b2)
            if q=='one' and s is not None and ';' in s: break
            if s is None and not (neg and (';' in b or kind=='F')): break   # (an answer F..; holds no ';' before its end)
            if q=='rep' and s is not None and ';' in s: break
        return (kind,None,None)
    if '=' in f or 'F' in f: return (None,None,None)
    a,b=two(t)
    return ('',a,b)
# top-level items after :top
items=[];i=top+1;pre=[]
n=len(src)
# the counter block stays at :top
while not src[i].startswith('/i~/{'): pre.append(src[i]); i+=1
j=i
while src[j]!='}': j+=1
counter=src[i:j+1]; i=j+1
tail=[]
while i<n:
    l=src[i]
    if l.startswith('#') or l=='': i+=1; continue
    m=re.match(r'^s/((?:[^/\\]|\\.)*)/((?:[^/\\]|\\.)*)/(.*)$',l)
    ma=re.match(r'^/((?:[^/\\]|\\.)*)/(!?)(.*)$',l)
    if m:
        it={'lines':[l],'key':key(m.group(1)),'repl':m.group(2),'s':True}
        if i+1<n and src[i+1]=='t top': it['t']=True; i+=1
        items.append(it); i+=1
    elif ma and ma.group(3)=='{':
        d=1;j=i+1
        while d:
            if src[j].endswith('{') and not src[j].startswith('s/'): d+=1
            if src[j]=='}': d-=1
            j+=1
        k=key(ma.group(1)) if not ma.group(2) else (None,None,None)
        items.append({'lines':src[i:j],'key':k}); i=j
    elif ma:
        k=key(ma.group(1)) if not ma.group(2) else (None,None,None)
        m2=re.match(r'^s/((?:[^/\\]|\\.)*)/((?:[^/\\]|\\.)*)/',ma.group(3))
        it={'lines':[l],'key':k}
        if m2:
            k2=key(m2.group(1)); it['repl']=m2.group(2); it['s']=True
            if k==(None,None,None): it['key']=k2
        if i+1<n and src[i+1]=='t top': it['t']=True; i+=1
        items.append(it); i+=1
    else:
        sys.exit('unexpected top-level line %d: %s'%(i+1,l))
# the classes: every concrete (kind,c1,c2) named by a rule
classes=set()
for it in items:
    k,a,b=it['key']
    if k is not None and a and b:
        for x in a:
            for y in b: classes.add((k,x,y))
def fits(it,cl):
    k,a,b=it['key']
    if k is None: return True
    if cl is None: return False
    if k!=cl[0]: return False
    if a is not None and cl[1] not in a: return False
    if b is not None and cl[2] not in b: return False
    return True
def other_fits(it,kind,known):
    # a line of this kind whose tag is none of the known classes
    k,a,b=it['key']
    if k is None: return True
    if k!=kind: return False
    return a is None or b is None or any((kind,x,y) not in known for x in a for y in b)
def lab(cl): return 'K%s%s'%({'':'p','=':'r','F':'f'}[cl[0]], ''.join('%02x'%ord(c) for c in cl[1:]))
def chain(it):
    if not it.get('t'): return None
    r=it.get('repl')
    if r is None or 'i~' in r: return 'top'
    if len(r)>=3 and r[0] not in '=F\\&' and r[1] not in '\\&' and r[2] in '|;' and ('',r[0],r[1]) in classes: return lab(('',r[0],r[1]))
    if r[:1]=='=': return 'topr'
    return 'top'
def emit(sel):
    o=[]
    for it in items:
        if not sel(it): continue
        o+=it['lines']
        c=chain(it)
        if c: o.append('t '+c)
    o.append('b end')
    return o
def tree(kind,cls,pfx):
    # two levels: first character, then second
    o=[]
    firsts=sorted(set(c[1] for c in cls))
    def esc(ch): return '\\'+ch if ch in '.*[]^$/\\' else ch
    def cc(chs): 
        chs=sorted(chs); 
        if len(chs)==1: return esc(chs[0])
        s=''.join(c for c in chs if c not in ']^-'); 
        return '['+(']' if ']' in chs else '')+s+('^' if '^' in chs else '')+('-' if '-' in chs else '')+']'
    def split(chs,leaf,depth):
        if len(chs)==1: return leaf(chs[0])
        m=len(chs)//2; a=chs[:m]; b=chs[m:]
        return ['/'+pfx+depth+cc(a)+'/{']+split(a,leaf,depth)+['}']+split(b,leaf,depth)
    def leaf1(c1):
        seconds=sorted(c[2] for c in cls if c[1]==c1)
        r=['/'+pfx+esc(c1)+'/!b O'+kind_l]
        return r+split(seconds,lambda c2:['/'+pfx+esc(c1)+esc(c2)+'/b '+lab((kind,c1,c2)),'b O'+kind_l],esc(c1))
    kind_l={'':'p','=':'r','F':'f'}[kind]
    return split(firsts,leaf1,'')
res=src[:top]+[':top','t top0',':top0']+pre+counter   # (a block may come here by b with the flag of t still set)
res+=['/^=/b topr','/^F/b topf']
pc=sorted(c for c in classes if c[0]=='')
res+=tree('',pc,'^')
res+=['b Op',':topr']+tree('=',sorted(c for c in classes if c[0]=='='),'^=[^;]*;')+['b Or',':topf']+tree('F',sorted(c for c in classes if c[0]=='F'),'^F[^;]*;')+['b Of']
tot=0
for cl in sorted(classes):
    body=emit(lambda it:fits(it,cl)); tot+=len(body)
    res+=[':'+lab(cl)]+body
for kind,l in (('','p'),('=','r'),('F','f')):
    res+=[':O'+l]+emit(lambda it:other_fits(it,kind,classes))
res+=[':end']
open('kernel.run.sed','wb').write('\n'.join(res).encode('latin-1')+b'\n')
gen=sum(1 for it in items if it['key'][0] is None)
print('%d items, %d classes, %d generic, %d lines'%(len(items),len(classes),gen,len(res)))
if '-v' in sys.argv:
    for it in items:
        if it['key'][0] is None or it['key'][1] is None or it['key'][2] is None: print(it['key'],it['lines'][0][:90])
