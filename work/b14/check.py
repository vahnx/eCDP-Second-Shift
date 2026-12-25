# Contact sheets of the new pictures: work/b14/a.png (screens, answer cards) and a2.png (procedure cards)
from PIL import Image
S=Image.new('RGB',(1540,1560),(255,0,255));O='outputs/source/'
def p(n,l='en'):return Image.open(O+l+'/'+n+'.png').convert('RGBA')
for i,n in enumerate(['v_talk','v_order','v_left','v_right','v_three','v_driver','v_man']):
 im=p(n);x=(i%3)*514;yy=(i//3)*386;S.paste(im,(x,yy),im)
for l,yy in(('en',1160),('fr',1290),('ja',1420)):
 for i in range(11):
  im=p('v_card%d'%i,l);S.paste(im,(i*139,yy),im)
S.save('work/b14/a.png');S=Image.new('RGB',(1540,1560));k=0
for l in('en','fr','ja'):
 for n in('v_fc_choice','v_fc_card0','v_fc_card1','v_fc_card2','v_fc_card3','v_fc_card4'):S.paste(p(n,l).resize((256,384)),(k%6*257,k//6*386));k+=1
for i,(n,l) in enumerate((('v_dt_card4','en'),('v_dt_card4','fr'),('v_dt_card4','ja'),('v_dt_choice','en'),('v_dt_choice','fr'),('v_dt_card0','fr'))):S.paste(p(n,l).resize((256,384)),(i*257,1160))
S.save('work/b14/a2.png')
