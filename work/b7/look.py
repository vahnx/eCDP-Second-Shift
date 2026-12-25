from PIL import Image,ImageChops
S='work/b3/'
I=lambda n:Image.open(S+n+'.png').convert('RGB').crop((0,384,512,768))
B={'soc':(380,232,512,384),'wc':(14,16,94,96),'out':(420,16,502,96)}
src={'lobby':('y_lobby','lot1',{'wc':'front','out':'front','soc':'sign'}),'wc':('y_wc','lotwc',{'out':'sign','soc':'mirror'}),'out':('y_out','lotout',{'out':'lot','soc':'glass'})}
spots={'lobby':dict(door='m_l1',**{k:'o_lot1_'+k for k in('chair','front','sign','station','table1')}),'wc':dict(can='m_w1',**{k:'o_lotwc_'+k for k in('sink','roll','sign','toilet','urinal')}),'out':dict(door='m_o1',**{k:'o_lotout_'+k for k in('bin','lot','shed','walk','glass')})}
W=Image.new('RGB',(1560,1180),(90,200,90))
C={}
for k,(n,(a,s,fx)) in enumerate(src.items()):
  im=I(a).copy()
  for b,v in fx.items():im.paste(I(f'o_{s}_{v}').crop(B[b]),B[b][:2])
  C[n]=im;W.paste(im,(k*520,0))
  for sp,f in spots[n].items():print(n,sp,ImageChops.difference(im,I(f)).getbbox())
  im.save(f'work/b7/clear_{n}.png')
for i in range(9):W.paste(I('ring%d'%i).crop((150,20,410,220)),((i%6)*260,390+(i//6)*205))
W.paste(I('o_lot1_sign').crop((0,0,512,150)),(780,600));W.paste(I('o_lot1_chair').crop((0,0,512,150)),(1040-0,760))
W.paste(Image.open(S+'v_04.png').convert('RGB').crop((0,384,512,768)),(0,800))
W.save(S+'s3.png')
