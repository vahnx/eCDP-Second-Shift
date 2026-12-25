# One time change, already applied: the documents of Build 12.
def edit(p,*rs):
 s=open(p,encoding='utf8').read()
 for a,b in rs:
  assert s.count(a)==1,(p,s.count(a),a[:60]);s=s.replace(a,b)
 open(p,'w',encoding='utf8',newline='').write(s)
edit('outputs/README.md',('Native practice 11','Native practice 12'),
('Teriyaki Patty or Fish Portions, tapping','Teriyaki Patty, Fish Portions, Cheeseburger, Big Mac, Teriyaki McBurger or Filet-O-Fish, tapping'),
('* All eleven end on','''* **Cheeseburger.** Check four cards and tap START. Drag the buns off the right edge of the bread cart and into the toaster. Tap the right edge or press Right, tap the wrapping sheets below the table, then tap the left edge or press Left. After about four seconds drag the toasted buns off the right edge and lay them on the sheet. Bring mustard, then ketchup to the left bun and hold still until it is squeezed out. Slide the sheet right. Add onions, a pickle and a cheese slice, and slide the sheet right again. Tap the lit 10:1 tray, take the meat with the tongs, tap the tray to close it and lay the patty on the bun. Drag the other bun over the sandwich, tap it to wrap it and slide it right twice, or flick it.
* **Big Mac.** The same start with the middle buns of the lowest tray and a box from the shelf above. Put sauce and then onions on both buns; you can do both without letting go. Slide the box right, add lettuce, pickles and cheese as the hints show, and slide it on. Take the meat, lay a patty on both sides, put the middle layer on the bottom bun, turn the top bun over and tap the box to close it.
* **Teriyaki McBurger.** Buns, toaster and sheet as above, then sauce and lettuce. Open the lit TERI tray, take the patty and dip it into the sauce at the right. Lift it out with the other tongs, pull it left so the sauce drips off and lay it on the bun. Turn the other bun over, wrap and slide.
* **Filet-O-Fish.** Put the buns into the steamer below the toaster, tap the handle and the red button. Fetch a sheet, come back, tap the handle after three seconds and take the buns. Add sauce and cheese, slide right twice, open the lit FISH tray and take the fish with the tongs. Then as above.
* All fifteen end on'''),
('and a hint while rubbing the towel costs 5.','and a hint while rubbing the towel costs 5. In the four burgers letting go is free and things stay where you leave them, but pressing beside what you should touch shows the hint and costs 1 to 5.'),
('and the steps of Canadian Bacon and Fish Portions, follow','and the steps of Canadian Bacon, Fish Portions and the four burgers, follow'))
edit('IMAGE-TEXT.md',('| Bacon and fish |','| Burgers | c_* (Cheeseburger), g_* (Big Mac), y_* (Teriyaki McBurger), o_* (Filet-O-Fish) and u_* (shared stations): no words, except choice and card0–4, which exist per language and are made by `work/b12/translate_cards.py` |\n| Bacon and fish |'))
edit('RUST-REFERENCE.md',('3. Cheeseburger, Big Mac, Teriyaki McBurger and Filet-O-Fish\n','3. Cheeseburger, Big Mac, Teriyaki McBurger and Filet-O-Fish (done in Build 12)\n'),
('## Batches for the remaining','''## The burger kitchen is mirrored too

The supplied game uses the mirrored burger kitchen: bread cart at the left, then toaster, prep table, UHC and HLZ to the right. The place tables in the burger files hold the default values first and the mirrored ones after them: **use the second half**. All of those places worked on the original at the first try, and the points of all four burgers matched. The tables of qp.rs and emc.rs were not checked for this yet.

## Batches for the remaining'''))
edit('HANDOFF.md',('Continue from Build 11','Continue from Build 12'),
('- **Build 11 added','- **Build 12 added Cheeseburger, Big Mac, Teriyaki McBurger and Filet-O-Fish.** One file, burger.gd, builds the table for all four from shared steps; main.gd makes one act.gd instance for each.\n- **Build 11 added'),
('Eleven are: the first ten and Fish Portions.','Fifteen are: all but Quarter Pounder, Double Quarter Pounder, Egg McMuffin, Front Counter and Drive-Thru.'),
('canadian bacon and fish portions to 100, scrolling','canadian bacon, fish portions and four burgers to 100, scrolling'),
('# bacon or fish; expect 100; add the word drop to expect 94 (bacon) or 98 (fish)','# bacon, fish, cheese, big, mcteri or filet; expect 100; add the word drop to expect 94 (bacon), 98 (fish) or 100 (burgers)'),
('(all three into work/b11/stage; 1 to 2 minutes, run it in the background)','(all three into work/b12/stage; 1 to 4 minutes, run it in the background)'),
('steps like work/b11/bacon.js.','steps like work/b12/burgers.js.'),('sh work/b11/q.sh 8791','sh work/b12/q.sh 8791'),
('bacon.gd and fish.gd are examples.','bacon.gd, fish.gd and burger.gd are examples.'),
('### Adding an activity with act.gd','''## Build 12

- Rules, points and hint costs are from the four burger files of ecdp-rust. All four were played to the end on the supplied game and the points after every step matched. Teriyaki McBurger and Filet-O-Fish read 100 at the end; for the other two 100 is the sum of the steps. One real mistake cost 5, as in Rust. The other hint costs were not measured there.
- burger.gd: table("c"), ("g"), ("y") or ("o"). buns() is the start up to the prep table, then piece, squeeze, gun, shake, along, middle, tray, tongs, shut, turned and wrapping. The Quarter Pounders can reuse most of them.
- act.gd learned: tap steps that an arrow key also finishes (side), food that cooks meanwhile (mark and kind wait), sliding along the table (rows, grab, span), things that turn over (turn), flicks (flick), and touches that are free (safe). All are explained at its top. main.gd forwards the left key too.
- work/b12 has the same tools as b11 plus burgers.js, clean.js, clean2.js and look.js (captures) and sheet.py (contact sheets of the drawn screens). Use these, not the b11 ones. add_words.py, patch_main.py and docs.py were one time changes and are already applied.
- Points in memory for all four: 0x25da5c, mistakes 4 bytes further. Checkpoints are work/b3/cb_*, bm_*, tb_* and ff_*.state.gz; keep them private.
- Capturing: the success ring covers the picture, so take a loose part after a detour. The meat hangs about 45 pixels above the finger that holds the tongs. A tap at x above 240 changes the station.
- Approximate: the length of the animations and the missing pink success ring.
- Verified: @@
- web_all.sh plays every run, four browsers at a time; a pattern as its argument picks some of them, for example `sh work/b12/web_all.sh 'table en big'`. Run it in the background.

### Adding an activity with act.gd'''),
('   - Cheeseburger, Big Mac, Teriyaki McBurger and Filet-O-Fish\n',''),('into all eleven activities','into all fifteen activities'))
s=open('HANDOFF.md',encoding='utf8').read();i=s.index('## Build and verify');j=s.index('## What was measured on')
s=s[:i]+s[i:j].replace('b11','b12').replace('build11','build12')+s[j:]
open('HANDOFF.md','w',encoding='utf8',newline='').write(s)
g=open('.gitignore').read()
open('.gitignore','a',newline='').write(('' if g.endswith('\n') else '\n')+'/work/b12/w*.png\n/work/b12/x*.png\n')
