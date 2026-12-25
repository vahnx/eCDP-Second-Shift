for(let i=14;i<18;i++){await t(484,722,24);await shot('n8_f'+i)}
await t(484,444,24);await shot('n8_g0_up');
await g([[482,640],[482,560]],14,24);await shot('n8_g1_knob')
await t(482,520,24);await shot('n8_g2_track')
await g([[260,700],[260,500]],14,24);await shot('n8_g3_list')
await p.mouse.move(264+484,722);await p.mouse.down();await wf(90);await shot('n8_g4_hold');await p.mouse.up()
await ld('study');await wf(10);for(let i=0;i<4;i++)await t(484,722,24)
await t(256,458,50);await shot('n8_m0');await t(256,458,170);for(let i=1;i<9;i++){await shot('n8_m'+i);await t(420,666,70)}
