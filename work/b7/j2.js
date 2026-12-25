await ld('lotG');await wf(200,1);for(let i=1;i<=7;i++){if([1,4,5,6,7].includes(i)){await t(470,735,60);await shot('w_a'+i);if(i==1){await t(470,735,60);await shot('w_a1b')}else await t(470,735,60)}await t(410,520,60)}
await shot('w_az')
