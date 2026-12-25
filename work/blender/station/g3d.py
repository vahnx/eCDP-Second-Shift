"""Our own reader for the DS 3D files of the supplied game (models, joint animation, visibility animation). Local use only.
Written from the public description of the formats; nothing is taken from ecdp-rust. Matrices follow the DS: row vectors, v * M."""
import struct,math
u8=lambda d,o:d[o]
u16=lambda d,o:struct.unpack_from('<H',d,o)[0]
s16=lambda d,o:struct.unpack_from('<h',d,o)[0]
u32=lambda d,o:struct.unpack_from('<I',d,o)[0]
s32=lambda d,o:struct.unpack_from('<i',d,o)[0]
fx=lambda v:v/4096
ID=[1,0,0, 0,1,0, 0,0,1, 0,0,0] # 3 x 3 row by row, then the translation
def mul(a,b): # first a, then b
    r=[sum(a[i*3+k]*b[k*3+j] for k in range(3)) for i in range(4) for j in range(3)]
    for j in range(3):r[9+j]+=b[9+j]
    return r
def app(v,m,t=1):return [v[0]*m[j]+v[1]*m[3+j]+v[2]*m[6+j]+t*m[9+j] for j in range(3)]
def sections(d):return {d[o:o+4]:o for o in(u32(d,16+4*i) for i in range(u16(d,14)))}
def table(d,o):
    """A name table: [(name, offset of its data)]"""
    n=d[o+1];e=o+u16(d,o+6);size=u16(d,e);names=e+u16(d,e+2)
    return [(d[names+16*i:names+16*i+16].split(b'\0')[0].decode('ascii','replace'),e+4+i*size) for i in range(n)]
def pivot(k,neg,rc,rd,a,b):
    r=[0.0]*9;r[k]=-1.0 if neg else 1.0;R,C=divmod(k,3);rows=[i for i in range(3) if i!=R];cols=[i for i in range(3) if i!=C]
    r[rows[0]*3+cols[0]]=a;r[rows[0]*3+cols[1]]=b;r[rows[1]*3+cols[0]]=-b if rc else b;r[rows[1]*3+cols[1]]=-a if rd else a
    return r
PARAMS={0x10:1,0x11:0,0x12:1,0x13:1,0x14:1,0x15:0,0x16:16,0x17:12,0x18:16,0x19:12,0x1a:9,0x1b:3,0x1c:3,0x20:1,0x21:1,0x22:1,0x23:2,0x24:1,0x25:1,0x26:1,0x27:1,0x28:1,0x29:1,0x2a:1,0x2b:1,0x30:1,0x31:1,0x32:1,0x33:1,0x34:32,0x40:1,0x41:0}
def s10(v):return (v&1023)-1024*((v>>9)&1)
def drawlist(d,o,n):
    """Primitive groups: [(kind, [(position, normal or None, colour or None, uv, matrix slot)])]"""
    end=o+n;out=[];cur=None;v=[0,0,0];nor=col=None;uv=(0,0);slot=None
    while o<end:
        cs=d[o:o+4];o+=4
        for c in cs:
            k=PARAMS.get(c,0);p=[u32(d,o+4*i) for i in range(k)];o+=4*k
            if c==0x14:slot=p[0]&31
            elif c==0x20:col=tuple((p[0]>>s&31)/31 for s in(0,5,10));nor=None
            elif c==0x21:nor=tuple(s10(p[0]>>s)/512 for s in(0,10,20));col=None
            elif c==0x22:uv=(struct.unpack('<h',struct.pack('<H',p[0]&65535))[0]/16,struct.unpack('<h',struct.pack('<H',p[0]>>16))[0]/16)
            elif c==0x40:cur=(p[0]&3,[]);out.append(cur)
            elif 0x23<=c<=0x28:
                S=lambda x:fx((x&65535)-65536*((x>>15)&1))
                if c==0x23:v=[S(p[0]),S(p[0]>>16),S(p[1])]
                elif c==0x24:v=[s10(p[0]>>s)/64 for s in(0,10,20)]
                elif c==0x25:v=[S(p[0]),S(p[0]>>16),v[2]]
                elif c==0x26:v=[S(p[0]),v[1],S(p[0]>>16)]
                elif c==0x27:v=[v[0],S(p[0]),S(p[0]>>16)]
                else:v=[v[i]+s10(p[0]>>s)/4096 for i,s in enumerate((0,10,20))]
                cur[1].append((tuple(v),nor,col,uv,slot))
            elif c==0x1b:raise ValueError('scale inside a draw list')
    return out
