const N=(...a)=>{let r=[];for(let i=0;i<a.length;i+=2)r.push([a[i]*2,a[i+1]*2+384]);return r}
const sc=()=>p.evaluate(()=>{const a=EJS_emulator.gameManager.getState(),d=new DataView(a.buffer,a.byteOffset);return [d.getUint32(0x25123c,true),d.getUint32(0x251240,true)]})
const log=[];const mark=async s=>log.push(s+' '+(await sc()).join('/'))
const fr=()=>p.evaluate(()=>EJS_emulator.gameManager.getFrameNum())
const wf=(n,fast=0)=>p.evaluate(([n,fast])=>new Promise(r=>{const g=EJS_emulator.gameManager,s=g.getFrameNum();if(fast)g.toggleFastForward(1);const t=setInterval(()=>{if(g.getFrameNum()-s>=n){clearInterval(t);if(fast)g.toggleFastForward(0);r(1)}},2)}),[n,fast])
// g(points, framesPerSegment, settleFrames, holdFramesAtEnd)
const g=async(pts,seg=14,settle=90,end=2)=>{await p.mouse.move(264+pts[0][0],pts[0][1]);await p.mouse.down();await wf(6)
 for(let i=1;i<pts.length;i++){const [a,b]=pts[i-1],[c,d]=pts[i];for(let k=1;k<=5;k++){await p.mouse.move(264+a+(c-a)*k/5,b+(d-b)*k/5);await wf(seg/5)}}
 await wf(end,end>60);await p.mouse.up();await wf(settle,1)}
const t=async(x,y,settle=60)=>{await p.mouse.move(264+x,y);await p.mouse.down();await wf(8);await p.mouse.up();await wf(settle,1)}
const ld=async n=>{await load(n);await wf(10)}
const hsc=()=>p.evaluate(()=>{const a=EJS_emulator.gameManager.getState(),d=new DataView(a.buffer,a.byteOffset);return [d.getUint32(0x24e5dc,true),d.getUint32(0x24e5e0,true)]})
const hm=async s=>log.push(s+' '+(await hsc()).join('/'))
