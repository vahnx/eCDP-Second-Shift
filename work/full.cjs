const pw=require('playwright-core'),fs=require('fs'),path=require('path');
(async()=>{
const b=await pw.chromium.launch({channel:'msedge',args:['--mute-audio','--enable-unsafe-swiftshader']}),p=await b.newPage({viewport:{width:1040,height:768},offline:true})
p.on('pageerror',e=>console.log(e.stack.slice(0,320)));p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,140))})
await p.addInitScript(()=>{
 Element.prototype.requestPointerLock=()=>Promise.resolve() // keep emulator clicks from locking the desktop pointer
 window.meters=[]
 const orig=AudioNode.prototype.connect
 AudioNode.prototype.connect=function(d,...args){
 if(d instanceof AudioDestinationNode){
 let a=this.context.createAnalyser();orig.call(this,a);meters.push(a)
 }
 return orig.call(this,d,...args)
 }
})
await p.goto(require('url').pathToFileURL(path.resolve('C:/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/../is-2/outputs/Original.html')).href)
await p.waitForTimeout(5200)
let snap=async()=>{await p.waitForTimeout(850);await p.screenshot({path:'work/h.png',clip:{x:264,y:0,width:512,height:768}});console.log('snap',await p.evaluate(()=>window.EJS_emulator?.gameManager?.getSaveFilePath()))}
await snap()
let tap=async(x,y,t=500)=>{await p.mouse.click(x+264,y,{delay:170});await p.waitForTimeout(t)}
for(let [x,y] of [[380,470],[370,498],[266,461]]){
 await tap(x,y);await snap();fs.copyFileSync('work/h.png','work/selected'+x+'.png');await tap(x,y,2800)
}
for(let i=0;i<5;i++)await tap(420,666,1150)
await tap(245,575,3600)
async function drag(x,y,u,v,t=110){
 await p.mouse.move(x+264,y);await p.mouse.down();await p.waitForTimeout(t)
 for(let i=1;i<=20;i++){await p.mouse.move(x+264+(u-x)*i/20,y+(v-y)*i/20);await p.waitForTimeout(28)}
 await p.mouse.up();await p.waitForTimeout(3700)
}
await drag(310,704,233,559)
for(let j=0;j<2;j++)for(let i=0;i<4;i++)await drag(i?250+(i-1)*80:j?468:280,j||i?490:540,145+i*78,565)
await snap()
async function flick(x,y,points,wait=1600){
 await p.mouse.move(264+x,y);await p.mouse.down();await p.waitForTimeout(200)
 for(let [u,v] of points){await p.mouse.move(264+u,v,{steps:10});await p.waitForTimeout(190)}
 await p.mouse.up();await p.waitForTimeout(wait)
}
for(let [x,u,v] of [[140,418,500],[220,418,420],[304,322,500],[388,322,420]])await flick(x,529,[[u,v]])
await flick(415,499,[[508,500]],2800)
await flick(80,488,[[403,631]])
await tap(439,735,1800);await tap(468,421,9000)
await snap();fs.copyFileSync('work/h.png','work/check.png')
await tap(437,730,1200)
await flick(406,642,[[403,545],[403,604],[403,543],[403,605],[403,543],[403,605]])
await snap()
async function capture(n){await snap();fs.copyFileSync('work/h.png','work/'+n+'.png')}
const repeat=(a,n)=>Array.from({length:n},()=>a).flat()
await flick(405,565,repeat([[405,609],[405,540]],4))
await flick(402,565,[[402,641]],2500)
await capture('stage1')
await tap(472,427,9000)
await tap(438,729,1400)
await flick(403,642,repeat([[401,553]],26))
await flick(403,542,[[462,516],[507,505]],2600)
await capture('stage2')
await tap(256,416,1200)
await flick(84,500,[[182,621]],3100)
await flick(124,573,[[6,513]],2800)
await flick(421,512,[[403,497]],2100)
await tap(499,573,2100)
await capture('stage3')
await flick(414,726,[[48,679],[83,636],[100,617],[111,621],[102,670],[122,633],[136,617],[153,626],[160,673],[162,627],[178,618],[222,680]])
await flick(237,721,[[179,661],...repeat([[150,690],[150,610]],8)],2200)
await capture('stage4')
for(let i=1;i<=3;i++){
 await flick(252+i*34,726,[[144,649],...repeat([[109,636],[154,636]],13)],1700)
 await capture('serve'+i)
 await flick(155,634,[[i==3?344:417,632]],3100)
 await capture('final'+i)
}
await b.close()})()

