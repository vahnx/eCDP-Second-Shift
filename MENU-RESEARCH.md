# Menu items for the remastered version: research

Gathered 2026-12-24. Research only, except that McFlurry and Shaker Fries were built into Modern in Build 28, and McPizza after it as Personal Pizza (see HANDOFF.md). Meant for the remastered / remake version, not Original, which stays as the supplied game has it.

## How far to trust this

| Mark | Meaning |
|---|---|
| **A** | Read on the page linked, and either from a crew member or agreed by several sources |
| **B** | Read on one unofficial page (crew flashcards, a blog, Wikipedia) |
| **C** | Only seen in a search summary; the page itself was not opened or refused to load |
| **Ours** | Our own design or guess, to make it playable |

No official McDonald's procedure was found for any item below. McDonald's own product pages and Quizlet refused automated reading. Items differ by country and year. Take facts, not text, pictures or documents: copies of internal manuals turn up on Scribd, and none was opened or used.

## What the game already has

Fries, hashbrowns, eggs, English muffins, sausage, Canadian bacon, 10:1, 4:1 and teriyaki patties, fish portions, Egg McMuffin, Cheeseburger, Big Mac, Quarter Pounder, Double Quarter Pounder, Teriyaki McBurger and Filet-O-Fish. Front Counter and Drive-Thru show a Coca-Cola being served, but there is no drink activity.

Not in the game: **pizza, McFlurry, nuggets**, any chicken sandwich, any dessert, shakes, coffee, hotcakes, McGriddles, wraps.

One lucky find: main.gd labels the second fryer **"Frier-2 (McNuggets)"**. The fish activity uses it, so nuggets already have a station.

## Best candidates

| Item | Era | What we know | New art | Effort (Ours) |
|---|---|---|---|---|
| Chicken McNuggets | 1983 to now | Good | Nuggets, box, sauces | Small |
| Shaker fries | 1990s, abroad, US Dec 2025 | Good | Bag, seasoning packet | Small |
| McChicken | 1980 to now | Good | Patty, wrapper | Small |
| McRib | 1981, comes and goes | Good | Patty, long bun, sauce bath | Medium |
| McFlurry | 1995 to now | Good | Whole dessert station | Medium |
| McDLT | about 1984 to 1991 | Fair | Two-sided box, tomato | Medium |
| McPizza | about 1989 to 1999 | Fair, crew steps thin | Whole pizza station | Large |

Suggested order: nuggets, shaker fries, McFlurry, McRib, pizza. The first two reuse the fryer. McFlurry then pays for a dessert station that sundaes, cones and shakes can share.

## Chicken McNuggets

**Facts**
- Crew steps: loosen the frozen bag, pour into a basket, shake to separate, lower, cook, lift, shake loose from the sides, tip out. **A** [1][2]
- Cook 3:30. **A**, two sources agree [1][3]
- Hold 20 minutes in the heated cabinet. **B** [3]
- Kept in half-size wire trays in the cabinet. **C** [4]
- US packs 4, 6, 10 (once 9) and 20; Japan 5 and 15. **B** [5][6]
- Sauces at launch: barbecue, sweet and sour, honey, hot mustard. Japan: barbecue and mustard. **B** [5][6]
- One source says Japan dropped nuggets in 2015. The Japanese list shows them as current, so ignore that.

**Playable steps (Ours):** pour bag into basket, shake to separate, lower, tap timer, fast-forward, alarm, lift and drain 5 s, tip into wire tray, tray to cabinet, timer, then count five into a box and add the sauce asked for.
**Reuse:** fish.gd for almost all of the fryer and cabinet part. New: counting into a box.

## Shaker fries (Grinch fries)

**Facts**
- Fries come with a separate bag and a seasoning packet. The customer adds both and shakes. **C** [7]
- US Grinch Meal: from 2 December 2025, Dill Pickle "Grinch Salt", with 10 McNuggets or a Big Mac and a medium drink. **C** [7]
- US had "Shake Shake Fries" in the 1990s. Poland had sour cream and black pepper, Canada masala. **C** [7][8]
- Japan's **Shaka Shaka Chicken** works the same way: fried chicken fillet, paper pouch, seasoning packet, shake. Current flavours red pepper and cheddar. **B** [6][9]
- What the seasoning is made of: not found.

**Playable steps (Ours):** the fries activity to the filled carton, tear packet, tip fries and seasoning into the bag, fold the top, shake ten times, hand over. In real life the customer shakes, so make this a bonus round rather than a crew rule.
**Reuse:** the carton shake in main.gd.

