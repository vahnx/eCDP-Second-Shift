# The program overlays of the supplied game, unpacked, for reading its texts and tables (data only).
import sys,struct;sys.path[:0]=['work/b17']
from rom import rom
def unblz(d):
 inc,=struct.unpack('<I',d[-4:])
 if not inc:return bytes(d)
 h,=struct.unpack('<I',d[-8:-4]);hl=h>>24;n=h&0xffffff
 a=bytearray(d[:len(d)-n]);s=d[len(d)-n:len(d)-hl][::-1];o=bytearray();size=n+inc;i=0
 while len(o)<size:
  f=s[i];i+=1
  for b in range(8):
   if len(o)>=size:break
   if f&(128>>b):
    v=s[i]<<8|s[i+1];i+=2;k=(v&0xfff)+3
    for _ in range((v>>12)+3):o.append(o[-k])
   else:o.append(s[i]);i+=1
 return bytes(a)+bytes(o[:size][::-1])
def overlay(n,r=None):
 r=r or rom();d=r.d;at,=struct.unpack('<I',d[0x50:0x54]);fat,=struct.unpack('<I',d[0x48:0x4c])
 i,ram,size,bss,_,_,fid,fl=struct.unpack('<8I',d[at+32*n:at+32*n+32]);a,b=struct.unpack('<2I',d[fat+8*fid:fat+8*fid+8])
 x=d[a:b];return ram,(unblz(x[:fl&0xffffff] if fl>>24&1 else x) if fl>>24&1 else x)
def arm9(r=None):
 r=r or rom();d=r.d;off,ent,ram,size=struct.unpack('<4I',d[0x20:0x30]);x=d[off:off+size]
 return ram,x
def strings(n,r=None):
 # every run of printable Shift-JIS of four bytes or more that ends in 0
 ram,x=overlay(n,r) if n>=0 else arm9(r);i=0;out=[]
 while i<len(x):
  j=i
  while j<len(x):
   c=x[j]
   if c==10 or 32<=c<127:j+=1
   elif (0x81<=c<=0x9f or 0xe0<=c<=0xef) and j+1<len(x) and x[j+1]>=0x40:j+=2
   else:break
  if j-i>=4 and j<len(x) and x[j]==0:
   try:out.append((ram+i,x[i:j].decode('cp932')))
   except UnicodeDecodeError:pass
  i=max(j,i+1)
 return out
if __name__=='__main__':
 sys.stdout.reconfigure(encoding='utf-8')
 for n in map(int,sys.argv[1:]):
  for a,s in strings(n):print(n,hex(a),repr(s))
