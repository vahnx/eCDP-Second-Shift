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
 await tap(260,540);await snap('h0');await tap(260,540);await snap('h1')
 for(let i=0;i<4;i++)await tap(420,666);await snap('h2');await tap(256,575);await snap('h3')
 await drag(368,632,160,588);await wait(150);await snap('h4');await wait(1000);await snap('h5')
 let half=async(x,y,u,v,n)=>{await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(u,v,{steps:6});await snap(n);await p.mouse.up();await wait(400)}
 await half(170,560,300,560,'h6')
 await half(70,600,380,600,'h7');await tap(438,730);await snap('h8');await tap(468,421);await wait(700);await snap('h9');await wait(2500);await snap('ha');await tap(438,730)
 await p.mouse.move(402,644);await p.mouse.down();await p.mouse.move(402,545,{steps:4});await wait(2000);await snap('hb');await wait(3200);await p.mouse.up()
 await half(403,600,500,600,'hc');await tap(256,416);await half(70,560,170,620,'hd');await wait(200);await snap('he');await wait(700)
 await half(180,600,60,600,'hf');await half(440,580,410,505,'hg');await p.keyboard.press('ArrowRight');await wait(400);await snap('hh')
 for(let i=0;i<3;i++){await half(286+i*30,726,92,650,'hi'+i)
  await p.mouse.move(208,736);await p.mouse.down();await p.mouse.move(170,650,{steps:5});await p.mouse.move(112,640,{steps:5});await snap('hj'+i);await p.mouse.up();await wait(200);await snap('hk'+i)
  await half(112,650,84,720,'hl'+i);await snap('hm'+i);await half(92,680,412,632,'hn'+i);await snap('ho'+i)}
 await wait(3500);await snap('hz');await tap(256,548);await snap('hy')

 }finally{await browser.close();server.close()}
})
