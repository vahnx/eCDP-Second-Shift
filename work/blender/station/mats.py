import sys;sys.path[:0]=['work/b17','work/blender/station']
from rom import rom;import g3d
r=rom();d=r.read('data/ope_flypotato_r.nsbmd')
for m in g3d.models(d):
    print(m.name,'hidden',m.hidden,'parents',m.parent[:14])
    for i,q in enumerate(m.mats):print('  mat',i,{k:(tuple(round(x,2) for x in v) if isinstance(v,tuple) else v) for k,v in q.items()})
    if m.name in('BAS','SALT','SC_PO','BAG_PO'):
        for vis,cur,mat,shp,slots in m.calls:
            t=list(g3d.triangles(m.shapes[shp]));v=[x for y in t for x in y];print('  call vis',vis,'cur',cur,'mat',mat,'slots',slots,'tris',len(t),'used',{x[4] for x in v},'colour',sum(x[2] is not None for x in v),'z',round(min(x[0][2] for x in v),2),round(max(x[0][2] for x in v),2))
