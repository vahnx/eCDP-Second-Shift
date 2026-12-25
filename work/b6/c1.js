const dn=async(pts,n,w=8)=>{await p.mouse.move(264+pts[0][0],pts[0][1]);await p.mouse.down();await wf(6);for(const q of pts.slice(1)){await p.mouse.move(264+q[0],q[1],{steps:5});await wf(w)}await shot(n)}
const up=async(w=30)=>{await p.mouse.up();await wf(w)}
const st=async(n,k,f=4)=>{for(let i=0;i<k;i++){await shot(n+String(i).padStart(2,'0'));await wf(f)}}
await ld('egg0');await shot('G_closed');await S.lid();await shot('G_open')
await dn([[453,550],[430,700]],'G_oil_low');await dn([[430,700],[60,440]],'x').catch(()=>{});await shot('G_oil_up');await p.mouse.move(264+310,500,{steps:5});await p.mouse.up();await st('G_spray',12,8);await wf(330,1);await shot('G_oiled')
await dn([[320,742],[320,690]],'G_egg');await p.mouse.move(264+250,500,{steps:4});await st('G_crack',7,3);await p.mouse.up();await wf(120);await shot('G_e1');await S.egg(1);await shot('G_e2');await S.egg(2);await shot('G_e3')
await t(457,652,1);await st('G_wipe',9,4);await wf(90);await shot('G_wiped')
