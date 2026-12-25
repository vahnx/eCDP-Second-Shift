// Plays the staged web build: main menu, eCDP Exercise, Self Check (list, START!, ten questions to 100, retry with no answers left out, Finish), the chart row, and a reload.
const pw=require("playwright-core"),fs=require("fs"),D='work/b18/stage/web/'
fs.mkdirSync('work/b18/web',{recursive:true})
const server=require('http').createServer((q,r)=>{const n=q.url.slice(1).split('?')[0];if(!/^[\w.-]+$/.test(n)||!fs.existsSync(D+n)){r.writeHead(404);r.end();return}
 r.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[n.split('.').pop()]||"application/octet-stream");fs.createReadStream(D+n).pipe(r)})
server.listen(0,'127.0.0.1',async()=>{
 const b=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{const p=await b.newPage({viewport:{width:512,height:768},hasTouch:true,locale:'en'})
 p.on('crash',()=>console.log('CRASH',Date.now()-t0));const t0=Date.now();p.on('pageerror',e=>console.log('ERR',e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 const wait=ms=>p.waitForTimeout(ms),tap=async(x,y)=>{await p.touchscreen.tap(x,y);await wait(250)},snap=async n=>{await wait(300);await p.screenshot({path:'work/b18/web/'+n+'.png'})}
 const read=c=>require('child_process').execFileSync('python',['work/b18/read.py','work/b18/web/q'+(process.argv[2]||'')+'.png',String(c)]).toString().trim()
 const Y=[460,540,620,700]
 // Ten questions; the first `good` right, the others wrong.
 const play=async(c,good,name)=>{await wait(4300);for(let i=0;i<10;i++){await p.screenshot({path:'work/b18/web/q'+(process.argv[2]||'')+'.png'});const t=read(c),r=+t[0];console.log(name,i+1,t)
  await p.touchscreen.tap(264,Y[i<good?r:(r+1)%4]);await wait(700);if(i==0||i==good)await snap(name+'_mark'+i);await wait(i==0||i==good?2300:2700)}
  await snap(name+'_finish');await wait(3600);await snap(name+'_result')}
 const hist=async()=>{await tap(245,444);await tap(130,470);await tap(130,470);await tap(256,460)}
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html');await wait(7000)
 await tap(245,444);await tap(380,480);await tap(380,480);await snap('0_exercise')
 if(process.argv[2]=='look')return
 await tap(250,680);await snap('1_tile');await tap(250,680);await snap('2_list')
 await tap(260,544);await snap('3_chosen');await tap(260,544);await snap('4_start');await tap(260,600);await wait(800);await snap('5_count');await wait(-0)
 const good=process.argv[2]=='2'?3:10,name=process.argv[2]=='2'?'b':'a'
 await play(1,good,name);if(good==3){await tap(264,540);await wait(800);await snap('b_again');await wait(3500);await snap('b_first');console.log('done 2');return}
 await tap(264,620);await wait(1500);await snap('6_left')
 await p.reload();await wait(7000);await hist();await snap('7_chart');await tap(480,700);await tap(480,700);await snap('7_kept');await tap(200,594);await snap('8_row');await tap(30,730);await snap('9_list');await tap(30,730);await snap('9_back');console.log('done')
 }finally{await b.close();server.close()}})
