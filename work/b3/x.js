const k=await p.evaluate(()=>Object.getOwnPropertyNames(Object.getPrototypeOf(EJS_emulator.gameManager)))
const a=await fr();await wait(1000);const b1=await fr()
await p.evaluate(()=>EJS_emulator.gameManager.toggleFastForward(1));await wait(200);const c=await fr();await wait(1000);const d=await fr()
await p.evaluate(()=>EJS_emulator.gameManager.toggleFastForward(0))
return [k.join(' '),b1-a,d-c]
