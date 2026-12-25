# One time change: documents for Build 08. Already applied.
def edit(p,pairs):
 s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
 for a,b in pairs:assert s.count(a)==1,(p,s.count(a),a);s=s.replace(a,b)
 open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
edit('outputs/README.md',[
('Native practice 07','Native practice 08'),
('then French Fries, Hashbrowns, Lot & Lobby or Eggs, tapping each twice.','then French Fries, Hashbrowns, Lot & Lobby, Eggs or English Muffins, tapping each twice. Scroll the list with the two arrows or by dragging the round knob; grey entries are not playable yet.'),
('* All four end on FINISH!','''* **English Muffins.** Scroll the list down once. Check four cards and tap START. Drag three muffins from the rack onto the plate, filling it from the right. Pull the handle down and push it up a little so the plate slides into the slot. Tap the left knob, pull the plate out and push it into the lower slot. Tap the yellow trays, then the left knob. Now keep your finger down: pull the plate out, push it up one slot, pull it out again and lift it to the top. Drag the oil spray to the right muffin. Swipe the muffins up into the tray, then swipe the other halves up. Slide the tray into the empty MUFF shelf and tap the MUFF timer there.
* All five end on FINISH!'''),
('In Eggs, letting go of anything halfway shows its hint at once and costs the same.','In Eggs, letting go of anything halfway shows its hint at once and costs the same. In English Muffins that goes for a muffin, the oil, the tray, and the plate between its last three moves.')])
edit('IMAGE-TEXT.md',[
('choice_lot, lc0–lc2 (made by `work/b7/translate_lot.py`),','choice_lot, lc0–lc2 (made by `work/b7/translate_lot.py`), choice_muf, mc0–mc4 (made by `work/b8/translate_muf.py`),'),
('| Live text | `strings.dat`, `quiz.dat` |','| Self Study list | Only the upper screen and the Back button come from study and the choice pictures. The rows are live text on list, list_sel, list_knob, list_top and list_end (no words except Back, which is covered, and the OK stamp) |\n| Live text | `strings.dat`, `quiz.dat` |'),
('the OK stamp,','the OK stamp, the toaster names HEMT-12 and MT-12,')])
edit('HANDOFF.md',[
('Continue from Build 07\n','Continue from Build 08\n'),
('Build 07 in the current D: outputs folder is the working copy, archived in archive\\Build07.','Build 08 in the current D: outputs folder is the working copy, archived in archive\\Build08. archive\\Build07 and archive\\Build07-source hold the build before it.'),
('- **Build 07 added Lot & Lobby**','- **Build 08 made the Self Study list scroll and added English Muffins** (muf.gd). study_list in main.gd holds all 20 entries; give an entry a key there, plus choices, reviews, kitchens, stations and My History, to make it playable. The first five are.\n- **Build 07 added Lot & Lobby**'),
('The first four Self Study entries are now playable.',''),
('# sh work/build7.sh   (all three into work/b7/stage)\nnode .\\work\\b7\\web_fries_one.cjs fr   # en, fr or ja; expect 100\nnode .\\work\\b7\\web_hash.cjs ja   # expect 100\nnode .\\work\\b7\\web_egg.cjs en   # expect 100; add the word drop to expect 94\nnode .\\work\\b7\\web_lot.cjs en ','# sh work/build8.sh   (all three into work/b8/stage)\nnode .\\work\\b8\\web_fries_one.cjs fr   # en, fr or ja; expect 100\nnode .\\work\\b8\\web_hash.cjs ja   # expect 100\nnode .\\work\\b8\\web_egg.cjs en   # expect 100; add the word drop to expect 94\nnode .\\work\\b8\\web_muf.cjs en   # expect 100; add the word drop to expect 90\nnode .\\work\\b8\\web_lot.cjs en '),
('"PASS fries and hashbrowns to 100, penalties,','"PASS fries, hashbrowns, lot & lobby, eggs and muffins to 100, scrolling list, SOC guide, penalties,'),
('## Build 03 tools\n','''## Self Study list and English Muffins, measured for Build 08

The list has 20 entries, four visible: French Fries, Hashbrowns, Lot & Lobby, Eggs, English Muffins, Sausage Patty, Canadian Bacon, 10:1 Patty, 4:1 Patty, Teriyaki Patty, Egg McMuffin, Cheeseburger, Big Mac, Quarter Pounder, Double Quarter Pounder, Teriyaki McBurger, Filet-O-Fish, Fish Portions, Front Counter, Drive-Thru. An arrow moves one row per tap and does not repeat while held for 1.5 seconds. The knob follows the pen, 13.25 pixels a row. The bar itself and dragging the rows do nothing. The choice scrolls along and stays chosen. An arrow is grey at its end of the list.

Muffin counters: points 0x24e7fc, mistakes 0x24e800. Points (hint cost): each muffin off the rack 5 (1), onto the plate 4 for the first and 5 for the others (3 each), plate down 4 (2) and up into the slot 4 (2), left knob 4 (1), pull out and push into the lower slot 4 together (2), tray 10 (1), left knob 5 (2), pull out and push up one slot 5 together (3), pull out again 5 (3), lift to the top 5 (4), oil 5 (4), first halves into the tray 5 (3), other halves 5 (3), tray into the MUFF shelf 5 (2), MUFF timer 5 (2). Total 100. One run without mistakes gave 100.

Letting go shows the hint at once for a muffin on the counter, the oil, the tray, and the plate from the second pull until it is at the top; those three moves in one stroke cost 0, letting go at each stop cost 3, 3 and 4. Letting go before the lower slot is free. The plate needs more than 60 pixels down and about 20 up. The oil only works at the right muffin.

Not measured, taken from the pattern: how the first plate move splits its points and costs between down and up. Approximate in muf.gd: hit areas, animation lengths, and that a half finished pull goes back to its start. The pink success ring of the original is left out. Lighter text and the message for entries that are not playable yet are ours.

## Build 03 tools
'''),
('## Next milestones, suggested\n','''## Build 08

- work/b8: assets.py (list and muffin art from work/b8/cap), translate_muf.py (menu picture and cards, plus strings.dat; wording is in work/b4/words.py), shots.gd (364 screens per language, takes a language as second argument so three can run at once), web_*.cjs, and work/build8.sh. patch_main.py, add_words.py and docs.py were one time changes and are already applied. Use these, not the b7 ones.
- work/b8/q.sh and steps.js replay English Muffins in the reference. C() and cap() pause it while taking pictures, into work/b8/cap. Checkpoints are work/b3/muf*.state.gz; keep them private. Windows ignores case in file names, so a capture N_C replaces n_c.
- Two reference drivers fit in memory. Set NODE_PATH before boot.sh, and click a fresh one once (p.mouse.click(514,190)) or it stays paused and every wait hangs.
- Verified: editor and packaged Windows tests; in the staged web build English Muffins 100 (en) and 90 when letting go of the plate (fr), Eggs 100 (en), fries 100 (ja), Hashbrowns 100 (en), Lot & Lobby 100 (ja); 1092 screens with no text problems; APK signature. Not verified: an Android device, or playing the Windows build by hand.

## Next milestones, suggested
'''),
('1. Next activity: the Self Study entries below Eggs. The list needs scrolling first.','1. Next activity: Sausage Patty, the entry below English Muffins.'),
('into all four activities','into all five activities')])
