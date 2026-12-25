# scan2.py idle1 state... : cells rising from 0 in small steps with a rising mistakes neighbour
import gzip,array,sys
A=[array.array('I',(lambda s:s[:len(s)//4*4])(gzip.open(f'work/b3/{x}.state.gz').read())) for x in sys.argv[1:]]
for i in range(len(A[0])-1):
 P=[a[i] for a in A]
 if P[0]==0 and 0<P[-1]<=100 and all(x<=y for x,y in zip(P,P[1:])):
  M=[a[i+1] for a in A]
  if M[0]==0 and M[-1]<30 and 0x200000<i*4<0x600000: print(hex(i*4),P,M,[a[i-1] for a in A][-1])
