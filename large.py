from pathlib import Path
from subprocess import check_output
import sys

old, new = [Path(x).resolve() for x in sys.argv[1:]]
for seed in [0,7,833333337,1000000006,42,12345678,987654321,13,896,99]:
    s=f"100000 100000 {seed} 1000000000".encode()
    a,b=[check_output([exe],input=s) for exe in [old,new]]
    if a!=b:
        raise AssertionError(seed)
    print(seed,len(a.splitlines()))
