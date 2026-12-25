#!/bin/sh
# Films the original for the comparison. From the project root, with NODE_PATH as in HANDOFF.md:
#   sh work/blender/tools/capture.sh [port] [folder ending in /]
# Uses the checkpoints fdrain, ftray and four more from work/b3 (read only). About a minute. Pick a free port.
P=${1:-8805}; export CAPDIR=${2:-work/blender/cap/}; mkdir -p "$CAPDIR"
S(){ sh work/blender/tools/run.sh $P 110; }
(node work/blender/tools/ref.cjs $P > work/blender/tools/$P.log 2>&1 &)
for i in $(seq 40); do grep -q ready work/blender/tools/$P.log && break; sleep 1; done
# The emulator's own menu would cover the game and catch the pen.
echo "await p.addStyleTag({content:'.ejs_menu_bar,.ejs_context_menu,.ejs_popup_container{display:none!important;pointer-events:none!important}'});await p.mouse.click(514,190);await wait(500);for(const n of ['fries_vat','f225','ftray','fries_bag']){await load(n);await wait(900);await still('s_'+n)};return 'stills'" | S
echo "await load('fdrain');await wait(900);await t(60,480,20);return [await film('lift',[[404,638],[404,560,40],[404,520,24],[380,500,24],[404,520,24],[404,520,40]],4,6)]" | S
echo "await load('ftray');await wait(900);await t(254,415,40);return [await film('tip',[[75,531],[100,560,24],[133,600,24],[133,644,32],[133,644,40]],4,30)]" | S
echo "await load('ftray');await wait(900);await t(254,415,40);await p.mouse.move(264+75,531);await p.mouse.down();await wf(6);for(const [x,y] of [[90,560],[110,590],[133,610],[133,636]]){await p.mouse.move(264+x,y);await wf(5)};await p.mouse.move(264+133,644);const r=await fine('pour',110);await p.mouse.up();return 'pour'" | S
curl -s -m 4 -d 'setTimeout(()=>{b.close().finally(()=>process.exit(0))},50);return "closed"' http://127.0.0.1:$P/
