"""Draws the fries carton of fries3d.dat for the DS game's Shaker Fries: ds/art/r_shaker_*.png, at twice the DS size.
The same picture as outputs/source/kitchen3d.gd makes, without perspective, one DS pixel at a time.
  ~/.dstools/Scripts/python ds/tools/shaker_art.py     then ds/tools/convert.py t
Every picture is SIZE pixels square with the carton's place (`at` in shaker.gd) at its middle.
"""
import os,json,zlib,struct,base64,io
import numpy as np
from PIL import Image
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); OUT=os.path.join(ROOT,'ds','art')
UNIT=0.09375; SIZE=64
raw=open(os.path.join(ROOT,'outputs','source','fries3d.dat'),'rb').read(); raw=zlib.decompress(raw[4:]); L=struct.unpack('<I',raw[:4])[0]
data=json.loads(raw[4:4+L]); num=np.frombuffer(raw[4+L:],'<f4').astype(np.float64)
tex=[np.asarray(Image.open(io.BytesIO(base64.b64decode(p['png']))).convert('RGBA')).astype(np.float64)/255 for p in data['pictures']]
LIGHTS=[(np.array([.3550,-.7097,-.6084]),1.0),(np.array([-.7913,.1484,-.5933]),.2903)]
def spin(x,y,z):
	x,y,z=np.radians([x,y,z]); c,s=np.cos,np.sin
	return np.array([[1,0,0],[0,c(x),-s(x)],[0,s(x),c(x)]])@np.array([[c(y),0,s(y)],[0,1,0],[-s(y),0,c(y)]])@np.array([[c(z),-s(z),0],[s(z),c(z),0],[0,0,1]])
def carton(x,turn,full,size=SIZE):
	"""x: where it stands on the screen, which turns it a little to the side. Returns size x size RGBA."""
	m=data['models'][0]; n=int(m['nodes']); j=data['joints'][0]; base=int(j['at']); root=num[int(j['root']):int(j['root'])+15]
	R=spin(0,x/16-8,turn)@np.diag(root[12:15]); seen=[True]*n
	if not full: b=int(data['shows'][0]['bits'][0]); seen=[b>>i&1 for i in range(n)]
	A=[]
	for i in range(n):
		o=num[base+i*12:base+i*12+12]; A.append((R@o[:9].reshape(3,3).T,R@o[9:]))
	out=np.zeros((size,size,4),np.uint8); deep=np.full((size,size),-1e9)
	for s in m['surfaces']:
		v=num[int(s['at']):int(s['at'])+int(s['count'])*13].reshape(-1,13); t=tex[int(s['picture'])]; th,tw=t.shape[:2]
		dif,amb,spe,emi=[np.array(s[k]) for k in ('dif','amb','spe','emi')]
		assert s['repeat']==[0,0]
		for k in range(0,len(v),3):
			P=[];C=[]
			for q in v[k:k+3]:
				i=int(q[11]+.5)
				if not seen[int(q[12]+.5)]: break
				w=A[i][0]@q[:3]+A[i][1]; nn=A[i][0]@q[3:6]+[0,0,1e-6]; nn=nn/np.linalg.norm(nn)
				if q[6]>=0: c=q[6:9]
				elif not int(s['lights'])&3: c=dif
				else:
					c=emi.copy()
					for b,(l,f) in enumerate(LIGHTS):
						if int(s['lights'])>>b&1: h=max(0,-(nn@((l+[0,0,-1])*.5))); c=c+f*(dif*max(0,-(nn@l))+amb+spe*max(0,2*h*h-1))
					c=np.minimum(1,c)
				P.append([w[0]/UNIT+size/2,size/2-w[1]/UNIT,w[2]]); C.append(np.concatenate([c,q[9:11]]))
			if len(P)<3: continue
			(ax,ay,_),(bx,by,_),(cx,cy,_)=P; det=(bx-ax)*(cy-ay)-(by-ay)*(cx-ax)
			if abs(det)<1e-9: continue
			if s['cull']==2 and det<0 or s['cull']==1 and det>0: continue # the front runs clockwise on the screen
			x0,x1=max(0,int(min(ax,bx,cx))),min(size,int(max(ax,bx,cx))+2); y0,y1=max(0,int(min(ay,by,cy))),min(size,int(max(ay,by,cy))+2)
			if x1<=x0 or y1<=y0: continue
			X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5)
			b=((X-ax)*(cy-ay)-(Y-ay)*(cx-ax))/det; c=((bx-ax)*(Y-ay)-(by-ay)*(X-ax))/det; a=1-b-c
			z=a*P[0][2]+b*P[1][2]+c*P[2][2]; ok=(a>=0)&(b>=0)&(c>=0)&(z>deep[y0:y1,x0:x1])
			if not ok.any(): continue
			f=a[...,None]*C[0]+b[...,None]*C[1]+c[...,None]*C[2]
			u=np.clip(f[...,3]/s['size'][0],.001,.999); w=np.clip(f[...,4]/s['size'][1],.001,.999)
			p=t[(w*th).astype(int),(u*tw).astype(int)]; ok&=p[...,3]>=.5
			col=np.floor(p[...,:3]*f[...,:3]*63+.5)/63
			o=out[y0:y1,x0:x1]; o[ok]=np.concatenate([np.clip(col*255+.5,0,255),np.full(col.shape[:2]+(1,),255)],-1).astype(np.uint8)[ok]; deep[y0:y1,x0:x1][ok]=z[ok]
	return out
# name: (place on the screen, turn, full). The turns are those of the pour, every 15 degrees.
WANT={'0':(212,0,True),'1':(180,0,True),'2':(140,0,True),'3':(100,0,True)}
for a in range(15,121,15): WANT['t%d'%a]=(92,a,True)
WANT['empty']=(92,120,False)
if __name__=='__main__':
	os.makedirs(OUT,exist_ok=True)
	for k,a in WANT.items():
		im=carton(*a); assert not (im[0].any() or im[-1].any() or im[:,0].any() or im[:,-1].any()),k+' is cut off'
		Image.fromarray(im).resize((SIZE*2,SIZE*2),0).save(os.path.join(OUT,'r_shaker_%s.png'%k)); print(k,(im[...,3]>0).sum())
	# The station behind them is kept at DS size in the PC game, but convert.py halves every picture: double it first.
	im=Image.open(os.path.join(ROOT,'outputs','source','blank','k_table.png')).convert('RGB'); assert im.size==(256,192); im.resize((512,384),0).save(os.path.join(OUT,'r_shaker_table.png'))
