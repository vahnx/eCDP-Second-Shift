const S={btn:()=>t(222,748,190),right:()=>t(496,576,110),pat:()=>t(256,624,60),left:()=>g([[256,624],[120,624],[16,624]],20,90),
lay:()=>g([[432,624],[320,584],[204,544]],20,100),clean:()=>t(464,544,130),tray:()=>g([[368,416],[200,544],[40,688]],20,260),
turn1:()=>g([[320,604],[290,644],[262,684],[262,640]],20,50),a1:()=>g([[256,662],[256,624],[256,588]],16,50),a2:()=>g([[250,624],[250,588],[250,550]],16,50),
a3:()=>g([[244,586],[244,550],[244,512]],16,30),tip1:()=>g([[244,544],[162,610],[80,678]],16,60),a3tip:()=>g([[244,586],[244,550],[244,512],[244,544],[162,610],[80,678]],16,60),
turn2:()=>g([[44,730],[110,706],[186,684],[186,640]],16,50),b1:()=>g([[182,662],[182,624],[182,588]],16,50),b2:()=>g([[178,624],[178,588],[178,550]],16,50),
b3tip:()=>g([[174,586],[174,550],[174,512],[174,544],[126,610],[80,678]],16,60),wipe:()=>g([[110,730],[260,700],[396,648],[396,632],[396,660],[396,632],[396,660],[396,632]],15,130),
saus:()=>g([[128,640],[180,560],[190,524]],16,40),last:()=>t(158,408,30)}
const Q=async(ck,name,...f)=>{await ld(ck);for(const x of f.slice(0,-1))await x();await H(name,f[f.length-1],rd)}
// slow stroke that reports the counters whenever they change
const P=async(ck,name,pts,seg=20,after=40)=>{await ld(ck);let l='',o=[];const c=async s=>{const v=(await rd()).join('/');if(v!=l){o.push(s+'='+v);l=v}}
 await c('start');await p.mouse.move(264+pts[0][0],pts[0][1]);await p.mouse.down();await wf(6);await c('down')
 for(let i=1;i<pts.length;i++){const [a,b]=pts[i-1],[x,y]=pts[i];for(let k=1;k<=5;k++){const u=Math.round(a+(x-a)*k/5),w=Math.round(b+(y-b)*k/5);await p.mouse.move(264+u,w);await wf(seg/5);await c(u+','+w)}}
 await p.mouse.up();await wf(after);await c('up');log.push(name+': '+o.join(' '))}
// move slowly from the last point of pre toward b and report where the points change
const E=async(ck,name,pre,b,n=16)=>{await ld(ck);await p.mouse.move(264+pre[0][0],pre[0][1]);await p.mouse.down();await wf(6);for(const q of pre.slice(1)){await p.mouse.move(264+q[0],q[1],{steps:4});await wf(8)}
 const a=pre[pre.length-1];let v=(await rd())[0],o=[];for(let k=1;k<=n;k++){const x=Math.round(a[0]+(b[0]-a[0])*k/n),y=Math.round(a[1]+(b[1]-a[1])*k/n);await p.mouse.move(264+x,y);await wf(3);const w=(await rd())[0];if(w!=v){o.push('+'+(w-v)+'@'+x+','+y);v=w}}
 await p.mouse.up();await wf(20);const w=(await rd())[0];if(w!=v)o.push('+'+(w-v)+' after');log.push(name+' '+o.join(' '))}
const T=async(x,y)=>{await p.mouse.move(264+x,y);await p.mouse.down();await wf(6);await p.mouse.up()}
// film: a paused capture every k frames, n times
const film=async(n,c,k)=>{for(let i=0;i<c;i++){await wf(k);await cap(n+String(i).padStart(2,'0'))}}
// down, drag through points without capturing; pen stays down
const D=async(pts,seg=16)=>{await p.mouse.move(264+pts[0][0],pts[0][1]);await p.mouse.down();await wf(6);await M(pts[0],pts.slice(1),seg)}
const M=async(from,pts,seg=16)=>{let a=from;for(const b of pts){for(let k=1;k<=4;k++){await p.mouse.move(264+a[0]+(b[0]-a[0])*k/4,a[1]+(b[1]-a[1])*k/4);await wf(seg/4)}a=b}}
const U=()=>p.mouse.up()
const other=async(i,n)=>{await ld('study');await wf(10);for(let k=0;k<i-3;k++)await t(484,722,24);await t(256,710,50);await cap(n+'_a');await t(256,710,120);for(let k=0;k<7;k++){await cap(n+'_c'+k);await t(420,666,60)}
 await t(256,620,150);await cap(n+'_s0');const v=[];const m=async s=>{v.push(s+' '+(await rd()).join('/'))};await m('start')
 for(const s of ['btn','right','pat','left','lay','btn','clean','tray','turn1','a1','a2']){await S[s]();await m(s);await cap(n+'_z'+v.length)};log.push(n+': '+v.join(', '))}
