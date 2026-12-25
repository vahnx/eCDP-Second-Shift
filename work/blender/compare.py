"""Puts the renders on the kitchen picture and next to the original.
python compare.py look FILE NAME...     enlarged pairs of some pictures
python compare.py score                 differences per clip, in numbers
python compare.py sheet|clip            the comparison picture | the comparison video"""
import sys,json,os,glob,subprocess
from PIL import Image,ImageDraw,ImageChops
os.chdir(os.path.dirname(os.path.abspath(__file__)))
M=json.load(open('motion.json'))
clip_of=lambda n:{'lift':'drain','tip':'carry','pour':'pour'}[n.split('_')[0]]
_bg={}
def bg(clip):
    if clip not in _bg:
        k='bg_fryer' if clip=='drain' else 'bg_table';im=Image.open(f'cap/{k}.png').convert('RGB');front=None
        if clip!='drain':
            # the scoop stands in front of the heap: its grey pixels go on top again
            front=Image.new('L',im.size,0)
            for y in range(140,192):
                for x in range(78,126):
                    p=im.getpixel((x,y))
                    if max(p)-min(p)<14 and max(p)<190:front.putpixel((x,y),255)
            front=front.resize((512,384),0)
        _bg[clip]=(im.resize((512,384),0),front)
    return _bg[clip]
def orig(n):return Image.open(f'cap/{n}.png').convert('RGB').crop((0,384,512,768))
def ours(n,small=False):
    c=clip_of(n);b,front=bg(c);im=b.copy();r=Image.open(f'out/{c}/{n}.png').convert('RGBA')
    if small:r=r.resize((256,192),0).resize((512,384),0)
    im.paste(r,(0,0),r)
    if front:im.paste(b,(0,0),front)
    return im
def live(n):return Image.open(f'out/live/{n}.png').convert('RGB').crop((0,384,512,768))
def live_ds(n):return Image.open(f'out/live_ds/{n}.png').convert('RGB').crop((0,384,512,768))
def box(n):
    row=next(r for r in M[clip_of(n)] if r['picture']==n);x,y=row['at'];x0=max(0,min(512-240,int(2*x-110)));y0=max(0,min(384-260,int(2*y-170)));return(x0,y0,x0+240,y0+260)
def label(im,t):ImageDraw.Draw(im).text((4,2),t,fill='blue')
if __name__=='__main__':
    job=sys.argv[1]
    if job=='look':
        ns=sys.argv[3:];s=Image.new('RGB',(len(ns)*244,3*264),'white')
        for i,n in enumerate(ns):
            for j,im in enumerate((orig(n),ours(n),ours(n,True))):
                q=im.crop(box(n));label(q,['original ','2x ','DS size '][j]+n);s.paste(q,(i*244,j*264))
        s.save(sys.argv[2])
    if job=='score':
        # Only the area around the basket and the heap counts; 'shape' is how much of the changed area both share.
        # 'score live' judges the pictures drawn by Godot instead of the Blender renders
        draw={'live':live,'live_ds':live_ds}.get(sys.argv[-1],ours)
        for clip in(('carry','pour') if draw is not ours else ('drain','carry','pour')):
            v=[];small=[];io=[]
            for row in M[clip]:
                n=row['picture'];o=orig(n).resize((256,192),0);b=bg(clip)[0].resize((256,192),0);u=draw(n).resize((256,192),0);x=(0,33,(256 if clip=='drain' else 88),(145 if clip=='drain' else 192))
                if clip=='pour' and row['frame']<4 or clip=='drain' and row['frame']<20:continue # the pink ring of the original
                A,B,C=[list(q.crop(x).convert('RGB').getdata()) for q in(o,u,b)]
                ma=[max(abs(i-j) for i,j in zip(p,q))>24 for p,q in zip(A,C)];mb=[max(abs(i-j) for i,j in zip(p,q))>24 for p,q in zip(B,C)]
                io.append(sum(i and j for i,j in zip(ma,mb))/max(1,sum(i or j for i,j in zip(ma,mb))))
                # average colour difference inside the changed area, after a 4 x 4 blur, as seen at arm's length
                p,q=[k.crop(x).resize(((x[2]-x[0])//4,(x[3]-x[1])//4),Image.BOX) for k in(o,u)];d=list(ImageChops.difference(p,q).getdata());w=list(Image.eval(ImageChops.difference(p,b.crop(x).resize(p.size,Image.BOX)).convert('L'),lambda t:255 if t>8 else 0).getdata())
                e=[sum(t)/3 for t,k in zip(d,w) if k];v.append(sum(e)/max(1,len(e)))
            print(f'{clip}: {len(v)} pictures, shared shape {sum(io)/len(io):.2f} (lowest {min(io):.2f}), blurred colour difference {sum(v)/len(v):.1f} of 255 (highest {max(v):.1f})')
    if job=='sheet':
        ns='lift_026 tip_000 tip_008 pour_000 pour_006 pour_012 pour_020 pour_084'.split();s=Image.new('RGB',(len(ns)*244+70,5*264+18),'white');d=ImageDraw.Draw(s)
        for j,t in enumerate(('Original\n(DS)','Blender\n2x size','Blender\nDS size','Godot live\n2x size','Godot live\nDS size')):d.text((4,j*264+130),t,fill='black')
        for i,n in enumerate(ns):
            for j,k in enumerate((orig,ours,lambda n:ours(n,True),live,live_ds)):
                if k in(live,live_ds) and n[0]=='l':d.text((74,j*264+130),'not drawn live in this test',fill='gray');continue
                s.paste(k(n).crop(box(n)),(70+i*244,j*264+18))
            d.text((72+i*244,4),n,fill='black')
        s.save('out/comparison.png')
    if job=='clip':
        # original | Blender at 2x | Godot live, at the frame numbers of the original, 60 a second; the pour is then shown at a quarter speed
        os.makedirs('out/clip',exist_ok=True)
        for f in glob.glob('out/clip/*.png'):os.remove(f)
        k=0
        def put(n,times,note):
            global k
            s=Image.new('RGB',(1536,400),'white')
            for j,(im,t) in enumerate(((orig(n),'Original'),(ours(n),'Blender'),(live(n) if n[0]!='l' else ours(n,True),'Godot live' if n[0]!='l' else 'Blender, DS size'))):s.paste(im,(j*512,16));ImageDraw.Draw(s).text((j*512+4,3),f'{t}   {n}   {note}',fill='black')
            for _ in range(times):s.save(f'out/clip/{k:05d}.png',compress_level=1);k+=1
        for clip,slow in(('drain',1),('carry',1),('pour',1),('pour',4)):
            rows=M[clip]
            for r,q in zip(rows,rows[1:]+[None]):put(r['picture'],min(12,(q['frame']-r['frame'])*slow if q else 20),'quarter speed' if slow>1 else '')
        subprocess.run(['ffmpeg','-y','-loglevel','error','-framerate','60','-i','out/clip/%05d.png','-c:v','libx264','-crf','16','-pix_fmt','yuv420p','out/comparison.mp4'],check=True);print(k,'frames')
