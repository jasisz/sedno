# dev tool: the "key" of each top-level rule of kernel.sed (the first character
# of the frame it acts on: for ^=..; and ^F..; rules the frame after it)
import re,sys
def key(pat):
    if not pat.startswith('^'): return '?'
    p=pat[1:]
    p=p.replace('\\(','').replace('\\)','')
    if not p: return "?"
    if p[0] in "=F":
        q=re.sub(r'\[\^?\]?[^\]]*\]','@',p)   # bracket expressions
        i=q.find(';')
        if i<0 or i+1>=len(q): return '?'
        c=q[i+1]
        if c=='\\' : c=q[i+2]
        return p[0]+c if (c.isalnum() or c in '!') else '?'
    c=p[0]
    if c=='\\': c=p[1]
    return c if (c.isalnum() or c in '!') else '?'
def rules(path):
    out=[]
    for n,l in enumerate(open(path,'rb').read().decode('latin-1').split('\n'),1):
        m=re.match(r'^(/((?:[^/\\]|\\.)*)/)?(!?)([sb{}:t#]?)(.*)$',l)
        if l.startswith('s/'):
            m2=re.match(r'^s/((?:[^/\\]|\\.)*)/',l); out.append((n,'s',key(m2.group(1))))
        elif l.startswith('/'):
            m2=re.match(r'^/((?:[^/\\]|\\.)*)/(.*)$',l); out.append((n,'/'+m2.group(2)[:1],key(m2.group(1))))
        elif l and l[0] in ':tb{}xGHgh': out.append((n,l.split()[0][:1] if l[0]!=':' else l,''))
    return out
if __name__=='__main__':
    r=rules('kernel.sed'); prev=None; run=0; start=0
    for n,k,ky in r:
        if k not in('s',) and not k.startswith('/'): continue
        if ky!=prev:
            if prev is not None: sys.stdout.write('%s×%d@%d '%(prev,run,start))
            prev=ky; run=0; start=n
        run+=1
    print()
