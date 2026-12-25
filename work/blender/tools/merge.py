"""Tracks -> motion.json: for every filmed picture its frame number and the basket's pose (3x3 rotation, position in DS pixels)."""
import json,numpy as np
from fit import rot
from track import log
J=lambda n:json.load(open(f'cap/{n}.json'))
out={}
for clip,parts in(('drain',['d']),('carry',['c']),('pour',['a','b'])):
    T={}
    for q in parts:T|={int(k):v for k,v in J('track_'+q).items()}
    film={'drain':'lift','carry':'tip','pour':'pour'}[clip];rows=J(film);ks=sorted(T);Rs=[rot(np.array(T[k][:3])) for k in ks];ts=np.array([T[k][3:5] for k in ks])
    if clip=='pour':
        # a light smoothing over neighbouring frames removes tracking jitter; the still part becomes one pose
        still=[i for i,k in enumerate(ks) if 24<=k<=50];m=still[len(still)//2]
        S=[];Q=[]
        for i,k in enumerate(ks):
            if 24<=k<=50:S.append(Rs[m]);Q.append(np.median(ts[still],0));continue
            n=[j for j in(i-1,i,i+1) if 0<=j<len(ks)]
            S.append(rot(np.mean([log(Rs[j]@Rs[i].T) for j in n],0))@Rs[i]);Q.append(ts[n].mean(0))
        Rs,ts=S,Q
    out[clip]=[dict(picture=f'{film}_{k:03d}',frame=rows[k][1],R=np.round(R,5).tolist(),at=[round(float(v),3) for v in t]) for k,R,t in zip(ks,Rs,ts)]
out['shape']=json.load(open('fit.json'))['shape']
json.dump(out,open('motion.json','w'));print({k:len(v) for k,v in out.items()})
