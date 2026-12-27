import sys,glob,os
from PIL import Image,ImageDraw
d=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'shots'); n=sys.argv[1]; f=sorted(glob.glob(f'{d}/{n}_*.ppm'))
if f:
	c=min(6,len(f)); r=-(-len(f)//c); s=Image.new('RGB',(c*264,r*404),'#444'); w=ImageDraw.Draw(s)
	for i,p in enumerate(f): x,y=i%c*264+4,i//c*404; s.paste(Image.open(p),(x,y+14)); w.text((x,y+1),os.path.basename(p)[len(n)+1:-4],fill='white')
	s.save(f'{d}/{n}.png'); [os.remove(p) for p in f]; print(f'ds/shots/{n}.png',s.size)
