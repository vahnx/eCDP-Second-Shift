# sheet.py folder out.png scale name...   several shots side by side
import sys
from PIL import Image
d,out,k=sys.argv[1],sys.argv[2],float(sys.argv[3]);n=sys.argv[4:];w,h=int(256*k),int(384*k);c=max(1,int(2000//(w+3)));o=Image.new('RGB',(min(c,len(n))*(w+3),((len(n)-1)//c+1)*(h+3)),'white')
for i,a in enumerate(n):o.paste(Image.open('%s/%s.png'%(d,a)).convert('RGB').resize((w,h)),(i%c*(w+3),i//c*(h+3)))
o.save(out)
