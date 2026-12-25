"""French Fries basket, modelled, animated, rendered and exported by script. See README.md.
blender -b --factory-startup -P build.py -- [render CLIP|glb|all]
Space: 1 unit = 1 DS pixel, x right, y up (picture y is -y), z towards the player. One screen = 256 x 192, camera orthographic,
the same proportions as the original's 24 x 18 box. Only shapes and colours read from pictures are used; no game file is opened."""
import bpy, json, sys, os, math, random
import numpy as np
from mathutils import Matrix, Vector
here=os.path.dirname(os.path.abspath(__file__));os.chdir(here)
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['all']
M=json.load(open('motion.json'));a,b,h,c,e,g0y,g0z,g1y,g1z=M['shape']
rnd=random.Random(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene

# ---- one 128 x 128 texture, painted here -------------------------------------------------------------------------
N=128;T=np.zeros((N,N,4),np.float32);g=np.random.default_rng(5)
def fill(x,y,w,hh,col,noise=0):
    p=np.array(col,float)/255+g.normal(size=(hh,w,1))*noise/255;T[y:y+hh,x:x+w,:3]=np.clip(p,0,1);T[y:y+hh,x:x+w,3]=1
# wire mesh, 64 x 64, see-through between the wires, with the bright glints the original has
for i in range(64):
    for j in range(64):
        u,v=i%8<=(j//8+i//8)%2,j%8<=(i//8)%2
        if u or v:
            t=[(66,64,62),(88,86,84),(112,110,110),(44,42,38)][g.integers(4)]
            if u and v and g.random()<.35 or g.random()<.045:t=(214,212,222)
            T[j,i]=[*(np.array(t)/255),1]
fill(64,0,16,16,(118,111,109),7)   # rim
fill(80,0,16,16,(66,62,58),8)      # rods
fill(96,0,16,16,(38,38,32),6)      # grip
for x in range(96,112,4):T[0:16,x,:3]=np.array((58,58,50))/255
# a mass of fries, 48 x 48
fill(64,64,48,48,(226,78,0),14)
for _ in range(95):
    x,y=g.uniform(0,48,2);k=g.uniform(-.5,.5);t=[(255,150,0),(255,138,0),(255,166,0),(247,100,0),(178,40,0)][g.integers(5)]
    for s in np.linspace(-9,9,60):
        for q in(0,1):T[64+int(y+s*math.cos(k))%48,64+int(x+q+s*math.sin(k))%48,:3]=np.array(t)/255
# single fry: light side, dark side, end
fill(0,64,32,8,(255,146,0),10);fill(0,72,32,8,(222,66,0),14);fill(0,80,8,8,(128,18,0),10)
for _ in range(14):T[64+g.integers(8),g.integers(32),:3]=np.array((255,112,0))/255
img=bpy.data.images.new('basket',N,N,alpha=True);img.colorspace_settings.name='Non-Color'
img.pixels[:]=T[::-1].ravel();os.makedirs('out',exist_ok=True) # parallel runs all write the same picture
img.filepath_raw=os.path.join(here,'out','basket.png');img.file_format='PNG';img.save();img.pack()
R_WIRE=(0,0,64,64);R_RIM=(65,1,14,14);R_ROD=(81,1,14,14);R_GRIP=(97,1,14,14);R_MASS=(64,64,48,48);R_LIGHT=(0,65,32,6);R_DARK=(0,73,32,6);R_END=(1,81,6,6)

# ---- material: the DS's own arithmetic (texture x light, on screen values) ------------------------------------------
def material(name,lit):
    m=bpy.data.materials.new(name);m.use_nodes=True;m.use_backface_culling=False;t=m.node_tree;t.nodes.clear();n=t.nodes.new;l=t.links.new
    tex=n('ShaderNodeTexImage');tex.image=img;tex.interpolation='Closest';em=n('ShaderNodeEmission')
    if lit:
        geo=n('ShaderNodeNewGeometry');tot=None
        # the two lights of the original: direction and strength
        for d,k in(((.355,-.710,-.609),.78),((-.791,.148,-.592),.26)):
            dot=n('ShaderNodeVectorMath');dot.operation='DOT_PRODUCT';dot.inputs[1].default_value=[-v for v in d];l(geo.outputs['Normal'],dot.inputs[0])
            mu=n('ShaderNodeMath');mu.operation='MULTIPLY';mu.use_clamp=True;mu.inputs[1].default_value=k;l(dot.outputs['Value'],mu.inputs[0])
            ad=n('ShaderNodeMath');ad.operation='ADD';l(mu.outputs[0],ad.inputs[0])
            if tot is None:ad.inputs[1].default_value=.38
            else:l(tot,ad.inputs[1])
            tot=ad.outputs[0]
        mi=n('ShaderNodeMath');mi.operation='MINIMUM';mi.inputs[1].default_value=1;l(tot,mi.inputs[0])
        vm=n('ShaderNodeVectorMath');vm.operation='SCALE';l(tex.outputs['Color'],vm.inputs[0]);l(mi.outputs[0],vm.inputs['Scale']);l(vm.outputs[0],em.inputs['Color'])
    else:l(tex.outputs['Color'],em.inputs['Color'])
    cut=n('ShaderNodeMath');cut.operation='GREATER_THAN';cut.inputs[1].default_value=.5;l(tex.outputs['Alpha'],cut.inputs[0])
    mix=n('ShaderNodeMixShader');l(cut.outputs[0],mix.inputs[0]);l(n('ShaderNodeBsdfTransparent').outputs[0],mix.inputs[1]);l(em.outputs[0],mix.inputs[2])
    o=n('ShaderNodeOutputMaterial');l(mix.outputs[0],o.inputs[0]);return m
steel,fry=material('steel',True),material('fry',False)

# ---- shapes ---------------------------------------------------------------------------------------------------------
class Shape:
    def __init__(s):s.v=[];s.f=[];s.uv=[]
    def quad(s,p,r,flip=False):
        x,y,w,q=r;i=len(s.v);s.v+=p;s.f.append((i,i+1,i+2,i+3))
        s.uv+=[((x+u*w)/N,1-(y+v*q)/N) for u,v in((0,0),(1,0),(1,1),(0,1))]
    def bar(s,p,q,wx,wy,r,r2=None,side=None,ends=None,flare=1):
        """A four sided bar from p to q."""
        p,q=Vector(p),Vector(q);d=(q-p).normalized();sx=(side or (Vector((0,1,0)) if abs(d.y)<.9 else Vector((1,0,0)))).cross(d).normalized();sy=d.cross(sx)
        A=[p+sx*x*wx/2+sy*y*wy/2 for x,y in((-1,-1),(1,-1),(1,1),(-1,1))];B=[q+sx*x*wx*flare/2+sy*y*wy*flare/2 for x,y in((-1,-1),(1,-1),(1,1),(-1,1))]
        for k in range(4):
            j=(k+1)%4;s.quad([A[k],B[k],B[j],A[j]],(r2 if r2 and k%2 else r))
        s.quad([A[3],A[2],A[1],A[0]],ends or r);s.quad(B,ends or r)
    def make(s,name,mat):
        m=bpy.data.meshes.new(name);m.from_pydata(s.v,[],s.f);u=m.uv_layers.new(name='UV')
        for k,q in enumerate(s.uv):u.data[k].uv=q
        m.materials.append(mat);m.update();o=bpy.data.objects.new(name,m);sc.collection.objects.link(o);return o
V=lambda *p:Vector(p)
P={'FT':(b,a,h),'BT':(-b,a,h),'FB':(e,c,0),'BB':(-e,c,0)}
def at(k,s):z,x,y=P[k];return V(s*x,y,z)
B=Shape()
def wire(p,cells,rows):B.quad(p,(0,0,cells*8,rows*8))
wire([at('FT',-1),at('FT',1),at('FB',1),at('FB',-1)],6,5);wire([at('BT',1),at('BT',-1),at('BB',-1),at('BB',1)],6,5)
for s in(-1,1):wire([at('BT',s),at('FT',s),at('FB',s),at('BB',s)],8,5)
wire([at('BB',-1),at('BB',1),at('FB',1),at('FB',-1)],5,8)
for k in('FT','BT'):B.bar(at(k,-1),at(k,1),2.1,2.1,R_RIM)
for s in(-1,1):B.bar(at('BT',s),at('FT',s),2.1,2.1,R_RIM)
for k in('FB','BB'):B.bar(at(k,-1),at(k,1),1.5,1.5,R_ROD)
for s in(-1,1):
    B.bar(at('BB',s),at('FB',s),1.5,1.5,R_ROD)
    for t in('F','B'):B.bar(at(t+'B',s),at(t+'T',s),1.7,1.7,R_ROD)
    B.bar(V(s*2.3,0,e+1),V(s*2.3,h,b+1),1.5,1.5,R_ROD);B.bar(V(s*2.3,h,b+1),V(s*2.3,g0y,g0z+1),1.5,1.5,R_ROD)
    B.bar(V(s*2.3,g0y,g0z+1),V(s*2.3,g0y+(g1y-g0y)*.12,g0z+(g1z-g0z)*.12),1.5,1.5,R_ROD)
g0,g1=V(0,g0y,g0z),V(0,g1y,g1z);d=g1-g0;X=V(0,1,0).cross(d).normalized().cross(d)
B.bar(g0+d*.02,g0+d*.9,7.2,3.6,R_GRIP,side=X.normalized());B.bar(g0+d*.9,g1,9.8,3.8,R_GRIP,side=X.normalized())
basket=B.make('basket',steel)

# fries while they are in the basket: a tapered block plus loose sticks on top
top=.74
def inner(y,k=.9):return (c+(a-c)*y/h)*k,(e+(b-e)*y/h)*k
F=Shape();(x0,z0),(x1,z1)=inner(1.5),inner(h*top)
q0=[V(-x0,1.5,z0),V(x0,1.5,z0),V(x0,1.5,-z0),V(-x0,1.5,-z0)];q1=[V(-x1,h*top,z1),V(x1,h*top,z1),V(x1,h*top,-z1),V(-x1,h*top,-z1)]
for k in range(4):F.quad([q1[k],q1[(k+1)%4],q0[(k+1)%4],q0[k]],R_MASS)
F.quad([q1[3],q1[2],q1[1],q1[0]],R_MASS);F.quad(q0,R_MASS)
mass=F.make('fries_mass',fry);mass.parent=basket
sticks=[]
def stick(name,length,w=2.7):
    s=Shape();s.bar(V(-length/2,0,0),V(length/2,0,0),w,w,R_LIGHT,R_DARK,ends=R_END,side=V(0,1,0));return s.make(name,fry)

# The heap, read from picture pour_050: both ends of each fry in DS pixels, from the back to the front.
HEAP=[(62,127,76.5,130),(76.5,130.5,91,133),(48,132,63,131),(74.5,134,93,138),(57,135,73,137),(58,136.5,80,137),(89,142,102,136),(76,142,97,139),(88,141,101,138.5),(49,140,66,136),
(37,144,49,140),(45,142,64,138),(60,141,80,139),(72,139,90,146),(66,138,84,141),(33,151,46,146),(35,156,44,146),(46,154,49,143),(52,150,63,140),(56,144,74,142),(70,143,88,151),(78,146,92,142),
(45,150,64,144),(63,143,78,151),(42,154,58,147),(49,155,72,146),(58,149,80,148),(80,151,95,148),(70,152,90,158),(43,157,62,148),(60,150,79,157),(66,156,88,154),(84,152,100,158),(52,158,71,153),(74,150,92,160),
(33,163,52,156),(46,160,67,157),(64,156,82,161),(48,162,66,160),(74,158,90,157)]
order=sorted(range(len(HEAP)),key=lambda i:-(HEAP[i][1]+HEAP[i][3])/2+rnd.uniform(-9,9))
rot_of=[Matrix(r['R']) for r in M['pour']];pos_of=[Vector((r['at'][0],-r['at'][1],0)) for r in M['pour']];pf=[r['frame'] for r in M['pour']]
def pose(f):
    f=max(pf[0],min(pf[-1],f));i=min(range(len(pf)),key=lambda j:abs(pf[j]-f));return rot_of[i],pos_of[i]
def mat3(o,R,t):o.matrix_world=Matrix.Translation(t)@R.to_4x4()
plan=[]
for rank,i in enumerate(order):
    x0,y0,x1,y1=HEAP[i];n=len(HEAP);L=math.hypot(x1-x0,y1-y0);o=stick(f'fry_{i:02d}',L)
    # lying in the heap; later in the list means nearer to the player, and all of it behind the basket
    Rz=Matrix.Rotation(-math.atan2(y1-y0,x1-x0),3,'Z')@Matrix.Rotation(math.radians(rnd.uniform(34,62)),3,'X');end=(Rz,V((x0+x1)/2,-(y0+y1)/2,-330+i*3.2))
    # standing in the basket
    y=h*top-6+rnd.uniform(-3,3.5);x,z=inner(y,.68);st=(Matrix.Rotation(rnd.uniform(-.7,.7),3,'Z')@Matrix.Rotation(math.pi/2,3,'Z')@Matrix.Rotation(rnd.uniform(-1,1),3,'Y'),V(rnd.uniform(-x,x),y,rnd.uniform(-z,z)))
    out_f=3.5+(rank/n)**1.2*11;land=out_f+rnd.uniform(11,14)
    plan.append((o,st,end,out_f,land,rnd.uniform(-1.5,1.5)))
def stand(f):
    """Where every fry is at frame f of the pour."""
    for o,(sR,sp),(eR,ep),t0,t1,spin in plan:
        R,p=pose(min(f,t0));A=R@sR;q=p+R@sp
        if f<=t0:mat3(o,A,q);continue
        k=min(1,(f-t0)/(t1-t0));qa,qb=A.to_quaternion(),eR.to_quaternion()
        if qa.dot(qb)<0:qb.negate()
        r=qa.slerp(qb,k**.8);w=V(q.x+(ep.x-q.x)*k**.75,q.y+(ep.y-q.y)*k**1.7,q.z+(ep.z-q.z)*min(1,k*1.3));s=Matrix.Rotation(spin*math.sin(math.pi*k),3,'Z')
        mat3(o,s@r.to_matrix(),w)
def block(f):
    """The block empties towards the opening."""
    k=max(0,min(1,(f-5)/15));mass.matrix_parent_inverse=Matrix();mass.location=V(0,(h-3)*k*k,0);mass.scale=(1-.35*k,1-k,1-.45*k) if k<.97 else (.001,)*3
    mass.hide_render=k>=.97

# ---- camera and output ------------------------------------------------------------------------------------------------
cam=bpy.data.objects.new('camera',bpy.data.cameras.new('camera'));sc.collection.objects.link(cam);sc.camera=cam
cam.data.type='ORTHO';cam.data.ortho_scale=256;cam.data.clip_end=2000;cam.location=(128,-96,600)
r=sc.render;r.threads_mode='AUTO';r.engine='BLENDER_EEVEE';r.resolution_x,r.resolution_y,r.resolution_percentage=512,384,100;r.film_transparent=True;r.filter_size=.01;sc.eevee.taa_render_samples=1
sc.view_settings.view_transform='Raw';sc.display_settings.display_device='sRGB';r.image_settings.file_format='PNG';r.image_settings.color_mode='RGBA';r.dither_intensity=0
def render(clip,only=None):
    os.makedirs(f'out/{clip}',exist_ok=True)
    for i,row in enumerate(M[clip]):
        if only and i not in only:continue
        mat3(basket,Matrix(row['R']),V(row['at'][0],-row['at'][1],0));loose=clip=='pour'
        if loose:stand(row['frame']);block(row['frame'])
        else:
            block(0);R,p=Matrix(row['R']),V(row['at'][0],-row['at'][1],0)
            for o,(sR,sp),*_ in plan:mat3(o,R@sR,p+R@sp)
        bpy.context.view_layer.update();r.filepath=os.path.join(here,'out',clip,row['picture']);bpy.ops.render.render(write_still=True)
def glb():
    """basket.glb: basket, block and fries with one 'pour' animation at 60 frames a second, positions relative to the basket's resting point."""
    sc.render.fps=60;base=pos_of[-1];last=pf[-1];sc.frame_start,sc.frame_end=0,last;objs=[basket,mass]+[p[0] for p in plan]
    for o in objs:o.rotation_mode='QUATERNION'
    prev={}
    for f in range(0,last+1,1):
        R,p=pose(f);mat3(basket,R,p-base);stand(f);block(f)
        for o in objs:
            if o not in(basket,mass):o.location-=base
            q=o.rotation_quaternion.copy()
            if o in prev and prev[o].dot(q)<0:q.negate();o.rotation_quaternion=q
            prev[o]=q
            for c_ in('location','rotation_quaternion','scale') if o is mass else ('location','rotation_quaternion'):o.keyframe_insert(c_,frame=f)
    mass.hide_render=False
    # plain material for the file; the game puts its own shader on it
    for m in(steel,fry):
        t=m.node_tree;t.nodes.clear();bs=t.nodes.new('ShaderNodeBsdfPrincipled');tx=t.nodes.new('ShaderNodeTexImage');tx.image=img;tx.interpolation='Closest';t.links.new(tx.outputs[0],bs.inputs['Base Color']);t.links.new(tx.outputs[1],bs.inputs['Alpha'])
        t.links.new(bs.outputs[0],t.nodes.new('ShaderNodeOutputMaterial').inputs[0])
    bpy.data.objects.remove(cam)
    bpy.ops.export_scene.gltf(filepath=os.path.join(here,'out','basket.glb'),export_yup=False,export_animations=True,export_animation_mode='ACTIVE_ACTIONS',export_optimize_animation_size=True,export_force_sampling=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(here,'out','basket.blend'),compress=True) if args[0]=='all' else None
print('TRIANGLES',sum(len(o.data.polygons)*2 for o in bpy.data.objects if o.type=='MESH'))
if args[0]=='render':render(args[1],[i for v in args[2:] for i in range(int(v.split('-')[0]),int(v.split('-')[-1])+1)] or None)
if args[0]=='all':
    for k in('drain','carry','pour'):render(k)
if args[0] in('glb','all'):glb()
