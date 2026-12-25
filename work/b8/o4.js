for(const [x,y] of [[100,562],[184,562],[270,562],[184,600],[184,640],[236,540]]){await ld('mufC');const a=await rd();await g([[56,448],[x,y]],16,260);const b=await rd();log.push('oil '+x+','+y+' '+(b[0]-a[0]))}
const A=async(i,x,y)=>{await ld('muf0');for(let k=0;k<i;k++)await S.muf(k);const a=await rd();await g([[410,510],[320,500],[x,y]],16,150);const b=await rd();log.push('muf'+i+' '+x+','+y+' '+(b[0]-a[0]))}
for(const q of [[0,180,516],[0,124,516],[0,236,480],[1,124,516],[2,236,516]])await A(...q)
