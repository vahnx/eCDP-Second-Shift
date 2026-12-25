// Plays Hashbrowns in a staged web build, one touch per step and never lifted at the goal. node web_hash.cjs LANG [folder with web/] [slowdown]
const LANG=process.argv[2]||'en',DIR=process.argv[3]||'work/hash3d/stage',SLOW=+process.argv[4]||1
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync(DIR+'/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream(DIR+'/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:{en:'en-US',fr:'fr-FR',ja:'ja-JP'}[LANG]})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:DIR+'/shots/hash_'+LANG+(SLOW>1?SLOW:'')+'_'+n+'.png'})}
 let tap=async(x,y)=>{await p.touchscreen.tap(x,y);await wait(175)}
 let drag=async(x,y,u,v)=>{await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(u,v,{steps:5});await p.mouse.up();await wait(90)}
 async function path(x,y,points){
  await p.mouse.move(x,y);await p.mouse.down()
  for(let [a,b] of points)await p.mouse.move(a,b,{steps:3})
  await p.mouse.up();await wait(120)
 }

 let times=(n,...pts)=>Array.from({length:n},()=>pts).flat()
 await require(require('path').resolve('work/b24/opening.cjs'))(p,tap,wait)
 for(let [x,y] of [[380,460],[370,495]]){await tap(x,y);await tap(x,y)}
 await tap(260,540);await tap(260,540)
 for(let i=0;i<4;i++)await tap(420,666);await tap(256,575);await snap('00')
 if(SLOW>1)await (await p.context().newCDPSession(p)).send('Emulation.setCPUThrottlingRate',{rate:SLOW})
 const fps=()=>p.evaluate(()=>new Promise(r=>{let n=0,t=performance.now();const k=()=>{n++;const d=performance.now()-t;d>2000?r(Math.round(n*1000/d)):requestAnimationFrame(k)};k()}))
 let k=1;const hold=async(pts,stay=0,shot=1)=>{await p.mouse.move(...pts[0]);await p.mouse.down();for(const q of pts.slice(1,-1))await p.mouse.move(...q,{steps:8});if(shot)await snap(String(k).padStart(2,'0')+'a');await p.mouse.move(...pts.at(-1),{steps:8});await wait(stay+60);if(shot)await snap(String(k++).padStart(2,'0')+'b');await p.mouse.up();await wait(120)}
 await hold([[368,632],[280,560],[160,588]],900);await wait(1600);await snap('box')
 await hold([[160,560],[320,560],[500,560]],400)
 await hold([[70,560],[280,560],[400,625]]);console.log('fps in the oil',await fps());await tap(438,730);await snap('timer');await tap(468,421);await wait(700);await snap('clock');await wait(2600);await tap(438,730)
 await p.mouse.move(404,640);await p.mouse.down();await p.mouse.move(404,545,{steps:4});await wait(1500);await snap('drain');console.log('fps draining',await fps());await wait(1900);await snap('drained')
 await p.mouse.move(500,560,{steps:8});await wait(500);await snap('table');await p.mouse.up() // drain and carry in one touch
 await tap(254,415);await hold([[70,560],[110,570],[176,626]],500);await wait(1700);await snap('tipped')
 await hold([[180,600],[100,600],[20,600]],400);await hold([[440,580],[430,540],[403,497]]);await p.keyboard.press('ArrowRight');await wait(450);await snap('back')
 for(let i=0;i<3;i++){await hold([[290+24*i,726],[240,700],[92,650]]);await hold([[208,736],[170,650],[112,645],[96,725]]);await hold([[92,680],[250,650],[414,632]])}
 await snap('finish');await wait(4200);await snap('score');console.log('done')

 }finally{await browser.close();server.close()}
})
