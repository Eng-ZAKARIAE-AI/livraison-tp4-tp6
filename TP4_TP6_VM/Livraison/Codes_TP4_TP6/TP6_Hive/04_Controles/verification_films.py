from pathlib import Path
from collections import Counter
def key(u,m,r):return (u*10000+m)*10+r
ref=Counter()
for l in open('tp6-hive-v2/ml-1m/ratings.dat'):
 u,m,r,t=map(int,l.split('::'))
 ref[key(u,m,r)]+=1
for name in ('films','users'):
 seen=set()
 remaining=ref.copy()
 for f in sorted(Path('TP4_TP6_VM/Sorties/hive6/sorties/triFilms',name).glob('0*')):
  last=(-1,0)
  keys=set()
  for l in f.open():
   a,b,r=map(int,l.split(','))
   k=(a,-r if name=='users' else 0)
   assert k>=last
   last=k
   keys.add(a)
   remaining[key(a,b,r) if name=='users' else key(b,a,r)]-=1
  assert not keys & seen
  seen.update(keys)
 assert not any(remaining.values())
 print(name,len(seen),sum(ref.values()))
