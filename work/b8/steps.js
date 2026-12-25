const rd=async()=>{const a=await msc();return [a[1],a[2]]}
const S={
muf:i=>g([[410,510],[320,512],[[236,180,124][i],516]],20,150),
platen:()=>g([[184,588],[184,640],[184,684],[184,656]],15,60),
knob:()=>t(68,600,40),
pull1:()=>g([[178,634],[178,654],[178,674]],12,0), push1:()=>g([[184,724],[184,704],[184,684]],12,40),
low:()=>g([[178,634],[178,654],[178,674],[184,724],[184,704],[184,684]],12,40),
tray:()=>t(102,748,60), knob2:()=>t(68,620,40),
mid:()=>g([[178,674],[178,694],[178,714],[184,724],[184,704],[184,684],[184,664]],12,40),
pull3:()=>g([[178,658],[178,674],[178,714]],12,2), push3:()=>g([[184,724],[184,684],[184,644],[184,604]],12,40),
out:()=>g([[178,658],[178,674],[178,714],[184,724],[184,684],[184,644],[184,604]],12,40),
oil:()=>g([[56,448],[160,500],[236,520],[236,562]],12,240),
crown:()=>g([[184,512],[180,484],[178,460]],15,60), heel:()=>g([[184,536],[180,484],[178,460]],15,150),
box:()=>g([[256,664],[160,600],[72,540],[64,524]],12,40), last:()=>t(56,508,30)}
const Q=async(ck,name,...f)=>{await ld(ck);for(const x of f.slice(0,-1))await x();await H(name,f[f.length-1],rd)}
const hold=v=>p.evaluate(v=>EJS_emulator.gameManager.functions.toggleMainLoop(v),v)
const cap=async n=>{await hold(0);await wait(60);await shot('../b8/cap/'+n);await hold(1)}
// path with a paused capture every k frames: C(name,points,framesPerLeg,shotsPerLeg,afterFrames[])
const C=async(n,pts,seg=16,per=4,after=[])=>{let c=0;const N=()=>n+String(c++).padStart(2,'0');await p.mouse.move(264+pts[0][0],pts[0][1]);await p.mouse.down();await wf(6);await cap(N())
 for(let i=1;i<pts.length;i++){const [a,b]=pts[i-1],[x,y]=pts[i];for(let k=1;k<=per;k++){await p.mouse.move(264+a+(x-a)*k/per,b+(y-b)*k/per);await wf(seg/per);await cap(N())}}
 await p.mouse.up();for(const f of after){await wf(f);await cap(N())}}