def triangles(groups):
    for kind,v in groups:
        if kind==0:yield from(v[i:i+3] for i in range(0,len(v)-2,3))
        elif kind==1:
            for i in range(0,len(v)-3,4):yield [v[i],v[i+1],v[i+2]];yield [v[i],v[i+2],v[i+3]]
        elif kind==2:
            for i in range(len(v)-2):yield [v[i],v[i+1],v[i+2]] if i%2==0 else [v[i+1],v[i],v[i+2]]
        else:
            for i in range(0,len(v)-3,2):yield [v[i],v[i+1],v[i+3]];yield [v[i],v[i+3],v[i+2]]
rgb=lambda c:tuple((c>>s&31)/31 for s in(0,5,10))
class Model:pass
def models(d):
    b=sections(d)[b'MDL0'];r=[]
    for name,e in table(d,b+8):
        o=b+u32(d,e);m=Model();m.name=name;m.scale=fx(s32(d,o+0x1c));nn,nm,ns=d[o+0x17],d[o+0x18],d[o+0x19]
        nd=o+0x40;m.nodes=[]
        for nname,q in table(d,nd):
            p=nd+u32(d,q);f=u16(d,p);a0=fx(s16(d,p+2));p+=4;T,R,S=[0,0,0],ID[:9],[1,1,1]
            if not f&1:T=[fx(s32(d,p+4*i)) for i in range(3)];p+=12
            if not f&2:
                if f&8:R=pivot(f>>4&15,f&0x100,f&0x200,f&0x400,fx(s16(d,p)),fx(s16(d,p+2)));p+=4
                else:R=[a0]+[fx(s16(d,p+2*i)) for i in range(8)];p+=16
            if not f&4:S=[fx(s32(d,p+4*i)) for i in range(3)]
            m.nodes.append((nname,T,R,S))
        q=o+u32(d,o+8);m.mats=[]
        for mname,e2 in table(d,q+4):
            p=q+u32(d,e2);da,se,pa,_,ti=[u32(d,p+4+4*i) for i in range(5)];fl=u16(d,p+0x1e)
            m.mats.append(dict(name=mname,dif=rgb(da),amb=rgb(da>>16),spe=rgb(se),emi=rgb(se>>16),vtx=bool(da&0x8000),lights=pa&15,cull=pa>>6&3,alpha=(pa>>16&31)/31,mode=pa>>4&3,repeat=(ti>>16&1,ti>>17&1),flip=(ti>>18&1,ti>>19&1),size=(u16(d,p+0x20),u16(d,p+0x22)),flag=fl,tex=None,pal=None))
        for key,at in(('tex',0),('pal',2)):
            for tname,e2 in table(d,q+u16(d,q+at)):
                l=q+u16(d,e2)
                for i in range(d[e2+2]):m.mats[d[l+i]][key]=tname
        q=o+u32(d,o+12);m.shapes=[]
        for sname,e2 in table(d,q):
            p=q+u32(d,e2);m.shapes.append(drawlist(d,p+u32(d,p+8),u32(d,p+12)))
        # the drawing programme: which node, material and shape belong together
        p=o+u32(d,o+4);m.parent=[-1]*len(m.nodes);m.calls=[];slots={};cur=0;mat=0;m.odd=set();m.hidden=set()
        while True:
            c=d[p];k,opt=c&31,c>>5;p+=1
            if k==1:break
            if k==2:
                if not d[p+1]&1:m.hidden.add(d[p])
                vis=d[p];p+=2
            elif k==3:cur=slots.get(d[p],0);p+=1
            elif k==4:mat=d[p];p+=1
            elif k==5:m.calls.append((vis,cur,mat,d[p],dict(slots)));p+=1
            elif k==6:
                n,par=d[p],d[p+1];p+=3;m.parent[n]=par if par!=n else -1;cur=n
                if opt&1:slots[d[p]]=n;p+=1
                if opt&2:p+=1
            elif k in(7,8):m.odd.add('billboard');p+=1+(opt&1)+(opt>>1&1)
            elif k==9:m.odd.add('mix');n=d[p+1];slots[d[p]]=d[p+3];p+=2+3*n
            elif k==10:p+=8
            elif k in(12,13):p+=2
        r.append(m)
    return r
