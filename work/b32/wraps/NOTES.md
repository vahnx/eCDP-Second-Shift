# Snack Wraps in Modern: notes for merging into HANDOFF.md

Built 2026-12-26. English only, not yet played by the user. Research with sources: [RESEARCH.md](RESEARCH.md).

## How it plays

1. **Steamer:** put a tortilla in (two for an order of two), swipe the lid down, tap the steamer while the needle is in the green, slide right.
2. **Table, once for each wrap:** draw a line of sauce, hold lettuce over the tortilla and let go in the green (16 g), the same with cheese (10 g), chicken on top.
3. **Rolling:** swipe the bottom up, the left side over, pull back to tighten, roll to the right in one calm swipe.
4. **Packing:** swipe the paper over, tap the sticker for crispy or grilled, slide right. Then onto the tray.

- **Too full:** nothing is said while pouring. The bottom fold springs open, and tapping the filling takes some out.
- **Rolling:** a swipe of about 0.3 seconds or longer works; a flick comes open.
- Customer 1, the lesson: one wrap, ranch, crispy. The steamer's needle waits in the green.
- Customer 2: one wrap, any other mix. Customer 3: two wraps with different sauces.

## Fact or ours

| Fact (RESEARCH.md; the crew steps are not from a confirmed official source) | Ours |
|---|---|
| Sauce in one line, then lettuce, cheese, chicken | Pouring by holding; the green zones: 14 to 20 g and 8 to 13 g |
| 16 g lettuce, about 10 g cheese | That too much stops the fold |
| Folded over, rolled tightly | The four gestures and the speed limit |
| Paper wrapper, sticker for crispy or grilled | Their look; the sticker goes on last |
| Ranch and Spicy Pepper (2025), honey mustard (2007), chipotle BBQ (some markets) | All four side by side |
| Grilled chicken, until 2016 in the US | On the same menu as 2025's Spicy Pepper |
| Sold warm | The steamer, 6 seconds, drying out |

Left out: the holding cabinet.

## Points (ours)

Start at 100. Each mistake counts once in a step, and never for the first customer.

| Mistake | Points |
|---|---|
| Wrong sauce, chicken or sticker | 5 each |
| Too full to fold | 5 |
| Wrong order of sauce, lettuce, cheese and chicken | 4 |
| Steamer opened too early, or too late (a new tortilla) | 3 each |
| Rolled too fast, or let go halfway | 3 each |
| Help after five idle seconds | 2 |

Free: letting go of the sauce, a fold or the paper early, and too little lettuce or cheese (add more).

## Files and tools

- `wraps.gd`, `en/r_wraps_*.png` (42), `en/r_small_wraps.png`, `en/r_icon_wraps.png`. No shared pictures except the counter.
- `python work/b32/wraps/assets.py` draws all pictures into this chat's copy. Import afterwards with `sync.sh wraps pull`.
- `sh work/b32/wraps/look.sh` takes 66 pictures of every step, on sheets `shots/wall_*.png`.

## Checked

- Editor tests: a perfect game to 100, all eight mixes of sauce and chicken, orders dealt 40 times, and each mistake above.
- Pictures of every step looked at; no missing text and nothing that does not fit in English.

## Not checked

- Played by hand, with a finger or on a phone: above all how rolling and pouring feel. To tune: PULL, SPIN, FLOW and RANGE at the top of `wraps.gd`.
- Sounds by ear; they were chosen by number.
- Exported builds.
- Translation: the texts wait in `words()`. STEAM on the steamer and WRAP on the paper are part of the pictures.

## Wishes for shared files

- **MENU-RESEARCH.md**, Snack Wrap: point to RESEARCH.md; add Spicy Pepper, honey mustard and chipotle BBQ, and the paper with its sticker.
- **main.gd**: `drafts` keeps `wraps` until it is translated.
