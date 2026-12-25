// Plays a staged web build. node work/web.cjs <bNN> <lang> <steps.json-ish js file>. The steps file exports async({tap,wait,snap,drag,reload,p}).
const [,,B,LANG='en',STEPS]=process.argv,pw=require("playwright-core"),fs=require("fs"),path=require("path"),D='work/'+B+'/stage/web/',O='work/'+B+'/web/'
fs.mkdirSync(O,{recursive:true})
const server=require('http').createServer((q,r)=>{const n=q.url.slice(1).split('?')[0];if(!/^[\w.-]+$/.test(n)||!fs.existsSync(D+n)){r.writeHead(404);r.end();return}
 r.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[n.split('.').pop()]||"application/octet-stream");fs.createReadStream(D+n).pipe(r)})
server.listen(0,'127.0.0.1',async()=>{const b=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']});let bad=0
 try{const p=await b.newPage({viewport:{width:512,height:768},hasTouch:true,locale:LANG})
 p.on('crash',()=>{bad++;console.log('CRASH')});p.on('pageerror',e=>{bad++;console.log('ERR',e.message)});p.on('console',m=>{if(m.type()==='error'&&!/favicon/.test(m.text())){bad++;console.log(m.text().slice(0,200))}})
 const wait=ms=>p.waitForTimeout(ms),tap=async(x,y,ms=250)=>{await p.touchscreen.tap(x,y);await wait(ms)},snap=async n=>{await wait(300);await p.screenshot({path:O+LANG+'_'+n+'.png'})}
 const drag=async(x,y,u,v)=>{await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(u,v,{steps:6});await p.mouse.up();await wait(150)}
 const load=async()=>{await p.goto('http://127.0.0.1:'+server.address().port+'/index.html');await wait(7000)}
 await load();await require(path.resolve(STEPS))({p,tap,wait,snap,drag,load,LANG});console.log(LANG,'done, errors',bad)
 }catch(e){console.log('FAILED',e.message)}finally{await b.close();server.close()}})
