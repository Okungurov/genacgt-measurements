import sys,random
# hard.py in out seed n tailfrac indelfrac junkfrac
i,o,seed,n,tail,indel,junk=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),*map(float,sys.argv[5:8])
r=random.Random(seed);f=open(i);g=open(o,'w')
for _ in range(n):
    h=f.readline();s=f.readline().strip();f.readline();f.readline()
    x=r.random()
    if x<junk:
        s=''.join(c if r.random()>.18 else r.choice('ACGT') for c in s)
    elif x<junk+tail:
        k=r.randint(40,110);s=s[:k]+''.join(c if r.random()>.25 else r.choice('ACGT') for c in s[k:])
    elif x<junk+tail+indel:
        k=r.randint(20,130);l=r.randint(1,12)
        s=(s[:k]+s[k+l:]+''.join(r.choice('ACGT') for _ in range(l))) if r.random()<.5 else (s[:k]+''.join(r.choice('ACGT') for _ in range(l))+s[k:])[:150]
    g.write(f"{h}{s}\n+\n{'I'*150}\n")
