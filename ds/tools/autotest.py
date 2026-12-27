"""Runs ds/out/autotest.nds in the emulator, several at once: python ds/tools/autotest.py [NAME ...]"""
import sys,os,subprocess
H=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); N=['flurry','shaker','pizza','mcrib','hotcakes','happy','rush','nuggets','drinks','donuts','wraps','pies','pickup']
if len(sys.argv)==4 and sys.argv[1]=='one':
	from desmume.emulator import DeSmuME
	k,t=int(sys.argv[2]),int(sys.argv[3]); e=DeSmuME(); e.open(H+'/out/autotest.nds'); e.volume_set(0)
	for i in range(200): e.cycle(False)
	e.input.touch_set_pos(k*18+9,150 if t else 40)
	for i in range(20): e.cycle(False)
	e.input.touch_release(); import hashlib; still=0; last=b''
	for i in range(60000):
		e.cycle(False)
		if i%120==0:
			b=e.screenshot().convert('RGB').crop((0,192,256,384)).tobytes(); still=still+1 if b==last else 0; last=b
			if still>=25: break
	e.screenshot().convert('RGB').save(f'{H}/shots/auto_{N[k]}_{t}.png'); print(N[k],'test' if t else 'shots','frames',i); sys.stdout.flush(); os._exit(0)
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
want=sys.argv[1:] or N; jobs=[(N.index(n),t) for n in want for t in (0,1)]
def run(j): return [l for l in subprocess.run([sys.executable,__file__,'one',str(j[0]),str(j[1])],capture_output=True,text=True).stdout.splitlines() if 'frames' in l]
with ThreadPoolExecutor(7) as p:
	for r in p.map(run,jobs): print(*r)
c=6; w=Image.new('RGB',(c*260,-(-len(jobs)//c)*196))
for i,(k,t) in enumerate(jobs):
	f=f'{H}/shots/auto_{N[k]}_{t}.png'
	if os.path.exists(f): im=Image.open(f); w.paste(im.crop((0,192,256,384)) if im.crop((0,192,256,384)).getextrema()!=((0,0),)*3 else im.crop((0,0,256,192)),(i%c*260,i//c*196)); os.remove(f)
w.save(H+'/shots/autotest.png')
