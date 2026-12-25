import sys;sys.path.insert(0,'work/b4')
from clean import *
S=sys.argv[1]
m,e,st,se,ch,pk,rs=[load(n) for n in ('main','exercise','study','self','choice','pink','result')]
T=[108,146,256,192];log={}
mt=[(0,0,256,150)] # logo and figures in main
log['study msg']=clone(st,(50,88,206,104),[(e,[(100,150,256,192)])],(20,8))
log['exercise title']=clone(e,(84,151,256,192),[(m,[(0,0,256,132)])],(30,6),True)
log['study title']=clone(st,(138,151,256,192),[(e,[]),(m,[(0,0,256,132)])],(30,6),True)
log['main sub']=clone(m,(100,113,250,127),[(e,[])],(12,8),True)
log['pink msg']=clone(pk,(48,362,206,384),[(m,[])],(0,0),True)
print(log)
out=Image.new('RGB',(1040,1560))
for i,a in enumerate((e,st,m,pk)):out.paste(full(a),((i%2)*520,(i//2)*780))
out.save(S+'/t1.png')
