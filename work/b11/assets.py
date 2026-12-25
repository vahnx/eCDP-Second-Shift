# Build 11 art for Canadian Bacon (b_) and Fish Portions (p_) from local captures (work/b11/cap). Safe to rerun:
# writes only outputs/source/en/{b,p}_*.png and work/b11/orig. Boxes are DS lower screen pixels, x0,y0,x1,y1.
# loose() prints where the finger was inside each picture; act.gd uses that as "grab".
from PIL import Image
C='work/b11/cap/';O='outputs/source/en/'
I=lambda n:Image.open(C+n+'.png').convert('RGB')
OUT=lambda n:Image.open(O+n+'.png').convert('RGB')
src=open('work/b9/assets.py',encoding='utf8').read()
exec(src[src.index('def fill('):src.index("L=(0,384,512,768)")]) # fill, span, keep, sprite
L=(0,384,512,768)
B=lambda *b:(b[0]*2,b[1]*2+384,b[2]*2,b[3]*2+384)
def patch(base,*pairs):
 base=base.copy()
 for s,b in pairs:s=I(s) if isinstance(s,str) else s;b=B(*b);base.paste(s.crop(b),b[:2])
 return base
def top(n): # upper screen without label and without the menu button of the player
 t=I(n).crop((0,0,512,384));t.paste(max(t.crop((156,22,352,72)).getcolors(9999))[1],(156,22,352,72));t.paste(t.getpixel((500,60)),(476,4,512,36));return t
def frame(im,name,t):im=im.copy();im.paste(t,(0,0));im.save(O+name+'.png');return im
def film(name,caps):
 for i,n in enumerate(caps):I(n).crop(L).save(O+name+str(i)+'.png')
def loose(cap,bg,box,name,finger,**k):
 sprite(I(cap),bg,B(*box),name,(finger[0]*2,finger[1]*2+384),**k)
 if k.get('solid',True):keep(name)
