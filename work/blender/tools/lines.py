import json,math
from PIL import Image,ImageDraw
F=json.load(open('fit.json'));a,b,h,c,e,g0y,g0z,g1y,g1z=F['shape']
P={f+'T'+l:(x*a,h,z*b) for f,z in(('F',1),('B',-1)) for l,x in(('L',-1),('R',1))};P|={f+'B'+l:(x*c,0,z*e) for f,z in(('F',1),('B',-1)) for l,x in(('L',-1),('R',1))};P|={'G0':(0,g0y,g0z),'G1':(0,g1y,g1z),'R':(0,h,b)}
E=[('FTL','FTR'),('FTR','BTR'),('BTR','BTL'),('BTL','FTL'),('FBL','FBR'),('FBL','FTL'),('FBR','FTR'),('BBL','BTL'),('BBR','BTR'),('FBR','BBR'),('FBL','BBL'),('BBL','BBR'),('R','G0'),('G0','G1')]
def rot(v):
    t=math.hypot(*v);k=[q/t for q in v];s,c=math.sin(t),math.cos(t);x,y,z=k;d=1-c
    return [[c+x*x*d,x*y*d-z*s,x*z*d+y*s],[y*x*d+z*s,c+y*y*d,y*z*d-x*s],[z*x*d-y*s,z*y*d+x*s,c+z*z*d]]
K=[('tip',0),('tip',6),('tip',12),('pour',0),('pour',6),('pour',12),('pour',18),('pour',40),('pour',62),('pour',68),('pour',74),('pour',84),('lift',2),('lift',10),('lift',26),('lift',44)]
T={'tip':json.load(open('cap/track_c.json')),'lift':json.load(open('cap/track_d.json')),'pour':json.load(open('cap/track_a.json'))|json.load(open('cap/track_b.json'))}
s=Image.new('RGB',(8*250,2*310))
for i,(n,k) in enumerate(K):
    p=T[n][str(k)];R=rot(p[:3]);x0=max(0,min(156,int(p[3]-45)));y0=max(0,min(82,int(p[4]-70)))
    im=Image.open(f'cap/{n}_{k:03d}.png').convert('RGB').crop((0,384,512,768)).resize((256,192),0).crop((x0,y0,x0+100,y0+110)).resize((300,330),0);d=ImageDraw.Draw(im)
    q={m:((sum(R[0][j]*v[j] for j in range(3))+p[3]-x0)*3,(-sum(R[1][j]*v[j] for j in range(3))+p[4]-y0)*3) for m,v in P.items()}
    for u,v in E:d.line((q[u],q[v]),fill='cyan',width=1)
    d.text((2,2),f'{n}{k} {p[5]:.2f}',fill='blue');s.paste(im.resize((250,275)),(i%8*250,i//8*310))
s.save('cap/_o.png')
for n in('tip','lift'):
    for k,p in list(T[n].items())[::6]:
        R=rot(p[:3]);print(n,k,'x',round(p[3],1),'y',round(p[4],1),'yaw',round(math.degrees(math.atan2(R[0][2],R[2][2])),1),'pitch',round(math.degrees(math.asin(-R[1][2])),1),'roll',round(math.degrees(math.atan2(R[1][0],R[1][1])),1))
