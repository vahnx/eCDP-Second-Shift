const LANG=process.argv[2]||'en'
const pw=require("playwright-core"),fs=require("fs")
const server=require('http').createServer((req,res)=>{
 let name=req.url.slice(1).split('?')[0]
 if(!/^[\w.-]+$/.test(name)||!fs.existsSync('work/b16/stage/web/'+name)){res.writeHead(404);res.end();return}
 let ext=name.split('.').pop()
 res.setHeader("Content-Type",({js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png"})[ext]||"application/octet-stream")
 fs.createReadStream('work/b16/stage/web/'+name).pipe(res)
})
server.listen(0,'127.0.0.1',async()=>{
 let browser=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']})
 try{
 const p=await browser.newPage({viewport:{width:512,height:768},hasTouch:true,locale:LANG})
 p.on('pageerror',e=>console.log(e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,160))})
 await p.goto('http://127.0.0.1:'+server.address().port+'/index.html')
 let wait=ms=>p.waitForTimeout(ms),snap=async n=>{await wait(350);await p.screenshot({path:'work/b16/web/'+LANG+'_'+n+'.png'})}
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
 // node work/b16/web_service.cjs en counter|drive [wrong|late]   Serves the customer by finding the right card on screen.
 // Expect 100; wrong misses two questions (one of them twice): 90; late lets the clock run out first: 80.
 const K=process.argv[3],HOW=process.argv[4]||'',N=K+HOW
 const ORDER={counter:[0,1,2,3,4,5,6,7,0],drive:[0,1,3,4,5,6,2,7,0]}[K],SLOTS=[84,254,424]
 const eye=await browser.newPage(),url=f=>'data:image/png;base64,'+(Buffer.isBuffer(f)?f:fs.readFileSync(f)).toString('base64')
 await eye.evaluate(async list=>{
  window.pixels=async(u,x,y,w,h)=>{let i=new Image();i.src=u;await i.decode();let c=new OffscreenCanvas(w,h).getContext('2d');c.drawImage(i,-x,-y);return c.getImageData(0,0,w,h).data}
  window.known=[];for(let u of list)known.push(await pixels(u,0,0,128,128))
 },Array.from({length:11},(_,i)=>url((()=>{let f='outputs/source/'+LANG+'/v_card'+i+'.png';return [f,'outputs/source/blank/v_card'+i+'.png','outputs/source/en/v_card'+i+'.png'].find(x=>fs.existsSync(x))})())))
 // The card in each slot, or -1 when none is there.
 const look=async()=>eye.evaluate(async([u,slots])=>{
  let out=[]
  for(let x of slots){let s=await pixels(u,x-64,632,128,128),best=[-1,14]
   known.forEach((k,n)=>{let d=0,c=0;for(let i=0;i<k.length;i+=4)if(k[i+3]>250){c++;d+=Math.abs(k[i]-s[i])+Math.abs(k[i+1]-s[i+1])+Math.abs(k[i+2]-s[i+2])}
    d/=c*3;if(d<best[1])best=[n,d]})
   out.push(best[0])}
  return out},[url(await p.screenshot()),SLOTS])
 const wanted=async want=>{for(let t=0;t<400;t++){let c=await look();if(c.includes(want)&&!c.includes(-1))return c;await wait(120)}throw new Error('no card '+want)}
 const row=K==='counter'?18:19,top=16;for(let i=0;i<top;i++)await tap(482,722)
 await tap(260,458+84*(row-top));await snap(N+'_list');await tap(260,458+84*(row-top))
 for(let i=0;i<4;i++)await tap(420,666);await snap(N+'_begin');await tap(256,575)
 let shots=0
 for(let q=0;q<ORDER.length;q++){
  let c=await wanted(ORDER[q]);await snap(N+'_q'+q)
  if(HOW==='late'&&q===3){await wait(92000);await snap(N+'_zero')}
  if(HOW==='wrong'&&(q===1||q===4))for(let i=0;i<3;i++)if(c[i]!==ORDER[q]){await tap(SLOTS[i],690);await wait(500);if(q===4)break}
  await tap(SLOTS[c.indexOf(ORDER[q])],690)
  if(!HOW){await wait(1500);await snap(N+'_m'+shots++);await wait(2200);await snap(N+'_m'+shots++)}
 }
 await wait(8500);await snap(N+'_score');await tap(256,630);await snap(N+'_after');console.log(N,'answered',ORDER.length)
 }finally{await browser.close();server.close()}
})
