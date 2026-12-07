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
        it={'lines':[l],'key':key(m.group(1)),'repl':m.group(2),'s':True,'ln':i}
        if i+1<n and src[i+1]=='t top': it['t']=True; i+=1
        items.append(it); i+=1
    elif ma and ma.group(3)=='{':
        d=1;j=i+1
        while d:
            if src[j].endswith('{') and not src[j].startswith('s/'): d+=1
            if src[j]=='}': d-=1
            j+=1
        k=key(ma.group(1)) if not ma.group(2) else (None,None,None)
        items.append({'lines':src[i:j],'key':k,'ln':i}); i=j
    elif ma:
        k=key(ma.group(1)) if not ma.group(2) else (None,None,None)
        m2=re.match(r'^s/((?:[^/\\]|\\.)*)/((?:[^/\\]|\\.)*)/',ma.group(3))
        it={'lines':[l],'key':k,'ln':i}
        if m2:
            k2=key(m2.group(1)); it['repl']=m2.group(2); it['s']=True
            if k==(None,None,None): it['key']=k2
        if i+1<n and src[i+1]=='t top': it['t']=True; i+=1
        items.append(it); i+=1
    else:
        sys.exit('unexpected top-level line %d: %s'%(i+1,l))
FAST='--fast' in sys.argv
E3,E2,ED='\x03','\x02','\x1d'
FR='[^;]*;'
E5,E6,E7,EG,E4='\x05','\x06','\x07','\x0e','\x04'
def lookup(tag,sign,kind):
    # the key of a name is its last two digits: a tree of addresses to the leaf
    o=['/~%s|%s/{'%(tag,sign),'H','s/^[^~]*~//','s/;.*/;/']
    for a in '0123456789':
        o.append('/^%s|%s[0-9]*%s /{'%(tag,sign,a))
        for b in '0123456789': o.append('/^%s|%s[0-9]*%s%s /b %s%s%s'%(tag,sign,b,a,kind,b,a))
        o.append('}')
    o+=['b %sver'%kind,'}']
    return o
def lookup_leaves(tag,sign,kind):
    # a leaf marks the entries with its key; then the stack and every other entry
    # are dropped, and the name is compared among the few that are left
    o=[]
    for a in '0123456789':
        for b in '0123456789':
            k=b+a
            o+=[':%s%s'%(kind,k),'G','s/{%s %s\\([0-9]*%s\\)|/%s\\1|/g'%(kind,sign,k,E7),'b %sver'%kind]
    o+=[':%sver'%kind,'s/\\n.*\x02/\\n/','s/{[^}]*}//g','t %sv2'%kind,':%sv2'%kind,
        's/^%s|%s\\([0-9]*\\) ;\\n.*%s\\1|\\([^}]*\\)}.*/=\\2;/'%(tag,sign,E7),'t rst',
        's/.*/REJECT: unknown variable or named value/','b end']
    return o
