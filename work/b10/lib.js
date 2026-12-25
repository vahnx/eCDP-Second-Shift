const hold=v=>p.evaluate(v=>EJS_emulator.gameManager.functions.toggleMainLoop(v),v)
const cap=async n=>{await hold(0);await wait(60);await shot('../b10/cap/'+n);await hold(1)}
// step n: hint pictures of the current state (two phases), then continue
const hints=async(n)=>{await wf(310,1);for(let i=0;i<4;i++){await wf(13);await cap(n+'_H'+i)}}
const rd=()=>p.evaluate(()=>{const a=EJS_emulator.gameManager.getState(),d=new DataView(a.buffer,a.byteOffset);return [d.getUint32(0x24f75c,true),d.getUint32(0x24f760,true)]})
const sm=async s=>log.push(s+' '+(await rd()).join('/'))
