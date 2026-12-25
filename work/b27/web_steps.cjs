// Plays a round of the Challenge in the browser build, past the opening film.
module.exports=async({tap,snap,wait,p})=>{
 const yellow=async()=>{const b=await p.screenshot({clip:{x:120,y:440,width:4,height:4}});return p.evaluate(async d=>{const i=new Image();i.src='data:image/png;base64,'+d;await i.decode();const c=document.createElement('canvas');c.width=c.height=4;const x=c.getContext('2d');x.drawImage(i,0,0);const q=x.getImageData(1,1,1,1).data;return q[0]>200&&q[2]<150},b.toString('base64'))}
 for(let i=0;i<60&&!await yellow();i++)await wait(500)
 await wait(700);await tap(245,444,900);await tap(250,250);await wait(900)
 await tap(380,650);await tap(380,650);await wait(3000);await snap('1_choose');await tap(140,560);await snap('2_dialog');await tap(166,632);await wait(1300)
 await wait(4300);await snap('3_ask');await tap(256,490,150);await wait(1700);await snap('4_next')
 for(let i=0;i<9;i++){await tap(256,490+100*(i%3),1750);if(i<4)await snap('5_q'+i)}
 await wait(4500);await snap('6_result')}
