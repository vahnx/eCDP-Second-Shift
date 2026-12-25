// Stop and step the reference, so that a picture and a frame number belong together.
const capdir=process.env.CAPDIR||'work/blender/cap/'
const hold=v=>p.evaluate(v=>EJS_emulator.gameManager.functions.toggleMainLoop(v),v)
const still=async n=>{await hold(0);await wait(50);await shot(n);const f=await fr();await hold(1);return f}
// film(name, points, every, tail): pen goes through the DS points [x,y,frames]; a picture every `every` frames.
// Returns [file, frame, pen x, pen y, down] per picture. Points are in the 512x768 picture.
const film=async(name,pts,every,tail)=>{const rows=[];let i=0,f0=null
 const snap=async(x,y,d)=>{const n=name+'_'+String(i++).padStart(3,'0');await hold(0);await wait(35);await shot(n);const f=await fr();f0??=f;rows.push([n,f-f0,x,y,d]);await hold(1)}
 let [x,y]=pts[0];await p.mouse.move(264+x,y);await snap(x,y,0);await p.mouse.down();await wf(every)
 await snap(x,y,1)
 for(const [u,v,n] of pts.slice(1)){const a=x,b=y,k=Math.max(1,Math.round(n/every));for(let j=1;j<=k;j++){x=a+(u-a)*j/k;y=b+(v-b)*j/k;await p.mouse.move(264+x,y);await wf(every);await snap(x,y,1)}}
 await p.mouse.up();for(let j=0;j<tail;j++){await wf(every);await snap(x,y,0)}
 fs.writeFileSync(capdir+name+'.json',JSON.stringify(rows));return rows.length}
// fine(name, count): the pen stays where it is; pictures as close together as the reference allows.
const fine=async(name,count)=>{const rows=[];await hold(0);let f0=await fr();for(let i=0;i<count;i++){await wait(25);const n=name+'_'+String(i).padStart(3,'0');await shot(n);rows.push([n,await fr()-f0]);await p.evaluate(()=>new Promise(r=>{const g=EJS_emulator.gameManager,s=g.getFrameNum();g.functions.toggleMainLoop(1);const k=()=>{if(g.getFrameNum()>s){g.functions.toggleMainLoop(0);r(1)}else setTimeout(k,1)};k()}))}
 await hold(1);fs.writeFileSync(capdir+name+'.json',JSON.stringify(rows));return rows.map(r=>r[1]).join(' ')}
