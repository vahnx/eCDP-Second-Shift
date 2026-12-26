# Drinks & Coffee: notes for the merge

Built 2026-12-26 for Build 30, second batch. English only. Sources: RESEARCH.md in this folder.

## How it plays

**The idea: put the coffee on first, and make the cold drink while it brews.** The clock at the bottom keeps running through the cold drink.

1. **Brew:** two pots with timers. Take the one at 0:00 to the sink; a fresh filter, then the bag of coffee (not the orange decaf); swipe up to push the basket in; tap BREW.
2. **Cold drink:** take the size on the order. Hold the scoop over the cup until the ice is at the printed line, half of it for light ice, none for no ice, then slide the cup on. Tap the drink to pour and tap again to stop. **It foams:** pour in two goes, or it runs over. Diet Coke foams most, iced tea and Fruitopia not at all. Holding the key down works as well.
3. **Lid:** the clear one, then press COLA, DIET, TEA or OTHER on it, and into the carrier.
4. **Coffee:** take the size, tap CREAM and SUGAR as often as the order says, slide it to the pots. Hold a pot that is still good over the cup: the further left, the faster it pours. Stir from side to side, unless it is black. The brown lid, and into the carrier.
5. **Hand over:** a straw for each cold drink, slide the carrier to the counter, onto the tray.

| Order | What |
|---|---|
| 1, the lesson | Medium Coca-Cola and a medium double double, with a new pot |
| 2 and 3, in either order | Two cold drinks that look the same, Coca-Cola and Diet Coke, one with light or no ice |
| | Another cold drink and coffee. As order 2: two coffees from the pots that are there, one of them too old. As order 3: one coffee, and a pot has to be brewed |

After the lesson the order shows only the name ("Triple Triple"). The third card before the start says what the names mean, and help shows the numbers.

Different from McFlurry: nothing is a lever to hold until a line. The soda is two taps and waiting for foam, the coffee is a flow that the finger controls, and the ice is a scoop.

## Points

Start at 100. The lesson is free; each kind of mistake counts once in a step.

| Mistake | Costs |
|---|---|
| Wrong size, wrong drink, wrong pot, decaf | 5 |
| Too much ice, or moving on with the wrong ice | 4 |
| Foamed over, or too full | 4 |
| One cream or sugar too many, or moving on with too few | 4 |
| Coffee before the filter, wrong lid | 4 |
| Wrong button on the lid | 3 |
| Help after five idle seconds | 2 |

Letting go of a pot too early, or stopping the drink too early, costs nothing.

## Fact and invention

| From the research | Ours |
|---|---|
| 195 to 205 °F (shown as 200 °F and 93 °C), about 4 minutes, thrown away after 30 | The clock runs 16 times as fast, and faster if you stand and wait |
| Filter, bag of ground coffee, basket, warmers, a timer for each pot | The place of everything, the sink beside it, swiping the basket in |
| Cream and sugar before the coffee, and stirring | One tap for one portion in every size; six strokes of stirring |
| Regular, double double, triple triple | That the screen shows only the name |
| A line for the ice on the cup; light and no ice | Where the line is, half of it for light ice, the scoop (many stores have a machine) |
| Buttons on the lid | Which one is right: the names on the lid, OTHER for the rest. Stores differ |
| The drinks of a Canadian fountain | How high each one foams |
| Straws in paper, wooden sticks | A carrier for three |

Mixed on purpose: glass pots and manual cups of older stores with today's paper straws. Cups can be seen through so that the level shows, like the McFlurry's; real ones are paper. Left out: Coke Zero, milk and sweetener in coffee, decaf orders, sleeves, iced coffee, the automatic machine.

## Files

- `drinks.gd`: steps, drawing, tests. Cups, lids and drinks are drawn by code.
- `assets.py`: draws all pictures into work/b31/copies/drinks. Only the counter with the drawer is from the DS drinks station.
- `quick.sh`: only this activity's tests, 2 seconds. `look.sh`: pictures of every step in `shots`, sheets `wall_*.png`. `many.gd`: whole shifts with random orders.

## Joining Drive-Thru Rush

- `one()` and `make()` play any drink; `start_at(order_([...]))` sets up an order of any drinks. For Rush take cold drinks only (cup, ice, soda, lid with button: about 15 seconds) and leave the coffee to a pot that is kept going between cars.
- `cup_at(at, drink, scale)` draws a finished drink from `cold(size, kind, ice)` or `warm(size, kind)`, with `level` 0.86 and `lid` true. Rush's own `cola` picture could be replaced with it, and its carrier with `carrier(at)`.
- The 30-minute timer would suit Rush well: the pot runs out during the shift.

## Wishes for shared files

- HANDOFF.md: a section from this file. MENU-RESEARCH.md: replace the Coffee row with a link to RESEARCH.md.
- After the user has approved it: translate `words()`, then take drinks out of `drafts`. COLA, DIET, TEA and OTHER are short because they stand on small buttons (68 px). "Regular" for one cream and one sugar needs a note for translators, and so does "double double".
- No changes needed in main.gd, modern.gd or shift.gd.

## Not checked

- Sounds by ear; they were chosen by number from the DS effects.
- Played by hand or on a touch screen, an exported build, languages other than English.
- Whether the speeds feel right. FLOW (drinks), the foam in DRINKS, 0.28 (ice) and 0.5 (coffee) in working(), and 16 (clock) in process() are the numbers to turn.
- Whether anybody at McDonald's Canada pours in two goes; it is how foam behaves, but no source says so.
