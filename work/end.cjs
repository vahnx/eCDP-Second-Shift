 async function path(x,y,points){
  await p.mouse.move(x,y);await p.mouse.down()
  for(let [a,b] of points)await p.mouse.move(a,b,{steps:3})
  await p.mouse.up();await wait(120)
 }
 let times=(n,...pts)=>Array.from({length:n},()=>pts).flat()
 await path(402,562,times(3,[405,550],[405,640]))
 await snap(7);await tap(466,422);await wait(6100);await snap(8)
 await tap(432,730)
 await p.mouse.move(402,644);await p.mouse.down();await p.mouse.move(402,550);await wait(2650);await snap(9);await wait(2500);await p.mouse.up()
 await drag(402,544,501,516);await snap(10)
 await tap(255,415);await drag(80,500,147,637);await wait(900)
 await drag(125,582,15,521);await drag(420,522,403,485)
 await p.keyboard.press('ArrowRight');await snap(11)
 await path(415,725,[[85,618],[103,670],[131,617],[165,675],[180,617],[220,680]])
 await path(225,723,times(3,[150,606],[150,678]))
 for(let i=0;i<3;i++){
  await snap(12+i)
  await path(285+34*i,725,[[160,630],...times(3,[106,630],[160,630])])
  await drag(153,631,390,632)
 }
 await snap(15);await tap(360,720);await tap(260,445);await tap(121,460);await snap(16)
