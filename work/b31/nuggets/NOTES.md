# Chicken McNuggets in Modern: notes for merging into HANDOFF.md

Built 2026-12-26. English only, not yet played by the user. Research with sources: [RESEARCH.md](RESEARCH.md).

## How it plays

1. **Bench:** knock the frozen bag (3 taps), hold it over the basket until empty, shake the basket (6 strokes), slide it left.
2. **Frier-2:** lower the basket, tap the switch, Fast Forward from 3:30, tap the flashing switch, press the basket to lift it and hold 5 seconds, slide right. The same finger may go on after the 5 seconds.
3. **Bench:** tip the basket into the wire tray, slide the tray right.
4. **Cabinet:** push the tray into the empty NUGG shelf, tap its timer (20:00).
5. **Table:** tap the box of the right size (4, 6, 10, 20), count, swipe the lid down, take the sauces, slide to the counter, onto the tray.

- **Counting:** tap a nugget, or stroke over several, and they hop into the box. Tapping the box takes the last one back. The number is only checked when the lid is closed. The counter below the trainer shows in the lesson and when help appears; otherwise the player counts.
- Customer 1, the lesson: 6 with barbecue.
- Customer 2: 4 or 10, from the 19 still in the cabinet, starting at the boxes.
- Customer 3: 10 or 20, never the size customer 2 had, with a new batch and no explanations.
- Sauces for customers 2 and 3 are random and may repeat.

## Fact or ours

| Fact (RESEARCH.md) | Ours |
|---|---|
| Knock, pour, shake, 3:30, lift, wire tray, 20 minutes | 3 knocks, 6 strokes, 25 in a batch |
| NUGG shelves and the second frier are in the DS game | Which of the two shelves is empty |
| Nuggets are shaken a little after frying | Holding for 5 seconds instead, as the DS game does with fish |
| Four shapes; sizes 4, 6, 10, 20 (Canada and US) | One box at a time; boxes drawn from scratch |
| One, one, two, three sauces | Pots and their signs; honey is from the first US four, not found in Canada |

## Points (ours)

Start at 100. Each mistake counts once in a step, and never for the first customer.

| Mistake | Points |
|---|---|
| Switch of the other vat | 5 |
| Wrong box | 5 |
| Closed with too few, or with too many | 5 each |
| Sauce that is not in the order, or one too many | 5 |
| Timer of another shelf | 4 |
| Let go before it has drained | 3 |
| Help after five idle seconds | 2 |

Letting go of the bag early is free: what is in the basket stays.

## Files and tools

- `nuggets.gd`, `en/r_nuggets_*.png` (42), `en/r_small_nuggets.png`, `en/r_icon_nuggets.png`. Also uses the shared `r_skip`, `r_skip_on` and the DS's `p_bub0` to `p_bub3`.
- `python work/b31/nuggets/assets.py` draws all pictures into this chat's copy. Frier, bench, cabinet and basket come from the DS pictures. Import afterwards with `sync.sh nuggets pull`.
- `sh work/b31/nuggets/look.sh` takes 70 pictures of every step, on sheets `shots/wall_*.png`.

## Checked

- Editor tests: a perfect game to 100, every size from a new batch and from the cabinet, and each mistake above.
- Pictures of every step looked at; no missing text in English.

## Not checked

- Played by hand, with a finger or on a phone; how shaking and counting feel.
- Sounds by ear; they were chosen by number.
- Exported builds.
- Translation: the texts wait in `words()`.

## Wishes for shared files

- **MENU-RESEARCH.md**, Chicken McNuggets: point to RESEARCH.md, add the number of sauces, and the NUGG shelves of the DS cabinet. It says nuggets are not in the game, which is true only of making them.
- **main.gd**: the PASS line does not name nuggets yet. `drafts` keeps `nuggets` until it is translated.
- Idea: a Japanese order (5 or 15). 15 needs its own box.
