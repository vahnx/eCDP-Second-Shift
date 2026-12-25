await ld('egg0');await S.lid();await S.oil();await em('oil');for(const i of [0,1,2])await S.egg(i);await S.wipe();await em('wipe')
for(const i of [0,1,2]){await S.put(i);await S.turn(i)}await em('scraper');await S.shut();await S.water();await em('water');await S.timer();await S.tray();await em('tray')
await wf(90);await S.stop();await S.open();await S.rings();await em('rings');for(const i of [0,1,2])await S.plate(i);await em('plated');await wf(180);await S.slot();await em('slot');await S.last();await em('last');await shot('fa_0');await wf(180);await shot('fa_1')
