// Opens the first pages and an Advice of the SOC Guide in the browser build.
module.exports=async({tap,snap,wait,p})=>{
 const yellow=async()=>{const b=await p.screenshot({clip:{x:120,y:440,width:4,height:4}});return p.evaluate(async d=>{const i=new Image();i.src='data:image/png;base64,'+d;await i.decode();const c=document.createElement('canvas');c.width=c.height=4;const x=c.getContext('2d');x.drawImage(i,0,0);const q=x.getImageData(1,1,1,1).data;return q[0]>200&&q[2]<150},b.toString('base64'))}
 for(let i=0;i<60&&!await yellow();i++)await wait(500)
 await wait(700);await tap(245,444,900);await tap(250,250);await wait(900)
 await tap(380,470);await tap(380,470);await tap(145,520);await tap(145,520);await tap(260,460);await tap(260,460);await tap(260,710);await tap(260,710);await snap('1_page')
 for(let i=0;i<4;i++)await tap(384,500,250)
 await snap('2_page');await tap(470,734);await snap('3_advice')}
