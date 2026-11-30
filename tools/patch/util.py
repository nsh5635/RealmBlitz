import sys
P='/home/claude/rb/main.lua'
def load(): return open(P,encoding='utf-8').read()
def save(s): open(P,'w',encoding='utf-8').write(s)
class Ed:
    def __init__(s): s.s=load()
    def rep(s,old,new,cnt=1):
        n=s.s.count(old)
        if n!=cnt:
            print("MISMATCH",n,"!=",cnt,"for:\n",old[:300]); sys.exit(1)
        s.s=s.s.replace(old,new)
    def func(s,header,new):
        # replace a whole top-level function starting with header up to the next line that is exactly 'end' at col 0
        i=s.s.find(header)
        if i<0 or s.s.count(header)!=1: print("FUNC NOTFOUND/dup",header); sys.exit(1)
        j=s.s.find("\nend\n",i)
        s.s=s.s[:i]+new.rstrip('\n')+s.s[j+4:]
    def done(s): save(s.s)
