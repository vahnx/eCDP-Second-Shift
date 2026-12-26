# McRib in Modern: notes for merging into HANDOFF.md

Built 2026-12-26. English only, not yet played by the user. Research with sources: [RESEARCH.md](RESEARCH.md).

## How it plays

1. **Grill:** take the frozen patties and go over the six marks, tap McRib among 10:1, 4:1 and McRib, Fast Forward from 2:43, tap McRib again, lift all six with the spatula, slide the tray right.
2. **Sauce:** tip the tray into the pan, push the patties under with the fork (85 % is enough), push the pan up into the cabinet.
3. **Toaster:** both halves in, slide them right.
4. **Table:** bun into the open box, onions on the top half, pickles side by side, slide right.
5. **Pan:** lift a patty, let it drip a second, onto the bottom half, swipe the box shut, to the counter, onto the tray.

- Customer 1 is the lesson: a plain McRib with everything explained.
- Customer 2 starts at the toaster, because five patties are still in the cabinet.
- Customer 3 needs a new batch, now without explanations.
- Customers 2 and 3 get two different ones of: no onions, no pickles, extra onions, extra pickles.

## Fact or ours

| Fact (RESEARCH.md) | Ours |
|---|---|
| Six at once, from frozen, ribs down, clamshell grill, a McRib button | The two wrong buttons 10:1 and 4:1 beside it |
| 2:43 = 163 s, the grill maker's factory setting (one source, no crew member confirms it) | Fast Forward, as in the DS game |
| Dry tray, sauce pan, fork, patties stay in the sauce, cabinet slot reading MRIB | Rubbing with the fork until 100 |
| Bun toasted to order, in a vertical toaster | About 2 seconds of toasting; no time was found |
| Onions, then 2 pickles not overlapping, on the top half in the lid; patty on the bottom half | One onion for every 8 pixels of movement |
| 8 to 12 slivers (a fan site) | Extra onions 16 to 22, extra pickles 3 |
| Dripping first is **disputed**: one crew video does it, on a rack; the better one does not | One second over the pan, as the brief asked for a drip |
| Patties are held warm for later orders | Five left for customer 2, none for customer 3 |
| Box: brown card, red with a wavy edge, pickle slices, arches | Our own arrangement of it, drawn from scratch |

## Points (ours)

Start at 100. Each mistake counts once in a step, and never for the first customer.

| Mistake | Points |
|---|---|
| Wrong grill button | 5 |
| Topping that is not in the order | 5 |
| Pickles before onions | 4 |
| Too many onions | 4 |
| Pickles overlapping | 3 |
| Patty not dripped | 3 |
| Help after five idle seconds | 2 |

Letting go early on the grill, in the sauce or with too few onions is free: what is done stays.

## Files and tools

- `mcrib.gd`, `en/r_mcrib_*.png` (30), `en/r_small_mcrib.png`, `en/r_icon_mcrib.png`. Fast Forward is the shared `r_skip`.
- `python work/b30/mcrib/assets.py` draws all pictures into this chat's copy. Import afterwards with `sync.sh mcrib pull`.
- `sh work/b30/mcrib/look.sh` takes 54 pictures of every step in about 15 seconds, on sheets `shots/wall_*.png`.

## Checked

- Editor tests passed on every run, five in all with the push. They play every kind of order from a new batch and from the cabinet, and check each mistake above.
- Pictures of every step looked at; no text missing or too long in English.

## Not checked

- Played by hand, with a finger or on a phone; how the gestures feel.
- Sounds by ear; they were chosen by number from the DS set.
- Exported builds.
- Translation: about 50 texts wait in `words()`.

## Wishes for shared files

- **outputs/source** needs one import for the new pictures, together with the other activities.
- **MENU-RESEARCH.md**, McRib: replace "Counts, cook time and the exact order of toppings: not found" with a pointer to RESEARCH.md. "Other workers said that video did parts of it wrong" belongs to a different, older video (2020).
- **main.gd**: the PASS line does not name McRib yet. `drafts` keeps `mcrib` until it is translated.
- Nothing had to change in shift.gd.
