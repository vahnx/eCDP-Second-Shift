# Using ecdp-rust as the reference

Decided by the user on 2026-12-24. This replaces the older advice in HANDOFF.md to treat ecdp-rust as research leads only and to measure every activity on the original.

## The rule

- Look up steps, points, hint costs, touch areas, gesture thresholds and timings in `ecdp-rust` first. Do not measure them again on the original.
- Use the original (work/b3/ref.cjs) only when something looks wrong, when Rust and an earlier measurement disagree, or to capture pictures.
- Take facts, not code. The project has no licence, so do not copy, translate line by line, vendor or ship its code. Write our own GDScript step tables.
- Still true: players never need a ROM; Windows, Android and web; English, French and Japanese.

Why it can be trusted: for fries, hashbrowns, English Muffins and Lot & Lobby its rules matched nearly everything we had measured separately. Eggs was compared only lightly. Its claim that all 20 activities score 100 is its own and was not run here.

## Where to look

Code is in `ecdp-rust/src/scenes/selfstudy/`. Sample gestures for a perfect run are in `ecdp-rust/tools/selfstudy_scripts/`. Background is in `ecdp-rust/Docs/SELFSTUDY_RE.md`.

| Activity | Code | Gestures |
|---|---|---|
| French Fries | fries.rs | 00_fries |
| Hashbrowns | hash.rs | 01_hash |
| Lot & Lobby | lotlobby.rs | 02_lot_lobby |
| Eggs | egg.rs | 03_egg |
| English Muffins | muffin.rs | 04_muffin |
| Sausage Patty | grill.rs | 05_grill_sausage |
| Canadian Bacon | bacon.rs | 06_bacon |
| 10:1 Patty | grill.rs | 07_grill_10to1 |
| 4:1 Patty | grill.rs | 08_grill_4to1 |
| Teriyaki Patty | grill.rs | 09_grill_teriyaki |
| Egg McMuffin | emc.rs | 10_egg_mcmuffin |
| Cheeseburger | burger.rs | 11_cheeseburger |
| Big Mac | burger.rs | 12_big_mac |
| Quarter Pounder | qp.rs | 13_qp |
| Double Quarter Pounder | qp.rs | 14_double_qp |
| Teriyaki McBurger | burger.rs | 15_teriyaki_burger |
| Filet-O-Fish | burger.rs | 16_filet_o_fish |
| Fish Portions | fish.rs | 17_fish_portion |
| Front Counter | frontcounter.rs, service.rs | 18_front_counter |
| Drive-Thru | drivethru.rs, service.rs | 19_drive_thru |

## Reading it

- Positions are DS pixels on the lower screen, 256 x 192. Ours are x * 2 and y * 2 + 384.
- `in_rect(x, y, w, h)` is centred on x, y, not measured from the corner.
- Times are frames, 60 a second.
- `c.add(points, miss)` ends a step: it adds the points and takes the penalty waiting in `miss`.
- `press`, `press_at` and most tongs states call `c.wrong()` themselves when the finger goes down beside the target, so that costs points too. A `!c.touching` branch without `c.wrong()` means letting go is free there.
- `c.hint(...)` returns true when a hint appears after 300 idle frames. `c.wrong()` makes the hint appear at once, which is how letting go costs points.
- Final score is points minus misses, limited to 40-100 (common.rs, game.rs).

## Known exception: the holding cabinet

The original has two cabinet layouts, chosen by a byte in the save (0x7f0). grill.rs handles only the default one, and the supplied game uses the other. So take cabinet positions from the original for each activity. Everything else in grill.rs matched.

In the supplied game's layout, in our pixels:

| Activity | Shelf, tray dropped at | Timer |
|---|---|---|
| Sausage Patty | 146-180, 560 | 138, 458 |
| 10:1 Patty | 160, 536 | 138, 452 |
| 4:1 Patty | 80, 536 | 62, 452 |
| Teriyaki Patty | 240, 536 | 280, 452 |
| Canadian Bacon | 160, 586 | 138, 500 |
| Fish Portions | 256, 472 | 280, 448 |

bacon.rs and fish.rs do hold both layouts: `variant` 0 is the default one and **1 is the one of the supplied game**. Their numbers for 1 worked on the supplied game at the first try, so look for a `variant` in a file before searching for positions. In both, every point came out the same as in Rust.

## The burger kitchen is mirrored too

The supplied game uses the mirrored burger kitchen: bread cart at the left, then toaster, prep table, UHC and HLZ to the right. The place tables in the burger files hold the default values first and the mirrored ones after them: **use the second half**. All of those places worked on the original at the first try, and the points of all four burgers matched.

qp.rs and emc.rs hold only the default places. Mirror them yourself: x becomes 256 - x for everything on the tables and in the bins. The goals on a box or sheet were read from the hints of the supplied game; they are in qp.gd and emc.gd. Their points matched after every step.

## Batches for the remaining activities

1. 10:1, 4:1 and Teriyaki Patty (done in Build 10)
2. Canadian Bacon and Fish Portions (done in Build 11)
3. Cheeseburger, Big Mac, Teriyaki McBurger and Filet-O-Fish (done in Build 12)
4. Quarter Pounder, Double Quarter Pounder and Egg McMuffin (done in Build 13)
5. Front Counter and Drive-Thru (done in Build 14)

All twenty are done. For batch 5 the order of the questions, the 90 seconds, 5 points for a missed question and 20 for running out of time matched the supplied game. There the clock keeps standing at 0 and the customer is still served; the 20 come off at the end.

## Corrections applied in Build 10

These came from Rust and were not measured on the original.

| Letting go | Cost |
|---|---|
| While draining fries or hashbrowns | 4 |
| Of the salt on the way over | 6 |
| Of the scoop while stirring | 5 |
| Of a half filled carton | 5, once per run, shared with the slow filling charge |
