# Build 12 art for the burgers from local captures (work/b12/cap): c_ Cheeseburger, g_ Big Mac, y_ Teriyaki McBurger,
# o_ Filet-O-Fish, u_ shared. Safe to rerun: writes only outputs/source/en/{c,g,y,o,u}_*.png and work/b12/orig.
# Boxes are DS lower screen pixels, x0,y0,x1,y1. loose() prints the place of the finger inside each picture (grab).
from PIL import Image
C='work/b12/cap/';O='outputs/source/en/'
I=lambda n:Image.open(C+n+'.png').convert('RGB')
src=open('work/b9/assets.py',encoding='utf8').read()
exec(src[src.index('def fill('):src.index("L=(0,384,512,768)")]) # fill, span, keep, sprite
B=lambda *b:(b[0]*2,b[1]*2+384,b[2]*2,b[3]*2+384)
def patch(base,*pairs):
 base=(I(base) if isinstance(base,str) else base).copy()
 for s,b in pairs:s=I(s) if isinstance(s,str) else s;b=B(*b);base.paste(s.crop(b),b[:2])
 return base
def top(n): # upper screen without label and without the menu button of the player
 t=I(n).crop((0,0,512,384));t.paste(max(t.crop((156,22,352,72)).getcolors(9999))[1],(140,22,372,72));t.paste(t.getpixel((500,60)),(476,4,512,36));return t
def frame(im,name,t,bar=False):
 im=(I(im) if isinstance(im,str) else im).copy();im.paste(t,(0,0))
 if bar:im.paste(rail,(0,312))
 im.save(O+name+'.png');return im
def loose(cap,bg,box,name,finger,**k):
 sprite(I(cap) if isinstance(cap,str) else cap,I(bg) if isinstance(bg,str) else bg,B(*box),name,(round(finger[0]*2),round(finger[1]*2)+384),**k)
 if k.get('solid',True):keep(name)
 else:mend(name)
def mend(name): # close pinholes, where the item happens to have the colour of what lies behind it
 im=Image.open(O+name+'.png');p=im.load()
 for _ in range(3):
  a=[(x,y) for x in range(1,im.width-1) for y in range(1,im.height-1) if not p[x,y][3] and sum(p[x+i,y+j][3]>0 for i in(-1,0,1) for j in(-1,0,1))>=5]
  for x,y in a:p[x,y]=next(p[x+i,y+j] for i,j in((-1,0),(1,0),(0,-1),(0,1),(-1,-1),(1,1),(-1,1),(1,-1)) if p[x+i,y+j][3])
 im.save(O+name+'.png')
def film(name,caps,bg):
 for i,n in enumerate(caps):
  im=I(n)
  if ringed(im): # only the pink goes, so the paper in front of it stays
   a,b=im.load(),(I(bg) if isinstance(bg,str) else bg).load();x0,y0,x1,y1=B(86,56,170,138)
   for x in range(x0,x1):
    for y in range(y0,y1):
     if a[x,y][0]>110 and a[x,y][0]-a[x,y][1]>12 and a[x,y][2]-a[x,y][1]>8 or x>=184 and y<538 and min(a[x,y])>225:a[x,y]=b[x,y]
  im.crop((0,384,512,768)).save(O+name+str(i)+'.png')
def ringed(im): # the pink success ring in the middle of the screen
 c=im.crop(B(98,66,158,126)).get_flattened_data();return sum(p[0]>220 and 80<p[1]<190 and p[2]>150 and p[0]-p[1]>60 for p in c)>1500
