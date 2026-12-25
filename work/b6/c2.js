const dn=async(pts,n,w=8)=>{await p.mouse.move(264+pts[0][0],pts[0][1]);await p.mouse.down();await wf(6);for(const q of pts.slice(1)){await p.mouse.move(264+q[0],q[1],{steps:5});await wf(w)}await shot(n)}
const st=async(n,k,f=4)=>{for(let i=0;i<k;i++){await shot(n+String(i).padStart(2,'0'));await wf(f)}}
await ld('eggD');await dn([[112,630],[420,600]],'G_scr');await p.mouse.move(264+312,400,{steps:5});await p.mouse.move(264+312,445,{steps:4});await wf(20);await p.mouse.up();await wf(10);await shot('G_prompt')
await p.mouse.move(264+356,400);await p.mouse.down();await wf(4);for(let k=1;k<=8;k++){await p.mouse.move(264+356-11*k,400+(k<5?6*k:48-6*k));await wf(3);await shot('G_turn'+k)}await p.mouse.up();await st('G_turned',4,8);await wf(30)
for(const i of [1,2]){await S.put(i);await S.turn(i);await shot('G_t'+i)}
await wf(30);await shot('G_alldone');await S.shut();await shot('G_shut')
await dn([[492,490],[440,430]],'G_jug');await p.mouse.move(264+250,490,{steps:5});await p.mouse.up();await st('G_pour',10,6);await wf(100);await shot('G_wet');await S.timer();await shot('G_timer')
await S.tray();await st('G_steam',12,5)
