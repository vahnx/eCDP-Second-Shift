import os
from PIL import Image,ImageDraw
import glob
U=[d for d in glob.glob('C:/Users/fishf/AppData/Roaming/Godot/app_userdata/*/look')][0]
L=["freezer","rack","slide","vat","lower","fast","resume","lift","drain","transfer","tray","tip","dump","returning","hang","right","arches","mix","bag1","filled1","bag2","filled2","bag3","filled3","fries_end"]
S=Image.new('RGB',(7*262,8*202),(0,120,120));g=ImageDraw.Draw(S)
for i,n in enumerate(L):
    for j,p in enumerate((f'game/en/{"full" if n=="rack" else n}.png',f'{U}/{n}.png')):
        x,y=i%7*262,(i//7*2+j)*202;S.paste(Image.open(p).convert('RGB').crop((0,384,512,768)).resize((256,192),0),(x,y+10));g.text((x,y),n+(' original' if j==0 else ' ours'))
S.save('_c.png');print(U)