## McFlurry

**Facts**
- Invented 1995 in Bathurst, New Brunswick; all US and Canadian stores by March 1998. **B** [10] (a podcast says 1996)
- Classic steps: soft serve in the cup, add candy or cookies and syrup, clip the hollow spoon to the mixer, blend while moving the cup up and down, release, serve with that same spoon. **A** [10][11]
- Blend time: 6 seconds in one account, 5 to 8 in others. **B/C** [11][12]
- Candy: 2 shots for the small, 3 for the regular. **C** [12]
- Weight: 155 g without extras (Dutch crew cards). **C** [12]
- Modern version: a reusable metal attachment does the mixing and the customer gets a wooden spoon, for example in Canada. **B** [10]
- Many stores no longer mix at all: 3 of 20 in Boston were mixed in November 2026. **A** [13]
- The soft serve machine needs a long heat-cleaning cycle, up to about 4 hours, and must not be used while heating. **C** [14]
- Refilling: bags of mix, then 15 to 20 minutes to freeze. **B** [15]

**Playable steps (Ours):** cup under the nozzle, hold the lever until the line, tap the candy dispenser 3 times, add syrup, clip on the spoon, raise and lower the cup for 6 s, release, hand over. A **1990s / Today** switch could change plastic spoon to metal attachment plus wooden spoon.
**Reuse:** the `hold` step for the lever. New: a rising fill level, and a step that counts up and down strokes in act.gd (fries and the grill have their own versions).
**Joke worth having:** "the machine is cleaning" as a random event.

## McPizza

