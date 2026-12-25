await ld('study');await wf(10);await t(484,722,24)
const box=async n=>{await cap('L_'+n)}
await box('1');await g([[482,488],[482,560]],14,24);await box('knob');await g([[482,560],[482,700]],14,24);await box('knob2')
await t(484,722,24);await box('dn');await t(482,600,24);await box('track')
for(const [x,y] of [[140,520],[184,520],[236,480]]){await ld('mufC');const a=await rd();await g([[56,448],[x,y]],16,260);const b=await rd();log.push('oil '+x+','+y+' '+(b[0]-a[0]))}
for(const [x,y] of [[400,600],[380,480],[340,440],[270,520],[250,560],[180,640]]){await ld('muf0');await g([[410,510],[x,y]],16,150);const b=await rd();log.push('muffin '+x+','+y+' '+b);await cap('R_'+x+'_'+y)}
