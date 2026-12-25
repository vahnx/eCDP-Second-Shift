// Plays the Sound Test in the staged web build, upright or wide. node work/b25/web_deck.cjs tall|wide
const WIDE=process.argv[2]==='wide',DIR='work/b25/stage'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync(DIR+'/web/'+name)){res.writeHead(404);res.end();return}
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[name.split('.').pop()]||"application/octet-stream")
 fs.createReadStream(DIR+'/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 fs.mkdirSync(DIR+'/shots',{recursive:true})
 const p=await browser.newPage({viewport:WIDE?{width:960,height:540}:{width:512,height:768},hasTouch:true,locale:'en-US'})
 p.on('pageerror',e=>console.log('PAGE',e.message));p.on('console',m=>{if(m.type()==='error')console.log('ERR',m.text().slice(0,200))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 const wait=ms=>p.waitForTimeout(ms),tag=WIDE?'wide':'tall'
 const snap=async n=>{await wait(300);await p.screenshot({path:`${DIR}/shots/deck_${tag}_${n}.png`})}
 const tap=async(x,y)=>{await p.touchscreen.tap(x,y);await wait(300)}
 await wait(9000)
 // The home screen is upright in the middle of a wide window.
 if(WIDE)await tap(300+250*540/768,630*540/768);else await tap(250,630)
 await wait(600);await snap('0open')
 if(WIDE)await tap(700,180);else await tap(200,581)
 await wait(2500);await snap('1play')
 if(WIDE)await tap(820,36);else await tap(376,434)
 await p.mouse.move(WIDE?700:250,WIDE?400:640);await p.mouse.down();await p.mouse.move(WIDE?700:250,WIDE?200:500,{steps:8});await p.mouse.up();await wait(900);await snap('2effects')
 await tap(46,34);await wait(600);await snap('3home')
 console.log(tag,'done')
 }finally{await browser.close();server.close()}
})
