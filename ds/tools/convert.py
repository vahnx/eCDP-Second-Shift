"""Turns the pictures, fonts and sounds of outputs/source into files for the DS (ds/nitro).
Run with the Python in ~/.dstools (pillow, numpy):  python ds/tools/convert.py [t] [f] [s]   (nothing = all)
"""
import sys,os,re,json,glob,struct,math
import numpy as np
from PIL import Image,ImageFont,ImageDraw
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC=os.path.join(ROOT,'outputs','source'); OUT=os.path.join(ROOT,'ds','nitro')
what=sys.argv[1:] or ['t','f','s']
def need(d): os.makedirs(os.path.join(OUT,d),exist_ok=True)

# --- pictures: half size, 255 colours. Name of a picture in blank/ (no words on it) starts with "b_".
def rgb15(c): return (c[...,0]>>3).astype(np.uint16)|((c[...,1]>>3).astype(np.uint16)<<5)|((c[...,2]>>3).astype(np.uint16)<<10)|0x8000
def picture(path,name):
	im=Image.open(path).convert('RGBA')
	if os.path.basename(path)=='k_table.png' and im.size==(256,192): im=im.resize((512,384),Image.NEAREST) # the one picture that is kept at DS size
	ow,oh=im.size; w,h=max(1,(ow+1)//2),max(1,(oh+1)//2)
	near=im.resize((w,h),Image.NEAREST)
	if not (ow%2==0 and oh%2==0 and near.resize((ow,oh),Image.NEAREST).tobytes()==im.tobytes()):
		a=np.asarray(im).astype(np.float32); a=np.concatenate([a[...,:3]*a[...,3:]/255,a[...,3:]],2)
		pad=np.zeros((h*2,w*2,4),np.float32); pad[:oh,:ow]=a
		if oh%2: pad[oh]=pad[oh-1]
		if ow%2: pad[:,ow]=pad[:,ow-1]
		m=pad.reshape(h,2,w,2,4).mean((1,3)); al=m[...,3:]
		m=np.concatenate([np.where(al>0,m[...,:3]*255/np.maximum(al,1),0),al],2)
		semi=((np.asarray(im)[...,3]%255)!=0).any()
		if not semi: m[...,3]=np.where(m[...,3]>=128,255,0)
		near=Image.fromarray(np.clip(m+.5,0,255).astype(np.uint8),'RGBA')
	px=np.asarray(near).copy(); A=px[...,3]; semi=bool(((A>7)&(A<248)).any())
	flat=px.reshape(-1,4)
	if semi:
		q=near.quantize(255,method=Image.FASTOCTREE,dither=0); idx=np.asarray(q).astype(np.uint8)+1
		pal=np.array(q.getpalette('RGBA'),np.uint8).reshape(-1,4)
		idx=np.where(A<=7,0,idx)
	else:
		op=A>=128; u,inv=np.unique((px[...,0]>>3).astype(int)<<10|(px[...,1]>>3).astype(int)<<5|(px[...,2]>>3),return_inverse=True)
		if len(u)<=250:
			pal=np.stack([(u>>10)<<3,((u>>5)&31)<<3,(u&31)<<3,np.full(len(u),255)],1).astype(np.uint8); idx=inv.reshape(h,w).astype(np.uint8)+1
		else:
			q=near.convert('RGB').quantize(255,method=Image.MEDIANCUT,dither=0); q=near.convert('RGB').quantize(255,palette=q,dither=0)
			idx=np.asarray(q).astype(np.uint8)+1; pal=np.array(q.getpalette()[:765],np.uint8).reshape(-1,3); pal=np.concatenate([pal,np.full((len(pal),1),255,np.uint8)],1)
		idx=np.where(op,idx,0)
	pal=pal[:255]; full=np.zeros((256,4),np.uint8); full[1:1+len(pal)]=pal
	flag=(1 if semi else 0)|(2 if (idx==0).any() else 0)
	with open(os.path.join(OUT,'t',name),'wb') as f:
		f.write(struct.pack('<HHHHHH',ow,oh,w,h,flag,0)); f.write(rgb15(full).astype('<u2').tobytes()); f.write(((full[:,3].astype(int)*32+127)//255).astype(np.uint8).tobytes()); f.write(idx.astype(np.uint8).tobytes())
	return w*h
if 't' in what:
	need('t'); names=set()
	for p in glob.glob(SRC+'/en/r_*.png'): names.add(('en',os.path.basename(p)[:-4]))
	for n in ['v_counter_a','v_counter_b','v_talk','v_man','v_left','v_right','x_floor','x_sheet','finish_word','result','digits','pass','fail']: names.add(('en',n))
	for n in ['k_card0','k_table','study']: names.add(('blank',n))
	extra=os.path.join(ROOT,'ds','art') # pictures made for the DS only (<name>.png, at twice the DS size like the others)
	for p in glob.glob(extra+'/*.png'): names.add((extra,os.path.basename(p)[:-4]))
	for d,n in sorted(names):
		p=os.path.join(SRC,d,n+'.png')
		if not os.path.exists(p): print('missing',d,n); continue
		picture(p,('b_' if d=='blank' else '')+n)
	print(len(names),'pictures')

# --- fonts: every whole DS size, 8 bits of cover for each pixel
CH=''.join(chr(c) for c in range(32,127))+'’‘“”–—…é×°½•›‹'
if 'f' in what:
	need('f')
	for f,p in {'p':'fonts/noto.woff2','r':'fonts/round.ttf'}.items():
		for s in range(5,37):
			font=ImageFont.truetype(os.path.join(SRC,p),s); asc,desc=font.getmetrics(); table=b''; data=b''
			for c in CH:
				l,t,r,b=font.getbbox(c,anchor='ls'); w,h=max(0,r-l),max(0,b-t)
				im=Image.new('L',(max(1,w),max(1,h)),0)
				if w and h: ImageDraw.Draw(im).text((-l,-t),c,font=font,fill=255,anchor='ls')
				a=np.asarray(im).astype(int)
				a=np.clip((a*1.25),0,255) if s<14 else a
				table+=struct.pack('<IHbbBBH',len(data),ord(c),l,t,w,h,round(font.getlength(c)*16)); data+=((a*32+127)//255).astype(np.uint8).tobytes() if w and h else b''
			open(os.path.join(OUT,'f',f+str(s)),'wb').write(struct.pack('<HHhh',len(CH),s,asc,desc)+table+data)
	print('fonts')

# --- sounds: the note lists of the game played into one wave each, as IMA ADPCM
STEP=[7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31,34,37,41,45,50,55,60,66,73,80,88,97,107,118,130,143,157,173,190,209,230,253,279,307,337,371,408,449,494,544,598,658,724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,2499,2749,3024,3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,9493,10442,11487,12635,13899,15289,16818,18500,20350,22385,24623,27086,29794,32767]
MOVE=[-1,-1,-1,-1,2,4,6,8]
def adpcm(x):
	x=np.clip(x,-32767,32767).astype(int).tolist(); x+= [0]*((-len(x))%8)
	p,i=0,0; out=bytearray(struct.pack('<hH',p,i)); low=None
	for v in x:
		st=STEP[i]; d=v-p; n=0
		if d<0: n=8; d=-d
		df=st>>3
		if d>=st: n|=4; d-=st; df+=st
		if d>=st>>1: n|=2; d-=st>>1; df+=st>>1
		if d>=st>>2: n|=1; df+=st>>2
		p=max(-32767,min(32767,p-df if n&8 else p+df)); i=max(0,min(88,i+MOVE[n&7]))
		if low is None: low=n
		else: out.append(low|n<<4); low=None
	return bytes(out)
if 's' in what:
	need('s'); banks=json.load(open(SRC+'/events.dat',encoding='utf8')); raw=open(SRC+'/samples.dat','rb').read(); b=banks[0]
	def render(kind,n,rate):
		e=b['groups'][kind][n]; unit=1.25/e[1]; span=unit*e[2]; parts=[]; end=span
		for ev in e[3]:
			r,loop,off,size=b['waves'][ev[1]]; s=np.frombuffer(raw[int(off):int(off)+int(size)],'<i2').astype(np.float32); pitch=ev[2]
			life=max(.03,ev[3]*unit)
			if kind==1 and loop<0: life=len(s)/r/pitch
			if loop<0: life=min(life,len(s)/r/pitch)
			t=np.arange(int(life*rate))*(r*pitch/rate)
			if loop>=0: L=len(s)-loop; t=np.where(t<len(s),t,loop+np.mod(t-loop,max(1,L)))
			step=r*pitch/rate
			if step>1.5: # smooth before leaving samples out
				k=int(step); s=np.convolve(s,np.ones(k)/k,'same')
			v=np.interp(t,np.arange(len(s)),s) if len(s) else t*0
			left=life-np.arange(len(v))/rate; v=v*np.clip(left*25,0,1)
			parts.append((int(ev[0]*unit*rate),v*ev[4]*.52*(.65 if kind else .18))); end=max(end,ev[0]*unit+life)
		N=int((span if kind==0 else end)*rate)+1; mix=np.zeros(N+1,np.float32)
		for at,v in parts:
			if kind==0: # the last notes ring on into the start of the loop
				for i0 in range(0,len(v),N):
					seg=v[i0:i0+N]; pos=(at+i0)%N; k=min(len(seg),N-pos); mix[pos:pos+k]+=seg[:k]; mix[:len(seg)-k]+=seg[k:]
			elif at<N: v=v[:N-at]; mix[at:at+len(v)]+=v
		return mix[:N]
	total=0
	def save(name,x,rate):
		global total
		d=adpcm(x); total+=len(d); open(os.path.join(OUT,'s',name),'wb').write(struct.pack('<II',rate,len(d))+d)
	peak=0
	for n in range(len(b['groups'][1])):
		x=render(1,n,22050); peak=max(peak,abs(x).max() if len(x) else 0); save('e%d'%n,x*1.6,22050); 
		if len(x)>22050*6: print('long effect',n,len(x)/22050)
	for n in (3,9,10): x=render(0,n,16384); print('song',n,len(x)/16384,'s peak',abs(x).max()); save('m%d'%n,x*min(2.2,30000/max(1,abs(x).max())),16384)
	print('effects peak',peak,'bytes',total)
