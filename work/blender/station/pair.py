import sys
from PIL import Image
U='C:/Users/fishf/AppData/Roaming/Godot/app_userdata/Basket test/'
s=Image.new('RGB',(6*300,375),(0,160,160))
for i,n in enumerate(('pour_035','pour_100')):
    a=Image.open(f'ref/{n}.png').convert('RGB').crop((0,384,512,768)).resize((256,192),0);b=Image.open(U+f'best_{n}.png').convert('RGB');c=Image.open(U+f'raw_{n}.png').convert('RGBA')
    for j,q in enumerate((a,b,c)):q=q.crop((10,70,106,190)).resize((300,375),0);s.paste(q,((i*3+j)*300,0),q if j==2 else None)
s.save('../_q.png')
