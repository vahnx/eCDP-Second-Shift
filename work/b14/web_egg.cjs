const LANG=process.argv[2]||'en'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync('work/b14/stage/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream('work/b14/stage/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:{en:'en-US',fr:'fr-FR',ja:'ja-JP'}[LANG]})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:'work/b14/web/'+LANG+'_'+n+'.png'})}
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
 // node work/b14/web_egg.cjs en [drop]   drop: let go of the turner after each egg, expect 94 instead of 100
 const DROP=process.argv[3]==='drop',N=(DROP?'drop':'egg')
 await tap(260,710);await snap(N+'0');await tap(260,710)
 for(let i=0;i<4;i++)await tap(420,666);await tap(256,575);await snap(N+'1')
 await tap(340,545);await drag(453,560,250,500);await wait(1500);await snap(N+'2');await wait(2300)
 for(let i=0;i<3;i++){await drag(320+i*38,742,250,500);await wait(350);if(i==1)await snap(N+'3');await wait(850)}
 await tap(457,652);await snap(N+'4');await wait(1200)
 for(let i=0;i<3;i++){const x=312-64*i;await path(i?x+64:112,i?430:630,[[x,400],[x,446]]);if(!i)await snap(N+'5');await path(x+44,400,[[x,415],[x-44,400]]);await wait(600)}
 await snap(N+'6');await tap(340,398);await drag(492,490,250,490);await wait(300);await snap(N+'7');await wait(1100)
 await tap(282,602);await tap(96,742);await snap(N+'8');await tap(282,602);await tap(340,545);await tap(366,514);await snap(N+'9')
 await p.mouse.move(115,568);await p.mouse.down()
 for(let i=0;i<3;i++){const x=312-64*i;if(DROP&&i){await p.mouse.up();await wait(100);await p.mouse.down()}
  await p.mouse.move(x,620,{steps:4});await p.mouse.move(x,545,{steps:6});await wait(60);if(i==1)await snap(N+'a');await p.mouse.move(x,680,{steps:6});await wait(60)}
 await p.mouse.up();await wait(1300);await snap(N+'b');await drag(254,670,262,540);await wait(600);await snap(N+'c');await tap(282,496);await wait(900);await snap(N+'d')
 await wait(3300);await snap(N+'e');await tap(256,630);await snap(N+'f')
 }finally{await browser.close();server.close()}
})