import os
# the window of the stack kept in the pattern space: split off the rest when it
# reaches WMAX frames, keeping WKEEP
WKEEP=int(os.environ.get('WKEEP','8')); WMAX=int(os.environ.get('WMAX','16'))
STASH=['H','s/^[^~]*~//','s/;.*/;/']
if FAST:
    n_ind=next(i for i,l in enumerate(src) if l.startswith('# ---') and 'inductives --' in l)
    n_decl=next(i for i,l in enumerate(src) if l.startswith('# ---') and 'declarations --' in l)
    new_items=[]
    def blk(it,lines): it2=dict(it); it2['lines']=lines; it2.pop('s',None); it2.pop('repl',None); it2.pop('t',None); return it2
    for it in items:
        l=it['lines'][0]; ln=it['ln']
        if n_ind<=ln<n_decl: continue
        if l.startswith('/^decl|/{'): continue
        if l.startswith('s/^sc|in|n||\\([([]'):
            new_items.append(blk(it,['/~sc|in|n||[([]/{','s/~sc|in|n||/~'+E5+'/','s/||/'+E6+'/','H','x','s/'+E6+'.*$/}/',
                's/\\n[^~]*@\\([0-9]*\\)~'+E5+'/{v -\\1|/','x','s/@\\([0-9]*\\)~'+E5+'[^'+E6+']*'+E6+'/@\\1i~sc|in|n||-\\1 ||/','b cinc','}'])); continue
        if l.startswith('s/^ex|\\(-[0-9]*\\) ;\\(.*{v'): new_items.append(blk(it,lookup('ex','-','v'))); continue
        if l.startswith('s/^ty|\\(@[0-9]*\\) ;\\(.*{x'): new_items.append(blk(it,lookup('ty','@','x'))); continue
        if l.startswith('/^ex|/{'):
            L=it['lines']; a=L.index(':xs'); b=L.index('G')
            new_items.append(blk(it,['/~ex|/{']+STASH+['t xs']+L[a:b]+['b rst','}'])); continue
        if l.startswith('/^en|/{'):
            # the place of the declaration checked ({O}) stands in front of the request, so
            # the answer's own place {o} is next to it: the comparison is a short match
            cmp=['/^\\([0-9]*\\)%d[0-9]*~[FD]{o \\1[%s]/b no'%(k,''.join(map(str,range(k)))) for k in range(1,10)]
            # (with a definition's request comes the frame that asked: its compiled rule
            # answers D.. and both frames become the unfolded term)
            new_items.append(blk(it,['/~en|/{','H','s/^[^~]*{O \\([0-9]*\\)}[^~]*~/\\1~/',
                '/^[0-9]*~en|[^;]*;w[hD]|[^;]*;nd;/!s/^\\([0-9]*~en|[^;]*;[dw][uhD]|[^;]*;\\).*/\\1'+E5+'/',
                '/'+E5+'$/!s/;.*/;/','s/'+E5+'$//','t ns',':ns','#@ENV@','s/~en|\\([^|;]*\\)|[^;]*;/~en|\\1;/','t ns',':nd',
                # the rule of a definition did not fire and an argument is a closure: the
                # closures among the arguments are named (nam), and the request is made again
                '/^[0-9]*~F[^;]*{d [^;]*;[dw][uhD]|[(A ]*[^ (|;]*\\( [^ (|;[][^ |;]*\\)* \\[/b nam',
                '/^[0-9]*~[FD]{o /{']+cmp+['s/^[0-9]*~F[^;]*{[adt] \\([^|}]*\\)|.*/REJECT: \\1 is used before it is declared/',
                's/^[0-9]*~D.*/REJECT: a definition is used before it is declared/',':no','}',
                '/^[0-9]*~D/{','s/^[0-9]*~D\\({o [0-9]*}\\)\\{0,1\\}//','G','s/\\n.*\\n/'+E4+'/',
                's/^\\([^'+E4+']*\\)'+E4+'\\([^~]*~\\)[^;]*;[^;]*;/\\2\\1/','x','s/\\n.*//','x','b top','}',
                's/^[0-9]*~//','s/^\\(F[^;]*;\\).*/\\1/','s/^en|.*/F;/','b rst','}'])); continue
        if l.startswith('/^sc|/{'):
            L=it['lines']; a=L.index(':scan'); b=L.index(':scx')
            new_items.append(blk(it,['/~sc|/{']+STASH+L[a:b]+[':scx','b rst','}'])); continue
        if l.startswith('/^N[A-Za-z0-9]*|/{'):
            L=it['lines']; a=L.index(':ar'); b=len(L)-1-L[::-1].index('G')
            new_items.append(blk(it,['/~N[A-Za-z0-9]*|/{']+STASH+L[a:b]+['b rst','}'])); continue
        if l.startswith('s/^gc|\\(@[0-9]*\\) ;\\(.*\\){x'):
            new_items.append(blk(it,['/~gc|/{','s/~gc|[^;]*;/~/','b gcut','}'])); continue
        if l.startswith('s/^\\(=[^;]*;\\)gc|\\(@[0-9]*\\) ;\\(.*\\){x'):
            new_items.append(blk(it,['/~=[^;]*;gc|/{','s/\\(~=[^;]*;\\)gc|[^;]*;/\\1/','b gcut','}'])); continue
        if l.startswith('s/^\\(pu|[^;\']*\\)\'\\([^\']*\\)\'\\(.*{U'):
            new_items.append(blk(it,['s/\\({U [^}]*:\\([^:}]*\\)[:}][^~]*~pu|[^;\']*\\)\'\\2\'/\\1^\\2^/','t top'])); continue
        if l.startswith('s/^X|') and ('!K|\\(xs|' in l): continue
        if l.startswith('s/^w0;'): continue
        if l.startswith('/{a /s/^ty|') or l.startswith('s/^mk|\\([PL]\\)|\\([^|;]*\\)\\(@[0-9]*\\) |'): continue
        B={ 's/^ed|':('\\(@[0-9]*\\)~ed|\\([^|;]*\\)|\\([^|;]*\\)|\\([^|;]*\\);','\\1i~%s\\4%ssc|in|n||\\1 ||\\2;ef|\\1 |\\3;gc|\\1 ;','bindg'),
            's/^=![^ |;]* ;tn|':('\\(@[0-9]*\\)~=![^ |;]* ;tn|\\([^|;]*\\)|\\([^|;]*\\);','\\1i~%s\\2%ssc|in|n||\\1 ||\\3;to|\\2|\\1 ;','bindg'),
            's/^=!\\([^ |;]*\\) ;pc|':('\\(@[0-9]*\\)~=!\\([^ |;]*\\) ;pc|\\([^|;]*\\)|\\([^|;]*\\);','\\1i~%s\\3%ssc|in|n||\\1 ||\\4;pd|\\2;gc|\\1 ;','bindg'),
            's/^=\\([^|;]*\\)|\\([^|;]*\\);t1;':('\\(@[0-9]*\\)~=\\([^|;]*\\)|\\([^|;]*\\);t1;','\\1i~%s\\2%ssc|in|n||\\1 ||\\3;t2|\\2|\\1 ;','bind'),
            's/^=!\\([^ |;]*\\) ;t5|':('\\(@[0-9]*\\)~=!\\([^ |;]*\\) ;t5|\\([^|;]*\\)|\\([^|;]*\\);','\\1i~%s\\3%ssc|in|n||\\1 ||\\4;t6|\\2;gc|\\1 ;','bindg'),
            's/^=\\([^|;]*\\)|\\([^|;]*\\);tf|':('\\(@[0-9]*\\)~=\\([^|;]*\\)|\\([^|;]*\\);tf|\\([^|;]*\\)|\\([^|;]*\\);','\\1i~%s\\2%ssc|in|n||\\1 ||\\3;tg|\\4|\\5\\1 ;','bind')}
        hit=[k for k in B if l.startswith(k) and '~' in l]
        if hit:
            p,r,lab_=B[hit[0]]
            new_items.append(blk(it,['s/'+p+'/'+(r%(E6,E6))+'/','t '+lab_])); continue
        if ('~@' in l or '~\\(@' in l) and it.get('s'): sys.exit('a rule of the old layout is left: '+l[:100])
        new_items.append(it)
    items=new_items
