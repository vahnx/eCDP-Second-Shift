module.exports=async({tap,snap,wait,p})=>{
 // The page is ready when the dark loading panel has made way for the yellow button.
 const yellow=async()=>{const b=await p.screenshot({clip:{x:120,y:440,width:4,height:4}});return p.evaluate(async d=>{const i=new Image();i.src='data:image/png;base64,'+d;await i.decode();const c=document.createElement('canvas');c.width=c.height=4;const x=c.getContext('2d');x.drawImage(i,0,0);const q=x.getImageData(1,1,1,1).data;return q[0]>200&&q[2]<150},b.toString('base64'))}
 for(let i=0;i<60&&!await yellow();i++)await wait(500)
 await wait(700)
 await tap(245,444,600);await snap('1_logo');await wait(1500);await snap('2_logo');await wait(5200);await snap('3_film');await wait(9000);await snap('4_film')
 await tap(250,250);await wait(700);await snap('5_main');await wait(4500);await snap('6_main')
 await tap(380,470);await wait(300);await snap('7_tile');await tap(380,470);await tap(145,520);await tap(145,520);await tap(260,460);await tap(260,460)
 await tap(260,710);await tap(260,710);await snap('8_pages')
 for(let i=0;i<4;i++)await tap(384,500,250)
 await snap('9_page');await tap(270,680);await wait(200);await snap('a_title');await wait(5000);await snap('b_play');await tap(384,548);await snap('c_pause');await wait(700);await snap('d_still');await tap(32,722);await wait(800);await snap('e_back')}
