# Hashbrowns with the original's 3D props

Tools and measurements for live 3D Hashbrowns. **Joined in Build 24** (2026-12-25): edit hash3d.gd in outputs/source now. add/, hook.py and sync.sh were for the joining; hook.py stops on a source that already has it.

## Parts

- `add/`: the new game files. hash3d.gd (view and its test), hash3d.dat (props, 120 KB), blank/k_bars.png (the rack's front bars, drawn over the sleeves). kitchen3d.gd and the backgrounds k_rack, k_fryer, k_table, k_bits of French Fries are used unchanged.
- `hook.py <project folder>`: inserts the calls into main.gd and changes hash.gd. Writes nothing if an expected line has changed or it is already hooked.
- `sync.sh`: fresh hooked copy of outputs/source in copies/game. `test.sh [seconds] [exe]`: the editor tests on it.
- `build.sh [Web] [Windows] [Android]`: exports of the copy into stage/. `web_hash.cjs LANG [folder with web/] [slowdown]`: plays the web build to 100; needs NODE_PATH as in boot.sh.
- `import.sh`: imports new pictures of the copy once. Run it after sync.sh and before starting several Godots at a time.
- `export.py` with `mix.py`: makes hash3d.dat. `python work/hash3d/export.py ope_hashpotato r work/hash3d/add/hash3d.dat`. mix.py is needed because the tongs have blended joints. `front.py` makes k_bars.png.
- `boot.sh [stop]`, `films.sh`: the supplied game on port 8811, and filming it. Loading many checkpoints in one run crashes it; restart between groups.
- `look.sh [film ... | fit | fine]`: replays the filmed pen movements in ours. `pairs.py`, `zoom.py`, `strip.py`: comparison sheets.

copies/, cap/ and stage/ are ignored by git and can be made again.

## What changed in play

- A step goes on as soon as the prop is in place, without lifting the finger; lifting still works. Points, hint costs and touch areas are the same.
- Tongs stay in the hand from gripping to filling, and the basket from draining to the table.
- The patties take 2.5 s to fall in and the tipping 2 s, as in the original (before: 1.1 and 0.7 s). Two waits in main.gd's tests are longer for this.
- One sound as each patty lands, and the basket's closing sound only when it is full (hash.rs).

## Checked on 2026-12-25

- Editor tests on the hooked copy pass, including Hashbrowns with one touch per step never lifted at the goal.
- Web build of the copy: 100 points in English, also with the processor slowed 4 times; 61 frames a second in both.
- 19 filmed parts of the original against ours, average difference of the lower screen (0 to 255): 2.8 to 4.6 in 16 of them. transfer 11.9 and back 9.3 are higher mainly through scroll timing and basket height in single frames. end 8.1: the replay starts without the sleeve in the hand, so FINISH! never comes; the played web build does show it.

## Not like the original, or not checked

- Our touch areas differ in size from the original's at the tip, sleeve, box and rack, so some steps go on a few frames earlier or later.
- The pink ring on touching and the four arrows on a held prop are missing, as in French Fries.
- In one checkpoint the original held basket and patties at different heights; not copied.
- The third rack place comes from the game file; its fit against the film was poor before that and was not repeated.
- "ObjectDB instances leaked at exit" is older; Build 19's log has it too.
