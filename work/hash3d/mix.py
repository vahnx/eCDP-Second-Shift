"""Adds blended joints to g3d.py: importing this gives every model with a 'mix' one more node for each blend.
A blend is the weighted sum of (inverse rest matrix x joint matrix). Vertices that use it are stored in model space."""
import g3d
from g3d import u32,s32,fx,ID,mul
old_models,old_pose=g3d.models,g3d.pose
def programme(d,o):
    p=o+u32(d,o+4);slots={}
    while True:
        k,opt=d[p]&31,d[p]>>5;p+=1
        if k==1:return
        if k==2:p+=2
        elif k in(3,4,5):p+=1
        elif k==6:
            n=d[p];p+=3
            if opt&1:slots[d[p]]=n;p+=1
            if opt&2:p+=1
        elif k in(7,8):p+=1+(opt&1)+(opt>>1&1)
        elif k==9:
            to,n=d[p],d[p+1];yield to,[(slots[d[p+2+3*i]],d[p+3+3*i],d[p+4+3*i]/256) for i in range(n)];p+=2+3*n
        elif k==10:p+=8
        elif k in(12,13):p+=2
def models(d):
    r=old_models(d);b=g3d.sections(d)[b'MDL0'];at={n:b+u32(d,e) for n,e in g3d.table(d,b+8)}
    for m in r:
        m.mixes=[]
        if 'mix' not in m.odd:continue
        o=at[m.name];q=o+u32(d,o+0x10);m.own=len(m.nodes);new={}
        for to,parts in programme(d,o):
            total=sum(w for *_,w in parts);new[to]=m.own+len(m.mixes)
            m.mixes.append([(node,[fx(s32(d,q+rest*84+4*i)) for i in range(12)],w/total) for node,rest,w in parts])
        for i in range(len(m.mixes)):m.nodes.append((f'mix{i}',[0,0,0],ID[:9],[1,1,1]));m.parent.append(-1)
        for *_,slots in m.calls:slots.update(new)
    return r
def pose(m,anim=None,f=0,root=None):
    w=old_pose(m,anim,f,root)
    for i,parts in enumerate(m.mixes):
        w[m.own+i]=[sum(k*x for k,x in zip([p[2] for p in parts],c)) for c in zip(*(mul(rest,w[node]) for node,rest,_ in parts))]
    return w
g3d.models,g3d.pose=models,pose
