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
for await(let l of require('readline').createInterface({input:process.stdin})){
if(l==='exit'){await b.close();process.exit(0)}
if(l.startsWith('d ')){let [_,x,y,u,v]=l.split(' ').map(Number);await p.mouse.move(x+264,y);await p.mouse.down();for(let i=1;i<=20;i++){await p.mouse.move(x+264+(u-x)*i/20,y+(v-y)*i/20);await p.waitForTimeout(25)}await p.mouse.up();await snap();continue}if(l.startsWith('hold')){let [_,x,y,u,v]=l.split(' ').map(Number);await p.mouse.move(x+264,y);await p.mouse.down();await p.waitForTimeout(1700);await snap();fs.copyFileSync('work/h.png','work/held.png');if(u){await p.mouse.move(u+264,v,{steps:20});await snap();fs.copyFileSync('work/h.png','work/moved.png')}await p.mouse.up();await snap();continue}if(l.startsWith('f ')){let [x,y,...a]=l.slice(2).split(' ').map(Number);let pts=[];while(a.length)pts.push(a.splice(0,2));await flick(x,y,pts,700);await snap();continue}if(l==='save'){
let raw=await p.evaluate(()=>{let a=EJS_emulator.gameManager.getState(),s='';for(let i=0;i<a.length;i+=32000)s+=String.fromCharCode(...a.slice(i,i+32000));return btoa(s)})
fs.writeFileSync('work/menu.state.gz',require('zlib').gzipSync(Buffer.from(raw,'base64')));console.log(raw.length);continue}
if(l==='audio'){console.log(await p.evaluate(()=>meters.map(m=>{let a=new Float32Array(2048);m.getFloatTimeDomainData(a);return [m.context.state,Math.max(...a.map(Math.abs))]})));continue}
if(l==='settings'){console.log(await p.evaluate(()=>document.body.innerText.slice(-1100)));continue}
if(l==='opts'){console.log(await p.evaluate(()=>[Object.keys(EJS_emulator).filter(v=>/core|opt|setting/i.test(v)),EJS_emulator.settings]));continue}
for(let c of l.split(';')){let [x,y]=c.split(' ').map(Number);if(y)await p.mouse.click(x+264,y,{delay:140});else await p.waitForTimeout(x||100);await p.waitForTimeout(320)}
await snap()
}
await b.close()})()




