await ld('study');await wf(20);await t(256,644,50);await t(256,644,170);await t(420,666,70);await t(420,666,120)
await shot('l_a0');await t(256,580,60);await shot('l_a1');await wf(150);await shot('l_a2');await save('lot0')
await t(60,440,150);await shot('l_wc');await wf(300,1);await shot('l_wc2')
await ld('lot0');await t(460,440,150);await shot('l_out');await wf(300,1);await shot('l_out2')
await ld('lot0');await wf(330,1);for(let i=0;i<3;i++){await wf(9);await shot('l_h'+i)}
