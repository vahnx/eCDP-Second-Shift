"""Supplied game's 3D props -> one file for kitchen3d.gd.  python work/hash3d/export.py ope_hashpotato r work/hash3d/add/hash3d.dat (a copy of work/blender/station/export.py that also takes blended joints)
Layout: u32 length of the unpacked rest, then zlib: u32 length of JSON, JSON, floats."""
import sys,json,struct,zlib,io,base64;sys.path[:0]=['work/hash3d','work/b17','work/blender/station']
from rom import rom;import g3d;import mix
stem,side,out=sys.argv[1:4];r=rom();get=lambda x:r.read(next(n for n in(f'data/{stem}_{side}.{x}',f'data/{stem}.{x}') if n in r.files))
d=get('nsbmd');M=g3d.models(d);make,_=g3d.textures(d);J=g3d.joints(get('nsbca'));V=g3d.visible(get('nsbva')) if any(f'data/{stem}{s}.nsbva' in r.files for s in('','_'+side)) else []
F=[];pics={};head=dict(models=[],joints=[],shows=[],pictures=[])
def put(v):o=len(F);F.extend(v);return o
def rel(m,anim=None,f=0):
    """Nodes relative to the first one, whose own turn and scale are kept apart: the game replaces them."""
    w=g3d.pose(m,anim,f,([0,0,0],g3d.ID[:9],[1,1,1]));return w
def picture(t):
    k=(t['tex'],t['pal'])
    if k not in pics:
        im,f=make(*k);b=io.BytesIO();im.save(b,'PNG');pics[k]=len(pics);head['pictures'].append(dict(name=k[0],png=base64.b64encode(b.getvalue()).decode(),format=f))
    return pics[k]
for m in M:
    S={}
    for vis,cur,mat,shp,slots in m.calls:
        s=S.setdefault(mat,[])
        for t in g3d.triangles(m.shapes[shp]):
            # Godot's front faces run the other way round
            for p,nor,col,uv,slot in(t[0],t[2],t[1]):
                node=cur if slot is None else slots.get(slot,cur);s+=[*(c*m.scale for c in p),*(nor or(0,0,0)),*(col or(-1,-1,-1)),*uv,node,vis]
    head['models'].append(dict(name=m.name,nodes=len(m.nodes),names=[n[0] for n in m.nodes],hidden=sorted(m.hidden),root=[*m.nodes[0][1],*m.nodes[0][2],*m.nodes[0][3]],rest=put(x for w in rel(m) for x in w),
        surfaces=[dict(at=put(s),count=len(s)//13,picture=picture(m.mats[k]),**{q:m.mats[k][q] for q in('dif','amb','spe','emi','lights','cull','alpha','repeat','flip','size')}) for k,s in S.items()]))
for name,nf,fn in J:
    m=next(m for m in sorted(M,key=lambda m:-len(m.name)) if name.startswith(m.name+'_'));root=[]
    for f in range(nf):
        t,q,s=fn(f).get(0,(None,)*3);b=m.nodes[0];root+=[*(b[1] if t is None else t),*(b[2] if q is None else q),*(b[3] if s is None else s)]
    head['joints'].append(dict(name=name,frames=nf,nodes=len(m.nodes),at=put(x for f in range(nf) for w in rel(m,fn,f) for x in w),root=put(root)))
for name,nf,nn,fn in V:head['shows'].append(dict(name=name,frames=nf,nodes=nn,bits=[sum(fn(f,n)<<n for n in range(nn)) .__str__() for f in range(nf)]))
h=json.dumps(head,separators=(',',':')).encode();h+=b' '*(-len(h)%4);raw=struct.pack('<I',len(h))+h+struct.pack(f'<{len(F)}f',*F)
open(out,'wb').write(struct.pack('<I',len(raw))+zlib.compress(raw,9));print(len(raw)//1024,'KB unpacked',len(open(out,'rb').read())//1024,'KB',[ (m['name'],len(m['surfaces'])) for m in head['models']])
for p in head['pictures']:open('work/hash3d/tex_'+p['name']+'.png','wb').write(base64.b64decode(p['png']))
