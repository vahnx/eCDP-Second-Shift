# Hotcakes: notes for the merge

Built 2026-12-26 for Build 30, English only. Research with sources: RESEARCH.md in this folder.

## How it plays

The era in which crew made them from batter, following a crew member's account from Japan (about 1990) and a training video of McDonald's Australia (1995), which the user allowed to be watched.

1. **Mix** (first customer only, as the opening crew made the batter for the morning): tip the bag of mix into the bowl, hold the tap and let go when the water in the jug is at the red line, pour all of it in, stir until the lumps are gone, tip the bowl into the dispenser.
2. **Pour:** start the timer. Hold the dispenser still over each mark until the round is full.
3. **Turn:** bubbles open from the edge to the middle. When they cover the top, it steams and the timer says so, swipe up under it. Then the same again to lift it off. The three run at their own times, in any order, several in one stroke if you like.
4. **Pack:** slide the stack to the right, into the tray; add the sausage if it was ordered; swipe the lid shut; syrup, butter and cutlery into the clear bag; pull the sealer down.
5. **Serve:** slide it to the counter, onto the tray.

First order: Hotcakes. Then, in any order, Hotcakes & Sausage, and Hotcakes for Two (six on the grill, packed as two trays).

## Fact and invention

| From the research | Ours |
|---|---|
| A bag of mix, water up to a mark on the jug, stirred and not whipped, no lumps, made at opening | How long to stir; the batter goes straight into the dispenser, not into a container first |
| The dispenser: a steel pot on legs with a lever, one round at a time | 1.1 s for a round, the marks on the grill, its shelf |
| A timer with a display that says when to turn and to remove; 60 and 50 seconds | The clock runs twelve times as fast (5 and 4.2 s); each hotcake has its own time, really it is one for the batch |
| Three for an order, multiples of three | Six as the most |
| Small bubbles all over and a dry edge, one turn, a wide turner, slow means burnt | How soon it burns |
| White foam base, three overlapping, a separate printed lid (Australia), sausage beside them (US, Canada) | The lid leaning behind the base |
| Syrup, butter, fork and knife sealed in a clear bag, one for each order | Sealed for every order; really done ahead in quiet times |
| Hotcakes with sausage (US, Canada) | "Hotcakes for Two" is only our name for two orders |

Mixed on purpose: the clear bag comes from Japan, the times and the lid from Australia, hotcakes with sausage from North America. Jelly, ketchup, eggs, muffins and hash browns are there to be wrong. Left out: tearing one while turning, air under the batter, scraping the grill after each run, warming premade ones.

## Points

Start at 100. The first customer is free, and each kind of mistake counts once in a step.

| Mistake | Costs |
|---|---|
| Wrong food or packet | 5 |
| Too much water | 4 (only in the free lesson) |
| Turned or lifted too early | 4 |
| Too dark: 8 s after it was ready, 16 s with six | 4 for each side |
| Let go before a round is full, or before the batter is smooth | 3 |
| Help after five idle seconds | 2 |

Going past an unfinished hotcake costs nothing, and a tap only explains the swipe. Nothing burns until all the batter is poured.

## Files

- `hotcakes.gd`: steps, drawing, tests. The hotcakes are painted by the game, once for each state.
- `assets.py`: draws all other pictures into work/b30/copies/hotcakes. All our own drawing.
- `look.sh [mix] [grill] [table]`: pictures of every step in `shots`, about 10 seconds.
- `notes`: the longer research notes.

## Wishes for shared files

- HANDOFF.md: a section from this file. MENU-RESEARCH.md: replace the hotcakes row and source 28 with a link to RESEARCH.md.
- The lid has HOTCAKES printed on it in every language (IMAGE-TEXT.md), like the real packaging.
- After the user has approved it: translate `words()`, then take hotcakes out of `drafts`.
- No changes needed in main.gd, modern.gd or shift.gd.

## Not checked

- Sounds by ear; they were chosen by number from the DS effects.
- A real touch screen, an exported build, languages other than English (a few lines are long).
- Whether the speed feels right to play. FAST (twelve times) and WAIT (8 s until it burns) are at the top of hotcakes.gd.
