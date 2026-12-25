// From the loading page over the opening film to the main menu.
module.exports=async(p,tap,wait)=>{
 const yellow=async()=>{const b=await p.screenshot({clip:{x:120,y:440,width:4,height:4}});return p.evaluate(async d=>{const i=new Image();i.src='data:image/png;base64,'+d;await i.decode();const c=document.createElement('canvas');c.width=c.height=4;const x=c.getContext('2d');x.drawImage(i,0,0);const q=x.getImageData(1,1,1,1).data;return q[0]>200&&q[2]<150},b.toString('base64'))}
 for(let i=0;i<60&&!await yellow();i++)await wait(500)
 await wait(700);await tap(245,444);await wait(9000);await tap(250,250);await wait(3000)
}
