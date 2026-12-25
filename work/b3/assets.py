# Build 03 asset extraction from local reference captures. Safe to rerun: only writes the files listed here.
from PIL import Image,ImageChops
S='work/b3/';O='outputs/source/en/'
I=lambda n:Image.open(S+n+'.png').convert('RGB')
def sprite(a,b,box,name=None,tol=10):
 a=a.crop(box);b=b.crop(box);o=Image.new('RGBA',a.size)
 pa,pb,po=a.load(),b.load(),o.load()
 for y in range(a.height):
  for x in range(a.width):
   if max(abs(i-j) for i,j in zip(pa[x,y],pb[x,y]))>tol:po[x,y]=pa[x,y]+(255,)
 bb=o.getbbox();
 if name:o.save(O+name+'.png');print(name,box,'content',bb)
 return o
def patch(base,src,box):base=base.copy();base.paste(src.crop(box),box[:2]);return base
fz=I('H_bag');oil=I('H_oil');tb=I('H_table')
top={'f':fz,'v':oil,'t':tb}
def frame(cap,station,name,fix=()):
 im=I(cap) if isinstance(cap,str) else cap
 im=patch(im,top[station],(0,0,512,384))
 for src,box in fix:im=patch(im,src,box)
 im.save(O+name+'.png');return im
bag=frame('H_bag','f','h_bag')
slide=Image.open(O+'slide.png').convert('RGB')
emptyf=I('H_loaded')
for y in range(490,662):emptyf.paste(emptyf.getpixel((300,y)),(100,y,262,y+1))
emptyf=patch(emptyf,fz,(0,0,512,384));emptyf.save(O+'h_freezer.png')
sprite(I('H_loaded'),emptyf,(100,490,262,662),'h_basket')
vat0=patch(oil,I('H_vat'),(256,384,512,768));vat0.save(O+'h_vat.png')
sprite(I('H_vat'),vat0,(0,510,140,710),'h_basket2')
frame('H_oil','v','h_oil');frame('H_timer','v','h_timer');frame('H_ff','v','h_ff');frame('H_alarm','v','h_alarm')
sprite(I('H_drained'),vat0,(330,500,480,700),'h_fried')
s1=I('H_s1');t1=I('K_t1');p1=I('K_p1');i1=I('K_i1')
for y in range(600,684):s1.paste(s1.getpixel((90,y)),(91,y,126,y+1))
table0=frame('H_table','t','h_table0',[(s1,(0,480,125,680))])
sprite(I('H_table'),table0,(0,470,130,680),'h_fried2')
s1=I('H_s1');light=I('H_table2');light=patch(light,table0,(0,470,130,680));frame(light,'t','h_table')
sprite(I('H_tipA'),table0,(90,490,300,740),'h_tip')
frame('H_s1','t','h_s1')
tray=I('H_tipped');frame(patch(tray,s1,(60,480,256,694)),'t','h_pile')
sprite(tray,s1,(110,520,240,696),'h_empty')
sprite(I('H_back'),vat0,(390,490,512,700),'h_empty2')
frame('H_hung','v','h_hung')
sprite(p1,s1,(60,600,125,710),'h_sleeve')
sprite(p1,t1,(180,690,232,768),'h_tongs')
gr=sprite(t1,p1,(70,590,150,700));gr.paste((0,0,0,0),(40,72,80,110));gr.save(O+'h_grip.png')
sprite(i1,I('K_r1'),(60,590,125,710),'h_full')
frame('K_r1','t','h_s2');frame('K_r2','t','h_s3');frame('K_r3','t','h_end0')
FX,FY=130,534
fin=sprite(I('K_r3'),I('K_i3'),(FX,FY,430,614));fin.paste((0,0,0,0),(FX and 340-FX,602-FY,280,80));fin.save(O+'finish_word.png');print('finish',fin.getbbox())
# fries end frame with FINISH! removed
e=I('r_end01');c=I('r_c3');end=e.copy();a=fin.load();pe=e.load();pc=c.load();po=end.load();m=0
for y in range(fin.height):
 for x in range(fin.width):
  if a[x,y][3] and max(abs(i-j) for i,j in zip(pe[x+FX,y+FY],a[x,y]))<24:po[x+FX,y+FY]=(tb if x+FX<250 else c).getpixel((x+FX,y+FY));m+=1
end=patch(end,tb,(0,0,512,384));end.save(O+'fries_end.png');print('fries_end replaced',m)
h=I('K_r3');k=I('K_i3');po=h.load();pk=k.load()
for y in range(fin.height):
 for x in range(fin.width):
  if a[x,y][3]:po[x+FX,y+FY]=pk[x+FX,y+FY]
frame(h,'t','h_end');import os;os.remove(O+'h_end0.png')
# result screen
bg=I('r_end06');q=I('res89')
res=patch(bg,q,(80,520,456,664));p=res.load()
for y0 in (520,600):
 for y in range(y0+12,y0+50):
  for x in range(180,336):
   if sum(p[x,y])<735:p[x,y]=(251,251,251)
res.save(O+'result.png')
L={'9':('res95',0),'5':('res95',1),'1':('res100',-1),'0':('res100',0),'7':('q0',1)}
B={'8':('res84',0),'4':('res84',1),'3':('r_end12',1),'5':('res85',1),'7':('res87',1),'9':('res89',1),'0':('res30',1)}
def cell(cap,i):x=204+36*i;return sprite(I(cap),bg,(x,172,x+36,244),tol=14)
pk={k:cell(*v) for k,v in L.items()};bl={k:cell(*v) for k,v in B.items()}
def tint(im,ref_a,ref_b):
 # map colours between the pink and blue versions of a glyph present in both
 pairs={}
 for x,y in zip(ref_a.get_flattened_data(),ref_b.get_flattened_data()):
  if x[3] and y[3]:pairs.setdefault(x[:3],[]).append(y[:3])
 keys=list(pairs);o=Image.new('RGBA',im.size);d=[]
 for x in list(im.get_flattened_data()):
  if not x[3]:d.append((0,0,0,0));continue
  k=min(keys,key=lambda k:sum((i-j)**2 for i,j in zip(k,x)));v=max(pairs[k],key=pairs[k].count);d.append(v+(255,))
 o.putdata(d);return o
def fitflip(im,op):
 bb=im.getbbox();o=Image.new('RGBA',im.size);o.paste(im.crop(bb).transpose(op),bb[:2]);return o
for D in (pk,bl):D['2']=fitflip(D['5'],Image.FLIP_LEFT_RIGHT);D['6']=fitflip(D['9'],Image.ROTATE_180)
for g in '834':pk[g]=tint(bl[g],bl['0'],pk['0'])
bl['1']=tint(pk['1'],pk['0'],bl['0'])
dg=Image.new('RGBA',(360,144))
for i in range(10):dg.paste(pk[str(i)],(36*i,0));dg.paste(bl[str(i)],(36*i,72))
dg.save(O+'digits.png')
sprite(I('q0'),bg,(150,196,350,292),'x',14);import os;os.remove(O+'x.png')
for n,cap in(('pass','q0'),('fail','res89')):
 o=sprite(I(cap),bg,(170,172,350,296),tol=14)
 for y in range(72):
  for x in range(105):o.putpixel((x,y),(0,0,0,0))
 o.save(O+n+'.png')
# menus and cards
patch(I('h_sel'),Image.open(O+'choice.png').convert('RGB'),(0,0,0,0)).save(O+'choice_hash.png')
for i in range(4):I('h_p%d'%i).save(O+'hc%d.png'%i)
I('h_p7').save(O+'hc4.png')
