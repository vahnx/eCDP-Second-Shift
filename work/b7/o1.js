await ld('lotM');await ls('start');for(let i=0;i<3;i++){await t(277,491,60);await ls('cleaned spot tap '+(i+1))}await t(129,483,560);await ls('then clean sign')
await ld('lotM');await t(36,576,60);await t(277,491,60);await ls('wrong, cleaned');await t(277,491,60);await ls('cleaned again');await t(129,483,560);await ls('then clean sign')
await ld('lotM');await t(36,576,60);await t(60,440,120);await ls('wrong, then WC');await t(63,583,560);await ls('then clean can')
await ld('lotM');await wf(400,1);await t(60,440,120);await t(63,583,560);await ls('waited, WC, clean can')