def textures(d):
    from PIL import Image
    b=sections(d)[b'TEX0'];T={};info=lambda o:u32(d,b+o)
    pals={n:(u16(d,e)<<3,u16(d,e+2)) for n,e in table(d,b+u16(d,b+0x34))};pd=b+info(0x38);reg=b+info(0x14);com=b+info(0x24);idx=b+info(0x28)
    entries=table(d,b+u16(d,b+0xe))
    def make(name,pal):
        p=u32(d,dict(entries)[name]);w,h,f,clear=8<<(p>>20&7),8<<(p>>23&7),p>>26&7,p>>29&1;at=(p&65535)<<3;base=pd+pals[pal][0] if pal else 0
        C=lambda i,o=0:u16(d,base+o+2*i);col=lambda c,a=255:tuple(((c>>s&31)*255+15)//31 for s in(0,5,10))+(a,)
        im=Image.new('RGBA',(w,h));z=im.load()
        for y in range(h):
            for x in range(w):
                i=y*w+x
                if f in(1,6):
                    v=d[reg+at+i];c,a=(v&31,(v>>5)*255//7) if f==1 else(v&7,(v>>3)*255//31);z[x,y]=col(C(c),a)
                elif f in(2,3,4):
                    bits={2:2,3:4,4:8}[f];v=d[reg+at+i*bits//8]>>(i*bits%8)&((1<<bits)-1);z[x,y]=(0,0,0,0) if clear and v==0 else col(C(v))
                elif f==7:v=u16(d,reg+at+2*i);z[x,y]=col(v,255*(v>>15))
                elif f==5:
                    t=(y//4)*(w//4)+x//4;v=d[com+at+t*4+y%4]>>(2*(x%4))&3;q=u16(d,idx+at//2+t*2);o=(q&0x3fff)*4;md=q>>14;c0,c1=C(0,o),C(1,o)
                    mix=lambda a,b_,m,n,s:tuple((i_*m+j*n)//s for i_,j in zip(col(a),col(b_)))[:3]+(255,)
                    z[x,y]=[lambda:col(c0),lambda:col(c1),lambda:(col(C(2,o)) if md in(0,2) else mix(c0,c1,1,1,2) if md==1 else mix(c0,c1,5,3,8)),lambda:((0,0,0,0) if md<2 else col(C(3,o)) if md==2 else mix(c0,c1,3,5,8))][v]()
        return im,f
    return make,[n for n,_ in entries]
def joints(d):
    """[(name, frames, function(frame) -> {node: (T, R, S) with None where the model's own value stays})]"""
    b=sections(d)[b'JNT0'];r=[]
    for name,e in table(d,b+8):
        o=b+u32(d,e);nf,nn=u16(d,o+4),u16(d,o+6);r3,r5=o+u32(d,o+12),o+u32(d,o+16);tr=[]
        def key(info,f):
            step=1<<(info>>30);last=info>>16&0x1fff
            if step==1:return f,f,0
            if f>=last:q=last//step+(f-last);return q,q,0
            return f//step,f//step+1,(f%step)/step
        def scalar(p,n=1):
            info,at=u32(d,p),o+u32(d,p+4);half=info>>29&1
            rd=(lambda i:fx(s16(d,at+2*i*n))) if half else(lambda i:fx(s32(d,at+4*i*n)))
            def g(f):i,j,t=key(info,f);return rd(i) if not t else rd(i)*(1-t)+rd(j)*t
            return g
        def rotation(v):
            if v&0x8000:q=r3+(v&0x7fff)*6;k=u16(d,q);return pivot(k&15,k&16,k&32,k&64,fx(s16(d,q+2)),fx(s16(d,q+4)))
            q=[s16(d,r5+v*10+2*i) for i in range(5)];a=[fx(x>>3) for x in q];l=q[4]&7
            for i in range(4):l=l<<3|(q[i]&7)
            a.append(fx(((l<<3&65535)-65536*(l>>12&1))>>3));return a+[a[1]*a[5]-a[2]*a[4],a[2]*a[3]-a[0]*a[5],a[0]*a[4]-a[1]*a[3]]
        for n in range(nn):
            p=o+u16(d,o+20+2*n);t=u32(d,p);p+=4;T=R=S=None;node=t>>24
            if t&1:tr.append((node,lambda f:[0,0,0],lambda f:ID[:9],lambda f:[1,1,1]));continue
            if t&2:T=lambda f:[0,0,0]
            elif not t&4:
                g=[]
                for a in range(3):
                    if t&(8<<a):g.append(lambda f,v=fx(s32(d,p)):v);p+=4
                    else:g.append(scalar(p));p+=8
                T=lambda f,g=g:[h(f) for h in g]
            if t&0x40:R=lambda f:ID[:9]
            elif not t&0x80:
                if t&0x100:v=rotation(u16(d,p));p+=4;R=lambda f,v=v:v
                else:
                    info,at=u32(d,p),o+u32(d,p+4);p+=8
                    def R(f,info=info,at=at):
                        i,j,k=key(info,f);a=rotation(u16(d,at+2*i))
                        if not k:return a
                        c=rotation(u16(d,at+2*j));a=[x*(1-k)+y*k for x,y in zip(a,c)];q=[]
                        for h in(0,3):l=math.sqrt(sum(x*x for x in a[h:h+3])) or 1;q+=[x/l for x in a[h:h+3]]
                        return q+[q[1]*q[5]-q[2]*q[4],q[2]*q[3]-q[0]*q[5],q[0]*q[4]-q[1]*q[3]]
            if t&0x200:S=lambda f:[1,1,1]
            elif not t&0x400:
                g=[]
                for a in range(3):
                    if t&(0x800<<a):g.append(lambda f,v=fx(s32(d,p)):v);p+=8
                    else:g.append(scalar(p,2));p+=8
                S=lambda f,g=g:[h(f) for h in g]
            tr.append((node,T,R,S))
        r.append((name,nf,lambda f,tr=tr:{n:(T and T(f),R and R(f),S and S(f)) for n,T,R,S in tr}))
    return r
def visible(d):
    b=sections(d)[b'VIS0'];r=[]
    for name,e in table(d,b+8):
        o=b+u32(d,e);nf,nn=u16(d,o+4),u16(d,o+6)
        r.append((name,nf,nn,lambda f,n,o=o,nn=nn:u32(d,o+12+(f*nn+n)//32*4)>>((f*nn+n)%32)&1))
    return r
def pose(m,anim=None,f=0,root=None):
    """World matrix of every node. root: (T, R, S) that replaces the first node's, as the game does."""
    got=anim(f) if anim else {};out=[]
    for i,(_,T,R,S) in enumerate(m.nodes):
        t,r,s=got.get(i,(None,)*3);t=T if t is None else t;r=R if r is None else r;s=S if s is None else s
        if i==0 and root:t,r,s=[b if b is not None else a for a,b in zip((t,r,s),root)]
        l=[r[a*3+j]*s[a] for a in range(3) for j in range(3)]+list(t);out.append(l)
    done={}
    def w(i):
        if i not in done:done[i]=out[i] if m.parent[i]<0 else mul(out[i],w(m.parent[i]))
        return done[i]
    return [w(i) for i in range(len(out))]
