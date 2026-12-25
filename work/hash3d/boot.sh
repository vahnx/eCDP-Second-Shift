#!/bin/sh
# Starts the reference on port 8811 (stays until stop.sh). It is only ours: other sessions use other ports.
cd "$(dirname "$0")/../.."; export NODE_PATH="C:/Users/fishf/Documents/Codex/2026-12-24/is-2/work/node_modules"
curl -s -m 4 -d 'setTimeout(()=>{b.close().finally(()=>process.exit(0))},50);return "closed"' http://127.0.0.1:8811/; sleep 1
[ "$1" = stop ] && exit; : > work/hash3d/ref.log; node work/hash3d/ref.cjs 8811 > work/hash3d/ref.log 2>&1 &
for i in $(seq 25); do grep -q ready work/hash3d/ref.log && break; sleep 1; done
echo "await p.addStyleTag({content:'.ejs_menu_bar,.ejs_context_menu,.ejs_popup_container{display:none!important;pointer-events:none!important}'});await p.mouse.click(514,190);await wait(500);const a=await fr();await wait(500);return [a,await fr()]" | sh work/hash3d/run.sh 20
wait
