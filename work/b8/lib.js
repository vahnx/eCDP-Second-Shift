const msc=()=>p.evaluate(()=>{const a=EJS_emulator.gameManager.getState(),d=new DataView(a.buffer,a.byteOffset);return [0x24e7f8,0x24e7fc,0x24e800,0x24e804,0x24e808].map(x=>d.getUint32(x,true))})
const mm=async s=>log.push(s+' '+(await msc()).join('/'))
