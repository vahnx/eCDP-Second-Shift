const N=(...a)=>{let r=[];for(let i=0;i<a.length;i+=2)r.push([a[i]*2,a[i+1]*2+384]);return r}
await path([[170,540],[320,560],[505,560]],2800,{gap:200});await shot('h_a2');await save('hash_vat')
await path(N(8,84,40,84,56,112),2200,{gap:200,during:'h_a3d'});await shot('h_a3')
await wait(3500);await shot('h_a4')