F=lambda n,ids:[n+'_f%02d'%i for i in ids]
rail=Image.open(O+'right.png').convert('RGB').crop((0,312,512,384)) # the wordless bar of the fries
T={'rack':top('cb_first'),'toast':top('cb_toast'),'prep':top('cb_must'),'uhc':top('cb_meat'),'hlz':top('cb_w2')}
if __name__=='__main__':
 # ---- shared: bread cart, toaster, prep table
 frame('cb_bun','u_rack',T['rack']);bare=frame('cb_go1','u_toast',T['toast']);frame(bare,'u_go1',T['toast'],True)
 prep=frame('cb_box','u_prep',T['prep'])
 # ---- things held in the hand at the prep table
 slot={'must':(1,38,42,86),'ketch':(43,38,84,86),'onion':(136,66,172,95),146:(135,0,157,36),186:(175,0,197,36),226:(214,0,238,36)}
 def out(cap,far,s,name):return frame(patch(cap,(far,slot[s])),name,T['prep'])
 must=out('cb_must','cb_must_d1','must','c_1o');ketch=out('cb_ketch','cb_ketch_d1','ketch','c_2o');on=out('cb_onion','cb_onion_d1','onion','c_4o')
 loose('cb_must_d1',must,(86,25,240,190),'u_must',(190,125));loose('cb_ketch_d1',ketch,(86,25,240,190),'u_ketch',(190,125))
 loose('cb_onion_d1',on,(30,70,110,150),'u_shake',(60,130),solid=False)
 loose('cb_pick_d1','cb_pick',(40,95,80,125),'u_pick',(60,110));loose('cb_chee_d1','cb_chee',(35,90,85,130),'u_chee',(60,110))
 loose("bm_lett_d1","bm_lett",(40,95,82,130),"u_lett",(60,110))
 # ---- buns: raw in the hand, toasted in the hand
 for n,q,y in(('cb','c',43),('bm','g',149),('tb','y',93),('ff','o',43)):
  loose(n+'_bun_d1','cb_bun',(195,y-24,256,min(192,y+24)),q+'_bun',(226,y))
 for n,q,fx,fy in(('cb','c',56,110),('bm','g',90,120),('tb','y',130,110),('ff','o',80,130)):
  loose(n+'_lay_d1',n+'_go2',(fx-34,fy-24,fx+34,fy+28),q+'_bun2',(fx,fy))
 for n,q in(('cb','c'),('bm','g'),('tb','y'),('ff','o')):
  frame(n+'_go2',q+'_prep',T['prep']);frame(n+'_go2',q+'_go2',T['prep'],True)
 for n,q in(('cb','c'),('bm','g'),('tb','y')):frame(n+'_out',q+'_out',T['toast'])
 film('c_in',F('cb_toast',range(3)),bare);film('g_in',F('bm_toast',range(3)),bare)
 # ---- steamer
 frame('ff_lid','o_in',T['toast']);frame('ff_go1','o_go1',T['toast'],True);frame('ff_go1','o_lit',T['toast']);frame('ff_out','o_out',T['toast'])
 frame(patch('ff_out_d1',(bare,(176,118,228,170))),'o_open',T['toast'])
 # ---- prep table, one picture before each step; the names with o have the tool taken out of its place
 P=lambda im,n:frame(im,n,T['prep'])
 for i,n in enumerate(('must','ketch',None,'onion','pick','chee'),1):
  if n:P('cb_'+n,'c_%d'%i)
 heel=(133,118,177,164)
 P('bm_s1','g_1');out('bm_s1','bm_s2_d2',146,'g_1o');g2=P(patch('bm_o1',('bm_s1',heel)),'g_2');g2=P(patch(g2,('bm_s2_d2',slot[146])),'g_2o')
 P('bm_o1','g_3');P(patch('bm_o1',('cb_onion_d1',slot['onion'])),'g_3o')
 P(patch('bm_slide',('bm_o1',heel),('cb_onion_d1',slot['onion'])),'g_4o');P('bm_lett','g_6');P('bm_pick','g_7');P('bm_chee','g_8')
 P('tb_s1','y_1');y1=out('tb_s1','tb_s1_d1',186,'y_1o');P('tb_lett','y_2')
 P('ff_s1','o_1');o1=out('ff_s1','ff_s1_d3',226,'o_1o');P('ff_chee','o_2')
 loose('bm_s2',g2,(85,0,146,130),'g_sauce',(109,66),solid=False);loose('tb_s1_d1',y1,(90,0,152,170),'y_sauce',(120,85),solid=False);loose('ff_s1_d3',o1,(30,0,92,170),'o_sauce',(60,85),solid=False)
 loose('ff_chee_d1','ff_chee',(35,90,85,130),'o_chee',(60,110))
 film('c_on',F('cb_onion',range(5)),'cb_onion');film('g_on',F('bm_o1',range(5)),'bm_o1');film('g_om',F('bm_o2',range(5)),'bm_o1')
 for cap,q,x,y in(('cb_slide','c_box0',74,120),('cb_away','c_box1',184,120),('bm_slide','g_box0',128,132),('bm_away','g_box1',200,132),('tb_away','y_box1',204,128),('ff_away','o_box1',182,120)):
  loose(cap,prep,(x-70,y-32,min(256,x+72),y+32),q,(x,y))
 # ---- UHC table
 U=lambda im,n:frame(im,n,T['uhc']);red=(194,14,210,52);violet=(231,14,250,52)
 none={}
 for n,q,k in(('cb','c',7),('bm','g',9),('tb','y',5)):
  U(n+'_tray',q+'_%d'%k);U(n+'_meat',q+'_%d'%(k+1));U(patch(n+'_meat',(n+'_meat_d1',red)),q+'_%do'%(k+1));none[q]=U(patch(n+'_tray',(n+'_meat_d1',red)),q+'_%do'%(k+2))
 loose('cb_meat_d1',Image.open(O+'c_8o.png').convert('RGB'),(165,65,220,165),'u_tongs',(190,130),solid=False)
 loose('cb_put',none['c'],(76,30,144,150),'u_meat',(110,93),solid=False);loose('bm_put',none['g'],(76,30,144,150),'g_meat',(110,93),solid=False);loose('tb_dip',none['y'],(121,30,189,150),'y_meat',(155,93),solid=False)
 U('cb_heel','c_11');c11=U(patch('cb_heel',('cb_wrap',(96,112,150,164))),'c_11o');U('cb_wrap','c_12')
 U(patch(none['g'],('bm_club',(68,104,120,152))),'g_12o');U('bm_club','g_13');g13=U(patch('bm_club',('bm_club_d2',(15,104,110,152))),'g_13o');loose('bm_club_d2',g13,(120,145,180,190),'g_club',(150,170))
 U('bm_crown','g_14');g14=U(patch('bm_crown',('bm_wrap',(15,104,66,152))),'g_14o');U('bm_wrap','g_15')
 U('tb_take','y_8');y8=U(patch('tb_take',('tb_take_d2',violet)),'y_8o');y9=U(patch('tb_tray',('tb_take_d2',violet)),'y_9o')
 loose('tb_take_d2',y8,(108,85,155,190),'y_tongs',(130,160),solid=False);loose('tb_drag',y9,(155,65,225,180),'y_drag',(192,127),solid=False);loose('tb_put',y9,(138,70,208,190),'y_meat2',(173,127),solid=False)
 film('y_shake',F('tb_drag',range(5)),y9)
 U('tb_heel','y_10');y10=U(patch('tb_heel_d1',('tb_heel',(124,80,180,134))),'y_10o');U('tb_wrap','y_11')
 # ---- buns turning over: the first picture lies flat, the last is nearly upside down
 def turns(q,bg,start,caps):
  loose(start[0],bg,start[1],q+'0',start[2])
  for i,(n,x,y) in enumerate(caps,1):loose(n,bg,(max(0,x-26),y-26,x+26,min(192,y+26)),q+'%d'%i,(x,y))
 turns('c_heel',c11,('cb_heel',(98,126,144,162),(124,144)),[('cb_heel_d%d'%i,x,150) for i,x in((1,116),(2,106),(3,96),(4,87))])
 turns('g_crown',g14,('bm_crown',(20,108,66,150),(41,134)),[('bm_crown_d%d'%i,x,150) for i,x in((1,53),(2,63),(3,73),(4,83))])
 turns('y_heel',y10,('tb_heel_d1',(124,82,178,134),(150,108)),[('tb_heel_d%d'%i,150,y) for i,y in((2,114),(3,120),(4,126),(5,132),(6,138))])
 # ---- second UHC and HLZ
 H=lambda im,n:frame(im,n,T['hlz']);clip=(143,102,172,144)
 u=U(patch('ff_away2',(patch('cb_w1',('cb_w1_d2',(10,104,130,162))),(0,100,150,176))),'o_uhc');loose('ff_away2',u,(4,102,150,168),'o_box2',(74,136))
 H('ff_tray','o_5');H('ff_meat','o_6');o6=H(patch('ff_meat',('ff_meat_d1',clip)),'o_6o');o7=H(patch('ff_tray',('ff_meat_d1',clip)),'o_7o')
 loose('ff_meat_d1',o6,(178,60,228,150),'o_tongs',(200,110),solid=False);loose('ff_put',o7,(120,60,190,170),'o_fish',(155,119),solid=False);keep('o_fish')
 H('ff_heel','o_8');o8=H(patch('ff_heel',('ff_wrap',(96,112,150,164))),'o_8o');H('ff_wrap','o_9')
 turns('o_heel',o8,('ff_heel',(98,126,144,162),(124,144)),[('ff_heel_d%d'%i,x,150) for i,x in((1,116),(2,106),(3,96),(4,87))])
 # ---- wrapping and sending
 for n,q,w,x,y in(('cb','c','w1',70,138),('bm','g','w1',86,133),('tb','y','w1',70,138),('ff','o','w2',70,138)):
  bg=patch(n+'_'+w,(n+'_'+w+('_d2' if w=='w1' else '_f00'),(10,102,130,164)));loose(n+'_'+w,bg,(x-40,104,x+40,164),q+'_pack',(x,y))
  if n!='ff':U(bg,q+'_uhc2');film(q+'_wr',F(n+'_wrap',range(12 if n!='bm' else 6)),bg)
  else:film(q+'_wr',F(n+'_wrap',range(12)),bg)
  H(patch(n+'_w2',(n+'_w2_f00',(4,102,128,170))),q+'_hlz');H(n+'_w2_f00',q+'_end')
 # ---- menu and cards, before translation
 for n,q in(('cb','c'),('bm','g'),('tb','y'),('ff','o')):
  for a,b in[(n+'_menu',q+'_choice')]+[(n+'_k%d'%i,q+'_card%d'%i) for i in range(5)]:
   im=I(a);muf=Image.open('work/b8/orig/'+('choice_muf' if a.endswith('menu') else 'mc4')+'.png').convert('RGB');im.paste(muf.crop((470,0,512,40)),(470,0));im.save('work/b12/orig/'+b+'.png')
