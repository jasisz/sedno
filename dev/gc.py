p='kernel.sed'; s=open(p,'rb').read().decode('latin-1')
def rep(old,new,cnt=1):
    global s
    assert s.count(old)==cnt,(old,s.count(old)); s=s.replace(old,new)
rep("/sc|ab|n||\\3||\\1;tq|\\2;/","/sc|ab|n||\\3||\\1;tq|\\2;gc|\\3;/")
rep("/sc|in|n||\\5 ||\\3;pd|\\1;\\4~","/sc|in|n||\\5 ||\\3;pd|\\1;gc|\\5 ;\\4~")
rep("/sc|in|n||\\5 ||\\3;t6|\\1;\\4~","/sc|in|n||\\5 ||\\3;t6|\\1;gc|\\5 ;\\4~")
rep("/sc|in|n||\\5 ||\\1;ef|\\5 |\\2;\\4~","/sc|in|n||\\5 ||\\1;ef|\\5 |\\2;gc|\\5 ;\\4~")
old="# fx|OUT|IN;"
new='''# gc|@x ;  the binder opened with @x is closed: what stands after gc (and a
# result before it) was made before @x or has it bound, so @x and every
# variable and named value made after it are forgotten
s/^gc|\\(@[0-9]*\\) ;\\(.*\\){x \\1|.*$/\\2/
t top
s/^\\(=[^;]*;\\)gc|\\(@[0-9]*\\) ;\\(.*\\){x \\2|.*$/\\1\\3/
t top
s/^gc|[^;]*;//
t top
s/^\\(=[^;]*;\\)gc|[^;]*;/\\1/
t top
'''
rep(old,new+old)
open(p,'wb').write(s.encode('latin-1'))
