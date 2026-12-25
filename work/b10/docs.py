# One time change: documents for Build 10. Already applied.
def ed(p,*rs):
 s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
 for a,b in rs:assert s.count(a)==1,(p,s.count(a),a);s=s.replace(a,b)
 open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
ed('outputs/README.md',
('Native practice 09','Native practice 10'),
('English Muffins or Sausage Patty, tapping each twice','English Muffins, Sausage Patty, 10:1 Patty, 4:1 Patty or Teriyaki Patty, tapping each twice'),
('* All six end on FINISH!','''* **10:1 Patty and 4:1 Patty.** Like Sausage Patty, with one more step. When the tray is down, pick up the yellow shaker and, without letting go, shake it down once over each patty, following the arrow from the front right. 4:1 has six patties, so each column needs one push less. Use the 10:1 or the 4:1 shelf and timer.
* **Teriyaki Patty.** Like Sausage Patty, without cleaning your hands. Use the TERI shelf and timer.
* All nine end on FINISH!'''),
('Letting go of a filled carton before the rack costs 2.','Letting go of a filled carton before the rack costs 2, and of a half filled one 5. Letting go while a basket drains costs 4, of the salt on the way to the fries 6, and of the scoop in the fries 5.'),
('In Sausage Patty it goes for everything you drag.','At the grill it goes for everything you drag.'),
('A few Sausage Patty details follow notes','The penalties for letting go in fries and hashbrowns, and many details of the four grill patties, follow notes'))
ed('IMAGE-TEXT.md',
('(made by `work/b9/translate_sau.py`)','(made by `work/b9/translate_sau.py`), t_choice, t_card0–5 (10:1), f_choice, f_card0–5 (4:1), k_choice, k_card0–5 (Teriyaki) (made by `work/b10/translate_grill.py`)'),
('| Live text |','| Patty films | t_* (10:1), f_* (4:1), k_* (Teriyaki) with open names like the sausage films, also without words |\n| Live text |'),
('the MUFF, SAUS and EGG lights','the MUFF, SAUS, EGG, 10:1, 4:1 and TERI lights'),
('on the sausage cards','on the sausage and patty cards'))
s=open('RUST-REFERENCE.md',encoding='utf8').read().replace('\r\n','\n')
i=s.index('## Known exception');j=s.index('## Batches')
s=s[:i]+'''## Known exception: the holding cabinet

The original has two cabinet layouts, chosen by a byte in the save (0x7f0). grill.rs handles only the default one, and the supplied game uses the other. So take cabinet positions from the original for each activity. Everything else in grill.rs matched.

In the supplied game's layout, in our pixels:

| Activity | Shelf, tray dropped at | Timer |
|---|---|---|
| Sausage Patty | 146-180, 560 | 138, 458 |
| 10:1 Patty | 160, 536 | 138, 452 |
| 4:1 Patty | 80, 536 | 62, 452 |
| Teriyaki Patty | 240, 536 | 280, 452 |

'''+s[j:]
s=s.replace('1. 10:1, 4:1 and Teriyaki Patty (same code as Sausage Patty)','1. 10:1, 4:1 and Teriyaki Patty (done in Build 10)')
i=s.index('## Corrections waiting');s=s[:i]+s[i:].replace('## Corrections waiting for Build 10\n\nRust charges for these and ours does not. Apply them without measuring again.','## Corrections applied in Build 10\n\nThese came from Rust and were not measured on the original.')
open('RUST-REFERENCE.md','w',encoding='utf8',newline='\n').write(s)
ed('HANDOFF.md',
('Continue from Build 09','Continue from Build 10'),
('- **Build 09 added Sausage Patty** (sau.gd), the first activity at the grill and freezer. Its table is the start for Teriyaki, 10:1 and 4:1 Patty, see below.','- **Build 10 added 10:1, 4:1 and Teriyaki Patty**, and the four penalties for letting go in fries and hashbrowns. KINDS at the top of sau.gd holds what differs between the four grill patties; main.gd makes one instance for each.\n- **Build 09 added Sausage Patty** (sau.gd), the first activity at the grill and freezer.'),
('The first six are.','Nine are: the first ten except Canadian Bacon.'),
('Build 09 in the current D: outputs folder is the working copy, archived in archive\\Build09.','Build 10 in the current D: outputs folder is the working copy, archived in archive\\Build10, with its source in archive\\Build10-source. archive\\Build09 holds the build before it (source in its ZIP and in Git).'),
('The root became a Git repository during Build 09, made by another session; archive copies are still made for every build.','The root is a Git repository since Build 09, pushed at the user\'s request to the private GitHub repository vahnx/eCDP-Remastered. Keep it private: it holds original game artwork and sound. Builds, archives, snapshots and ecdp-rust are left out by .gitignore. Archive copies are still made for every build.'),
('These three can be built together on top of sau.gd. Captures','Built in Build 10. Captures'),
('## Android layout plan','''## Build 10

- work/b10: assets.py (art from work/b10/cap), translate_grill.py (menu pictures and cards, plus strings.dat), shots.gd (785 screens per language), web_*.cjs, test.sh, wall.py and work/build10.sh. penalties.py, patch_sau.py, patch_main.py and docs.py were one time changes and are already applied. Use these, not the b9 ones.
- web_grill.cjs plays the three new patties: node work/b10/web_grill.cjs en ten [drop], with ten, four or teri.
- Points, hint costs, shaker spots and turner strokes are from grill.rs. The points after every step, the shelves and the timers were seen on the supplied game. Letting go of the shaker, and the hint costs, were not measured there.
- grill.js, lib.js, steps.js and q.sh replay the patties in the reference. Checkpoints are work/b3/ten*, four* and teri*.state.gz; keep them private.
- The hint for a tray or shaker now circles the item itself, as grill.rs has it. In Build 09 it circled the middle of the grill.
- The falling grains under the shaker are drawn by us.
- Verified: editor and packaged Windows tests; in the staged web build 10:1 100 (en) and 92 when letting go of the two stacks (fr), 4:1 100 (fr), Teriyaki 100 (ja), Sausage Patty 100 (en), English Muffins 100 (fr), Eggs 100 (ja), fries 100 (fr), Hashbrowns 100 (ja), Lot & Lobby 100 (en); 2355 screens with no text problems; APK signature. Not verified: an Android device, or playing the Windows build by hand.

## Android layout plan'''),
('Order: finish Build 09, try','Order: try'),
('   - 10:1, 4:1 and Teriyaki Patty, on top of sau.gd\n',''),
('\n   Before them, Build 10 takes the four fries and hashbrowns corrections listed in that file. Another session has them.\n',''),
('work/b9/test.sh   (the','work/b10/test.sh   (the'),('work/build9.sh   (all three into work/b9/stage)','work/build10.sh   (all three into work/b10/stage)'),
*[('node .\\work\\b9\\web_'+n+'.cjs','node .\\work\\b10\\web_'+n+'.cjs') for n in('fries_one','hash','egg','muf','lot')],
('node .\\work\\b9\\web_sau.cjs en','node .\\work\\b10\\web_grill.cjs en ten   # ten, four or teri; expect 100; add the word drop to expect 92\nnode .\\work\\b10\\web_sau.cjs en'),
('into all six activities','into all nine activities'))
