const N=(...a)=>{let r=[];for(let i=0;i<a.length;i+=2)r.push([a[i]*2,a[i+1]*2+384]);return r}
await tap(256,575,3200);await save('hash0');await shot('h_a0')
await path(N(184,124,130,110,80,102),2600,{during:'h_a1d'});await shot('h_a1')
await path(N(72,40,40,80,10,84),2600,{during:'h_a2d'});await shot('h_a2')
await path(N(216,84,120,100,56,112),2200,{during:'h_a3d'});await shot('h_a3');await save('hash_vat')
await tap(96,720,1500);await shot('h_a4')
await tap(468,438,1200);await shot('h_a5');await wait(3000);await shot('h_a6');await wait(3500);await shot('h_a7');await save('hash_alarm')
await tap(96,720,1500);await shot('h_a8')
