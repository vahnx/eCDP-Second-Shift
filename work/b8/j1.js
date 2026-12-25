const T=async(ck,n,pre,fn)=>{await ld(ck);await pre();const a=await rd();await wf(n,1);await fn();const b=await rd();log.push(ck+' wait '+n+' m+'+(b[1]-a[1])+' p+'+(b[0]-a[0]))}
const no=async()=>{}
for(const n of [120,240])await T('muf3',n,no,S.platen)
for(const n of [20,120,240])await T('muf5',n,S.pull1,S.push1)
for(const n of [20,120])await T('mufB',n,()=>g([[178,658],[178,674],[178,714]],20,20),S.push3)
