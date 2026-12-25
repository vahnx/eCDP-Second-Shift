# sheet.py out.png columns name... : a contact sheet of screenshots, each name is <language>:<screen>
import sys,re,os
from PIL import Image
o,c,*N=sys.argv[1:];c=int(c);W=300;H=450;D=os.environ.get('SHOTS','work/b16/shots')+'/'
F={(m[1]+':'+m[2]):f for f in os.listdir(D) if (m:=re.match(r'([a-zA-Z-]+)_\d+_(.*)\.png',f))}
im=Image.new('RGB',(c*W,-(-len(N)//c)*H))
for i,n in enumerate(N):
 if n in F:im.paste(Image.open(D+F[n]).convert('RGB').resize((W,H),1),(i%c*W,i//c*H))
 else:print('no',n)
im.save(o)
