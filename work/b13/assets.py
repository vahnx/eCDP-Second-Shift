# Build 13 art from local captures (work/b13/cap): q_ Quarter Pounder, d_ Double Quarter Pounder, z_ Egg McMuffin.
# Bread cart, toaster and buns are those of Build 12. Safe to rerun: writes only outputs/source/en/{q,d,z}_*.png and work/b13/orig.
# Boxes are DS lower screen pixels, x0,y0,x1,y1. loose() prints the place of the finger inside each picture (grab).
from PIL import Image
C='work/b13/cap/';O='outputs/source/en/'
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
T={'prep':top('qp_must'),'uhc':top('qp_tray'),'hlz':top('qp_w2')}
def turns(q,bg,caps):
 for i,(n,x,y,h) in enumerate(caps):loose(n,bg,(x-28,y-h,x+28,min(192,y+h)),q+str(i),(x,y))
if __name__=='__main__':
 P=lambda im,n:frame(im,n,T['prep']);U=lambda im,n:frame(im,n,T['uhc']);H=lambda im,n:frame(im,n,T['hlz'])
 # ---- prep table with the machines of the Quarter Pounders. Holes a tool leaves in its place:
 slot={'must':(1,38,42,86),'ketch':(43,38,84,86),'onion':(136,66,174,102)}
 prep=P('qp_box','q_prep')
 for n,q in(('qp','q'),('dq','d')):
  box=(72,104,180,156)
  if q=='q':frame('qp_go2','q_lay',T['prep']);frame('qp_go2','q_go2',T['prep'],True)
  else:frame('dq_go2','d_lay',T['prep']);frame('dq_go2','d_go2',T['prep'],True)
  P(n+'_must',q+'_1');P(patch(n+'_must',(n+'_must_d1',slot['must'])),q+'_1o')
  P(n+'_ketch',q+'_2');P(patch(n+'_ketch',(n+'_ketch_d1',slot['ketch'])),q+'_2o')
  P(n+'_onion' if q=='d' else 'qp_onion',q+'_3');on=P(patch(n+'_onion',(n+'_onion_d1',slot['onion'])),q+'_3o')
  P(patch(n+'_slide',(n+'_onion_d1',slot['onion'])),q+'_4o')
  loose(n+'_slide',prep,(66,100,190,164),q+'_box0',(128,132))
  P(n+'_pick',q+'_5');P(n+'_chee',q+'_6')
  loose(n+'_away',prep,(140,100,256,164),q+'_box1',(200,132))
  # ---- UHC table
  U(n+'_tray',q+'_7');U(n+'_meat',q+'_8');tong=(194,14,210,52)
  U(patch(n+'_meat',(n+'_meat_d1',tong)),q+'_8o');none=U(patch(n+'_tray',(n+'_meat_d1',tong)),q+'_9o')
  loose(n+'_put',none,(30,30,98,150),q+'_meat',(64,93),solid=False)
  far=(130,60,230,175)
  c2=n+'_chee2';U(c2,q+'_10');c2o=U(patch(c2+'_d1',(c2,far)),q+'_10o')
  if q=='d':
   clean=U(patch('dq_put2_d1',('dq_put2',(150,75,225,172))),'d_11o');U('dq_put2','d_11');loose('dq_put2_d1','dq_put2',(150,75,225,172),'d_meat2',(190,140),solid=False)
  U(n+'_heel',q+'_12');h=U(patch(n+'_heel_d6',(n+'_heel',(10,155,110,192))),q+'_12o');U(n+'_wrap',q+'_13')
  # ---- closing the box and sending it
  bg=patch(n+'_w1',(n+'_w2',(0,0,0,0)),(n+'_w1_d1',(8,102,100,160)));U(bg,q+'_uhc2');film(q+'_wr',F(n+'_wrap',range(1,8)),bg)
  loose(n+'_w1',bg,(4,100,90,164),q+'_pack',(40,133))
  H(patch(n+'_w2',(n+'_w2_f00',(4,102,128,170))),q+'_hlz');H(n+'_w2_f00',q+'_end')
 film('q_on',F('qp_onion',range(1,5)),'qp_onion');film('d_on',F('dq_onion2',range(1,5)),'dq_onion')
 loose('qp_onion_d1',Image.open(O+'q_3o.png').convert('RGB'),(175,90,225,176),'q_tong',(200,150),solid=False)
 sprite(I('qp_chee_d1'),I('qp_chee'),B(20,90,105,130),'q_chee',(120,604));loose('qp_chee2_d1','qp_chee2',(140,130,200,170),'q_slice',(170,150))
 turns('q_heel',Image.open(O+'q_12o.png').convert('RGB'),[('qp_heel_d%d'%i,x,168,17) for i,x in((1,98),(2,88),(3,78),(4,68),(5,58),(6,48))])
 # ---- Egg McMuffin
 T['e1']=top('em_paper');T['e2']=top('em_copen');A=lambda im,n:frame(im,n,T['e1']);Z=lambda im,n:frame(im,n,T['e2'])
 hold=(216,38,232,60)
 A('em_paper','z_1');A('em_tray','z_2');A('em_muf','z_3');A('em_shut','z_4');A('em_chee','z_5');A('em_eopen','z_6');A('em_egg','z_7')
 A(patch('em_egg',('em_egg_d1',hold)),'z_7o');e9=A(patch('em_eopen',('em_egg_d1',hold)),'z_9o')
 loose('em_muf_d1','em_muf',(30,125,90,175),'z_muf',(60,150));loose('em_chee_d1','em_chee',(155,115,205,145),'z_chee',(180,130))
 loose('em_egg_d1',patch('em_egg',('em_egg_d1',hold)),(170,95,212,160),'z_fork',(190,150),solid=False);loose('em_put',e9,(130,30,170,102),'z_egg',(154,93),solid=False)
 loose('em_away','em_paper',(4,116,144,176),'z_box',(74,134))
 Z('em_copen','z_10');free=Z(patch('em_copen',('em_crown',(146,85,200,154))),'z_10o');Z('em_cb','z_11');Z(patch('em_cb',('em_crown',(146,85,200,154))),'z_11o')
 loose('em_cb','em_crown',(145,85,170,156),'z_rest',(161,140),solid=False);loose('em_cb_d1',patch('em_cb',('em_crown',(146,85,200,154))),(172,95,208,162),'z_tongs',(190,150),solid=False)
 loose('em_cput',free,(85,60,130,132),'z_cbac',(107,117),solid=False)
 Z('em_crown','z_14');z14=Z(patch('em_turn_d1',('em_crown',(150,85,205,150))),'z_14o');Z('em_wrap','z_15')
 turns('z_top',z14,[('em_turn_d%d'%i,170,y,20) for i,y in enumerate((108,114,120,126,132,138),1)])
 bg=patch('em_send',('em_send_d1',(30,110,112,176)));Z(bg,'z_hlz');film('z_wr',F('em_wrap',range(1,12)),bg);loose('em_send',bg,(40,100,110,172),'z_pack',(74,142))
 Z('em_send_f00','z_end')
 # ---- menu and cards, before translation
 for n,q in(('qp','q'),('dq','d'),('em','z')):
  for a,b in[(n+'_menu',q+'_choice')]+[(n+'_k%d'%i,q+'_card%d'%i) for i in range(5)]:
   im=I(a);muf=Image.open('work/b8/orig/'+('choice_muf' if a.endswith('menu') else 'mc4')+'.png').convert('RGB');im.paste(muf.crop((470,0,512,40)),(470,0));im.save('work/b13/orig/'+b+'.png')
