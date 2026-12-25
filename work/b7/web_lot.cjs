const LANG=process.argv[2]||'en'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync('work/b7/stage/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream('work/b7/stage/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:{en:'en-US',fr:'fr-FR',ja:'ja-JP'}[LANG]})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:'work/b7/web/'+LANG+'_'+n+'.png'})}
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
 // node work/b7/web_lot.cjs en          full clean run, expect 100
 // node work/b7/web_lot.cjs ja guide    one stray tap, then the SOC Guide
 const G=process.argv[3]==='guide',N=G?'guide':'lot'
 const go=async()=>{await tap(256,644);await tap(256,644);await tap(420,666);await tap(420,666);await tap(256,575)}
 await go();await snap(N+'0')
 const A=[[277,491],[357,537],[129,483],[160,561],[207,611],[143,711]],B=[[63,583],[141,526],[331,607],[189,683],[374,640],[274,526]],C=[[321,627],[401,597],[177,603],[70,469],[234,683],[220,726]]
 const clean=async(l,k)=>{for(let i=0;i<l.length;i++){await tap(...l[i]);if(i==k){await wait(1200);await snap(N+'_'+l.length+l[0][0]);await wait(6600)}else await wait(8150)}}
 if(G){
  await tap(36,576);await snap(N+'1');await tap(277,491);await wait(8200);await snap(N+'2')
  await tap(450,710);await snap(N+'3');await wait(3300);await snap(N+'4');await tap(460,730);await tap(376,500);await snap(N+'5');await tap(36,740);await tap(376,500);await tap(376,500);await snap(N+'6');await tap(36,740);await snap(N+'7')
 }else{
  await clean(A,1);await snap(N+'1');await tap(53,441);await clean(B,2);await tap(461,441);await tap(461,441);await clean(C,2);await wait(500);await snap(N+'2');await wait(3500);await snap(N+'3');await tap(256,630);await snap(N+'4')
 }
 }finally{await browser.close();server.close()}
})
