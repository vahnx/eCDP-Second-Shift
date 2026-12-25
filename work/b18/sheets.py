# Contact sheets of work/b18/shots:  python work/b18/sheets.py
from PIL import Image
import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
def sheet(ns,out,cols,s):
    ims=[Image.open(n if '/' in n else 'shots/'+n+'.png').convert('RGB').resize(s,Image.LANCZOS) for n in ns];r=-(-len(ims)//cols)
    o=Image.new('RGB',(cols*(s[0]+3),r*(s[1]+3)),'red')
    for i,m in enumerate(ims):o.paste(m,(i%cols*(s[0]+3),i//cols*(s[1]+3)))
    o.save(out)
L='en zh zh-TW hi es ar fr bn pt ru ur id de ja ko it tr pl'.split()
S='tile list0 list1 start00 q00_0 q03_3 q08_7 right finish result2 result10'.split()
for k in range(3):sheet([l+'_'+x for l in L[k*6:k*6+6] for x in S],'l%d.png'%k,11,(176,264))
sheet(['st8.png'.join(['./','']),'en_start00','ref/P8_6.png','en_q08_7','ref/G0.png','en_finish','ref/H0.png','en_result2','ref/x1.png','en_tile','ref/L1.png','en_list0'],'cmp.png',6,(256,384))
