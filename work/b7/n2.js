await ld('lotG');await wf(200,1);await t(470,735,70);await shot('y_1a');await t(410,520,70);await shot('y_1b');await t(36,740,120);await shot('y_back')
for(const n of [4,5,6,7]){await ld('lotG');await wf(200,1);for(let i=1;i<n;i++)await t(410,520,45);await t(470,735,70);await shot('y_'+n+'a');await t(410,520,70);await shot('y_'+n+'b')}
await ld('lot1');await shot('y_lobby');await ld('lotwc');await wf(5);await shot('y_wc');await ld('lotout');await shot('y_out')
