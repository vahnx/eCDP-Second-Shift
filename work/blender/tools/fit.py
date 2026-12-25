"""Solve the basket's shape and its pose in several original frames from corner points.
Orthographic camera: picture = first two rows of R times point + offset. Units are DS pixels, y down in pictures, up in 3D.
Run with Blender's own Python (it has numpy)."""
import numpy as np, json, sys
# F/B front/back, T/B top/bottom, L/R; G0/G1 lower and upper end of the grip. Read from 6x enlargements.
SEEN={
'pour_100':dict(FTL=(49.2,113.8),FTR=(79.7,113.8),BTL=(55,101.7),BTR=(86.7,101.7),FBL=(54.5,141.7),FBR=(78,141.7),BBR=(82.5,136.3),G0=(65,100.5),G1=(60.5,89.2)),
's_ftray':dict(BTL=(11.2,63.8),BTR=(42.3,63.8),FTL=(22.7,75.3),FTR=(53.7,75),FBL=(26.5,103.3),FBR=(49.5,103.3),BBL=(15.3,93),G0=(39,62.8),G1=(45.2,50.8)),
'pour_040':dict(FTR=(31.5,124.7),FTL=(52.3,103.8),FBR=(16,99.7),FBL=(34,84.7),BTL=(80.3,92.7),BBL=(57.8,74.7),BTR=(60.7,113),G0=(49.8,123),G1=(44,145)),
'lift_042':dict(FTL=(177,93.7),FTR=(207.5,104.8),FBL=(169.7,126),FBR=(192,135.2),G0=(202.5,84.3),G1=(204.2,66)),
}
def rot(v):
    t=np.linalg.norm(v)
    if t<1e-9:return np.eye(3)
    k=v/t;K=np.array([[0,-k[2],k[1]],[k[2],0,-k[0]],[-k[1],k[0],0]])
    return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def points(s):
    a,b,h,c,e,g0y,g0z,g1y,g1z=s
    P={}
    for f,z in(('F',1),('B',-1)):
        for l,x in(('L',-1),('R',1)):
            P[f+'T'+l]=(x*a,h,z*b);P[f+'B'+l]=(x*c,0,z*e)
    P['G0']=(0,g0y,g0z);P['G1']=(0,g1y,g1z)
    return {k:np.array(v,float) for k,v in P.items()}
def lm(f,x,n=200):
    l=1e-2;r=f(x);
    for _ in range(n):
        J=np.stack([(f(x+d)-r)/1e-5 for d in np.eye(len(x))*1e-5],1)
        s=np.linalg.solve(J.T@J+l*np.eye(len(x)),-J.T@r);q=f(x+s)
        if q@q<r@r:x,r,l=x+s,q,l*.4
        else:l*=4
        if l>1e9:break
    return x,r
def solve(shape0,names,starts):
    def res(x):
        P=points(x[:9]);out=[]
        for i,n in enumerate(names):
            R=rot(x[9+5*i:12+5*i]);t=x[12+5*i:14+5*i]
            for k,(u,v) in SEEN[n].items():
                q=R@P[k];out+=[q[0]+t[0]-u,-q[1]+t[1]-v]
        return np.array(out)
    best=None;rng=np.random.default_rng(1)
    for _ in range(starts):
        x=list(shape0)
        for n in names:
            v=rng.normal(size=3);v=v/np.linalg.norm(v)*rng.uniform(0,3.1)
            x+=list(v)+list(np.mean(list(SEEN[n].values()),0))
        try:x,r=lm(res,np.array(x,float),60)
        except np.linalg.LinAlgError:continue
        if best is None or r@r<best[1]@best[1]:best=(x,r)
    return best
if __name__=='__main__':
    s=[15.2,15,33,11.8,13,38,16,52,20]
    # a good pose for each picture with the first guess of the shape, then everything together
    names=list(SEEN);x=list(s)
    def one(n):
        P=points(s)
        def f(p):
            R=rot(p[:3]);o=[]
            for k,(u,v) in SEEN[n].items():
                q=R@P[k];o+=[q[0]+p[3]-u,-q[1]+p[4]-v]
            return np.array(o)
        rng=np.random.default_rng(2);c=[]
        for _ in range(60):
            v=rng.normal(size=3);v=v/np.linalg.norm(v)*rng.uniform(0,3.1)
            p,r=lm(f,np.r_[v,np.mean(list(SEEN[n].values()),0)],40);c.append((r@r,list(p)))
        c.sort(key=lambda t:t[0]);print(n,[round(q[0],1) for q in c[:40:6]]);return c[0][1]
    for n in names:x+=one(n)
    def res(x):
        P=points(x[:9]);out=[]
        for i,n in enumerate(names):
            R=rot(x[9+5*i:12+5*i]);t=x[12+5*i:14+5*i]
            for k,(u,v) in SEEN[n].items():
                q=R@P[k];out+=[q[0]+t[0]-u,-q[1]+t[1]-v]
        return np.r_[out,(np.array(x[:9])-s)*.02]
    x,r=lm(res,np.array(x),300)
    print('rms px',np.sqrt(np.mean(r[:-9]**2)));print('shape',np.round(x[:9],2))
    out={'shape':list(x[:9]),'pose':{n:list(x[9+5*i:14+5*i]) for i,n in enumerate(names)}}
    i=0
    for n in names:
        k=len(SEEN[n]);print(n,'worst',np.round(np.abs(r[i:i+2*k]).max(),2),dict(zip(SEEN[n],np.round(r[i:i+2*k].reshape(-1,2),1).tolist())));i+=2*k
        print(np.round(rot(np.array(out['pose'][n][:3])),2).tolist())
    json.dump(out,open('fit.json','w'),indent=1)
