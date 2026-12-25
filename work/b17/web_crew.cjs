// Plays the staged web build: main menu, My History, Recognition Chart, a Self Check to 100, and a reload to see it was kept.
const pw=require("playwright-core"),fs=require("fs"),D='work/b17/stage/web/'
fs.mkdirSync('work/b17/web',{recursive:true})
const server=require('http').createServer((q,r)=>{const n=q.url.slice(1).split('?')[0];if(!/^[\w.-]+$/.test(n)||!fs.existsSync(D+n)){r.writeHead(404);r.end();return}
 r.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[n.split('.').pop()]||"application/octet-stream");fs.createReadStream(D+n).pipe(r)})
server.listen(0,'127.0.0.1',async()=>{
 const b=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{const p=await b.newPage({viewport:{width:512,height:768},hasTouch:true,locale:'en'})
 p.on('pageerror',e=>console.log('ERR',e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 const wait=ms=>p.waitForTimeout(ms),tap=async(x,y)=>{await p.touchscreen.tap(x,y);await wait(250)},snap=async n=>{await wait(300);await p.screenshot({path:'work/b17/web/'+n+'.png'})}
 const hist=async()=>{await tap(245,444);await tap(130,470);await snap('1_tile');await tap(130,470)}
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html');await wait(7000)
 await hist();await snap('2_list');await tap(256,460);await snap('3_chart')
 await tap(480,700);await tap(480,700);await tap(200,594);await snap('4_quiz')
 for(let i=0;i<10;i++){await tap(260,420);await tap(370,720)}
 await snap('5_result');await tap(80,722);await snap('6_chart');await wait(1500)
 await p.reload();await wait(7000);await hist();await snap('7_kept');console.log('done')
 }finally{await b.close();server.close()}})