def renum(s):
    return re.sub(r'\\([1-8])',lambda m:'\\'+str(int(m.group(1))+1),s)
def anchor(l):
    """one top-level line of the old layout -> the new one: the frames begin after the first ~"""
    m=re.match(r'^(/(?:[^/\\]|\\.)*/!?)?(.*)$',l)
    adr=m.group(1) or ''; rest=m.group(2)
    if adr.startswith('/^'): adr='/~'+adr[2:]
    ms=re.match(r'^s/\^((?:[^/\\]|\\.)*)/((?:[^/\\]|\\.)*)/(.*)$',rest)
    if ms:
        p,r,fl=ms.groups()
        if re.search(r'(?<!\\)&',r):
            p='\\('+renum(p)+'\\)'; r=re.sub(r'(?<!\\)&',r'\\1',renum(r))
        rest='s/~'+p+'/~'+r+'/'+fl
    return adr+rest
ROUT=[':cinc']+['PLACEHOLDER']+['b top',
  ':bindg','s/~'+E6+'/~'+EG+E6+'/',':bind','H','x','s/'+E6+'[^'+E6+']*$/}/',
  's/\\n[^~]*@\\([0-9]*\\)i~\\('+EG+'\\{0,1\\}\\)'+E6+'/\\2{x @\\1|/','x','s/~'+EG+'\\{0,1\\}'+E6+'[^'+E6+']*'+E6+'/~/','b cinc',
  ':nam','g','s/.*\\n//','x','s/\\n.*//','x',':nl','t nl0',':nl0',
  's/\\(~en|[^;]*;[dw][uhD]|[(A ]*[^ (|;]*\\( [^ (|;[][^ |;]*\\)* \\)\\(\\[[^ ]* \\)/\\1'+E5+'\\3'+E6+'/','t nl1','b '+'NAMEN',':nl1',
  'H','x','s/'+E6+'.*$/}/','s/\\n[^~]*@\\([0-9]*\\)~[^'+E5+']*'+E5+'/{v -\\1|/','x',
  's/@\\([0-9]*\\)\\(~[^'+E5+']*\\)'+E5+'[^'+E6+']*'+E6+'/@\\1i\\2-\\1 /','NAMINC','/^REJECT/b end','b nl',
  ':gcut','x','s/'+EG+'[^'+EG+']*$//','x','b top',
  ':split','/^REJECT/b fin','/~REJECT/b fin','/~ACCEPT /b fin','G','s/\\n//','t sp1',':sp1','s/~'+FR*WKEEP+'/&'+ED+'/','t sp2','s/'+E2+'/'+ED+E2+'/',':sp2','h','s/'+ED+'.*//','x','s/^[^'+ED+']*'+ED+'//','x','b top',
  ':rst','/^REJECT/b end','G','s/\\n.*\\n/'+E4+'/','s/^\\([^'+E4+']*\\)'+E4+'\\([^~]*~\\)[^;]*;/\\2\\1/','x','s/\\n.*//','x','/~=[^;]*;wx|/b Kr7778','b top']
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
    if FAST:
        # every step passes the size test at :top, except a step into a frame whose
        # rules read that frame alone (a look-up, a walk): there the window cannot be short
        if it['lines'][-1].startswith('t '): return None
        if r and 'i~' not in r and r[:3] in ('ex|','en|','sc|','ui|','pu|') and ('',r[0],r[1]) in classes: return lab(('',r[0],r[1]))
        return 'top'
    if r is None or 'i~' in r: return 'top'
    if len(r)>=3 and r[0] not in '=F\\&' and r[1] not in '\\&' and r[2] in '|;' and ('',r[0],r[1]) in classes: return lab(('',r[0],r[1]))
    if r[:1]=='=': return 'topr'
    return 'top'
