# One time change: documents for Build 11. Already applied.
def ed(p,*rs):
 s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
 for a,b in rs:assert s.count(a)==1,(p,s.count(a),a);s=s.replace(a,b)
 open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
ed('outputs/README.md',
('Native practice 10','Native practice 11'),
('Sausage Patty, 10:1 Patty, 4:1 Patty or Teriyaki Patty, tapping each twice','Sausage Patty, Canadian Bacon, 10:1 Patty, 4:1 Patty, Teriyaki Patty or Fish Portions, tapping each twice'),
('* All nine end on FINISH!','''* **Canadian Bacon.** Check three cards and tap START. Drag a yellow tray from the shelf at the bottom left to the front of the egg cooker and tap the pack to open it. Drag the three slices onto the cooker, from right to left. After four seconds, take the turner with the yellow handle from its box at the left and bring it to the right side of each slice, again from the right. After four more seconds, touch the right side of each slice with the turner to stack them, then carry the stack to the tray. Slide the tray into the empty CBAC shelf and tap the CBAC timer.
* **Fish Portions.** Check four cards and tap START. Drag three portions from the box to the basket on the left. Slide the basket off the left edge, lower it into the oil and tap the switch below the vat. Tap fast-forward, then the flashing switch. Press the basket and keep holding for five seconds. Slide it off the right edge and hang it on the left. With the tongs, take each portion from the basket and lay it on the tray. Slide the empty basket off the left edge and hang it above the vat. Slide the tray up into the empty FISH shelf and tap the FISH timer.
* All eleven end on FINISH!'''),
('At the grill it goes for everything you drag.','At the grill it goes for everything you drag. In Canadian Bacon it goes for the slices and the last tray, in Fish Portions for the draining basket, hanging the full basket and the last tray; in both, touching beside what you should touch does it too.'),
('and many details of the four grill patties, follow notes','many details of the four grill patties, and the steps of Canadian Bacon and Fish Portions, follow notes'))
ed('IMAGE-TEXT.md',
('(made by `work/b10/translate_grill.py`)','(made by `work/b10/translate_grill.py`), b_choice, b_card0–3 (Canadian Bacon), p_choice, p_card0–4 (Fish Portions) (made by `work/b11/translate_cards.py`)'),
('| Live text |','| Bacon and fish | b_* (Canadian Bacon) and p_* (Fish Portions) with other names: stations, films and loose parts, without words |\n| Live text |'),
('10:1, 4:1 and TERI lights','10:1, 4:1, TERI, CBAC and FISH lights'))
ed('RUST-REFERENCE.md',
('| Teriyaki Patty | 240, 536 | 280, 452 |\n','''| Teriyaki Patty | 240, 536 | 280, 452 |
| Canadian Bacon | 160, 586 | 138, 500 |
| Fish Portions | 256, 472 | 280, 448 |

bacon.rs and fish.rs do hold both layouts: `variant` 0 is the default one and **1 is the one of the supplied game**. Their numbers for 1 worked on the supplied game at the first try, so look for a `variant` in a file before searching for positions. In both, every point came out the same as in Rust.
'''),
('2. Canadian Bacon and Fish Portions\n','2. Canadian Bacon and Fish Portions (done in Build 11)\n'),
('- `c.hint(...)` returns true','- `press`, `press_at` and most tongs states call `c.wrong()` themselves when the finger goes down beside the target, so that costs points too. A `!c.touching` branch without `c.wrong()` means letting go is free there.\n- `c.hint(...)` returns true'))
ed('HANDOFF.md',
('Continue from Build 10','Continue from Build 11'),
('- **Build 10 added 10:1','- **Build 11 added Canadian Bacon and Fish Portions** on a general step table, act.gd, with one table each in bacon.gd and fish.gd. Use it for the next activities; see "Adding an activity with act.gd".\n- **Build 10 added 10:1'),
('Nine are: the first ten except Canadian Bacon.','Eleven are: the first ten and Fish Portions.'),
('Build 10 in the current D: outputs folder is the working copy, archived in archive\\Build10, with its source in archive\\Build10-source.','Build 11 in the current D: outputs folder is the working copy, archived in archive\\Build11, with its source in archive\\Build11-source. archive\\Build10 and archive\\Build10-source hold the build before it.'),
('# sh work/b10/test.sh   (the same tests with a time limit; after a failed assert Godot never quits by itself)\n# sh work/build10.sh   (all three into work/b10/stage)','# sh work/b11/test.sh   (the same tests; stops at the first failed assert, where Godot would wait forever; about 3 seconds)\n# sh work/b11/test.sh 60 work/b11/stage/StackShift.exe   (the same in the exported build)\n# sh work/b11/shots.sh   (every screen in three languages, 40 seconds)\n# sh work/build11.sh   (all three into work/b11/stage; 1 to 2 minutes, run it in the background)\nnode .\\work\\b11\\web_table.cjs en bacon   # bacon or fish; expect 100; add the word drop to expect 94 (bacon) or 98 (fish)'),
('muffins and sausage patties to 100, scrolling list','muffins, all four grill patties, canadian bacon and fish portions to 100, scrolling list'),
('## Android layout plan','''## Build 11

- Rules, points and hint costs are from bacon.rs and fish.rs. On the supplied game a perfect run gave the same points after every step up to 100. Hint costs and letting go were not measured there.
- work/b11: act.js, bacon.js, fish.js and q.sh (captures), assets.py (art), translate_cards.py (menu pictures and cards, plus strings.dat), shots.gd and shots.sh (1007 screens per language), web_*.cjs, web_table.cjs, test.sh, wall.py and parts.py (contact sheets) and work/build11.sh. add_words.py, patch_main.py and docs.py were one time changes and are already applied. Use these, not the b10 ones.
- Points and mistakes in memory: Canadian Bacon 0x24c7dc, Fish Portions 0x24df5c, mistakes 4 bytes further. Checkpoints are work/b3/bacon_* and fish_*.state.gz; keep them private.
- My History makes its rows from study_list and lowers them as more are added. There is room for all 20.
- Approximate: the length of the animations, baskets that do not turn while they move, and the missing pink success ring.
- VERIFIED

### Adding an activity with act.gd

1. **Rules.** Read its file in ecdp-rust and write the table: one line per state, places as at(x, y) and box(x, y, w, h) with the numbers from Rust. The fields are explained at the top of act.gd; bacon.gd and fish.gd are examples. A step that needs something new gets a new kind in act.gd.
2. **Captures.** Write the sample gestures as steps like work/b11/bacon.js. `openAct(name, row, cards)` takes the menu picture and cards and saves the start; row counts from 0. `act(name, from, steps)` plays from a checkpoint and takes pictures before, during (legs) and after (film) each step. Pipe it into `sh work/b11/q.sh 8791`, at most two instances side by side, and keep each call under 110 seconds. Set ADR to the points cell to log points. To find that cell, compare the save states of a few checkpoints with known points, 4 bytes at a time. A pink ring covers the picture for 15 frames after each success: use hold:18 before a film.
3. **Art.** assets.py: patch() puts empty places together from several captures, loose() cuts out an item by comparing it with the empty place and prints its grab point. solid=False keeps gaps see-through (baskets, turner).
4. **Words.** Add them to work/b4/words.py and a line to CARDS in translate_cards.py.
5. **Wiring in main.gd:** reviews, study_list, choices, ends, stations (picture names per label), bars and skips if needed, a variable, kitchens, and the lists in test_languages. Input, drawing and My History follow by themselves.
6. **Tests.** Add the strokes, points and costs to test_tables, the names to shots.gd and the strokes to web_table.cjs.

## Android layout plan'''),
('all nine activities','all eleven activities'),
('   - Canadian Bacon and Fish Portions\n',''))
