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
- `c.hint(...)` returns true when a hint appears after 300 idle frames. `c.wrong()` makes the hint appear at once, which is how letting go costs points.
- Final score is points minus misses, limited to 40-100 (common.rs, game.rs).

## Known exception: the holding cabinet

Build 09 found that grill.rs has the wrong cabinet positions for Sausage Patty (it uses a default layout). It says the SAUS slot is at x 352, y 532 and its timer at x 316, y 448. The original took the tray near x 146-180, y 560, with the timer near x 138, y 458. Check cabinet positions on the original for each activity.

## Batches for the remaining activities

1. 10:1, 4:1 and Teriyaki Patty (same code as Sausage Patty)
2. Canadian Bacon and Fish Portions
3. Cheeseburger, Big Mac, Teriyaki McBurger and Filet-O-Fish
4. Quarter Pounder, Double Quarter Pounder and Egg McMuffin
5. Front Counter and Drive-Thru

## Corrections waiting for Build 10

Rust charges for these and ours does not. Apply them without measuring again.

| Letting go | Cost |
|---|---|
| While draining fries or hashbrowns | 4 |
| Of the salt on the way over | 6 |
| Of the scoop while stirring | 5 |
| Of a half filled carton | 5, once per run, shared with the slow filling charge |
