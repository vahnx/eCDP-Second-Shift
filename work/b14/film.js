// Plays Front Counter / Drive-Thru by reading the right card from memory, and takes a picture every few frames.
// film(N,ms,every,wrong): continues from where the game stands, returns the log; pictures f_<N>_<frame>.
const mem=()=>p.evaluate(()=>{const s=EJS_emulator.gameManager.getState(),d=new DataView(s.buffer,s.byteOffset),S=0x30+0x239c4c,G=0x30+0x23f9bc,u=a=>d.getInt32(a,true);
 return {wait:s[S+0x48],idle:s[S+0x49],ok:u(S+8),ids:[u(S+0xc),u(S+0x1c),u(S+0x2c)],done:s[S+0x52],ev:d.getUint16(S+0x56,true),busy:s[S+0x58],secs:u(G+0x10),score:u(G+0x14)}})
const poke=(n,list)=>{const zlib=process.getBuiltinModule('zlib'),f='work/b3/'+n+'.state.gz',b=zlib.gunzipSync(fs.readFileSync(f));for(const [a,v,k] of list)k?b.writeInt32LE(v,0x30+a-0x2000000):b[0x30+a-0x2000000]=v;return p.evaluate(s=>{const r=atob(s),a=new Uint8Array(r.length);for(let i=0;i<r.length;i++)a[i]=r.charCodeAt(i);EJS_emulator.gameManager.loadState(a)},b.toString('base64'))}
const film=async(N,ms,every,wrong=0)=>{const t0=Date.now();await hold(1);let seen=0,last='',n=0;while(Date.now()-t0<ms){await wf(every);await hold(0);const f=await fr(),m=await mem(),k=JSON.stringify([m.wait,m.ok,m.ids,m.done,m.ev,m.busy,m.idle,m.score]);
 if(every<40)await shot('../b14/cap/f_'+N+'_'+String(f).padStart(6,'0'));if(k!==last){log.push([f,m.secs,k]);last=k;seen=f}
 await hold(1);if(m.wait&&!m.done&&f-seen>45){const i=m.ids.findIndex(v=>wrong?v!==m.ok:v===m.ok);if(i<0)throw Error(k);await tapAt([84,254,424][i],696);if(wrong)wrong--;seen=f}
}await hold(0)}
