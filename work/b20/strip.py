import sys
from PIL import Image
d=sys.argv[1];n=sys.argv[3:];s=1 if len(n)>6 else 1.5;w=int(256*s);h=int(384*s);o=Image.new('RGB',(len(n)*(w+4),h))
for i,k in enumerate(n):o.paste(Image.open(d+'/%s.png'%k).convert('RGB').resize((w,h)),(i*(w+4),0))
o.save(sys.argv[2])
