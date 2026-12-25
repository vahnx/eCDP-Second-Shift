# Build 20 art and text: the SOC Guide, straight from the supplied game's own files. Safe to rerun:  python work/b20/assets.py
import sys,json;sys.path[:0]=['work/b20']
from pack import *;from guide import guide
import math
G=guide(R)
clean=lambda s:s.replace('＆','&').replace('（','(').replace('）',')').replace('\u3000',' ').rstrip()
pics={};C=nds.Cells(R.read('data/soc_03_001.NCER'));out=[]
for c in G:
 its=[]
 for t in c['items']:
  ps=[]
  for p in t['pages']:
   e={'t':clean(p['text'])}
   if p['advice']:e['a']=[clean(a) for a in p['advice']]
   if p['film']:e['f']=clean(p['film']);e['id']=p['id']
   if p['flags']&1:
    n='soc/soc_gp%s.'%p['id'];im,_=nds.cell(C,0,nds.Tiles(R.read(n+'NCGR')),nds.palette(R.read(n+'NCLR')));k=im.tobytes()
    if k not in pics:pics[k]=(len(pics),im)
    e['p']=pics[k][0]
   ps.append(e)
  its.append({'title':clean(t['title']),'sub':clean(t['sub']),'pages':ps})
 out.append({'name':clean(c['name']),'items':its})
open(O+'en/soc.dat','w',encoding='utf8',newline='\n').write(json.dumps(out,ensure_ascii=False,indent=0).replace('tranfser','transfer').replace('autmatically','automatically'))
W=13;o=Image.new('RGBA',(W*96,math.ceil(len(pics)/W)*96))
for i,im in pics.values():o.paste(im,(i%W*96,i//W*96))
o.save(O+'en/soc_pics.png',optimize=True);print(len(pics),o.size)
A=std('soc_01');B=std('soc_02');D=std('soc_03');X=std('tit_03');P=Pack()
for n,a in(('back',0),('back_on',1),('knob',4),('knob_on',5),('row',27),('row_on',28),('bar',51),('bar_top',52),('bar_end',53),('up_on',54),('down_on',55),('pen',56),('frame',57)):P.add(n,A,a)
P.add('title',A,6,[]);im,at,n=P.P['title'][0];z=im.load()
for y in range(12):
 for x in range(im.width):z[x,y]=(0,0,0,0)
for i in range(11):P.add('icon%d'%i,A,30+i)
for i,a in enumerate((71,72,73,74,75)):P.add('star%d'%i,A,a)
ROW=range(3,10)
K2=[((-62,-3,62,17),range(2,10)),((0,-3,18,17),)]
KANA=lambda r:((-49,-28,91,15),r);ALL=lambda r:((-49,-46,91,33),r)
for n,a in(('prev',0),('prev_on',1),('prev_off',2),('next',3),('next_on',4),('next_off',5)):
 r=range(3,9) if n.endswith('on') else ROW;P.add(n,B,a,[KANA(r)]);P.add('b_'+n,B,a,[ALL(r)])
for n,a in(('movie',9),('movie_on',10)):P.add(n,B,a,K2);P.add('b_'+n,B,a,[((-62,-22,62,20),range(2,10))]+K2)
P.add('advice',B,6);P.add('advice_on',B,7);P.add('advice_off',B,8)
P.add('mark',D,2);P.add('dot_on',D,3);P.add('dot',D,4)
P.add('t_frame',X,6);P.add('t_pen',X,0)
P.save('soc_sheet','soc_art.gd',512,'work/b20/assets.py')
for n,s in(('soc_page',8),('soc_pagepic',6),('soc_tip',7)):bg(n,'data/soc_00_00%d.NSCR'%s,'data/soc_00_000.NCGR','data/soc_00_000.NCLR')
