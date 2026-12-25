// The grill activities other than Sausage. N = ten, four or teri; checkpoints work/b3/N*.state.gz
const D2=a=>{let r=[];for(let i=0;i<a.length;i+=2)r.push([a[i]*2,a[i+1]*2+384]);return r}
const ROW={ten:7,four:8,teri:9}
const menu=async N=>{await ld('study');await wf(10);for(let k=0;k<ROW[N]-3;k++)await t(484,722,24)
 await t(256,710,50);await wf(170);await cap(N+'_menu');await T(256,710);await wf(170);await cap(N+'_k0');for(let i=1;i<5;i++){await T(420,666);await wf(i==1?170:70);await cap(N+'_k'+i)};await T(420,666);await wf(170);await cap(N+'_k5')
 await t(256,620,150);await save(N+'1')}
// where each shake goes, from RUST-REFERENCE (DS pixels, one spot above every patty)
const SPOTS={ten:[[124,96],[86,96],[84,77],[121,77],[118,58],[82,58],[80,39],[115,39]],four:[[123,90],[83,90],[81,68],[120,68],[117,46],[79,46]]}
const front=async N=>{await ld(N+'1');await cap(N+'_shut');await S.btn();await sm('open');await S.right();await S.pat();await sm('pat');await save(N+'4');await cap(N+'_frz1');await S.left();await save(N+'5')
 await D([[432,624],[330,584]],20);await cap(N+'_hold');await M([330,584],[[204,544]],16);await film(N+'_lay',14,4);await U();await wf(80);await sm('lay');await cap(N+'_raw');await S.btn();await sm('close');await save(N+'7')
 if(N!='teri'){await S.clean();await sm('clean')};await save(N+'8');await D([[368,416]]);await M([368,416],[[300,500],[60,700]]);await film(N+'_cook',16,10);await U();await wf(80);await sm('tray');await save(N+'9')}
const shake=async N=>{await ld(N+'9');await cap(N+'_9s');await D(D2([131,148,131,120]));await cap(N+'_sh0');let a=D2([131,120])[0],i=0
 for(const s of SPOTS[N]){const [b]=D2(s);await M(a,[b],10);await wf(4);if(i==0)await cap(N+'_sh1');await M(b,[[b[0],b[1]+10]],12);await wf(8);if(i==0)await cap(N+'_sh2');await wf(14);a=[b[0],b[1]+10];i++}
 await U();await wf(40);await sm('season');await save(N+'A');await cap(N+'_seasoned')}
// column c (0 right, 1 left): start stroke, then the pushes and the lift with the tray, in DS pixels
const TURN={ten:{first:[[160,110,131,150,131,142,131,128],[22,173,93,150,93,142,93,128]],push:[[128,139,128,102],[125,120,125,83],[122,101,122,64]],left:[[91,139,91,102],[89,120,89,83],[87,101,87,64]],top:[122,87]},
 four:{first:[[160,110,130,144,130,136,130,122],[22,173,90,144,90,136,90,122]],push:[[127,130,127,93],[124,108,124,71]],left:[[88,130,88,93],[86,108,86,71]],top:[124,86]}}
TURN.teri=TURN.ten
const col=async(N,c)=>{const k=TURN[N],L='BC'[c],f=D2(k.first[c]);await wf(8);await cap(N+L+'_0');await D(f.slice(0,3));await M(f[2],[f[3]]);await film(N+L+'_t0',9,4);await U();await wf(24);await sm(L+' front');await cap(N+L+'_1')
 const ps=c?k.left:k.push;for(let i=0;i<ps.length;i++){const q=D2(ps[i]),last=i==ps.length-1;await D([q[0],[q[0][0],q[0][1]-22]]);await M([q[0][0],q[0][1]-22],[q[1]]);await film(N+L+'_t'+(i+1),last?5:9,last?5:4)
  if(last){await M(q[1],[[c?140:200,600]]);await cap(N+L+'_load');await M([c?140:200,600],[[80,690]]);await film(N+L+'_tip',8,4)}
  await U();await wf(24);await sm(L+' push'+i);await cap(N+L+'_'+(i+2))}}
const turn=async(N,from)=>{await ld(N+from);await col(N,0);await save(N+'E');await col(N,1);await save(N+'I')}
const towel=async N=>{await ld(N+'I');await wf(8);await cap(N+'_two');await D([[110,730],[180,720]]);await cap(N+'_w0');await M([180,720],[[260,700]]);await cap(N+'_w1');await M([260,700],[[396,648],[396,632],[396,660],[396,632],[396,660],[396,632]],16);await U();await wf(130);await sm('towel');await save(N+'J');await cap(N+'_J')
 await D([[128,640],[300,560]]);await cap(N+'_J1');await U();await ld(N+'J');await wf(306,1);for(let i=0;i<4;i++){await wf(11);await cap(N+'_JH'+i)}}
const slot=async(N,xs)=>{for(const x of xs){await ld(N+'J');const a=await rd();await g([[128,640],[x+20,580],[x,536]],20,40);const b=await rd();log.push(N+' slot '+x+' +'+(b[0]-a[0]));if(b[0]>a[0]){await save(N+'K');await cap(N+'_K');await wf(306,1);for(let i=0;i<3;i++){await wf(11);await cap(N+'_KH'+i)};break}}}
const timer=async(N,xs)=>{for(const x of xs){await ld(N+'K');const a=await rd();await t(x,452,30);const b=await rd();log.push(N+' timer '+x+' +'+(b[0]-a[0]));if(b[0]>a[0]){await ld(N+'K');await T(x,452);await film(N+'_fin',3,6);break}}}
const close=async N=>{await ld(N+'5');await S.lay();await T(222,748);await film(N+'_close',12,10)}
