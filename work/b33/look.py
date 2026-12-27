# Plays every step of the nine activities of Build 30 in the named languages (all 17 without a name) and lists missing or overflowing text.
#   python work/b33/look.py [--shots] [--only mcrib,pies] [language ...]      pictures (with --shots) go to work/b33/shots/<activity>/<language>
import re,subprocess,sys,glob
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
sys.stdout.reconfigure(encoding='utf-8')
G=glob.glob('C:/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe')[0]
R=Path.cwd();O=R/'work/b33/shots';A=sys.argv[1:];shots='--shots' in A;A=[a for a in A if a!='--shots'];only=None
if '--only' in A:i=A.index('--only');only=A[i+1].split(',');del A[i:i+2]
PARTS={'mcrib':('b30','ab'),'hotcakes':('b30',['mix','grill','table']),'happy':('b30',['-']),'rush':('b30','abc'),'nuggets':('b31','ab'),'drinks':('b31','ab'),'donuts':('b31','ab'),'wraps':('b32','ab'),'pies':('b32','abc')}
L=A or sorted(p.stem for p in (R/'work/b33/modern').glob('*.txt'))
gen=O/'scripts';gen.mkdir(parents=True,exist_ok=True)
for k,(b,_) in PARTS.items():
 s=(R/'work'/b/k/'look.gd').read_text(encoding='utf8')
 s,n=re.subn(r'g\.set_language\((?:"en"|code)\)','g.set_language(OS.get_cmdline_user_args()[2])',s);assert n==1,(k,n)
 if not shots:s=re.sub(r'\n(\s*)(?:await process_frame\n\s*)?root\.get_texture\(\)\.get_image\(\)\.save_png\(.*?\)(; n \+= 1)?\s*?\n',r'\n\1n += 1\n',s);assert 'save_png' not in s,k
 s=s.replace('print("DONE','print("FITS ",g.fits.size()); print("DONE')
 (gen/(k+'.gd')).write_text(s,encoding='utf8')
def run(j):
 k,p,l=j;o=O/k/l;o.mkdir(parents=True,exist_ok=True)
 c=[G]+([] if shots else ['--headless'])+['--path','outputs/source','--script',str(gen/(k+'.gd')),'--',str(o),p,l]
 try:t=subprocess.run(c,capture_output=True,timeout=100).stdout.decode('utf8','replace')
 except subprocess.TimeoutExpired:return j,['TIMEOUT'],0
 bad=re.findall(r'^(?:PROBLEM|SCRIPT ERROR|.*stuck).*$',t,re.M);m=re.search(r'FITS (\d+)',t)
 return j,bad+([] if 'DONE' in t else ['NOT FINISHED '+t[-200:]]),int(m[1]) if m else 0
J=[(k,p,l) for k,(b,ps) in PARTS.items() if not only or k in only for p in ps for l in L];seen={};least={}
with ThreadPoolExecutor(6 if shots else 12) as x:
 for (k,p,l),bad,n in x.map(run,J):
  least[k]=min(least.get(k,9999),n)
  for b in bad:seen.setdefault((k,b),l)
for (k,b),l in sorted(seen.items()):print(k,b)
print(len(J),'runs,',len(seen),'problems; texts measured at least:',least)
