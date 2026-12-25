const LANG=process.argv[2]||'en'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync('work/b10/stage/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream('work/b10/stage/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:{en:'en-US',fr:'fr-FR',ja:'ja-JP'}[LANG]})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:'work/b10/web/'+LANG+'_'+n+'.png'})}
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
 // node work/b10/web_grill.cjs en ten [drop]   ten, four or teri; expect 100. drop: let go of both lifted stacks, expect 92
 const K=process.argv[3],DROP=process.argv[4]==='drop',N=K+(DROP?'drop':''),m=p.mouse,four=K==='four'
 const up=async(x,y)=>{if(DROP){await m.up();await wait(80);await m.move(x,y);await m.down()}}
 for(let i=0;i<{ten:4,four:5,teri:6}[K];i++)await tap(482,722)
 await tap(260,710);await snap(N+'0');await tap(260,710)
 for(let i=0;i<5;i++)await tap(420,666);await tap(256,575);await snap(N+'1')
 await tap(222,748);await wait(2100);await tap(484,576);await wait(400);await tap(256,624);await snap(N+'2')
 await drag(256,624,16,624);await wait(450);await path(430,624,[[320,584],[204,544]]);await snap(N+'3');await wait(1700)
 await tap(222,748);await wait(2100)
 if(K!=='teri'){await tap(464,544);await wait(2200)}
 await m.move(368,416);await m.down();await m.move(200,544,{steps:5});await m.move(40,688,{steps:5});await m.up();await wait(3400)
 if(K!=='teri'){
  await m.move(262,664);await m.down();await wait(120)
  const S=four?[[246,588],[166,588],[162,544],[240,544],[234,500],[158,500]]:[[248,600],[172,600],[168,562],[242,562],[236,524],[164,524],[160,486],[230,486]]
  for(const [i,[x,y]] of S.entries()){await m.move(x,y,{steps:4});await wait(80);await m.move(x,y+14,{steps:3});if(i===3)await snap(N+'s');await wait(420)}
  await m.up();await wait(300)}
 for(let c=0;c<2;c++){const x=74*(1-c),d=four?12:0
  await m.move([320,44][c],[604,730][c]);await m.down();await m.move(188+x,690-d,{steps:4});await m.move(188+x,628-d,{steps:4});await m.up();await wait(1150)
  for(const y of four?[644]:[662,624]){await m.move(178+x,y);await m.down();await m.move(178+x,y-74,{steps:5});await m.up();await wait(1150)}
  const L=four?600:586
  await m.move(174+x,L);await m.down();await m.move(174+x,L-74,{steps:5});await up(174+x,L-74);await m.move(126,610,{steps:4});await snap(N+'6'+c);await m.move(80,678,{steps:4});await m.up();await wait(200)}
 await m.move(110,730);await m.down();await m.move(260,700,{steps:3});for(const y of [648,624,664,628])await m.move(396,y,{steps:4});await m.up();await wait(1000);await snap(N+'7')
 await path(128,640,[[420,650],[{ten:160,four:80,teri:240}[K],536]]);await snap(N+'8');await tap({ten:138,four:62,teri:280}[K],452);await wait(700);await snap(N+'9')
 await wait(3300);await snap(N+'a');await tap(256,630);await snap(N+'b')
 }finally{await browser.close();server.close()}
})
