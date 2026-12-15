from pathlib import Path
import sys, subprocess, random

def run(s):
    return list(map(int,subprocess.check_output([exe],input=s.encode()).split()))

def naive(n,m,seed,v):
    def rnd():
        nonlocal seed
        old = seed
        seed = (seed*7+13)%1000000007
        return old
    a = [rnd()%v+1 for _ in range(n)]
    out = []
    for _ in range(m):
        op = rnd()%4+1
        l,r = sorted([rnd()%n,rnd()%n])
        r += 1
        x = rnd()%(r-l if op==3 else v)+1
        if op==1:
            a[l:r] = [t+x for t in a[l:r]]
        elif op==2:
            a[l:r] = [x]*(r-l)
        elif op==3:
            out.append(sorted(a[l:r])[x-1])
        else:
            y = rnd()%v+1
            out.append(sum(pow(t,x,y) for t in a[l:r])%y)
    return out

exe = Path(sys.argv[1]).resolve()
assert run("10 10 7 9") == [2,1,0,3]
assert run("10 10 9 9") == [1,1,3,3]
rng = random.Random(896)
for case in range(100):
    args = rng.randint(1,180),500,rng.randrange(1000000007),rng.choice([1,7,10**9])
    assert run(" ".join(map(str,args))) == naive(*args), args
print("2 samples and 100 generator tests passed")
