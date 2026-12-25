cd "$(dirname "$0")/../.."
echo "await p.mouse.click(514,190);await hold(1);await ld('fc_k4pre');await tapAt(420,666);await wf(170);await p.evaluate(()=>{const g=EJS_emulator.gameManager,s=g.getState();s[0x30+0x23f9bc+5]=0;g.loadState(s)});await wf(20);await tapAt(256,580);await film('fb',60000,6,1)" | sh work/b14/q.sh 8792 115 > work/b14/fb1.log
for i in 2 3; do echo "await film('fb',50000,6)" | sh work/b14/q.sh 8792 115 > work/b14/fb$i.log; done
