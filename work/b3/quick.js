const I=async(k,W)=>{if(W&&W[k])await wf(W[k],1)}
const tail=async(name,start,W,verbose)=>{await ld(start);const L=[];const m=async s=>{const v=await sc();L.push(s+v.join('/'))}
if(start=='ftray'){await t(256,416,40);await m('timer ');await g([[84,500],[182,621]],12,135);await m('tip ');await g([[124,573],[6,513]],12,100);await g([[421,512],[403,497]],12,60);await m('hang ');await t(499,573,90);await save('qsalt')}
await I('salt',W);await g([[416,728],[256,684],[96,640],...rep([[96,604],[96,664]],6)],8,70);await m('salt ');if(start=='ftray')await save('qstir')
await I('stir',W);await g([[237,721],[179,661],...rep([[150,690],[150,610]],5)],8,60);await m('stir ')
for(let i=1;i<=3;i++){await I('c'+i,W);await g([[252+i*34,726],[202,678],[116,624],...rep([[109,636],[154,636]],10),[268,628],[i==3?360:416,i==1?634:620]],8,i==3?40:75);if(i==2)await m('c2 ')}
await m('end ');log.push(name+': '+L.join('  '))}
