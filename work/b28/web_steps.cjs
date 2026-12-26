// Plays Modern in the staged web build with real pointer input: the McFlurry lesson, then Shaker Fries up to the tray.
module.exports=async({p,tap,wait,snap,drag})=>{
 const m=p.mouse,D=async(a,b,c,d)=>{await m.move(a,b);await m.down();await wait(60);await m.move(c,d,{steps:12});await wait(60);await m.up();await wait(450)}
 await tap(256,540,700);await snap('menu')
 await tap(256,434,700);for(let i=0;i<3;i++)await tap(423,667,500)
 await wait(400);await tap(256,600,700);await snap('cup')
 await D(52,688,104,572);await m.move(104,480);await m.down();await wait(2080);await m.up();await wait(400);await snap('filled')
 await D(104,570,490,570);await snap('tops');for(let i=0;i<3;i++)await tap(308,470,800)
 await tap(44,504,1400);await snap('sauced');await D(200,660,20,660);await D(104,570,360,570);await D(468,540,362,500);await snap('clipped')
 await m.move(360,580);await m.down();for(let i=0;i<48;i++){await m.move(360,i%2?580:540,{steps:4});await wait(110)}await m.up();await wait(400);await snap('mixed')
 await D(360,570,490,570);await D(400,650,148,610);await wait(300);await snap('served')
 await tap(40,185,600);await snap('back')
 await tap(256,534,700);for(let i=0;i<2;i++)await tap(423,667,500)
 await wait(400);await tap(256,600,700);await D(424,640,148,584);await wait(1200);await snap('fries')
 const best=await p.screenshot({clip:{x:369,y:144,width:52,height:68}});require('fs').writeFileSync('work/b28/web/pack.png',best)
 for(const x of [292,360,428]){await D(x,730,148,584)}await snap('tear')
 await D(96,464,192,466);await wait(1300);await D(144,560,144,640);await snap('folded')
 await m.move(144,670);await m.down();for(let i=0;i<11;i++){await m.move(i%2?100:190,670,{steps:5});await wait(40)}await m.up();await wait(400);await snap('shaken')
 await D(144,670,490,670);await D(392,660,148,600);await wait(300);await snap('served2')
}
