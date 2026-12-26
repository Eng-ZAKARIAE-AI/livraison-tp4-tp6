from pathlib import Path
from decimal import Decimal
from collections import Counter
import csv
root=Path('TP4_TP6_VM/Sorties/hive6/sorties')
expected=Counter((int(b),int(a),Decimal(e)) for a,b,c,d,e,f,g in csv.reader(open('tp6-hive-v2/hive-donne/transactions.csv')) if int(b)<=100)
assert len(expected)==9998
for folder in (root/'tri').iterdir():
 if not folder.is_dir():continue
 total=Counter();ids=set()
 for path in folder.glob('0*'):
  rows=[(int(a),int(b),Decimal(c)) for a,b,c in csv.reader(path.open())]
  total.update(rows)
  if folder.name in ['ordre_global','tri_local']:assert sorted(rows,key=lambda x:-x[2])==rows
  if folder.name in ['cluster','distribution','distribution_tri']:
   keys=set(a for a,b,c in rows)
   assert not keys&ids
   ids.update(keys)
  if folder.name=='cluster':assert sorted(rows,key=lambda x:x[0])==rows
  if folder.name=='distribution_tri':assert sorted(rows,key=lambda x:(x[0],-x[2]))==rows
 assert total==expected
 print(folder.name,len(total))
