import sys;sys.path[:0]=['work/b22','work/b17','work/b20'];sys.setrecursionlimit(9999)
from find import *
from multiprocessing import Pool
Sx={k:S(k) for k in('00UpSp00','00DwSp00','10UpSp00','10UpSp10','10DwSp10')}
def g(s,i):return cell2d(Sx[s],i) if s in('10UpSp00','10UpSp10') else Sx[s].pic(i)
J=[('00UpSp00',0,'lc00',0),('00DwSp00',4,'c1',1),('00DwSp00',5,'c1',1),('00DwSp00',6,'c1',1),('00DwSp00',7,'lc00',1),('00DwSp00',6,'lc00',1),('00DwSp00',3,'g00',1),
('10UpSp00',0,'g08',0),('10UpSp00',0,'g08',1),('10UpSp00',1,'g11',0),('10UpSp00',1,'g11',1),
('10UpSp10',0,'ha00',0),('10UpSp10',1,'ia00',0),('10UpSp10',9,'ja00',0),('10UpSp10',11,'ka00',0),('10UpSp10',12,'ka00',0),('10UpSp10',17,'ka00',0),('10UpSp10',13,'ka00',0),('10UpSp10',23,'ka00',0),
('10DwSp10',0,'ha00',1),('10DwSp10',1,'hb01',1),('10DwSp10',1,'ia01',1),('10DwSp10',6,'hb00',1),('10DwSp10',7,'ja56',1),('10DwSp10',8,'ja62',1),('10DwSp10',13,'g14',1),('10DwSp10',14,'ha00',1),('10DwSp10',11,'ka00',1),('10DwSp10',12,'ka00',1)]
def one(j):
 s,i,f,l=j;im,at=g(s,i);return s,i,f,l,at,im.size,find(im,at,f,l,3 if (s,i) in(('10DwSp10',0),('10UpSp10',11),('10UpSp10',12)) else 1)
if __name__=='__main__':
 with Pool(8) as p:
  for r in p.imap(one,J):print(*r)
