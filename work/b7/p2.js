await ld('lot1');await p.mouse.move(264+277,491);await p.mouse.down();await wf(3);await p.mouse.up();const f=await fr()
for(let i=0;i<9;i++){await wf(4);const n=await fr()-f;await shot('ring'+i);log.push(n)}
