const snap=n=>p.evaluate(()=>{const a=EJS_emulator.gameManager.getState();let s='';const b=a.slice(0x200000,0x480000);for(let i=0;i<b.length;i+=32000)s+=String.fromCharCode(...b.slice(i,i+32000));return btoa(s)}).then(s=>fs.writeFileSync('work/b3/m_'+n+'.bin',Buffer.from(s,'base64')))
await ld('START');STIR
await mark('bagging');await snap('TAG0')
for(let i=1;i<=3;i++){await g([[252+i*34,726],[202,678],[116,624],...rep([[109,636],[154,636]],10),[268,628],[i==3?360:416,i==1?634:620]],8,i==3?2:120);await snap('TAG'+i);await mark('carton '+i)}
return log
