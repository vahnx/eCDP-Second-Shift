# Which answer row is right? python work/b18/read.py <screenshot> <category>: compares with our own pictures of all ten questions.
import sys
from PIL import Image,ImageChops,ImageStat
Y=[384+2*y for y in(38,78,118,158)]
d=lambda a,b:sum(ImageStat.Stat(ImageChops.difference(a,b)).mean)
row=lambda i,r:i.crop((110,Y[r]-14,420,Y[r]+14));card=lambda i:i.crop((110,40,480,280))
s=Image.open(sys.argv[1]).convert('RGB');best=min((d(card(s),card(i)),q,i) for q in range(10) for i in[Image.open('work/b18/shots/en_q%02d_%d.png'%(int(sys.argv[2]),q)).convert('RGB')])
rows=sorted((d(row(s,r),row(best[2],0)),r) for r in range(4));print(rows[0][1],best[1],round(best[0],2),round(rows[0][0],2),round(rows[1][0],2))
