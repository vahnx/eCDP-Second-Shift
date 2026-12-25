await ld('eggB');await wf(260,1);await save('eggB');await shot('ed')
const D=async(a,b,n)=>{await p.mouse.move(264+a[0],a[1]);await p.mouse.down();await wf(6);for(let k=1;k<=6;k++){await p.mouse.move(264+a[0]+(b[0]-a[0])*k/6,a[1]+(b[1]-a[1])*k/6);await wf(4)};await shot(n+'_d');await p.mouse.up();await wf(25);await shot(n+'_u');await wf(90);await shot(n+'_v')}
await D([320,742],[183,500],'ed1');await hint('ed',290)