**Facts**
- 1985 folded pocket pizza near Philadelphia; 1987 frozen round pizza in Madison; 1989 large test in Evansville and Owensboro; more than 500 stores by 1991. Canada about 1992 to 1999. The last two US stores stopped on 31 August 2017. **A** [16][17]
- US toppings: Cheese, Pepperoni, Sausage, Deluxe (sausage, peppers, mushrooms, onions). Canada also had ham and pineapple. **B** [17][18][19]
- Cheese and sauce as advertised: mozzarella, aged Romano and Parmesan; crushed tomato, garlic, basil, oregano. **B** [17]
- A former crew member: at first assembled in the store from crust, sauce, cheese and toppings, later delivered premade and frozen. **B** [18]
- Oven: McDonald's own quick-cook oven with superheated air, frozen to done in under 6 minutes. McDonald's Canada later gave about 11 minutes as preparation time. Most likely baking against total time. **A** for both numbers, the explanation is ours [16][17]
- Canadian personal size as one customer remembers it: about 8 inches, prebaked crust, belt oven, cut in four, small square box with the arches. **B** [19]
- **Photos looked at on 2026-12-25** (for reference only, not copied): the Canadian personal box of 1992 from above ([Threads](https://www.threads.com/@consumertc/post/DWg0NYhkYeg/heres-an-original-mc-donalds-individual-sized-pizza-box-from-this-is-the)) and a 1992 box from the side ([Flickr](https://www.flickr.com/photos/jasonliebigstuff/25952906490)). Brown cardboard, a green and white checkered diamond, a red sign "Pizza" whose Zs are the arches on their side, a small logo below, "Made Fresh, Oven-Baked" on one edge, and squares to tick on another: Cheese, Pepperoni, Deluxe, Special. **A**
- Canadian ad of 1992 and a press photo ([blogTO](https://www.blogto.com/eat_drink/2025/03/mcpizza-canada/)): pale cheese with brown spots, golden crust, family pizzas in a dark pan on a red holder. The ad names pepperoni, sausage, onions, mushrooms, green peppers, ham and pineapple; personal size as Pepperoni, Ham and Pineapple, or Deluxe, ready in under five minutes. The game keeps 5:30. **A**
- No photo of the oven or of crew making it was found.
- Family size: about 14 inches, brought to the table on a raised rack. **B** [17]
- Kitchens got a warming bin. Family boxes did not fit many drive-thru windows, so drivers were asked to park and wait. **A** [16][17]

**Not found:** sauce and cheese weights, number of pepperoni slices, oven temperature, holding time, any training video or station checklist.

**Playable steps (Ours):** crust onto the pan, spread sauce in a spiral, sprinkle cheese, place pepperoni where shown, into the oven, timer 5:30, fast-forward, slide out, cut twice across for four slices, into the box, close, carry to the table. Use the early 1990s "assembled in store" version, as it plays better than frozen.
**Reuse:** carry, tap and clock steps. New: spreading sauce and cutting along a line.
**Drive-Thru idea:** the box does not fit; choose "Please park and we'll bring it out".

## McRib

**Facts**
- Boneless pork patty shaped like ribs, barbecue sauce, onions, pickles, roll of about 5.5 inches. First sold 1981, removed 1985, back 1989, now seasonal. Japan last had it in 2019. **B** [20]
- Crew steps from a worker's video: grill until browned, warm the sauce, soak the patties in sauce, drain on a rack, hold; per order put on a toasted bun with slivered onions, pickles and sauce. **A** [21] Other workers said that video did parts of it wrong. **C**
- Cook time, topping order and counts were found on 2026-12-26: see [work/b30/mcrib/RESEARCH.md](work/b30/mcrib/RESEARCH.md). It also says that the disputed video is an older one from 2020, not the one above.

**Reuse:** the teriyaki burger already dips a patty and lets it drip (burger.gd), and sau.gd has the grill. Probably the best value among the sandwiches.

## McDLT

**Facts**
- Two-sided foam box. Hot side: bottom bun and patty. Cool side: top bun, lettuce, tomato, cheese, pickles, sauces. The customer folds them together. **B** [22]
- Started 1984 or 1985 depending on the source, gone by January 1991 after complaints about foam. **B** [22]
- Patty size, sauce amounts and crew order: not found.

**Playable idea (Ours):** two halves built at two tables against the clock, a lid that must close without mixing them. Scoring: anything put on the wrong side costs points.
**Reuse:** the box, patty and lettuce steps of the Big Mac and Quarter Pounder.

## McChicken and other quick sandwiches

All fit burger.gd with new pictures.

| Item | Build | Trust |
|---|---|---|
| McChicken | Bun, McChicken sauce (1 shot), shredded lettuce, chicken patty | B [23] |
| Hamburger | Mustard, ketchup, diced onion, 1 pickle, one 10:1 | B [23] |
| McDouble | Mustard, ketchup, diced onion, 2 pickles, 1 cheese, two 10:1 | B [23] |
| Double Cheeseburger | As McDouble with 2 cheese | B [23] |
| Arch Deluxe (1996 to 2000) | Bakery roll, beef, bacon, cheese, lettuce, tomato, onion, ketchup, mustard-mayonnaise sauce | B [24] |
| Snack Wrap (2006; back in the US July 2025) | Tortilla, chicken, lettuce, shredded cheese, ranch or other sauce. Crew steps, sauces and packaging: work/b32/wraps/RESEARCH.md | B [25] |
| Hula Burger (1963 test) | Bun with a pineapple slice instead of meat | B [5] |
| McLean Deluxe (1991 to 1996) | Lean beef held together with carrageenan | B [24] |

Crispy chicken patties cook 5:45. The card does not say which patty, so do not assume McChicken. **B** [3]

## Japanese items, closest to the original game

The original is a Japanese trainer from around 2010, so these fit its world best.

| Item | What we know | Trust |
|---|---|---|
| Tsukimi Burger | Every autumn since 1991. Egg, beef patty, smoked bacon, creamy tomato sauce, sesame bun | B/C [26][27] |
| Mega Mac | 2007; a Big Mac with double the patties | B [6] |
| Ebi Filet-O | Limited 2005, regular from January 2006. Shrimp patty | B [6] |
| McPork | July 2007 to September 2012, back February 2026 | B [6] |
| Bacon Lettuce Burger | Beef, lots of lettuce, bacon, cheese, Caesar sauce | B [26] |
| Shaka Shaka Chicken | See shaker fries | B [9] |

**Tsukimi and Mega Mac are the cheapest additions of all:** the game already has the egg, the patties, the bun and the Big Mac. Tsukimi needs bacon strips and a sauce; Mega Mac needs almost nothing.

## Desserts, drinks and breakfast

| Item | Useful facts | Trust |
|---|---|---|
| Cone | 3 swirls, about 3 oz; another card says 3 inches high | B/C [3][12] |
| Sundae | 85 g soft serve (Dutch cards), then topping | C [12] |
| Shake | Made on a combined shake and soft serve machine in many stores | C [14] |
| Apple pie | Fried from 1968; most US stores baked them from 1992. Crew steps and times (sources disagree): work/b32/pies/RESEARCH.md | B [5] |
| Coffee | Brew at 195 to 205 °F, keep 30 minutes | B [3] |
| Hotcakes | Made from batter by the crew, later premade. Full research of 2026-12-26: [work/b30/hotcakes/RESEARCH.md](work/b30/hotcakes/RESEARCH.md) | C [28] |
| McGriddles | Maple griddle cakes with egg, cheese and bacon or sausage; US from June 2003, also in Japan | B [29] |
| Donuts | Krispy Kreme delivered them fresh; ended 2 July 2025, about 2,400 US stores | C [30] |

Donuts were delivered, not made in the store, so a donut activity would be about display and packing. A frying or glazing station would be invented.

**Also researched on 2026-12-26:** [Happy Meal packing](work/b30/happy/RESEARCH.md) and [the drive-thru](work/b30/rush/RESEARCH.md).

## Policies that could become questions or rules

Crew flashcards [3], so **B**. They are US rules, partly in °F, and may differ from the Japanese rules in the original quiz.

- Wash hands 20 seconds.
- Throw blue gloves away after handling raw product, before touching anything else.
- Fries keep 7 minutes, beef 15, nuggets 20.
- Beef at least 155 °F.
- Shake fries 30 seconds after they go in.
- Wash, rinse and sanitize tools every 4 hours; sanitizer soak 1 minute.
- Greet drive-thru guests three times: at the order point and at each window.
- Enemies of frying oil: air, salt, heat, water, carbon, detergent.

## Videos to watch

Found by title and confirmed to be online, but **not watched**; they are the best next source for hand movements.

- [McDonald's POV: Nuggets Start To Finish](https://www.youtube.com/watch?v=O6WxfWi-leY)
- [McDonald's POV: Chicken Nuggets](https://www.youtube.com/watch?v=EYlMK1iZTyM)
- [POV: How McDonald's makes the Brand New Milkyway McFlurry](https://www.youtube.com/watch?v=ZSeT8khU-YU)
- Also found, not checked: [a playlist of old McDonald's training videos](https://www.youtube.com/playlist?list=PLbv6mqrRqwof9-xMIbhlkl2c-qLpW0UWy) and [the 1980s nuggets training film](https://theawesomer.com/chicken-mcnuggets-training-video/723368/)

### Plan: learning steps from videos

Noted 2026-12-24 at the user's request. **Not started; do not start without the user asking.** This is studying videos to write step notes, not training an AI model. Claude cannot watch video or hear sound directly, only read captions and look at still frames.

1. Pick two or three videos per item, as one worker's way may be wrong (other workers disputed the McRib video).
2. Read the captions, if there are any, for times and amounts.
3. Step through the video in the browser pane with a screenshot every second or two, more often in fast parts.
4. Write down each step: hand movement, tool, place, duration. Mark guesses.
5. Compare with the facts in this file, then draft a step table in the style of act.gd.

- **First test:** McNuggets. There are two videos, both from the same worker, and written steps above to check against.
- **Good for:** order of steps, station layout, tools, rough timings, gestures. **Weak for:** quick motions, exact weights and temperatures.
- **Pizza:** no video of it being made was found. Ask someone who worked there in the 1990s: pans, amounts, slice counts, oven handling, cutting, boxing.
- **Rights:** view in the browser, do not download from YouTube. Take facts only; draw our own art, with no reused footage or traced frames.

## Fitting them into the game

- act.gd already plays tap, take, carry, hold, count, clock and wait steps. New step kinds needed: repeated strokes (blend, shake), filling to a line, spreading, cutting.
- Original's points were measured. New items have no original, so points, hint costs and touch areas are ours to choose: 100 points in total, pass at 90, hints 1 to 5.
- The real obstacle is **art**. Every current station is a captured picture of the original. New stations need newly drawn pictures, plus labels in English, French and Japanese.
- Use our own drawings and wording. McDonald's names, logos and film characters such as the Grinch are trademarks; that matters if this ever leaves private use.

## Still missing

1. Crew steps for pizza from someone who made it: weights, slice counts, pans, oven handling.
2. Order and counts for the McRib and McDLT.
3. Pie, shake and sundae procedures.
4. Official ingredient lists; open the McDonald's product pages by hand.

## Sources

1. [Fox News: worker shows nuggets and fries](https://www.foxnews.com/food-drink/mcdonalds-worker-nuggets-fries-made-tiktok)
2. [Yahoo / In The Know: nuggets](https://www.yahoo.com/lifestyle/tiktok-reveals-mcdonald-makes-mcnuggets-204340277.html)
3. [Brainscape: crew training questions](https://brainscape.com/flashcards/crew-training-questions-10303594/packs/18431199)
4. [Frymaster UHC manual](https://manualmachine.com/frymaster/uhc/5993152-manual/)
5. [Wikipedia: List of McDonald's products](https://en.wikipedia.org/wiki/List_of_McDonald%27s_products)
6. [Japanese Wikipedia: product list](https://ja.wikipedia.org/wiki/マクドナルドの商品一覧) (only partly read)
7. [Kotaku](https://kotaku.com/mcdonalds-new-grinch-meal-shaker-shake-fries-pickle-holiday-christmas-meal-2000650144) and [Today: Grinch Meal](https://www.today.com/food/restaurants/mcdonalds-grinch-meal-rcna246982)
8. [ReMIND: McShaker fries](https://www.remindmagazine.com/article/37596/mcdonalds-brings-back-90s-menu-item-mcshaker-fries-dill-pickle-grinch-meal/)
9. [Mashed: Shaka Shaka Chicken](https://mashed.com/827344/what-makes-mcdonalds-shaka-shaka-chicken-so-unique)
10. [Wikipedia: McFlurry](https://en.wikipedia.org/wiki/McFlurry)
11. [Underunderstood: What happened to the McFlurry?](https://underunderstood.com/podcast/episode/mcflurry/)
12. Quizlet crew cards, for example [Dutch crew trainer exam](https://quizlet.com/169549628/mcdonalds-crewtrainer-examen-flash-cards/) and [crew trainer review](https://quizlet.com/439640951/mcdonalds-crew-trainer-review-flash-cards/)
13. [Boston.com: 20 McFlurries](https://boston.com/food/off-beat/2026/11/16/mcflurry-at-20-mcdonalds-in-boston-only-3-came-mixed/)
14. [Taylor C602 service manual](https://www.manualslib.com/manual/1605591/Taylor-C602.html) and [Wikipedia: McDonald's ice cream machine](https://en.wikipedia.org/wiki/McDonald%27s_ice_cream_machine)
15. [Fox News: former employee on the machine](https://www.foxnews.com/food-drink/former-mcdonalds-employee-mcflurry-machine-not-broken.amp)
16. [Mental Floss: McDonald's pizza](https://www.mentalfloss.com/food/pizza/short-strange-life-mcdonalds-pizza)
17. [Retroist: History of McPizza](https://www.retroist.com/p/history-mcpizza-and-mcdonalds-pizza)
18. [The Impulsive Buy: pizza flashback, with comments](https://www.theimpulsivebuy.com/wordpress/2017/11/30/fast-food-flashback-mcdonalds-pizza/)
19. [Natalie Tan: In Memory of McDonald's Pizza](https://www.natalietan.ca/in-memory-of-mcdonald's-pizza)
20. [Wikipedia: McRib](https://en.wikipedia.org/wiki/McRib)
21. [Daily Dot](https://www.dailydot.com/news/mcdonalds-mcrib-how-its-made/) and [Bored Panda: how the McRib is made](https://www.boredpanda.com/mcdonalds-worker-reveals-how-mcrib-is-made/) (the same video)
22. [Wikipedia: McDLT](https://en.wikipedia.org/wiki/McDLT)
23. [StudyStack: McDonald's builds](https://www.studystack.com/flashcard-3236939); the McChicken order is from [Quizlet, Australia](https://quizlet.com/au/510176129/maccas-build-cards-flash-cards/), seen only in a search summary
24. [Wikipedia: Deluxe line](https://en.wikipedia.org/wiki/McDonald%27s_Deluxe_line)
25. [Wikipedia: Snack Wrap](https://en.wikipedia.org/wiki/Snack_Wrap)
26. [Mynavi: hit products, 2010](https://news.mynavi.jp/article/20100216-macchronicle/2)
27. [McDonald's Japan: Tsukimi release](https://www.mcdonalds.co.jp/company/news/2021/0901b/)
28. [NeoGAF: hotcakes](https://www.neogaf.com/threads/mcdonalds-hotcakes.398943/)
29. [Wikipedia: McGriddles](https://en.wikipedia.org/wiki/McGriddles)
30. [CNBC: Krispy Kreme partnership ends](https://www.cnbc.com/2025/06/24/mcdonalds-and-krispy-kreme-end-doughnut-partnership.html)
