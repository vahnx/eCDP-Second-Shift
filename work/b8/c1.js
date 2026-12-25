const snapst=()=>p.evaluate(()=>{const a=EJS_emulator.gameManager.getState();(window.ST=window.ST||[]).push(a.slice(0,0x460000));return a.length})
await ld('muf0');await p.evaluate(()=>{window.ST=[]});await snapst()
const xs=[236,210,190]
for(let i=0;i<3;i++){await g([[410,510],[320,512],[[236,180,124][i],516]],20,150);await snapst();await shot('n8_u'+i)}
await save('muf3')
const r=await p.evaluate(()=>{const d=ST.map(a=>new DataView(a.buffer,a.byteOffset));const o=[];for(let i=0;i<0x45fff0;i+=4){const v=d.map(x=>x.getUint32(i,true));if(v[0]==0&&v[1]>0&&v[1]<20&&v[2]>=v[1]&&v[3]>=v[2]&&v[3]<60&&v[3]>v[1])o.push(i.toString(16)+':'+v.join(','))}return o})
log.push(r.slice(0,80),r.length)
