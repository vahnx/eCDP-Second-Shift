# Contact sheet of pictures: sheet.py out.png file...
import sys
from PIL import Image
f=[Image.open(p).convert('RGB') for p in sys.argv[2:]]
w=sum(i.width for i in f);o=Image.new('RGB',(w,max(i.height for i in f)));x=0
for i in f:o.paste(i,(x,0));x+=i.width
o.save(sys.argv[1])
