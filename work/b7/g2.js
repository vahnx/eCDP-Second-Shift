await ld('lot1');await t(460,690,10);for(let i=0;i<8;i++){await shot('s_g'+i);await wf(25)}await save('lotG')
await ld('lot1');await t(277,491,1);const q=async()=>(await p.screenshot({clip:{x:264+440,y:420,width:40,height:20}})).toString('base64');const f0=await fr();await wf(100);const k=await q();for(let i=0;i<120;i++){await wf(6);if(await q()!=k){log.push('ends after '+(await fr()-f0));break}}
