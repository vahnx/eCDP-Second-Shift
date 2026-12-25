from PIL import Image,ImageChops
C='work/b8/cap/'
I=lambda n:Image.open(n if '/' in n else C+n+'.png').convert('RGB')
def d(a,b,box=None):
 x=ImageChops.difference(I(a),I(b)).convert('L').point(lambda v:255 if v>12 else 0)
 return x.crop(box).getbbox() if box else x.getbbox()
print('top same',d('N_0','N_C',(0,0,512,384)),d('N_0','N_4',(0,0,512,384)),d('N_F','work/b3/J_placed.png',(0,0,512,384)))
for a,b in(('N_0','M_a05'),('N_0','M_a13'),('N_0','M_a10'),('N_3','M_b03'),('N_F','work/b3/n9_g0.png'),('N_G','work/b3/n9_f1.png'),('N_G','N_F'),('N_D','N_C'),('N_D','Q_o09'),('Q_o06','Q_o09'),('N_E','O_e00'),('N_3','n8dummy') ):
 try:print(a,b,d(a,b))
 except Exception as e:print(a,b,'-')
W=Image.new('RGB',(1536,1160))
for i,n in enumerate(['work/b3/n8_s1.png','outputs/source/fr/study.png','outputs/source/en/study.png']):W.paste(I(n),(i*512,0))
for i,n in enumerate(['M_a05','M_a13','work/b3/n9_g0.png']):W.paste(I(n).crop((0,384,512,768)),(i*512,776))
W.save('work/b8/s1.png')
