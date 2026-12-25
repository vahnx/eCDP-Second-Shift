const hint=async(n,w=305)=>{await wf(w,1);for(let i=0;i<3;i++){await wf(9);await shot(n+'_h'+i)}}
const esc=()=>p.evaluate(()=>{const a=EJS_emulator.gameManager.getState(),d=new DataView(a.buffer,a.byteOffset);return [d.getUint32(0x24f1fc,true),d.getUint32(0x24f200,true)]})
const em=async s=>log.push(s+' '+(await esc()).join('/'))
// slow drag with a picture during and after each leg
const X=async(n,pts,seg=25,after=[20,90])=>{await p.mouse.move(264+pts[0][0],pts[0][1]);await p.mouse.down();await wf(8);await shot(n+'_0')
 for(let i=1;i<pts.length;i++){const [a,b]=pts[i-1],[c,d]=pts[i];for(let k=1;k<=5;k++){await p.mouse.move(264+a+(c-a)*k/5,b+(d-b)*k/5);await wf(seg/5)};await shot(n+'_'+i)}
 await p.mouse.up();let j=0;for(const f of after){await wf(f);await shot(n+'_e'+j++)}}
