const mv=async(x,y,w=8)=>{await p.mouse.move(264+x,y,{steps:5});await wf(w)}
await ld('eggK');await S.stop();await wf(60,1);await shot('J_stopA');await wf(8);await shot('J_stopB');await wf(8);await shot('J_stopC');await S.open();await shot('J_open');await S.rings();await shot('J_rings')
await p.mouse.move(264+115,568);await p.mouse.down();await wf(6);await mv(60,440);await shot('J_turner')
for(const [n,x] of [['R',312],['M',247],['L',183]]){await mv(x,620);await mv(x,545,14);await shot('J_pick'+n);await mv(60,440);await shot('J_carry'+n);if(n=='R'){await mv(470,440);await shot('J_carryR2')}
 await mv(x,620);await mv(x,680,12);await shot('J_down'+n);if(n!='L'){await mv(60,440);await shot('J_tray'+n)}}
await shot('J_trayL');await p.mouse.up();for(let i=0;i<8;i++){await wf(5);await shot('J_fade'+i)}
