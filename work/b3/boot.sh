#!/bin/sh
# (Re)start one driver on port $1 and warm it so late fries checkpoints load.
curl -s -m 4 -d 'setTimeout(()=>{b.close().finally(()=>process.exit(0))},50);setTimeout(()=>process.exit(0),3000);return 1' http://127.0.0.1:$1/ >/dev/null; sleep 4
(node work/b3/ref.cjs $1 > work/b3/$1.log 2>&1 &); for i in $(seq 25); do grep -q ready work/b3/$1.log 2>/dev/null && break; sleep 1; done
echo "for(const n of ['study','fries0','fries_vat','fdrain','fsalt']){await load(n);await wait(900)};return [await sc(),await fr()]" | sh work/b3/run.sh $1
