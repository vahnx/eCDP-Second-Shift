// The original's Hashbrowns, step by step; films.sh runs one part at a time.
//-- freezer
await load('hash0');await wf(30);const r=[];r.push(await film('box',[[368,632],[330,620,16],[256,560,24],[200,560,16],[160,588,16]],4,40));r.push(await film('slide',[[160,560],[320,560,24],[420,560,16],[505,560,16]],4,12));return r
//-- vat
await load('hash_vat');await wf(30);const r=[];r.push(await film('vat',[[56,560],[160,540,24],[330,560,24],[400,625,16]],4,6));await load('halarm');await wf(30);await t(438,730,20);r.push(await film('drain',[[404,630],[404,580,10],[380,530,20],[425,560,20],[404,540,20],[404,540,250]],5,14));return r
//-- move
await load('hdrained');await wf(30);const r=[];r.push(await film('transfer',[[404,560],[440,560,12],[505,560,16]],4,10));await load('hret');await wf(30);r.push(await film('hang',[[440,580],[425,540,16],[403,497,16]],4,6));return r
//-- tip
await load('htray');await wf(30);await t(254,415,20);const r=[];r.push(await film('tip',[[70,560],[110,570,16],[176,626,20]],4,28));r.push(await film('back',[[180,600],[120,580,16],[60,590,16],[20,600,12]],4,8));return r
//-- bag
await load('hbag2');await wf(30);const r=[];r.push(await film('sleeve1',[[290,726],[200,690,16],[92,650,16]],4,3));r.push(await film('tongs1',[[208,736],[170,650,16],[130,640,12],[112,645,12]],4,3));r.push(await film('grip1',[[112,650],[96,690,12],[84,725,12]],4,3));r.push(await film('full1',[[92,680],[250,650,16],[414,632,20]],4,3));return r
//-- bag2
await load('hbag2');await wf(30);const r=[],T=[[208,736],[170,650],[96,664]];await path([[290,726],[92,650]],300);await path(T,300);await path([[92,680],[414,632]],300)
r.push(await film('sleeve2',[[318,726],[200,690,16],[92,650,16]],8,2));r.push(await film('tongs2',[[208,736],[170,650,16],[96,664,24]],4,2));r.push(await film('full2',[[92,680],[250,650,16],[414,632,16]],8,2));return r
//-- bag3
const r=[];r.push(await film('sleeve3',[[346,726],[200,690,16],[92,650,16]],8,2));r.push(await film('tongs3',[[208,736],[170,650,16],[96,664,24]],4,2));r.push(await film('full3',[[92,680],[250,650,16],[370,640,16]],8,0));r.push(await film('end',[[360,640],[352,652,8]],4,4));return r
