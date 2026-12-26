import sys,glob
from PIL import Image
fs=sorted(glob.glob('work/b28/remake/shots/'+sys.argv[2])); w=int(sys.argv[3]); a,b=int(sys.argv[4]),int(sys.argv[5]); fs=fs[a:b]
c=1536//w; h=w*3//2; s=Image.new('RGB',(c*w,h*((len(fs)+c-1)//c)))
for i,f in enumerate(fs): s.paste(Image.open(f).convert('RGB').resize((w,h),Image.LANCZOS),(i%c*w,i//c*h))
s.save(sys.argv[1]); print(len(fs),[f.split('en_')[-1][:-4] for f in fs])
