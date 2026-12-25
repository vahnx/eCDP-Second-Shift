# Build 08 list and muffin art from local reference captures (work/b8/cap, work/b3/n8_*, n9_*). Safe to rerun:
# writes only outputs/source/en/list*.png, outputs/source/en/m_*.png and work/b8/orig.
from PIL import Image,ImageDraw
C='work/b8/cap/';B='work/b3/';O='outputs/source/en/'
I=lambda n:Image.open(n+'.png').convert('RGB')
def rows(im,box,x):
 for y in range(box[1],box[3]):im.paste(im.getpixel((x,y)),(box[0],y,box[2],y+1))
# --- the list, lower screen only: wordless rows, both arrows on, bar without its knob
s=I(C+'L_1').crop((0,384,512,768));far=I(C+'L_knob').crop((0,384,512,768))
s.paste(far.crop((460,80,504,130)),(460,80))
for i in range(4):rows(s,(168,56+84*i,372,94+84*i),166)
s.save(O+'list.png')
k=I(C+'L_1').crop((465,470,497,504));m=Image.new('L',k.size,0);ImageDraw.Draw(m).ellipse((0,1,31,32),fill=255);k.putalpha(m);k.save(O+'list_knob.png')
I(B+'n8_a0').crop((462,424,502,462)).save(O+'list_top.png');I(C+'L_knob2').crop((462,704,502,742)).save(O+'list_end.png')
sel=Image.new('RGB',(392,4*128))
for i,n in enumerate(('n8_a3','n8_a2','n8_a1','n8_a0')):
 im=I(B+n);y=430+84*i;rows(im,(168,y+10,372,y+48),166);sel.paste(im.crop((76,y-46,468,y+82)),(0,128*i))
 if i:sel.paste(s.crop((76,y-46-384,336,y-10-384)),(0,128*i)) # words of the row above
 if i<3:sel.paste(s.crop((76,y+68-384,468,y+82-384)),(0,128*i+114))
sel.save(O+'list_sel.png')
# --- muffin scenes: the toaster picture stays on the upper screen, without its label
top=I(C+'N_0').crop((0,0,512,384));utop=I('work/b3/J_placed').crop((0,0,512,384))
for t in(top,utop):t.paste(max(t.crop((156,22,352,72)).getcolors(9999))[1],(156,22,352,72))
def frame(im,name,t=top):
 im=(I(im) if isinstance(im,str) else im).copy();im.paste(t,(0,0));im.save(O+name+'.png');return im
def patch(base,src,box):base=base.copy();base.paste((I(src) if isinstance(src,str) else src).crop(box),box[:2]);return base
for i in range(4):frame(C+'N_%d'%i,'m_%d'%i)
frame(C+'N_4','m_shut')
frame(C+'N_5','m_knob');low=frame(C+'N_7','m_low');frame(C+'N_8','m_tray');nine=frame(C+'N_9','m_tray2');mid=frame(C+'M_d13','m_mid')
toast=frame(C+'O_a18','m_toast');frame(C+'N_D','m_oiled');frame(C+'N_E','m_crown');frame(C+'O_e08','m_heel')
# the platen while it is being moved; numbers are positions of the pointer
for i in range(7):frame(C+'M_b%02d'%i,'m_a%d'%i)     # 588 to 684, raw muffins
# the closing flash, without the success ring over its right half: mirror the clean left half
fl=I(C+'N_4');half=I(C+'M_b07').crop((88,616,168,664));fl.paste(half,(88,616));fl.paste(half.transpose(Image.FLIP_LEFT_RIGHT),(200,616));fl.paste(half.crop((60,0,76,48)).resize((32,48),0),(168,616))
fl.paste(I(C+'N_4').crop((168,652,192,680)),(168,652));frame(fl,'m_in')
for i in range(1,7):frame(C+'M_c%02d'%i,'m_b%d'%i)    # 634 to 674, empty, upper slot
for i in range(1,7):frame(C+'M_d%02d'%i,'m_c%d'%i)    # 674 to 714, empty, lower slot
frame(C+'M_d07','m_in2')
for i,n in enumerate((14,13,12,11,10,9,8,7)):frame(C+'O_a%02d'%n,'m_d%d'%i) # 644 to 724, toasted
for i in range(1,8):frame(C+'O_e%02d'%i,'m_f%d'%i)    # heels flip onto the crowns
# --- loose parts
def fill(o,a):
 w,h=o.size;p=o.load();q=a.load();seen=set();st=[(x,y) for x in range(w) for y in(0,h-1)]+[(x,y) for y in range(h) for x in(0,w-1)]
 while st:
  x,y=st.pop()
  if (x,y) in seen or not(0<=x<w and 0<=y<h) or p[x,y][3]:continue
  seen.add((x,y));st+=[(x+1,y),(x-1,y),(x,y+1),(x,y-1)]
 for x in range(w):
  for y in range(h):
   if not p[x,y][3] and (x,y) not in seen:p[x,y]=q[x,y]+(255,)
def sprite(a,b,box,name,point=None,solid=True):
 a=(I(a) if isinstance(a,str) else a).crop(box);b=(I(b) if isinstance(b,str) else b).crop(box);o=Image.new('RGBA',a.size);pa,pb,po=a.load(),b.load(),o.load()
 for y in range(a.height):
  for x in range(a.width):
   if max(abs(i-j) for i,j in zip(pa[x,y],pb[x,y]))>12:po[x,y]=pa[x,y]+(255,)
 if solid:fill(o,a)
 bb=o.getbbox();o=o.crop(bb);o.save(O+name+'.png');at=(box[0]+bb[0],box[1]+bb[1])
 print(name,'at',at,'size',o.size,'grab',(point[0]-at[0],point[1]-at[1]) if point else '');return o,at
sprite(C+'M_a05',C+'N_0',(260,480,340,540),'m_bun')
sprite(C+'M_a10',C+'N_0',(140,470,380,620),'m_hands0');sprite(C+'M_a13',C+'N_0',(140,470,380,620),'m_hands1')
nob=patch(I(C+'N_C'),C+'Q_o09',(0,384,110,520));nob.crop((20,410,84,520)).save(O+'m_no_oil.png')
sprite(C+'Q_o01',nob,(60,384,200,560),'m_oil',(108,474))
sprite(C+'Q_o09',nob,(262,470,400,570),'m_oil2');sprite(C+'Q_o06',C+'Q_o09',(190,490,290,590),'m_mist',solid=False)
right=I(B+'n9_g0');left=I(C+'N_F');bg=left.copy();bg.paste(right.crop((0,384,330,768)),(0,384));frame(bg,'m_uhc',utop)
sprite(left,bg,(190,440,330,680),'m_box')
G=I(C+'N_G');frame(G,'m_uhc2',utop);frame(patch(G,B+'n9_f1',(40,494,140,522)),'m_end',utop)
for a,b in(('n8_m0','choice_muf'),('n8_m1','mc0'),('n8_m2','mc1'),('n8_m3','mc2'),('n8_m4','mc3'),('n8_m7','mc4')):I(B+a).save('work/b8/orig/'+b+'.png')
