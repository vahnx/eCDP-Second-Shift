const T=async(n,c,f)=>{await ld(c);await H(n,f,esc)}
await T('egg1','eggB',()=>S.egg(0));await H('egg2',()=>S.egg(1),esc);await H('egg3',()=>S.egg(2),esc)
await ld('eggN');await wf(330,1);await g([[115,568],[312,620],[312,545]],15,20);await em('idle, pick');await g([[312,545],[312,680]],15,40);await em('quick tray')
await ld('eggN');await g([[115,568],[312,620],[312,545]],15,20);await em('quick pick');await wf(330,1);await g([[312,545],[312,680]],15,40);await em('idle, tray')
await ld('eggQ');await H('slot',S.slot,esc);await wf(60);await H('uhc',S.last,esc)
await ld('eggF');await wf(330,1);await S.put(1);await em('idle put1');await S.turn(1);await em('turn1')
