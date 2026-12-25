# One time change, already applied: README, HANDOFF and RUST-REFERENCE for Build 14.
import re
def edit(f,pairs):
 s=open(f,encoding='utf8').read()
 for a,b in pairs:
  assert s.count(a)==1,(f,s.count(a),a[:60]);s=s.replace(a,b)
 open(f,'w',encoding='utf8',newline='\n').write(s)
edit('outputs/README.md',[
('# Stack Shift · Native practice 13','# Stack Shift · Native practice 14'),
('Quarter Pounder, Double Quarter Pounder or Egg McMuffin, tapping each twice. Scroll the list with the two arrows or by dragging the round knob; grey entries are not playable yet.','Quarter Pounder, Double Quarter Pounder, Egg McMuffin, Front Counter or Drive-Thru, tapping each twice. Scroll the list with the two arrows or by dragging the round knob.'),
('* All eighteen end on FINISH!','''* **Front Counter and Drive-Thru.** Check four cards and tap START. Serve one customer: whenever three cards appear, tap the one that shows the next step. At the counter, greet, take the order, take the payment, put the order together with drink, sandwich and fries, hand it over and greet again. At the Drive-Thru the payment comes after the fries, at the second window. The cards are in a new order every time. A question you miss costs 5, however often you miss it. You have 90 seconds; if they run out you still serve the customer to the end, but lose 20.
* All twenty end on FINISH!'''),
('and the steps of Canadian Bacon, Fish Portions, the six burgers and Egg McMuffin, follow','and the steps of Canadian Bacon, Fish Portions, the six burgers, Egg McMuffin, Front Counter and Drive-Thru, follow'),
])
edit('HANDOFF.md',[
('Continue from Build 13','Continue from Build 14'),
('- **Build 13 added Quarter','- **Build 14 added Front Counter and Drive-Thru, so all 20 Self Study activities are playable.** Both are in service.gd: a list of scenes, spoken lines, questions and picture events.\n- **Build 13 added Quarter'),
('Eighteen are: all but Front Counter and Drive-Thru.','All 20 are playable since Build 14.'),
('Build 13 in the current D: outputs folder is the working copy, archived in archive\\Build13, with its source in archive\\Build13-source. Builds 12, 11 and 10','Build 14 in the current D: outputs folder is the working copy, archived in archive\\Build14, with its source in archive\\Build14-source. Builds 13, 12, 11 and 10'),
('### Adding an activity with act.gd','''## Build 14

- The order of the steps, the 90 seconds and the lost points are from service.rs, frontcounter.rs and drivethru.rs, and were played on the supplied game: both reach 100, a missed question costs 5 once however often it is missed, and running out of time costs 20 at the end while the service goes on.
- service.gd counts frames, 60 a second. visits holds the scenes: a number asks for that card, [who, line] is spoken, a word plays an entry of events (length, pictures, sounds, a line). The clock stops during the white change of scene. The counter customer is a woman or a man at random; the driver is always the same.
- service_art.gd (positions of the v_* pictures) is written by work/b14/assets.py; do not edit it by hand. Then run translate_cards.py and import the project.
- Letters on the pictures are only on the cards; every other word is drawn by the game. The reading time of a line goes by its English length in all languages, as in the original.
- work/b14 has the same tools as b13 plus film.js (timed captures), dump.py (the order of events), mem.py and mem2.py (memory) and web_service.cjs, which finds the right card by comparing the screen with the card pictures. Use these, not the b13 ones. add_words.py, patch_main.py and docs.py were one time changes and are already applied.
- Memory of the supplied game, main RAM: 0x223f9bc (+5 customer, +0x10 seconds, +0x14 score). Checkpoints are work/b3/fc_* and dt_*.state.gz; keep them private. After film the game is paused: `await hold(1)` before waiting for anything.
- The numbers of the sound effects in the original are those of archive 1, effects, in our Sound Test. So these two activities have their sounds, and the same numbers can be used for the older ones.
- Ours, not from the original: a wrong card turns grey for a third of a second (the original only plays a sound). Approximate: the white change of scene and the lettering of the spoken lines. The SOC Guide is not offered during these two, as in the supplied game.
- @VERIFIED@

### Adding an activity with act.gd'''),
('''1. Remaining activities:
   - Front Counter and Drive-Thru
2. Wire more of the supplied sound effects into all eighteen activities (FINISH!, misses, timers). Only menu taps have sound now.
3.''','''1. Wire more of the supplied sound effects into the other eighteen activities (FINISH!, misses, timers). They only have menu sounds now; Front Counter and Drive-Thru show how.
2.'''),
('\n4. Try the APK','\n3. Try the APK'),
('Do one batch per chat, one at a time, because they all edit main.gd. The batches are from RUST-REFERENCE.md:','All twenty Self Study activities are done. Do one of these per chat, one at a time, because they edit main.gd:'),
])
s=open('HANDOFF.md',encoding='utf8').read()
i=s.index('## Build and verify');j=s.index('## What was measured')
t=s[i:j].replace('b13','b14').replace('build13','build14').replace('node .\\work\\b14\\web_fries_one','node .\\work\\b14\\web_service.cjs en counter   # counter or drive; expect 100; add wrong to expect 90, late to expect 80\nnode .\\work\\b14\\web_fries_one')
open('HANDOFF.md','w',encoding='utf8',newline='\n').write(s[:i]+t+s[j:])
edit('RUST-REFERENCE.md',[
('5. Front Counter and Drive-Thru','''5. Front Counter and Drive-Thru (done in Build 14)

All twenty are done. For batch 5 the order of the questions, the 90 seconds, 5 points for a missed question and 20 for running out of time matched the supplied game. There the clock keeps standing at 0 and the customer is still served; the 20 come off at the end.'''),
])
