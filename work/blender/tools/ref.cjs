// Build 03 local reference driver. Loopback only; checkpoints live in page memory or work/b3/*.state.gz.
// POST a JS body to /; it runs with helpers: tap,path,drag,wait,shot,save,load,strip. Never writes the user's save.
const pw=require('playwright-core'),fs=require('fs'),http=require('http'),zlib=require('zlib')
const out=process.env.CAPDIR||'work/blender/cap/',states='work/b3/'
;(async()=>{
const b=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader','--disable-background-timer-throttling']})
const p=await b.newPage({viewport:{width:1040,height:768},offline:true})
// Keep emulator clicks from locking the desktop pointer during captures.
await p.addInitScript(() => {
    Element.prototype.requestPointerLock = function () {
        return Promise.resolve();
    };
});
p.on('pageerror',e=>console.log('ERR',e.message.slice(0,200)))
await p.goto(require('url').pathToFileURL('C:/Users/fishf/Documents/Codex/2026-12-24/is-2/outputs/Original.html').href)
await p.waitForTimeout(6000)
const wait=ms=>p.waitForTimeout(ms)
const shot=async n=>{await p.screenshot({path:out+n+'.png',clip:{x:264,y:0,width:512,height:768}});return n}
const strip=async(n,count,ms)=>{for(let i=0;i<count;i++){await shot(n+String(i).padStart(2,'0'));await wait(ms)}}
const tap=async(x,y,t=500)=>{await p.mouse.click(x+264,y,{delay:170});await wait(t)}
const path=async(pts,t=800,o={})=>{
 await p.mouse.move(264+pts[0][0],pts[0][1]);await p.mouse.down();await wait(o.hold||180)
 for(const [x,y] of pts.slice(1)){await p.mouse.move(264+x,y,{steps:o.steps||10});await wait(o.gap||150)}
 if(o.end)await wait(o.end)
 if(o.during)await shot(o.during)
 await p.mouse.up();await wait(t)}
const drag=async(x,y,u,v,t=1500)=>path([[x,y],[u,v]],t,{steps:20})
const save=async n=>{const raw=await p.evaluate(()=>{const a=EJS_emulator.gameManager.getState();let s='';for(let i=0;i<a.length;i+=32000)s+=String.fromCharCode(...a.slice(i,i+32000));return btoa(s)});fs.writeFileSync(out+n+'.state.gz',zlib.gzipSync(Buffer.from(raw,'base64')));return 'saved '+n}
const load=async n=>{const s=zlib.gunzipSync(fs.readFileSync(states+n+'.state.gz')).toString('base64');await p.evaluate(s=>{const r=atob(s),a=new Uint8Array(r.length);for(let i=0;i<r.length;i++)a[i]=r.charCodeAt(i);EJS_emulator.gameManager.loadState(a)},s);await wait(500);return 'loaded '+n}
const rep=(a,n)=>Array.from({length:n},()=>a).flat()
const F=Object.getPrototypeOf(async()=>{}).constructor
const api={p,b,wait,shot,strip,tap,path,drag,save,load,rep,fs}
const srv=http.createServer((q,r)=>{let s='';q.on('data',d=>s+=d);q.on('end',async()=>{try{const v=await new F(...Object.keys(api),s)(...Object.values(api));r.end(JSON.stringify(v??'ok')+'\n')}catch(e){r.end('ERR '+e.stack.slice(0,400)+'\n')}})})
srv.requestTimeout=0;srv.listen(+(process.argv[2]||8791),'127.0.0.1',()=>console.log('ready'))
})()
