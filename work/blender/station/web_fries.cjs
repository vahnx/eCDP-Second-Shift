const LANG=process.argv[2]||'en'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync('work/blender/station/stage/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream('work/blender/station/stage/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--use-angle=d3d11','--enable-gpu','--ignore-gpu-blocklist']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:{en:'en-US',fr:'fr-FR',ja:'ja-JP'}[LANG]})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 if(process.argv[3]){const c=await p.context().newCDPSession(p);await c.send('Emulation.setCPUThrottlingRate',{rate:+process.argv[3]})}
 const fps=async n=>console.log(n,'frames a second:',await p.evaluate(()=>new Promise(r=>{let k=0,t=performance.now();const f=()=>{k++;const d=performance.now()-t;d>2000?r(Math.round(k*1000/d)):requestAnimationFrame(f)};f()})))
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:'work/blender/station/stage/'+LANG+(process.argv[3]||'')+'_one_'+n+'.png'})}
 let tap=async(x,y)=>{await p.touchscreen.tap(x,y);await wait(175)}
 let drag=async(x,y,u,v)=>{await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(u,v,{steps:5});await p.mouse.up();await wait(90)}
 async function path(x,y,points){
  await p.mouse.move(x,y);await p.mouse.down()
  for(let [a,b] of points)await p.mouse.move(a,b,{steps:3})
  await p.mouse.up();await wait(120)
 }

 let times=(n,...pts)=>Array.from({length:n},()=>pts).flat()
 await wait(7000);await snap(0)
 await tap(245,444)
 for(let [x,y] of [[380,460],[370,495],[256,462]]){await tap(x,y);await tap(x,y)}
 await snap(1)
 for(let i=0;i<5;i++)await tap(420,668)
 await tap(247,520);await snap(2);await fps('freezer')
 await drag(312,701,275,470)
 let x=275
 for(let j=0;j<2;j++)for(let i=0;i<4;i++){await drag(x,473,146+78*i,562);x=Math.min(427,238+78*i);if(j==0&&i==2)await snap(3)}
 let hooks=[[418,498],[418,416],[322,498],[322,416]]
 for(let i=0;i<4;i++){await drag(146+i*78,529,...hooks[i]);if(i==1)await snap(4)}
 await drag(390,495,500,495);await snap(5)
 await drag(80,491,403,635);await tap(440,730);await tap(470,420);await snap(6)
 await wait(3200);await drag(405,645,400,548);
 await path(402,562,times(3,[405,550],[405,640]))
 await snap(7);await tap(466,422);await wait(6100);await snap(8)
 await tap(432,730)
 await p.mouse.move(402,644);await p.mouse.down();await p.mouse.move(402,550);await wait(2650);await snap(9);await wait(2500);await p.mouse.up()
 await drag(402,544,501,516);await snap(10)
 await tap(255,415);await drag(80,500,147,637);await wait(900)
 await drag(125,582,15,521);await drag(420,522,403,485)
 await p.keyboard.press('ArrowRight');await snap(11);await fps('table')
 await path(415,725,[[85,618],[103,670],[131,617],[165,675],[180,617],[220,680]])
 await path(225,723,[...times(4,[150,606],[150,678]),[150,606]])
 for(let i=0;i<3;i++){
  await snap(12+i)
  await path(285+34*i,725,[[160,630],...times(10,[106,630],[160,630]),[390,632]])
 }
 await snap(15);await wait(3500);await snap(16);await tap(256,630);await snap(17)

 }finally{await browser.close();server.close()}
})
