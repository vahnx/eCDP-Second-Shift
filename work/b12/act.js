// Capture helper for any Self Study activity. Everything is in DS lower screen pixels, as ecdp-rust has it.
// cap11 pictures go to work/b12/cap, checkpoints to work/b3/<N>_<step>.state.gz (private).
// points and mistakes; set ADR to the cell found for the activity
let ADR=0x25da5c;const rd11=()=>p.evaluate(a=>{const s=EJS_emulator.gameManager.getState(),d=new DataView(s.buffer,s.byteOffset);return [d.getUint32(a,true),d.getUint32(a+4,true)]},ADR)
const cap11=async n=>{await hold(0);await wait(50);await shot('../b12/cap/'+n);await hold(1)}
const ds=a=>{let r=[];for(let i=0;i<a.length;i+=2)r.push([a[i]*2,a[i+1]*2+384]);return r}
const at=q=>p.mouse.move(264+q[0],q[1])
// open the list, choose row r (0 based), take its menu picture and n cards, start; checkpoint N_0
const openAct=async(N,r,n)=>{await ld('study');await wf(10);const s=Math.min(Math.max(r-3,0),16);for(let k=0;k<s;k++)await t(484,722,24)
 const y=458+84*(r-s);await t(256,y,50);await wf(170);await cap11(N+'_menu');await tapAt(256,y);await wf(170);await cap11(N+'_k0')
 for(let i=1;i<=n;i++){await tapAt(420,666);await wf(170);await cap11(N+'_k'+i)}
 await t(256,620,150);await save(N+'_0');await cap11(N+'_first')}
const tapAt=async(x,y)=>{await at([x,y]);await p.mouse.down();await wf(6);await p.mouse.up()}
// play steps from checkpoint N_from. A step is [name, points, opts]. Takes: name (before), name_d1.. (pen down after each
// leg, opts.legs), name_f00.. (opts.film=[count,every frames]), and logs points/mistakes. opts.wait: frames afterwards,
// opts.keep: finger stays down (opts.cont: continues it), opts.save: checkpoint N_name BEFORE the step.
const act=async(N,from,steps)=>{if(from)await ld(N+'_'+from);let last=null
 for(const [n,a,o={}] of steps){if(o.save){await save(N+'_'+n)}
  if(!o.cont||o.pic)await cap11(N+'_'+n);const q=ds(a);let c=last
  if(!o.cont){await at(q[0]);await p.mouse.down();await wf(4);c=q.shift()}
  let i=0;for(const e of q){for(let k=1;k<=4;k++){await at([c[0]+(e[0]-c[0])*k/4,c[1]+(e[1]-c[1])*k/4]);await wf((o.seg||16)/4)}c=e;i++;if(o.legs)await cap11(N+'_'+n+'_d'+i)}
  last=c;if(o.hold)await wf(o.hold,1)
  if(o.film)for(let k=0;k<o.film[0];k++){await wf(o.film[1]);await cap11(N+'_'+n+'_f'+String(k).padStart(2,'0'))}
  if(!o.keep)await p.mouse.up();await wf(o.wait??40);log.push(n+" "+(await rd11()).join("/"))}}
