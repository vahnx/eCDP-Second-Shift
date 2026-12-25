const W=async(ck,name,pts,s=40,seg=12)=>{await ld(ck);const a=await rd();await g(pts,seg,s);const b=await rd();log.push(name+' p+'+(b[0]-a[0])+' m+'+(b[1]-a[1]))}
for(const y of [700,724])await W('muf3','platen to '+y+' then up 20',[[184,588],[184,640],[184,y],[184,y-20]]);
await W('muf3','platen 684 up 10',[[184,588],[184,640],[184,684],[184,674]])
await W('muf3','platen 664 up 20',[[184,588],[184,664],[184,644]])
await W('muf3','platen let go at 684',[[184,588],[184,640],[184,684]],10);await g([[184,690],[184,656]],12,40);await mm('.. then up')
await ld('muf0');await g([[410,510],[320,460]],20,100);await shot('n9_h0');const a0=await rd();await g([[320,460],[260,500],[236,516]],20,150);await mm('counter to platen');await shot('n9_h1')
await ld('muf0');await g([[410,510],[320,460]],20,30);await wf(330,1);await shot('n9_h2');await g([[320,460],[260,500],[236,516]],20,150);await mm('counter to platen after hint')
