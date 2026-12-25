const cartons=async()=>{for(let i=1;i<=3;i++)await g([[252+i*34,726],[202,678],[116,624],...rep([[109,636],[154,636]],10),[268,628],[i==3?360:416,i==1?634:620]],8,120)}
for(const n of [1,2]){await ld('fstir');await g([[237,721],[179,661],[150,690],...rep([[150,610],[150,690]],n),[150,610]],10,140);await mark('stir '+n+' end top');await shot('st'+n)}
await cartons();await mark('end after stir 2');await shot('st3')
return log
