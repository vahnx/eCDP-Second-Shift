import gzip,array
n=['fries0','fries_vat','fries_225','fries_tray','fries_salt','fries_bag','fries_last']
S=[array.array('I',gzip.open(f'work/b3/{x}.state.gz').read()[:]) if False else gzip.open(f'work/b3/{x}.state.gz').read() for x in n]
print([len(s) for s in S])
for off in range(4):
 A=[array.array('I',s[off:off+(len(s)-off)//4*4]) for s in S]
 for i in range(min(map(len,A))-1):
  p=A[-1][i]
  if not 60<p<=100:continue
  P=[a[i] for a in A]
  if P[0]>5 or any(x>y for x,y in zip(P,P[1:])) or len(set(P))<5:continue
  M=[a[i+1] for a in A]
  if any(x>y for x,y in zip(M,M[1:])) or M[-1]>60:continue
  print(hex(i*4+off),P,M)
