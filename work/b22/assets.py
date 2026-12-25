# Build 22 art and English questions: Challenge the McDonald's, from the supplied game's own files. Safe to rerun:  python work/b22/assets.py
import sys,json;sys.path[:0]=['work/b22','work/b17','work/b20']
from find import *
from ovl import overlay
P=Pack();T=S('00UpSp00');K=S('00DwSp00');U=S('10UpSp10');N=S('10UpSp00');D=S('10DwSp10')
def two(name,s,off,on,kana=(),words=()):
 # the pressed picture stands 2 lower and to the right in its own frame, so both share one origin
 for k,i in(('',off),('_on',on)):
  a=list(kana);b=a+list(words)
  if k:a,b=[[((x+1,y+1,w+4,h+2),r) for (x,y,w,h),r in l] for l in(a,b)]
  P.cell(name+k,s,i,a);P.cell('b_'+name+k,s,i,b)
W=range(50,58)
im,at=T.pic(0);z=im.load();x0=min(x for x in range(im.width) if any(z[x,y][3] for y in range(im.height)))
for y in range(11):
 for x in range(im.width):z[x,y]=(0,0,0,0)
P.put('title',im,at)
two('beginner',K,4,0,[((3,36,39,11),None),((42,36,11,10),None),((53,36,26,11),None)],[((3,2,74,35),None)])
two('advance',K,5,1,[((3,36,16,12),W),((19,36,71,12),None)],[((3,2,16,35),W),((19,2,60,35),None)])
two('start',K,7,3,(),[((4,6,48,19),None)]);two('back',K,6,2)
two('retry',D,11,9,[((18,45,59,16),None)],[((18,24,59,21),None)])
for i in range(3):P.cell('star%d'%i,K,8+i)
for n,i in(('bar',0),('bar_on',1),('yes',6),('no',7),('finish',8),('go',13),('time',14)):P.cell(n,D,i)
for i in range(4):P.cell('gauge%d'%(4-i),D,15+i)
for i in range(10):P.put('q%d'%(i+1),*cell2d(U,i));P.put('d%d'%i,*cell2d(U,13+i))
for n,i in(('good',11),('bad',12),('points',23)):P.put(n,*cell2d(U,i))
for n,i in(('n2',0),('n1',1)):P.put(n,*cell2d(N,i))
P.save('quiz_sheet','quiz_art.gd',512,'work/b22/assets.py')
b=lambda n,s,c=False:bg(n,*['data/minidata/bg/%s.%s'%(s,e) for e in('NSCR','NCGR','NCLR')],c)
b('quiz_up','00UpBg00');b('quiz_low','00DwBg00');b('quiz_box','00DwBg01',True);b('quiz_three','10UpBg00');b('quiz_end','20UpBg00');b('quiz_foot','20DwBg00')
im=b('quiz_ask','10UpBg10');im=im.convert('RGB');im.paste(im.getpixel((60,60)),(9,50,48,66));im.save(O+'en/quiz_page.png',optimize=True) # without the Japanese number line
# questions and pictures
r,x=overlay(4);G=lambda a,n:x[a-r:a-r+n].split(b'\0')[0].decode('cp932');names=[];out=[]
def flow(s,w):
 rows=[]
 for part in s.split('\n'):
  while len(part)>w:
   cut=w if part[w]==' ' or part[w-1] in ' ' or ' ' not in part[:w] else w;rows.append(part[:cut].strip());part=part[cut:].lstrip()
  rows.append(part.strip())
 # a word cut at the edge of the page is put back together
 return rows
for q,p,A in(((0x2267660,0x56),(0x226520c,14),((0x226697c,32),(0x226633c,32),(0x2266fbc,34))),((0x226872c,0x7c),None,((0x2265914,26),(0x22654c8,22),(0x2265e28,26)))):
 c=[]
 for k in range(50):
  n=G(p[0]+k*p[1],p[1]) if p else ''
  if n and n not in names:names.append(n)
  c.append(['\n'.join(flow(G(q[0]+k*q[1],q[1]),11 if n else 29)),names.index(n) if n else -1]+[G(a+k*m,m) for a,m in A])
 out.append(c)
S=lambda i:G(0x2264100+i*0x32,0x32)
com=['\n'.join(filter(None,(S(i*3),S(i*3+1),S(i*3+2)))) for i in range(8)]
from slips import quiz;out=quiz(out) # misspellings and cut words of the English text
open(O+'en/quiz.dat','wb').write(json.dumps(out,ensure_ascii=False,indent=0).encode('utf8'));json.dump(com,open('work/b22/comments.json','w'),indent=0)
sheet=Image.new('RGB',(448,384))
for i,n in enumerate(names):
 d=R.read('data/minidata/quest/%s.nbd'%n);u=lambda o:d[o]|d[o+1]<<8;pal=[]
 for k in range(256):c=u(16+2*k);pal+=[(c>>s&31)*255//31 for s in(0,5,10)]
 im=Image.frombytes('P',(112,128),d[0x210:0x210+112*128]);im.putpalette(pal);sheet.paste(im.convert('RGB'),(i%4*112,i//4*128))
sheet.save(O+'en/quiz_pics.png',optimize=True);print(com);print([q[0] for q in out[0] if q[1]>=0][:12]);print([l for c in out for q in c for l in q[0].split('\n') if len(l)>(29 if q[1]<0 else 11)])
