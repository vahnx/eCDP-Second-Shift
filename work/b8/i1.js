await Q('muf0','muf1',()=>S.muf(0));await Q('muf0','muf2',()=>S.muf(0),()=>S.muf(1));await Q('muf0','muf3',()=>S.muf(0),()=>S.muf(1),()=>S.muf(2))
await Q('muf3','platen',S.platen);await Q('muf4','knob',S.knob);await Q('muf5','low before pull',S.low);await Q('muf5','low let go',S.pull1,S.push1);await Q('muf7','tray',S.tray)
