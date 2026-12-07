# microbenchmark data: short lines; long lines of S bytes made of ~60 B frames
import sys
fr=lambda i:"eq|(A (A Nat.add @%07d Nat.zero |(A (A Nat.add @0000004 +1 ;"%i
def stack(S,sep):
    out=[];n=0;i=0
    while n<S: f=fr(i);out.append(f);n+=len(f)+1;i+=1
    return sep.join(out)
M=200000
open('short','w').write(''.join("wh|(A (A Nat.add @%07d Nat.zero ;\n"%i for i in range(M)))
for S in (100,1000,10000):
    # one stack line (frames joined by \x01 so it is one input line), then M short lines
    open('hold%d'%S,'w').write(stack(S,'\x01')+'\n'+''.join("wh|(A (A Nat.add @%07d Nat.zero ;\n"%i for i in range(M)))
    m=M//10 if S==10000 else M
    open('long%d'%S,'w').write(''.join(stack(S,'')+'\n' for i in range(m)))
