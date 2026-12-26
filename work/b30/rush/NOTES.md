# Drive-Thru Rush: notes

Built 2026-12-26 for Modern, in English only. Facts and links: [RESEARCH.md](RESEARCH.md). Code: `rush.gd` on the base `shift.gd`. Pictures: `python work/b30/rush/assets.py`.

## How it plays

- The player is the **runner** at the present window. Other crew take the orders and the money.
- **Upper screen:** the lane from above with every car and its clock, one order for each car with the car's picture, the time left in the shift, and the trainer's line.
- **Lower screen:** a strip of buttons: window, McFlurry, Shaker Fries, pizza, and the two parking bays.
- Make the food, tap it on the shelf to bag it, compare bag and order, slide the bag to the car. Big Mac and Coca-Cola always stand ready on the shelf.
- **Lesson:** two cars that between them use every station and a parking bay. Every step is shown and mistakes are free.
- **Rush:** eight cars, five minutes. Help only after eight idle seconds. Then a board with cars served, on time and average time, and the usual score.
- One pair orders side by side in the two lanes and arrives **the other way round**. The car's colour shows whose food it is.
- Pizza bakes while other cars are served. Tap P to send its driver to a bay, then bring the food out through the bay's button.

Short versions of the finished activities: McFlurry is filling to the line and one tap on the topping; Shaker Fries is one packet and six shakes; pizza is one topping, into the oven, two cuts.

## Fact or ours

| In the game | From the research | Ours |
|---|---|---|
| Runner makes ready, bags, decides about parking | yes | that one person also cooks everything |
| Order, pay, present window; two lanes that merge | yes | 9 s at the pay window |
| Car picture on the order, cars out of turn | yes | exactly one mix-up in each shift |
| Clock starts when the order is finished | yes (OEPE) | |
| 35 s at the window | one worker, Australia 2023 | |
| 2:00 in all | crew and trade press, US | |
| 3:30 for a parked car | crew name it as a goal for the whole visit | using it for the bays |
| Green, yellow, red, parked cars blue | yes, makers' screens | yellow from three quarters of the goal; in one store it began at the goal |
| One beep for lane 1, two for lane 2 | one headset maker | the sound itself |
| Pizza means parking | yes, 1990s | mixing it with today's items |
| Bag open until handed out, then folded | film and videos | |
| Drinks apart, in a carrier | yes | McFlurry in the carrier too |
| Apology when asking a car to park | yes | the exact words |
| Oven 5:30 | see Personal Pizza | its clock runs 11 times faster, so 30 s |
| Points, gestures, kitchen times, number of cars, five minutes | | all ours |

## Points

Start at 100. Mistakes in the lesson are free. A repeated mistake counts once until the next car is served. The lowest result is 40, as everywhere.

| Mistake | Costs |
|---|---|
| Wrong food or flavour | 5 |
| Handing out with something missing | 5 |
| Cup too full | 4 |
| Parking a car that has nothing slow | 2 |
| More than 35 s at the window | 3 |
| More than 2:00 in all, or 3:30 once parked | 6 |
| Help | 2 |
| Each car not served when the time is up | 8 |

Balance, played by the test without mistakes, by seconds between two actions: 2 s gives 100 points, 3 s 97, 4.5 s 91 to 94 with 15 to 20 s of the shift left. These are not real players; the user should judge.

## Adding an item (McRib, Hotcakes, Happy Meal)

**Ready from the kitchen, the simple way:**
1. A line in `ITEMS`: `"mcrib":{"name":"McRib"}`. Add `"apart":true` if it goes in the carrier.
2. A picture `en/r_rush_mcrib.png`, about 28 x 30 DS pixels saved at twice that, standing on its lower edge.
3. Use `"mcrib"` in the orders in `deal()`. An order has room for three items.

Three such items fit on the top shelf. `bin_at` and `shelf_at` place them, so a third one needs `shelf_at` to start one place later (`i+3`, and `SHELF` 6). With more, make the shelf's columns narrower.

**With a station of its own:** give the item `"at":"name"` and `"kinds"`, add it to `STATIONS` and `TILES`, and add its part to `touch`, `drag`, `plan` and `station`. Finish with `finish_food(key, place)`. `"slow":true` makes it worth parking for. The strip has room for one more button if the bays move right. `plan()` gives the lesson, the help and the tests their next step, so a step missing there shows up as "stuck" in the tests.

## Checks

- `sh work/b30/rush/check.sh`: test suite, 24 shuffles without a mistake, pictures of every step, all at once in about 25 s.
- `sh work/b30/rush/look.sh`: pictures only, in `work/b30/rush/shots` (`wall_*.png` are overviews).
- `sweep.gd` with a third number plays at a chosen pace and prints the points.
- `test()` covers: perfect shifts, an unhurried one, the free lesson, the overtaking car, wrong and missing food, needless parking, the full cup, a parked pizza, and a shift in which nobody works.

## Not checked

- Played by a person, by hand or on a touch screen. Difficulty is a guess until then.
- Sounds by ear; they were chosen by number.
- An exported build, Windows, web or Android.
- Longest names on the orders are small (Honeycomb, Strawberry). In other languages they may need shorter words.
- The game draws parts of McFlurry and Personal Pizza by calling their code. If those files change, run `check.sh`.

## Wishes for the shared files

- HANDOFF.md, "Build 30": add a line about this activity and link here.
- MENU-RESEARCH.md: link RESEARCH.md. New there: pizza parking is confirmed again, and the US "60 seconds" test was in 2014.
- The new pictures have to be imported in `outputs/source`.
- No change to `main.gd`, `modern.gd` or `shift.gd` is needed.
- "Coca-Cola" and the flavour names have translations already; 40 or so other texts are new (`words()`).
