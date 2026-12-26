# Li'L Donuts in Modern: notes

Built 2026-12-26 in its own copy, English only. Facts and links: RESEARCH.md.

## How it plays

Three customers; the first is a free lesson with two donuts. After it, in either order: six donuts, and three donuts with one in its own bag. Before each order three flavours have run out in the display, and the player finishes one of each.

1. **Tray:** drag a round donut or a ring to each flavour's place.
2. **Fill:** hold a round donut under the right nozzle; let go when the gauge is in the green.
3. **Ice:** dip each one in its icing for a moment; roll the strawberry one back and forth in sugar.
4. **Decorate:** zigzag chocolate or vanilla from the bottle, all the way down the donut (the player's own line stays on it); press the ring into the sprinkles.
5. **Display:** put each donut on the shelf with its name.
6. **Pack:** small bag for one donut, big bag for more. Bring the ordered donuts with the tongs; each gets a small bag, which hops into the big one.
7. Swipe down to close the bag, slide the order to the counter, put it on the tray.

Any order of donuts will do within a step. The list at the top shows each flavour's filling, icing and topping in colours.

## Points (ours)

| Mistake | Cost |
|---|---|
| Wrong donut, filling, icing or topping | 5 |
| A donut that was not ordered | 5 |
| Closing the bag too early | 5 |
| Wrong shelf | 4 |
| Wrong size of bag | 4 |
| Filled until it bursts (start again with a new one) | 3 |
| Help after five idle seconds, as everywhere | 2 |

Each kind counts once in a step. Not a mistake: too little filling, too short in the icing, half a drizzle, letting something go on the way.

## Fact and invention

- **From the research:** the name, small donuts, all six flavours, what each is filled, iced and topped with, sold as one, two or six.
- **Weak (one review, seen as a search summary):** small bags in a big bag instead of a box.
- **Ours, as nothing was found about the crew's work:** that the donuts are finished in the store at all, the filling machine, bowls, bottles and sprinkles tray, the display case and tongs, one donut to a small bag, the look of the bags, which flavours are rings, gestures, times and points. They may well arrive finished.
- **Left out:** the pack of twelve, Triple Chocolate, Cookies & Cream (no description found), any thawing or holding time.

## Files

- `donuts.gd`; pictures `en/r_donuts_*.png` and `en/r_small_donuts.png`.
- `python work/b31/donuts/assets.py` draws them all into the copy. Our own drawing, nothing from photos or the DS. Counter and people are the DS's, through shift.gd.
- `sh work/b31/donuts/look.sh`: pictures of every step in `shots/` (about 10 seconds; wall_N.png are sheets of eight).
- `mouse.gd`: plays all three orders in a real window with mouse events (command at its top, under a minute).

## Wishes for shared files

- Done at the user's word: the menu in modern.gd says "Li'L Donuts".
- List it in HANDOFF.md, README and MENU-RESEARCH.md (which only has the US Krispy Kreme donuts).
- When translating: "Strawberry Jelly" sits in a box 116 px wide on the tray. In Quebec the product is called "P'tits beignes".

## Checked and not checked

- Checked: tests (a perfect game to 100, 98 with help once, every mistake), a picture of every step looked at, all three orders through real mouse events in a window to 100.
- **Not checked:** played by a person or on a touch screen, sounds by ear (chosen by number), Android, web or packaged builds, other languages.
