const LANG=process.argv[2]||'en'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync('work/b8/stage/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream('work/b8/stage/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:{en:'en-US',fr:'fr-FR',ja:'ja-JP'}[LANG]})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:'work/b8/web/'+LANG+'_'+n+'.png'})}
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
 // node work/b8/web_muf.cjs en [drop]   drop: let go of the plate between its moves, expect 90 instead of 100
 const DROP=process.argv[3]==='drop',N=(DROP?'mdrop':'muf'),m=p.mouse
 const up=async(x,y)=>{if(DROP){await m.up();await wait(80);await m.move(x,y);await m.down()}}
 await tap(482,722);await tap(260,710);await snap(N+'0');await tap(260,710)
 for(let i=0;i<4;i++)await tap(420,666);await tap(256,575);await snap(N+'1')
 for(let i=0;i<3;i++){await m.move(410,510);await m.down();await m.move(320,512,{steps:5});if(i==1)await snap(N+'2');await m.move(236-56*i,516,{steps:5});await m.up();await wait(300);if(i==2)await snap(N+'3');await wait(850)}
 await m.move(184,588);await m.down();await m.move(184,650,{steps:5});await snap(N+'4');await m.move(184,684,{steps:4});await m.move(184,656,{steps:4});await m.up();await wait(350)
 await tap(68,600);await path(178,634,[[178,674],[184,640]]);await snap(N+'5');await tap(102,748);await tap(68,620);await snap(N+'6')
 await m.move(178,674);await m.down();await m.move(178,714,{steps:4});await up(184,720);await m.move(184,664,{steps:5});await wait(350);await up(178,658);await m.move(178,718,{steps:6});await snap(N+'7');await up(184,716);await m.move(184,604,{steps:8});await m.up();await snap(N+'8')
 await drag(56,448,236,545);await wait(1000);await snap(N+'9');await wait(2500);await drag(184,512,180,470);await snap(N+'a');await drag(184,536,180,470);await wait(400);await snap(N+'b');await wait(1400)
 await m.move(256,664);await m.down();await m.move(160,600,{steps:4});await snap(N+'c');await m.move(72,540,{steps:4});await m.up();await wait(500);await tap(56,508);await wait(700);await snap(N+'d')
 await wait(3300);await snap(N+'e');await tap(256,630);await snap(N+'f')
 }finally{await browser.close();server.close()}
})
