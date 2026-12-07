# hold = S bytes of lines "@NNNNNNN|TYPE"; then M short query lines "ti|@K ;" with K in the middle of the table
M=100000
for S in (1000,10000,100000):
    out=[];n=0;i=0
    while n<S: f="@%07d|(A (A Nat.add @0000004 (P Nat $:%d  "%(i,i*7);out.append(f);n+=len(f)+1;i+=1
    k=i//2
    open('tab%d'%S,'w').write('\x01'.join(out)+'\n'+("ti|@%07d ;\n"%k)*M)
    open('key%d'%S,'w').write("@%07d"%k)
