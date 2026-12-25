const pl=async P=>{await p.evaluate(P=>{const G=EJS_emulator.gameManager,a=G.getState().slice(),d=new DataView(a.buffer,a.byteOffset);if(d.getUint32(0x25123c,true)!=79)throw new Error('bad');d.setUint32(0x25123c,P,true);G.loadState(a)},P);await wf(5)}
for(const s of LIST){await ld('fries_last');await pl(s-4);await g([[155,634],[344,632]],16,470);await shot('res'+s)}
