# One time change: documents for Build 09. Already applied.
def ed(p,*rs):
 s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
 for a,b in rs:assert s.count(a)==1,(p,s.count(a),a);s=s.replace(a,b)
 open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
ed('outputs/README.md',
('Native practice 08','Native practice 09'),
('Eggs or English Muffins, tapping each twice','Eggs, English Muffins or Sausage Patty, tapping each twice'),
('* All five end on FINISH!','''* **Sausage Patty.** Scroll the list down twice. Check five cards and tap START. Tap the green button to raise the grill plate, then tap the right edge or press Right. Tap the freezer, slide the patties off the left edge and drag them onto the grill. Tap the green button again, then the white bottle to clean your hands. Drag a yellow tray from the stack at the top to the front left of the grill. Drag the turner below the right column of patties and push it up; push up twice more to stack the column, and once more to lift it. Carry the stack down into the tray without letting go. Do the same with the left column. Drag the turner to the towel on the right and rub it up and down. Slide the tray into the empty SAUS shelf and tap the SAUS timer there.
* All six end on FINISH!'''),
('and the plate between its last three moves.','and the plate between its last three moves. In Sausage Patty it goes for everything you drag.'))
ed('IMAGE-TEXT.md',('(made by `work/b8/translate_muf.py`)','(made by `work/b8/translate_muf.py`), choice_sau, sc0–sc5 (made by `work/b9/translate_sau.py`)'),
('and the tiny unreadable ribbon on the hand washing badge.','the temperatures in °C and °F on the sausage cards, and the tiny unreadable ribbon on the hand washing badge.'),
('| Live text |','| Sausage films | s_open0–10, s_close0–10, s_cook0–14, s_lay0–7, s_p*, s_q* are 512 × 384 pictures of the lower screen without words |\n| Live text |'))
ed('HANDOFF.md',
('Continue from Build 08','Continue from Build 09'),
('- **Build 08 made the Self','- **Build 09 added Sausage Patty** (sau.gd), the first activity at the grill and freezer. Its table is the start for Teriyaki, 10:1 and 4:1 Patty, see below.\n- **Build 08 made the Self'),
('The first five are.','The first six are.'),
('Build 08 in the current D: outputs folder is the working copy, archived in archive\\Build08.','Build 09 in the current D: outputs folder is the working copy, archived in archive\\Build09. archive\\Build08 and archive\\Build08-source hold the build before it.'),
('''# sh work/build8.sh   (all three into work/b8/stage)
node .\\work\\b8\\web_fries_one.cjs fr   # en, fr or ja; expect 100
node .\\work\\b8\\web_hash.cjs ja   # expect 100
node .\\work\\b8\\web_egg.cjs en   # expect 100; add the word drop to expect 94
node .\\work\\b8\\web_muf.cjs en   # expect 100; add the word drop to expect 90
node .\\work\\b8\\web_lot.cjs en ''','''# sh work/b9/test.sh   (the same tests with a time limit; after a failed assert Godot never quits by itself)
# sh work/build9.sh   (all three into work/b9/stage)
node .\\work\\b9\\web_fries_one.cjs fr   # en, fr or ja; expect 100
node .\\work\\b9\\web_hash.cjs ja   # expect 100
node .\\work\\b9\\web_egg.cjs en   # expect 100; add the word drop to expect 94
node .\\work\\b9\\web_muf.cjs en   # expect 100; add the word drop to expect 90
node .\\work\\b9\\web_sau.cjs en   # expect 100; add the word drop to expect 92
node .\\work\\b9\\web_lot.cjs en '''),
('eggs and muffins to 100, scrolling','eggs, muffins and sausage patties to 100, scrolling'),
('## Build 03 tools','''## Sausage Patty, measured for Build 09

Counters: points 0x24f75c, mistakes 0x24f760. Points (hint cost): green button 3 (1), Right 0, freezer 4 (1), patties off the left edge 0, onto the grill 4 (3), green button 3 (1), clean hands 4 (4), tray off the stack 4 and down 4 (1 when waiting first, 1 more for letting go), then for each of the two columns: turner under the front row 8 (4), next row 8 (4), next row 8 (4), lift 4 (4), into the tray 4 (4). Towel 4 (2), SAUS shelf 3 (1), SAUS timer 3 (1). Total 100. One run reached 100 points.

- A hint before Right is charged at the freezer, one before or during the slide to the left on the grill.
- Letting go halfway shows the hint at once and costs the same: patties, tray, turner before or during a push, lifted stack, turner on the way to the towel. Letting go after a finished push is free. A whole column, including the tray, also works in one stroke with short pauses.
- The front row needs the turner below the patties and about 20 pixels up. The towel needs three rubs. The grill lifts by itself when the tray is down; there is no clock and no fast-forward.

Approximate in sau.gd: hit areas, animation lengths (taken from 4 to 10 frame steps), 30 pixels for the later pushes, the tray turning in three pictures, and that a finger resting on the turner after a push may be lifted for free. The pink success ring is left out. Not measured: what a hint during the tray's way down costs apart from letting go.

### Entries that share this station

Played with the sausage gestures up to the second push, same counter cells:

- **Teriyaki Patty**: same grill, freezer and steps as far as played, including the turner. Best next one. Green button 4 instead of 3, clean hands 0 on the same tap (not looked into).
- **10:1 Patty and 4:1 Patty**: same up to the tray. Then a seasoning shaker and a napkin come before the turner. 4:1 has six patties, 10:1 eight. Points differ (10:1: green button 2, freezer 4, grill 2, button 3, hands 4, tray 8; 4:1: 4, 4, 4, 4, 4, 8).
- **Canadian Bacon** is different: it uses the Egg Cooker station.

These three can be built together on top of sau.gd. Captures of their first cards and steps are work/b9/cap/O_ten*, O_four*, O_teri* and O_bacon*.

## Build 03 tools'''),
('## Next milestones, suggested','''## Build 09

- work/b9: assets.py (art from work/b9/cap), translate_sau.py (menu picture and cards, plus strings.dat; wording is in work/b4/words.py), shots.gd (471 screens per language), web_*.cjs, test.sh, wall.py (contact sheets) and work/build9.sh. patch_main.py, add_words.py and docs.py were one time changes and are already applied. Use these, not the b8 ones.
- work/b9/q.sh, lib.js and steps.js replay Sausage Patty in the reference. S holds each step, Q measures a hint, P and E report where points change, film() takes pictures, other() tries the gestures on another entry. Checkpoints are work/b3/sau*.state.gz; keep them private.
- VERIFIED

## Next milestones, suggested'''),
('1. Next activity: Sausage Patty, the entry below English Muffins.','1. Next activities: Teriyaki, 10:1 and 4:1 Patty together, on top of sau.gd. Canadian Bacon, the entry right below Sausage Patty, needs the egg cooker instead.'),
('into all five activities','into all six activities'))
