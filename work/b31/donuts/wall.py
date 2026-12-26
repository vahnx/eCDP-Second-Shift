# Puts the pictures of all steps on sheets of eight: shots/wall_N.png
from pathlib import Path
from PIL import Image
S=Path('work/b31/donuts/shots'); f=sorted(S.glob('[ab]_*.png'))
for o in S.glob('wall_*.png'): o.unlink()
for n in range(0,len(f),8):
    w=Image.new('RGB',(4*400,2*600))
    for k,p in enumerate(f[n:n+8]): w.paste(Image.open(p).convert('RGB').resize((396,594)),((k%4)*400,(k//4)*600))
    w.save(S/f'wall_{n//8}.png')
print(len(f),'pictures')
