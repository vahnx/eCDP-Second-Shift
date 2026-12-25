import struct,sys
A,B=sys.argv[1:3]
R={k+str(j):open(f'work/b3/m_{k}{j}.bin','rb').read() for k in (A,B) for j in range(4)}
for w,f in((4,'I'),(2,'H')):
 n=len(R[A+'0'])//w;U={k:struct.unpack(f'<{n}{f}',v) for k,v in R.items()}
 print('width',w)
 for i in range(n):
  a=[U[A+str(j)][i] for j in range(4)];b=[U[B+str(j)][i] for j in range(4)]
  if max(a+b)<=30 and a!=b and a==sorted(a) and b==sorted(b) and b[3]>a[3]:
   if w==2 and i%2==0 and U[A+'0'][i+1]==0==U[B+'3'][i+1]:continue
   print(hex(0x200000+i*w),a,b)
