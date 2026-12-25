import sys
from PIL import Image
n=sys.argv[1:];o=Image.new('RGB',(len(n)*390,576))
for i,x in enumerate(n):o.paste(Image.open('work/b18/ref/%s.png'%x).convert('RGB').resize((384,576)),(i*390,0))
o.save('work/b18/c1.png')
