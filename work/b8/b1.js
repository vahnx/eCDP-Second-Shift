await t(256,580,60);await shot('n8_st0');await wf(120,1);await shot('n8_st1');await save('muf0')
await wf(330,1);for(let i=0;i<3;i++){await wf(9);await shot('n8_sh'+i)}
await ld('muf0');await X('n8_t1',[[410,510],[320,512],[236,516]],20,[20,60,120])
