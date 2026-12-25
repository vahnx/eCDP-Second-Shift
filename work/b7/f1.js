await ld('lot1');await p.mouse.move(264+277,491);await p.mouse.down();await wf(8);await p.mouse.up();
for(const f of [30,40,50,50,50,40,30,30,30,30,30]){await wf(f);await shot('q_t'+String(await fr()).slice(-4))}
