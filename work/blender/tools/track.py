"""Follow the basket through the filmed frames: for each picture, the pose whose outline fits the grey wire pixels.
Usage: python track.py   (Blender's own Python; needs cap/*.bin made by raw.py)   -> track.json"""
import numpy as np, json, sys
from fit import rot, points
F=json.load(open('fit.json'));S=F['shape'];P=points(S)
W,H=256,192
def load(n):return np.fromfile(f'cap/{n}.bin',np.uint8).reshape(H,W,3).astype(int)
def grey(im,bg):
    m=im.max(2)-im.min(2);d=np.abs(im-bg).max(2)
    return (m<26)&(im.max(2)<150)&(d>30)
corners=['FTL','FTR','BTR','BTL','FBL','FBR','BBR','BBL']
edges=[('FTL','FTR'),('FTR','BTR'),('BTR','BTL'),('BTL','FTL'),('FBL','FBR'),('FBL','FTL'),('FBR','FTR'),('BBL','BTL'),('BBR','BTR'),('FBR','BBR'),('FBL','BBL'),('BBL','BBR')]
def grip():
    a,b=P['G0'],P['G1'];o=[]
    for q in(a,b):
        for x in(-4.4,4.4):o.append(q+[x,0,0])
    return np.array(o)
L=np.linspace(0,1,26)[:,None]
E3=np.concatenate([P[a]*(1-L)+P[b]*L for a,b in edges]) # 12 x 26
gr=grip();G3=np.concatenate([gr[i]*(1-L)+gr[j]*L for i,j in((0,2),(1,3),(2,3))])
R3=np.concatenate([(np.array([x,0,S[4]])*(1-L)+np.array([x,S[2],S[1]])*L) for x in(-2.2,2.2)]+[(np.array([x,S[2],S[1]])*(1-L)+np.array([x,S[5],S[6]])*L) for x in(-2.2,2.2)])
A3=np.concatenate([E3,G3,R3]);w=np.r_[np.repeat([1.3]*4+[1]*8,26),np.ones(len(G3)),np.ones(len(R3))*.7]
C3=np.array([P[c] for c in corners]);H3=np.concatenate([C3,gr])
def hull(p):
    p=p[np.lexsort((p[:,1],p[:,0]))]
    def half(p):
        o=[]
        for q in p:
            while len(o)>1 and np.cross(o[-1]-o[-2],q-o[-1])<=0:o.pop()
            o.append(q)
        return o
    import warnings;warnings.simplefilter('ignore')
    a,b=half(p),half(p[::-1]);return np.array(a[:-1]+b[:-1])
def outside(q,h):
    a=h;b=np.roll(h,-1,0);n=np.stack([(b-a)[:,1],-(b-a)[:,0]],1);n/=np.linalg.norm(n,axis=1)[:,None]+1e-9
    return np.maximum(0,((q[:,None]-a[None])*n[None]).sum(2).max(1))
def proj(p,X):
    R=rot(p[:3]);q=X@R.T;return np.stack([q[:,0]+p[3],-q[:,1]+p[4]],1)
def field(m):
    ys,xs=np.nonzero(m);f=np.stack([xs,ys],1)+.5;gy,gx=np.mgrid[0:H,0:W]
    g=np.stack([gx.ravel(),gy.ravel()],1)+.5;d=np.empty(len(g))
    for i in range(0,len(g),4096):d[i:i+4096]=np.sqrt(((g[i:i+4096,None]-f[None])**2).sum(2).min(1))
    return d.reshape(H,W),f
def cost(p,D,f):
    q=proj(p,A3);i=np.clip(q.astype(int),0,[W-1,H-1]);d=np.minimum(D[i[:,1],i[:,0]],5)
    o=np.minimum(np.minimum(outside(f,hull(proj(p,C3))),outside(f,hull(proj(p,gr)))),6)
    # pixels of the rods between basket and grip are allowed
    return (d*w).sum()/w.sum()+1.6*o.mean()
def refine(p,D,f,rng,n,a,t):
    best=cost(p,D,f);p=p.copy()
    for k in range(n):
        s=1-.9*k/n;d=np.r_[rng.normal(size=3)*a,rng.normal(size=2)*t]*s
        if k%3==0:d[3:]=0
        if k%3==1:d[:3]=0
        # turns are applied on the picture side, so that they are small in every pose
        q=np.r_[log(rot(d[:3])@rot(p[:3])),p[3:]+d[3:]];c=cost(q,D,f)
        if c<best:p,best=q,c
    return p,best
def log(R):
    t=np.arccos(np.clip((np.trace(R)-1)/2,-1,1))
    if t<1e-7:return np.zeros(3)
    if t>3.1:
        A=(R+np.eye(3))/2;i=np.argmax(np.diag(A));v=A[i]/np.sqrt(A[i,i]);
        s=np.array([R[2,1]-R[1,2],R[0,2]-R[2,0],R[1,0]-R[0,1]]);return v*t*(1 if v@s>=0 else -1)
    return np.array([R[2,1]-R[1,2],R[0,2]-R[2,0],R[1,0]-R[0,1]])/(2*np.sin(t))*t
def run(name,order,start,bg):
    rng=np.random.default_rng(3);p=np.array(start,float);v=np.zeros(3);dt=np.zeros(2);out={}
    for i in order:
        n=f'{name}_{i:03d}';D,f=field(grey(load(n),bg));c=[]
        g=np.r_[log(rot(v)@rot(p[:3])),p[3:]+dt]
        for s in(p,g):c.append(refine(s,D,f,rng,260,.10,1.6))
        q,b=min(c,key=lambda t:t[1]);q,b=refine(q,D,f,rng,150,.02,.4)
        v=log(rot(q[:3])@rot(p[:3]).T);dt=q[3:]-p[3:];
        if np.linalg.norm(v)>.35:v*=0
        p=q;out[i]=[*map(float,p),float(b)]
    return out
if __name__=='__main__':
    bg=load('bg_table');job=sys.argv[1]
    if job=='a':r=run('pour',range(40,-1,-1),F['pose']['pour_040'],bg)
    if job=='b':r=run('pour',range(40,85),F['pose']['pour_040'],bg)
    if job=='c':r=run('tip',range(12,0,-1),F['pose']['pour_100'],bg)|run('tip',[0],F['pose']['s_ftray'],bg)
    if job=='d':r=run('lift',range(2,46),F['pose']['lift_042'],load('bg_fryer'))
    json.dump(r,open(f'cap/track_{job}.json','w'))
    print(job,{k:round(v[5],2) for k,v in list(r.items())[::4]})
