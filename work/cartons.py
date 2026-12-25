from pathlib import Path
from shutil import copyfile
src=Path("outputs/source")
p=src/'main.gd'
s=p.read_text(encoding='utf8')
for i in range(1,4):
 for key,shot in [('bag','stage4' if i==1 else 'final'+str(i-1)),('filled','serve'+str(i))]:
  copyfile('work/'+shot+'.png',src/'en'/(key+str(i)+'.png'))
s=s.replace('key = "bag1" if state=="bag" else "filled1"','key = state+str(carton)')
a=s.index('		if carton>1:')
b=s.index('		if state=="bag":',a)
s=s[:a]+s[b:]
s=s.replace('part("filled1",112,579,74,90,pos-Vector2(37,45))','part("filled1",116,580,66,90,pos-Vector2(33,45))')
p.write_text(s,encoding='utf8')
