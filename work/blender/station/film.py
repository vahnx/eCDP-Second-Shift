import sys
from PIL import Image
U='C:/Users/fishf/AppData/Roaming/Godot/app_userdata/Basket test/'
L=[0,4,8,12,16,20,30,60,90];s=Image.new('RGB',(9*200,3*230))
for i,f in enumerate(L):
    for j,p in enumerate((f'../../cap/pour_{max(0,f-4):03d}.png',U+f'l/f_{f:03d}.png',U+f'r/f_{f:03d}.png')):
        s.paste(Image.open(p).convert('RGB').crop((0,524,200,754)),(i*200,j*230))
s.save('../_p.png')
