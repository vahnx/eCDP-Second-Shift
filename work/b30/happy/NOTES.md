# Happy Meal in Modern: notes

Built 2026-12-26 in its own copy, English only. Facts and links: RESEARCH.md.

## How it plays

Three customers, the first is a free lesson (hamburger, apple slices, milk, toy 1). Of the other two, one orders nuggets with a sauce and one has a child of two; the rest of those orders is drawn by chance.

1. Drag a flat box to the mat.
2. Push its side in until it stands.
3. Press and hold until the bottom is flat (0.7 s).
4. Drag everything on the order into the box: cold side, main, sauce with nuggets, fries, toy. Any order will do; the help shows the most common one.
5. Swipe up: the handles meet.
6. Push in the tips at both sides, which locks the box.
7. Slide it right, put the ordered drink next to it.
8. Slide it to the counter and put it on the tray.

## Points (ours)

| Mistake | Cost |
|---|---|
| Wrong item, wrong toy or wrong drink | 5 |
| Closing with something missing (a swipe on the box) | 5 |
| Taking the box away before both sides are locked | 4 |
| Letting go of the bottom too early (a short tap is free) | 3 |
| Help after five idle seconds, as everywhere | 2 |

Each kind counts once in a step. Not a mistake: letting an item fall back, opening the box only halfway, taking something that is in the box already.

## Facts and inventions

- **From the research:** the flat sleeve and its smile and arches, a bottom that has to lock, sides that fold outwards and lock with a tip, the box opening again otherwise, food and toy inside in no fixed order, drink outside, wrappers and the box of four, sauce with nuggets, toys by name and number, a special toy for under three.
- **Mixed:** mains, sides and drinks from several countries and years: apple slices and small fries (US), yogurt tube (Canada, US), juice, milk and water. It is not one country's menu.
- **Ours:** gestures, times, points, the three toys and the star, a toy box marked "Under 3", all packaging designs, the look of the shelves, the notice on the wall, the order "for my two-year-old".
- **Left out:** pressing the side tab in first, folding ahead and nesting, napkin and straw, books instead of toys, soda, breakfast, the paper bag Japan uses, limits on how many can be bought.
- An idea for later: fold a pile of boxes before the rush, as crew do, and take them from the pile.

## Files

- `happy.gd`; pictures `en/r_happy_*.png` and `en/r_small_happy.png` (menu and first card).
- `python work/b30/happy/assets.py` draws them all into the copy; all drawn by us, nothing from the DS or from photos. The counter and the people are the DS's, through shift.gd.
- `sh work/b30/happy/look.sh`: imports, then takes a picture of every step into `shots/` (wall_N.png are sheets of eight). About 20 seconds.

## Wishes for shared files

- None needed. On merging: import the new pictures in outputs/source, and list this activity in HANDOFF.md, README and MENU-RESEARCH.md.
- When translating: "Under 3" sits in a box only 64 px wide.
- r_icon_happy.png is not used; the card shows r_small_happy.

## Checked and not checked

- Checked: tests repeatedly (every main with every toy and drink, every mistake, 100 points without one, 98 with help once), a picture of every step looked at.
- **Not checked:** played by hand with a mouse or on a touch screen, sounds by ear (chosen by number), Android, web or packaged builds, other languages.
