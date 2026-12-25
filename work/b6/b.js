await ld('egg0');await t(340,545,90);await save('eggA')
await p.mouse.move(264+453,550);await p.mouse.down();await wf(6);await shot('eb0')
for(let k=1;k<=10;k++){await p.mouse.move(264+453-14*k,550-5*k);await wf(3)};await shot('eb1')
for(const x of [250,180]){for(let k=1;k<=6;k++){await p.mouse.move(264+x+70-70*k/6,500);await wf(3)};await shot('eb_'+x)}
await p.mouse.up();await wf(60);await shot('eb2');await hint('eb')
