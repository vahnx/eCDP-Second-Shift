const LANG=process.argv[2]||'en'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync('work/b11/stage/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream('work/b11/stage/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:{en:'en-US',fr:'fr-FR',ja:'ja-JP'}[LANG]})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:'work/b11/web/'+LANG+'_'+n+'.png'})}
 let tap=async(x,y)=>{await p.touchscreen.tap(x,y);await wait(175)}
 let drag=async(x,y,u,v)=>{await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(u,v,{steps:5});await p.mouse.up();await wait(90)}
 async function path(x,y,points){
  await p.mouse.move(x,y);await p.mouse.down()
  for(let [a,b] of points)await p.mouse.move(a,b,{steps:3})
  await p.mouse.up();await wait(120)
 }

 let times=(n,...pts)=>Array.from({length:n},()=>pts).flat()
 await wait(4200);await tap(245,444)
 for(let [x,y] of [[380,460],[370,495]]){await tap(x,y);await tap(x,y)}
 // node work/b11/web_table.cjs en bacon [drop]   Plays an activity made from act.gd by strokes; expect 100.
 // STROKES are in DS lower screen pixels, like the sample gestures of ecdp-rust; a number waits that many ms.
 // drop: let go halfway in the strokes listed in DROPS.
 const K=process.argv[3],DROP=process.argv[4]==='drop',N=K+(DROP?'drop':'')
 const ROW={bacon:6,fish:17},CARDS={bacon:3,fish:4},DROPS={bacon:[2,3],fish:[10]}
 const STROKES={
  bacon:[[48,180,90,160,120,144],[168,120],[168,120,180,110,156,84],[168,122,170,112,124,84],[168,124,165,112,92,84],4300,
   [36,99,150,130,254,75],1200,[232,73,226,76],1200,[230,73,215,90,192,73],5000,
   [168,120,210,130,252,68],1600,[230,88,222,68],1600,[215,88,192,68],600,[160,68,180,100,196,123],1500,[128,148,100,120,80,101],[69,58]],
  fish:[[184,152,110,110,36,72],[184,152,110,110,36,72],[184,152,110,110,36,72],700,[36,84,60,90,10,84],500,[216,84,190,80,160,112],[168,168],[234,27],4100,[168,168],
   [160,134,'hold',5400],[160,96,200,96,246,96],500,[40,96,60,90,46,62],700,[126,128,110,100,90,62],[66,62,120,90,163,104],[139,104,110,80,90,62],[66,62,120,80,164,94],
   [140,94,110,80,90,62],[66,62,120,80,165,84],700,[46,74,60,80,10,84],500,[216,96,190,85,160,77],1400,[128,128,128,90,128,44],[140,32]]}
 const m=p.mouse,X=x=>x*2,Y=y=>y*2+384
 const row=ROW[K],top=Math.min(row-3,16);for(let i=0;i<top;i++)await tap(482,722)
 await tap(260,458+84*(row-top));await snap(N+'_0');await tap(260,458+84*(row-top))
 for(let i=0;i<CARDS[K];i++)await tap(420,666);await tap(256,575);await snap(N+'_1')
 let k=0,n=0
 for(const s of STROKES[K]){
  if(typeof s==='number'){await wait(s);continue}
  await m.move(X(s[0]),Y(s[1]));await m.down();await wait(40)
  if(s[2]==='hold'){await wait(s[3]);await snap(N+'_hold')}
  else for(let i=2;i<s.length;i+=2){
   if(DROP&&DROPS[K].includes(k)&&i===4){await m.up();await wait(80);await m.down()}
   await m.move(X(s[i]),Y(s[i+1]),{steps:6})}
  await m.up();await wait(120);if(k%3===2)await snap(N+'_s'+n++);k++}
 await wait(700);await snap(N+'_end');await wait(3300);await snap(N+'_score');await tap(256,630);await snap(N+'_after')
 }finally{await browser.close();server.close()}
})
