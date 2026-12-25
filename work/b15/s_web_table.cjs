const LANG=process.argv[2]||'en'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync('work/splash/stage/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream('work/splash/stage/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:{en:'en-US',fr:'fr-FR',ja:'ja-JP'}[LANG]})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:'work/b15/web2/'+LANG+'_'+n+'.png'})}
 let tap=async(x,y)=>{await p.touchscreen.tap(x,y);await wait(175)}
 let drag=async(x,y,u,v)=>{await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(u,v,{steps:5});await p.mouse.up();await wait(90)}
 async function path(x,y,points){
  await p.mouse.move(x,y);await p.mouse.down()
  for(let [a,b] of points)await p.mouse.move(a,b,{steps:3})
  await p.mouse.up();await wait(120)
 }

 let times=(n,...pts)=>Array.from({length:n},()=>pts).flat()
 await wait(7000);await tap(245,444)
 for(let [x,y] of [[380,460],[370,495]]){await tap(x,y);await tap(x,y)}
 // node work/b14/web_table.cjs en bacon [drop]   Plays an activity made from act.gd by strokes; expect 100.
 // STROKES are in DS lower screen pixels, like the sample gestures of ecdp-rust; a number waits that many ms.
 // drop: let go halfway in the strokes listed in DROPS.
 const K=process.argv[3],DROP=process.argv[4]==='drop',N=K+(DROP?'drop':'')
 const ROW={bacon:6,fish:17,cheese:11,big:12,mcteri:15,filet:16,qp:13,dq:14,emc:10},CARDS={bacon:3,fish:4,cheese:4,big:4,mcteri:4,filet:4,qp:4,dq:4,emc:4},DROPS={bacon:[2,3],fish:[10],cheese:[5,6,10,17],big:[5,6,13,22],mcteri:[5,6,8,12],filet:[7,8,10,18],qp:[6,8,12,17],dq:[6,8,12,20],emc:[2,6,11,14]}
 const STROKES={
  bacon:[[48,180,90,160,120,144],[168,120],[168,120,180,110,156,84],[168,122,170,112,124,84],[168,124,165,112,92,84],4300,
   [36,99,150,130,254,75],1200,[232,73,226,76],1200,[230,73,215,90,192,73],5000,
   [168,120,210,130,252,68],1600,[230,88,222,68],1600,[215,88,192,68],600,[160,68,180,100,196,123],1500,[128,148,100,120,80,101],[69,58]],
  fish:[[184,152,110,110,36,72],[184,152,110,110,36,72],[184,152,110,110,36,72],700,[36,84,60,90,10,84],500,[216,84,190,80,160,112],[168,168],[234,27],4100,[168,168],
   [160,134,'hold',5400],[160,96,200,96,246,96],500,[40,96,60,90,46,62],700,[126,128,110,100,90,62],[66,62,120,90,163,104],[139,104,110,80,90,62],[66,62,120,80,164,94],
   [140,94,110,80,90,62],[66,62,120,80,165,84],700,[46,74,60,80,10,84],500,[216,96,190,85,160,77],1400,[128,128,128,90,128,44],[140,32]]}
 // The burgers: letting go is free, so their drop runs also end on 100. Each stroke is followed by a pause for the animation.
 const start=(y,box)=>[[203,y,226,y,248,y],[40,y,80,Math.min(y,80),104,8],[248,96],box,[8,96],4400,[107,91,180,91,248,91]]
 const send=[[74,132],1400,[74,138,156,138,248,138],600,[40,138,156,138,246,138]]
 const BURGERS={
  cheese:[...start(43,[67,186]),[40,91,56,104,74,122],[23,62,56,80,86,96],[65,62,80,80,86,96],[122,120,180,120,236,120],[154,82,186,100,156,112],[154,43,166,90,180,124],[196,74,186,100,180,126],[232,120,240,120,248,120],600,
   [83,43],[201,35,136,70,86,93],[83,61],[110,93,90,150,74,189],[124,144,96,138,74,132],...send],
  big:[...start(149,[93,12]),[40,91,90,120,128,140],[146,14,130,40,109,66],[109,66,130,68,157,70],[154,82,100,100,78,112],[78,85,100,100,126,112],[156,132,196,132,236,132],[235,73,216,100,200,134],[154,43,166,90,180,128],[196,74,211,100,222,134],[228,132,238,132,248,132],600,
   [83,43],[201,35,136,70,86,93],[83,61],[110,93,95,150,89,189],[89,189,66,185,42,182],[46,128,60,128,90,128],[41,134,66,130,86,126],[42,132],1000,[90,133,166,133,248,133],600,[40,133,156,133,246,133]],
  mcteri:[...start(93,[194,170]),[40,91,130,110,232,123],[186,14,200,40,226,74],[235,73,216,100,228,138],[226,128,238,128,248,128],600,[128,43],[201,35,156,70,131,93],[128,61],[155,93,150,110,192,131],[236,35,216,80,192,127],[192,127,180,127,160,127],[173,127,130,160,102,188],[98,126,98,134,98,142],...send],
  filet:[[203,43,226,43,248,43],[40,43,100,100,150,144],[126,181],[80,179],[248,96],[189,186],[8,96],3400,[126,141],[150,144,200,144,248,144],[40,144,110,130,182,122],[224,14,200,40,176,62],[196,74,211,100,226,126],[230,120,240,120,248,120],600,[122,136,180,136,248,136],600,
   [128,69],[162,140,140,130,131,119],[128,87],[155,119,110,150,74,180],[124,144,96,138,74,132],[74,132],1400,[74,138,156,138,246,138]]}
 const quarter=two=>[[203,93,226,93,248,93],[40,93,80,50,104,8],[248,96],[two?28:91,12],[8,96],4400,[107,91,180,91,248,91],[40,91,90,120,127,134],[22,62,90,80,122,106],[66,62,90,80,122,106],[155,82,130,130,108,178],
  [156,132,196,132,236,132],[196,39,185,90,177,147],[234,41,215,90,200,134],[228,132,238,132,248,132],600,[36,43],[201,35,120,70,40,93],[37,61],[64,93,50,140,36,176],[86,134,60,134,40,134],...(two?[[14,153,20,165,36,176]]:[]),
  [84,138,60,136,41,134],[86,136],1000,[40,133,150,133,248,133],600,[40,133,156,133,246,133]]
 BURGERS.qp=quarter(false);BURGERS.dq=quarter(true)
 BURGERS.emc=[[64,185],[36,43],[36,50,60,110,74,138],[37,61],[193,8,130,80,74,144],[128,43],[225,45,180,80,130,93],[128,61],[154,93,110,150,74,184],[122,134,180,134,248,134],600,
  [82,69],[161,140,120,130,84,117],[83,87],[108,117,90,150,74,190],[74,116,74,130,74,142],[74,142],1500,[74,142,156,142,246,142]]
 Object.assign(STROKES,BURGERS)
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
  await m.up();await wait(BURGERS[K]?950:120);if(k%3===2)await snap(N+'_s'+n++);k++}
 await wait(700);await snap(N+'_end');await wait(3300);await snap(N+'_score');await tap(256,630);await snap(N+'_after')
 }finally{await browser.close();server.close()}
})
