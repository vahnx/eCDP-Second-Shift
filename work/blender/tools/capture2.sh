#!/bin/sh
# Films the rest of French Fries: the salt, the stirring, the cartons and the bag of raw fries. Two references at once, under a minute.
#   sh work/blender/tools/capture2.sh [folder ending in /]
export CAPDIR=${1:-work/blender/cap/}; mkdir -p "$CAPDIR"
one(){ P=$1; S(){ sh work/blender/tools/run.sh $P 110; }
(node work/blender/tools/ref.cjs $P > work/blender/tools/$P.log 2>&1 &)
for i in $(seq 40); do grep -q ready work/blender/tools/$P.log && break; sleep 1; done
echo "await p.addStyleTag({content:'.ejs_menu_bar,.ejs_context_menu,.ejs_popup_container{display:none!important;pointer-events:none!important}'});await p.mouse.click(514,190);await wait(500);return 'on'" | S
while read -r line; do echo "$line" | S; done
curl -s -m 4 -d 'setTimeout(()=>{b.close().finally(()=>process.exit(0))},50);return "closed"' http://127.0.0.1:$P/; }
one 8805 <<'J' &
await load('fsalt');await wait(900);return [await film('salt',[[416,725],[350,690,24],[260,680,24],[200,660,24],[140,650,24],[140,610,16],[140,670,16],[140,610,16]],4,2)]
await load('fstir');await wait(900);return [await film('stir',[[230,720],[180,690,24],[120,690,24],[120,600,24],[120,690,24],[120,600,24],[120,690,24]],4,2)]
J
one 8806 <<'J' &
await load('fries_bag');await wait(900);return [await film('carton',[[285,730],[220,690,24],[143,629,24],[100,629,16],[190,629,16],[100,629,16],[190,629,16],[100,629,16],[190,629,16],[100,629,16],[190,629,16]],4,3)]
await load('fries0');await wait(900);return [await film('fillbag',[[316,700],[300,620,24],[200,560,24],[146,560,24],[146,560,100]],4,2)]
J
wait
