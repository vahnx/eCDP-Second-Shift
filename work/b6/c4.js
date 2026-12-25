const mv=async(x,y,w=8)=>{await p.mouse.move(264+x,y,{steps:5});await wf(w)}
await ld('eggQ');await shot('J_cab');await p.mouse.move(264+254,690);await p.mouse.down();await wf(6);await shot('J_cab_h');await mv(330,690);await shot('J_cab_h2');await mv(262,600,10);await mv(262,540,4);for(let i=0;i<5;i++){await shot('J_in'+i);await wf(5)}await p.mouse.up();await wf(40);await shot('J_placed')
await S.last();await shot('J_f0');for(let i=1;i<9;i++){await wf(8);await shot('J_f'+i)}
await ld('eggQ');await S.slot();await p.mouse.move(264+282,496);await p.mouse.down();await wf(8);await p.mouse.up();for(let i=0;i<6;i++){await shot('J_l'+i);await wf(4)}