F=lambda n,ids:[n+'_f%02d'%i for i in ids]
# ---- Canadian Bacon
egg,hlz=top('bacon_tray'),top('bacon_shelf');f=lambda im,n:frame(im,n,egg)
f(I('bacon_tray'),'b_0');bag=f(I('bacon_box'),'b_1')
pile=(138,104,200,134);grill=(70,70,190,102);tools=(0,72,76,124)
none=patch(I('bacon_t1'),('bacon_tray',grill)) # tray down, nothing on the grill
f(patch(I('bacon_s1'),('bacon_s2',pile)),'b_2') # the pile behind the slice in the hand
f(patch(I('bacon_s2'),('bacon_s3',pile)),'b_3');f(patch(I('bacon_s3'),('bacon_t1',pile)),'b_4')
raw=f(I('bacon_t1'),'b_5');bare=patch(raw,('bacon_c1',tools));f(bare,'b_6')
done=I('bacon_c1');slots=[(142,72,190,102),(108,72,142,102),(70,72,108,102)]
f(patch(bare,(done,slots[0])),'b_7');f(patch(bare,(done,slots[0]),(done,slots[1])),'b_8')
cooked=f(patch(bare,*((done,s) for s in slots)),'b_9')
off=patch(none,('bacon_c1',tools));two=I('bacon_c2');three=I('bacon_c3')
b10=f(patch(off,(two,(70,72,143,102))),'b_10');f(patch(off,(three,(70,72,120,102))),'b_11');f(off,'b_12')
f(patch(none,('bacon_put_d2',(90,124,166,154))),'b_13')
film('b_flip0',F('bacon_T1',range(7)));film('b_flip1',F('bacon_T2',range(7)));film('b_flip2',F('bacon_T3',range(4)))
film('b_pile0',F('bacon_C1',range(8)));film('b_pile1',F('bacon_C2',range(8)));film('b_pile2',F('bacon_C3',range(4)))
loose('bacon_t1',none,slots[0],'b_raw',(156,84));loose('bacon_t1_d1',bare,(60,90,256,160),'b_turn',(150,130),solid=False)
loose('bacon_c1_d1',cooked,(60,90,256,175),'b_turn2',(210,130),solid=False);loose('bacon_put_d1',off,(60,60,256,130),'b_stack',(180,100),solid=False)
loose('bacon_carry_d3',I('bacon_tray'),(20,70,210,120),'b_tray',(200,100))
for i,n in enumerate(F('bacon_s3',(0,2,4,6))):sprite(I(n),raw,B(90,20,160,60),'b_n%d'%(4-i),(246,474))
shut=I('bacon_timer');shelf=patch(shut,('bacon_shelf',(60,40,103,95)));frame(shelf,'b_uhc',hlz)
loose('bacon_shelf',shelf,(100,40,160,150),'b_box',(128,148));frame(shut,'b_uhc2',hlz);frame(patch(shut,('bacon_timer_f02',(60,52,120,62))),'b_end',hlz)
# ---- Fish Portions
frz,fry,uhc=top('fish_a1'),top('fish_drop'),top('fish_shelf')
rail=OUT('right').crop((0,312,512,384)) # the wordless bar of the fries
z=lambda im,n:frame(im,n,frz);y=lambda im,n:frame(im,n,fry)
def bar(im,n,t):t=t.copy();t.paste(rail,(0,312));return frame(im,n,t)
for i in(1,2,3):z(I('fish_a%d'%i),'p_%d'%i)
bar(I('fish_out'),'p_4',frz);clear=patch(I('fish_out_d1'),('fish_out_d2',(47,50,85,145)));bar(clear,'p_5',frz);z(clear,'p_16')
vat=patch(I('fish_drain_f05'),('fish_drop',(100,40,190,150)));y(vat,'p_6');bar(vat,'p_back',fry)
y(I('fish_on'),'p_7')
ff=I('fish_ff').copy();ff.paste(OUT('h_timer').crop((420,384,512,464)),(420,384));bar(ff,'p_ff',fry)
fg=I('fish_ff').copy();fg.paste(OUT('h_ff').crop((420,384,512,464)),(420,384));y(fg,'p_clock');y(I('fish_off'),'p_8');y(I('fish_lift'),'p_9')
low=(126,115,190,142)
for i,n in enumerate(F('fish_drop',(1,2,3,5))):I(n).crop(B(*low)).save(O+'p_bub%d.png'%i)
tongs=(80,118,180,140);hung=patch(I('fish_p1'),('fish_out',tongs));z(hung,'p_10')
z(patch(hung,('fish_q2',(88,72,150,130))),'p_11');z(patch(hung,('fish_q3',(88,70,150,130))),'p_12')
go=I('fish_go');bar(go,'p_14',frz);tray3=(82,44,150,130)
z(patch(go,(hung,(82,44,150,130)),('fish_q3',(88,70,150,130))),'p_13')
bar(patch(clear,(go,tray3)),'p_15',frz)
loose('fish_a1_d1',I('fish_a1'),(110,90,170,133),'p_raw',(140,120));loose('fish_out_d1',clear,(20,40,110,150),'p_full',(60,90),solid=False)
loose('fish_drop_d1',vat,(140,30,240,150),'p_full2',(190,80),solid=False);loose('fish_back_d1',vat,(150,30,250,150),'p_fried',(200,96),solid=False)
loose('fish_hang_d1',clear,(20,30,82,150),'p_fried2',(60,90),solid=False);loose('fish_go_d1',patch(clear,(go,tray3)),(20,30,82,150),'p_empty',(60,80),solid=False)
loose('fish_rack_d1',vat,(140,30,240,150),'p_empty2',(190,85),solid=False)
for i in range(3):sprite(I('fish_drain_f%02d'%i),vat,B(120,40,215,150),'p_drip%d'%i,(320,644),solid=False)
sprite(I('fish_p1'),hung,B(*tongs),'p_tongs0',(300,640));loose('fish_p1_d1',hung,(40,60,190,125),'p_tongs',(110,100),solid=False)
loose('fish_q1_d1',hung,(54,60,190,125),'p_grip',(120,90),solid=False)
down=I('fish_timer');shelf=patch(down,('fish_away_d2',(100,0,152,75)));frame(shelf,'p_uhc',uhc)
loose('fish_shelf',shelf,(95,15,160,140),'p_box',(128,128));frame(down,'p_uhc2',uhc);frame(patch(down,('fish_timer_f02',(60,27,150,36))),'p_end',uhc)
# ---- menu and cards, before translation
for a,b in [('bacon_menu','b_choice'),('fish_menu','p_choice')]+[('bacon_k%d'%i,'b_card%d'%i) for i in range(4)]+[('fish_k%d'%i,'p_card%d'%i) for i in range(5)]:
 im=I(a);muf=Image.open('work/b8/orig/'+('choice_muf' if a.endswith('menu') else 'mc4')+'.png').convert('RGB');im.paste(muf.crop((470,0,512,40)),(470,0));im.save('work/b11/orig/'+b+'.png')
