"""Plays a built .nds in DeSmuME and saves pictures: python ds/tools/emu.py ROM OUT.png STEP ...
Steps: wait N (frames) | tap X Y | drag X Y X2 Y2 [...] | key right|left|b|a | shot   Places are pixels of the lower screen (256 x 192).
Prints how many new pictures the game showed in each wait (60 = full speed)."""
import sys,os
from desmume.emulator import DeSmuME
from desmume.controls import Keys,keymask
from PIL import Image
rom,out,*s=sys.argv[1:]; e=DeSmuME(); e.open(rom); e.volume_set(0); shots=[]; last=[b'',0]
def go(n):
	new=0
	for i in range(n):
		e.cycle(False); b=bytes(e.display_buffer_as_rgbx())[256*192*4:]
		if b!=last[0]: new+=1; last[0]=b
	return new
def pic(): return e.screenshot().convert('RGB')
i=0
while i<len(s):
	c=s[i]; i+=1; a=[]
	while i<len(s) and s[i].lstrip('-').isdigit(): a.append(int(s[i])); i+=1
	if c=='wait': n=go(a[0]); print('wait',a[0],'new pictures',n)
	elif c=='tap': e.input.touch_set_pos(*a); go(5); e.input.touch_release(); go(5)
	elif c=='drag':
		p=list(zip(a[::2],a[1::2])); e.input.touch_set_pos(*p[0]); go(4)
		for q,r in zip(p,p[1:]):
			k=max(3,int(max(abs(r[0]-q[0]),abs(r[1]-q[1]))/4))
			for j in range(1,k+1): e.input.touch_set_pos(int(q[0]+(r[0]-q[0])*j/k),int(q[1]+(r[1]-q[1])*j/k)); go(2)
		e.input.touch_release(); go(5)
	elif c=='key':
		m=keymask({'right':Keys.KEY_RIGHT,'left':Keys.KEY_LEFT,'b':Keys.KEY_B,'a':Keys.KEY_A}[s[i]]); i+=1; e.input.keypad_add_key(m); go(5); e.input.keypad_rm_key(m); go(5)
	elif c=='shot': shots.append(pic())
if shots:
	c=min(6,len(shots)); r=-(-len(shots)//c); w=Image.new('RGB',(c*260,r*388),'#444')
	for k,p in enumerate(shots): w.paste(p,(k%c*260,k//c*388))
	w.save(out); print(out,w.size)
sys.stdout.flush(); os._exit(0)