def emit(sel):
    o=[]
    for it in items:
        if not sel(it): continue
        if FAST:
            L=it['lines']
            if L[0].endswith('{') and not L[0].startswith('/~'):
                # a small block (no stash): its rules act on the whole line
                o+=[anchor(L[0])]+[anchor(x) if x.startswith('s/^') else x for x in L[1:]]
            elif L[0].startswith('/~') or not (L[0].startswith('s/^') or L[0].startswith('/')): o+=L
            else: o+=[anchor(x) for x in L]
        else: o+=it['lines']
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
A='~' if FAST else '^'
if FAST:
    # two levels of stack: the pattern space holds the top frames (5 to 16),
    # the deeper ones wait at the front of the hold space: DEEP ^C ^B STORE
    # (^C: the bottom of the stack; ^B: where the variables begin)
    head=[l for l in src[:top] if l not in ('x','s/.*//')]+['x','s/.*/'+E2+'/','x','s/$/'+E3+'/']
    res=head+[':top','t top0',':top0']+pre+['/'+E3+'/!{','/~'+FR*5+'/!b split','}','/~'+FR*WMAX+'/b split',
        '/~X|/{','/;!K|/!{','/'+E3+'/!{','s/\\(~X|[^;]*;\\).*/\\1/','b split','}','}','}']
else:
    res=src[:top]+[':top','t top0',':top0']+pre+counter   # (a block may come here by b with the flag of t still set)
res+=['/%s=/b topr'%A,'/%sF/b topf'%A]
pc=sorted(c for c in classes if c[0]=='')
res+=tree('',pc,A)
res+=['b Op',':topr']+tree('=',sorted(c for c in classes if c[0]=='='),A+'=[^;]*;')+['b Or',':topf']+tree('F',sorted(c for c in classes if c[0]=='F'),A+'F[^;]*;')+['b Of']
tot=0
for cl in sorted(classes):
    body=emit(lambda it:fits(it,cl)); tot+=len(body)
    res+=[':'+lab(cl)]+body
for kind,l in (('','p'),('=','r'),('F','f')):
    res+=[':O'+l]+emit(lambda it:other_fits(it,kind,classes))
if FAST:
    i0=ROUT.index('PLACEHOLDER'); ROUT[i0:i0+1]=counter[1:-1]
    i0=ROUT.index('NAMINC'); ROUT[i0:i0+1]=[l.replace('t ci','t nci').replace(':ci',':nci').replace('t cz','t ncz').replace(':cz',':ncz') for l in counter[1:-1]]
    ROUT[ROUT.index('b NAMEN')]='b '+lab(('','e','n'))
    res+=ROUT+lookup_leaves('ex','-','v')+lookup_leaves('ty','@','x')
res+=[':end']+(['/^REJECT/b fin','/~REJECT/b fin','/~ACCEPT /b fin','/'+E3+'/!{','G','s/\\n//','s/'+E2+'/'+ED+E2+'/','h','s/'+ED+'.*//','x','s/^[^'+ED+']*'+ED+'//','x','b top','}',':fin','s/^[^~]*~//','s/'+E3+'.*//'] if FAST else [])
open('kernel.fast.sed' if FAST else 'kernel.run.sed','wb').write('\n'.join(res).encode('latin-1')+b'\n')
gen=sum(1 for it in items if it['key'][0] is None)
print('%d items, %d classes, %d generic, %d lines'%(len(items),len(classes),gen,len(res)))
if '-v' in sys.argv:
    for it in items:
        if it['key'][0] is None or it['key'][1] is None or it['key'][2] is None: print(it['key'],it['lines'][0][:90])
