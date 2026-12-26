# Apple Pies in Modern: notes for merging into HANDOFF.md

Built 2026-12-26. English only, not yet played by the user. Research with sources: [RESEARCH.md](RESEARCH.md).

## How it plays

**Customer 1, a free lesson: two baked pies**

1. **Table:** a frozen pie in each corner of the baking paper, tray to the right.
2. **Oven:** push the tray in, tap the button for 4 pies, Fast Forward from 9:00, tap the door at the bell, pull the tray out.
3. **Packing:** fold four cartons while the pies cool for 10 minutes, slide each pie in, pick the sticker (11:00 plus 3 hours is 2:00).
4. **Warmer:** new cartons at the back, the pie past its time into the bin, take the two oldest good ones, serve.

**Customer 2, the classic: two or three fried pies**

1. Pies into the basket, as many as ordered (a tap on the basket takes one back), slide it left.
2. Lower it into the vat for pies, switch, Fast Forward from 5:00, switch, lift and hold 5 seconds, slide right.
3. Open the paper sleeves, slide the hot pies in, serve. The trainer explains these steps without cost, as they are new.

**Customer 3, the lunch shift: six pies for a team at 2:30**

- One screen with freezer, oven, cooling rack, warmer, bin and counter. Four explanations first, while the clock stands still.
- The clock runs from 11:00 at 3 minutes a second, about 70 seconds in all. Six other customers want 11 pies before the team comes; the list above shows who comes when.
- Tap a tray of 4 (9 minutes) or 8 (12 minutes) to bake, the oven when it rings, the tray when it has cooled. The cartons get their time by themselves.
- Tap a pie to serve it, or drag it to the customer. Drag old ones into the bin.
- **The trap:** pies packed before 11:30 are past their time at 2:30. Too early is as wrong as too late.
- Fast Forward makes the clock four times as fast and stops by itself when something happens, so there is no waiting.

## Fact or ours

| Fact (RESEARCH.md, with how sure each is) | Ours |
|---|---|
| First four pies in the corners; trays of 4, 8 and 12 | Dragging, and one spot for each corner |
| 9 minutes for a small tray, longer for a larger one | Exactly 12 minutes for 8 |
| 10 minutes to cool (one source says none) | Folding cartons meanwhile |
| Good for 3 hours (others say 4), a time on every carton, the bin after that | Choosing the sticker; new ones at the back |
| Fried until 1992, a vat of their own, paper sleeve open at both ends | **5 minutes in the frier**, 5 seconds to drain, pies standing in the basket |
| A warmer | Its look, the oven's look, room for ten |
| | The lunch shift: customers, patience, clock, burning after 21 minutes |

Cartons, sleeves and people are our own drawings, after no photo.

## Points (ours)

Start at 100. A mistake counts once in a step, and never for the first customer.

| Mistake | Points |
|---|---|
| Serving a pie past its time (it is refused) | 6 |
| A customer leaves without a pie, **each one** | 5 |
| Pies burnt; the team waits over 30 minutes | 5 each |
| Fried: wrong number in the basket, switch of the fish vat | 5 each |
| Old pies left in the warmer at the end | 4 |
| Touching a tray that is still hot, throwing away a good pie, more than 8 left over, letting go before it has drained | 3 each |
| Help after five idle seconds | 2 |

In the shift idle time only counts while there is something to do.

## Files and tools

- `pies.gd`, `en/r_pies_*.png` (52), `en/r_small_pies.png`, `en/r_icon_pies.png`. Also uses the shared `r_skip`, `r_skip_on` and the DS's `p_bub0` to `p_bub3`.
- `python work/b32/pies/assets.py` draws all pictures into this chat's copy. Frier, bench and basket come from the DS pictures. Import afterwards with `sync.sh pies pull`.
- `sh work/b32/pies/look.sh [a] [b] [c] [t]` takes 84 pictures (a baked, b fried, c shift; sheets `shots/wall_*.png`); t runs only this activity's tests. About 10 seconds.
- To change how hard the shift is: the constants under "the lunch shift" in pies.gd, `deal()` for the customers, `open_shift()` for the first pies.

## Checked

- Tests: a perfect game to 100, seven more shifts with random customers played without a mistake, every mistake above that costs points, and a shift where nobody does anything.
- Pictures of every step looked at; no missing text in English.

## Not checked

- **Played by hand**, with a finger or on a phone. Above all whether the shift's pace feels right: the test plays faster than a person.
- Sounds by ear; they were chosen by number.
- Exported builds. Translation: the texts wait in `words()`.

## Wishes for shared files

- **main.gd:** the PASS line does not name pies yet. `drafts` keeps `pies` until it is translated.
- **MENU-RESEARCH.md**, apple pie row: it says no crew times were found; point it to RESEARCH.md.
- No shared file was changed.
