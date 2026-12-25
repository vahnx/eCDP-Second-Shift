# One time change, already applied: notes for Build 13.
def edit(p,*prs):
 s=open(p,encoding='utf8').read()
 for a,b in prs:assert s.count(a)==1,(p,s.count(a),a[:60]);s=s.replace(a,b)
 open(p,'w',encoding='utf8',newline='').write(s)
edit('RUST-REFERENCE.md',(' The tables of qp.rs and emc.rs were not checked for this yet.','\n\nqp.rs and emc.rs hold only the default places. Mirror them yourself: x becomes 256 - x for everything on the tables and in the bins. The goals on a box or sheet were read from the hints of the supplied game; they are in qp.gd and emc.gd. Their points matched after every step.'),
('4. Quarter Pounder, Double Quarter Pounder and Egg McMuffin\n','4. Quarter Pounder, Double Quarter Pounder and Egg McMuffin (done in Build 13)\n'))
edit('HANDOFF.md',('Continue from Build 12','Continue from Build 13'),
('- **Build 12 added Cheese','- **Build 13 added Quarter Pounder, Double Quarter Pounder and Egg McMuffin** (qp.gd and emc.gd, both made from the steps in burger.gd).\n- **Build 12 added Cheese'),
('Fifteen are: all but Quarter Pounder, Double Quarter Pounder, Egg McMuffin, Front Counter and Drive-Thru.','Eighteen are: all but Front Counter and Drive-Thru.'),
('canadian bacon, fish portions and four burgers to 100, scrolling','canadian bacon, fish portions, six burgers and egg mcmuffin to 100, scrolling'),
('mcteri or filet; expect 100; add the word drop to expect 94 (bacon), 98 (fish) or 100 (burgers)','mcteri, filet, qp, dq or emc; expect 100; add the word drop to expect 94 (bacon), 98 (fish) or 100 (the others)'),
('steps like work/b12/burgers.js.','steps like work/b13/qps.js.'),('sh work/b12/q.sh 8791','sh work/b13/q.sh 8791'),
('bacon.gd, fish.gd and burger.gd are examples.','bacon.gd, fish.gd, burger.gd, qp.gd and emc.gd are examples.'),
('Build 11 in the current D: outputs folder is the working copy, archived in archive\\Build11, with its source in archive\\Build11-source. archive\\Build10','Build 13 in the current D: outputs folder is the working copy, archived in archive\\Build13, with its source in archive\\Build13-source. Builds 12, 11 and 10 are archived the same way. archive\\Build10'),
('   - Quarter Pounder, Double Quarter Pounder and Egg McMuffin\n',''),('into all fifteen activities','into all eighteen activities'),
('### Adding an activity with act.gd','''## Build 13

- Rules, points and hint costs are from qp.rs and emc.rs. All three were played to the end on the supplied game: the points after every step matched, up to 100. Hint costs were not measured there.
- work/b13 has the same tools as b12 plus qps.js and emc.js (captures) and look.py (contact sheets of the finished art). Use these, not the b12 ones. add_words.py, patch_main.py and docs.py were one time changes and are already applied.
- see() in qps.js picks an item up, holds still until the original shows its hint and takes four pictures: the quickest way to find a goal. cells() in act.js finds the points cell from two checkpoints with known points.
- Points in memory: Quarter Pounders 0x2554fc, Egg McMuffin 0x2502fc, mistakes 4 bytes further. Checkpoints are work/b3/qp_*, dq_* and em_*.state.gz; keep them private.
- Approximate: the length of the animations, the lift of the second patty (it is simply up afterwards) and the missing pink success ring.
- Verified: @@

### Adding an activity with act.gd'''))
s=open('HANDOFF.md',encoding='utf8').read();i=s.index('## Build and verify');j=s.index('## What was measured on')
s=s[:i]+s[i:j].replace('b12','b13').replace('build12','build13')+s[j:]
open('HANDOFF.md','w',encoding='utf8',newline='').write(s)
edit('outputs/README.md',('Teriyaki McBurger or Filet-O-Fish, tapping each twice.','Teriyaki McBurger, Filet-O-Fish, Quarter Pounder, Double Quarter Pounder or Egg McMuffin, tapping each twice.'),
('* All fifteen end on','''* **Quarter Pounder and Double Quarter Pounder.** Buns, toaster and box as for Big Mac, with the buns of the middle tray. Lay the buns in the box, add mustard and ketchup, then take the onions with the tongs. Slide the box right, add pickles and cheese, and slide it on. Open the lit 4:1 tray, take the meat, close the tray and lay the patty on the bun. Move the cheese slice from the other bun onto the patty. For the Double, lay the second patty on top. Turn the other bun over, tap the box and slide it right twice, or flick it.
* **Egg McMuffin.** Check four cards and tap START. Tap the wrapping sheets below the table. Open the lit MUFF tray, lay a muffin on the sheet and tap the tray to close it. Add a cheese slice. Open the EGG tray, take an egg with the turner, close the tray and lay the egg on the cheese. Slide the sheet off the right edge. Do the same with the CBAC tray and the tongs, turn the top half over onto the sandwich, tap it to wrap it and slide it right.
* All eighteen end on'''),
('In the four burgers letting go','In the six burgers and Egg McMuffin letting go'),('shows the hint and costs 1 to 5.','shows the hint and costs 1 to 6.'),
('Fish Portions and the four burgers, follow','Fish Portions, the six burgers and Egg McMuffin, follow'))
g=open('.gitignore').read();open('.gitignore','a',newline='').write(('' if g.endswith('\n') else '\n')+'/work/b13/a*.png\n')
