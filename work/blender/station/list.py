import sys;sys.path[:0]=['work/b17','work/blender/station']
from rom import rom;import g3d
r=rom();s=sys.argv[1];d=r.read(f'data/{s}.nsbmd');M=g3d.models(d);mk,names=g3d.textures(d)
for i,m in enumerate(M):
    tri=sum(len(list(g3d.triangles(x))) for x in m.shapes);print(i,m.name,'nodes',len(m.nodes),'calls',len(m.calls),'tri',tri,'scale',m.scale,m.odd or '',[(q['name'],q['tex'],q['lights'],q['cull'],q['mode'],round(q['alpha'],2)) for q in m.mats][:4])
print('textures',names)
for x in 'lr':
    n=f'data/{s[:-1]}{x}.nsbca'
    print(x,[(i,a[0],a[1]) for i,a in enumerate(g3d.joints(r.read(n)))]);print(x,[(i,a[0],a[1],a[2]) for i,a in enumerate(g3d.visible(r.read(n.replace('bca','bva'))))])
