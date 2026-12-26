# Drive-thru timers and speed-of-service targets (McDonald's, with industry context)

Researched 26 Dec 2026. Grades: **A** = read on the page, and it is the primary source, a crew member's own account, or agreed by several sources. **B** = read on one unofficial page. **C** = seen only in a search summary, page not opened. Grade A on a crew account means "a crew member said it", not "it is company policy".

Three clocks get mixed up in the press. Keep them apart:

| Clock | Starts | Stops | Who uses it |
|---|---|---|---|
| OEPE (order end, present end) | car leaves the speaker | car's back tyres leave the present window | McDonald's stores |
| Service time (studies) | shopper starts ordering | leaves with food | QSR / SeeLevel / Intouch |
| Total time (studies) | car joins the lane | leaves with food | QSR / SeeLevel / Intouch |

## 1. What does the in-store timer measure, and what do crew see?

### Takeaway
The McDonald's number is OEPE, which leaves out ordering and queueing. The best visual reference is Acrelec's public QTimer brochure, made for McDonald's US: dark screen, top-down lane with coloured cars, a big OEPE tile, and separate tiles for Order, Cash and Present.

### Cited Findings

**OEPE**
- [A, US, brochure (c) 2018] OEPE means "order end to present end" and begins when the car leaves the order point. The maker says its kitchen display is built around McDonald's own metrics. — [Acrelec QTimer McD US](https://acrelec.com/wp-content/uploads/2020/10/QTIMER_McD_US.pdf)
- [A, US, assistant manager's account, article undated in my reading] OEPE runs from the tyres leaving the speaker until the back tyres pass the present-window sensor. Sensors time each car at each spot. — [Mental Floss](https://www.mentalfloss.com/culture/jobs/mcdonalds-employees-secrets)
- [A, Australia, Aug 2023, Melbourne worker] Three separate station timers: 30 s from pulling up to order, 25 s at the pay window, 35 s at the hand-over window. Staff are pushed to beat the "times" on the screens. — [Yahoo News Australia](https://au.news.yahoo.com/mcdonalds-worker-makes-desperate-plea-to-aussie-customers-085808612.html)
- [B, US, Reddit poster quoted in the press] A timer starts when the car reaches the speaker. That is a total clock, not OEPE. — [Tasting Table](https://www.tastingtable.com/2205258/mcdonalds-drive-thru-two-minute-rule-myth/)

**McDonald's QTimer screens (I looked at the pictures; all [A] as a record of the demo screens, US, 2018).** All from [Acrelec QTimer McD US](https://acrelec.com/wp-content/uploads/2020/10/QTIMER_McD_US.pdf). The numbers are demo data, not store data.
- Layout 1 ("arches" screen):
  - Near-black background, grey lane curving round the top and right, golden arches top left, two order lanes joining into one.
  - Small top-down cars coloured by status. Demo: green car at Present 00:12, yellow cars at Cash 00:14.
  - Left table: Hour and Day rows with Cars, Time and %ACH (percent of cars achieving goal). Demo: Hour 12 cars, 02:56; Day 874 cars, 02:15, 89%.
  - Right table: Lane 1, Lane 2, Cash, Present, each with Hour average, Day average, %ACH. Demo hour averages 0:39, 0:52, 0:30, 0:26.
  - "Bottleneck:" box naming the slow station in red (demo: Cash).
  - "Lead Car OEPE" (demo 02:17, green), "Cars in Lane" (demo 2), and "Current Hour: 12PM - 1PM" along the bottom.
- Layout 2 (tile screen):
  - Big OEPE tile, solid red with white digits: 3:52 against a small 3:00 goal.
  - Present avg 0:28, goal 0:30, amber. Cash avg 0:53, goal 0:20, red. Order avg 1:06, goal 0:30, green (inconsistent; clearly mock data).
  - Cars 67, "OEPE achieved" 74%, Curbside cars 10.
  - Pull Forward and Pull Ahead bays with their own clocks (0:12, 0:47). Cars waiting there are blue, outside the green/amber/red scheme.
- "Performance Board" league table: top 3 stores, own store highlighted among its nearest rivals, bottom 3 stores. Columns: Goal, then Cars, Avg and % for both current hour and current day. The goals shown are mostly 3:30 (small print, read by eye).
- Vendor claims: used in nearly 11,000 restaurants nationwide; tracks 4.5 million cars a day.

**HME ZOOM Nitro (industry-wide; guide Rev F, Apr 2025, US).** All [A] from the maker's [quick start guide](http://hme.com/wp-content/uploads/2026/07/D002347-Rev-F-web.pdf).
- Up to eight detection points. The example has Pre-Menu, Menu 1, Cashier, Service, three Pull-Forward, plus Mobile Pickup.
- Colours apply to both cars and digits: green = beating the goal, yellow = meeting it, red = missing it.
- Look: navy background, grey lane looping round six tiles, small top-down cars, white lane-total time beside each car.
- Tiles: Menu 1 Time, Leaderboard Ranking ("9 of 12"), Service Time, Drive Offs, Lane Total Time, Cars per Hour. Time tiles show the big live value with "Hour AVG" and "Goal" beneath.
- Example goals: Menu 0:30, Service 0:30, Lane Total 3:00, Cars per Hour 30. Cars per Hour also shows Prev, Best and Pace (a forecast for the hour).
- Total runs from arriving at the first detector to leaving the last one.
- A red "DRIVE OFF DETECTED" panel can appear. Days are split into dayparts and shifts.
- Leaderboard: top three and bottom three stores, own store outlined with its closest rivals, plus a trophy case, monster avatars and chat-style messages.
- Conflict: a later Rev H guide (May 2025) reportedly says green = meeting the goal, with other colours for exceeding it. [C] — [manuals.plus copy](https://manuals.plus/hme/cu60-zoom-nitro-drive-thru-timer-manual) (page refused, 403)

**Alerts**
- [A, US, current] HME sends alerts to crew headsets when a lane-total or wait-time threshold is passed. Current product: up to 16 detection points, a colour-coded "Bottleneck Ticker", contests, avatars and awards. — [HME ZOOM Nitro](http://hme.com/zoom-nitro-drive-thru-timers/)
- [C, US, 2026 manual, rival product] DTiQ's DRIVETHRUiQ changes colour once the target is passed (green = under goal) and has sound alerts; the brand sets the goals. — [DTiQ manual](https://info.dtiq.com/hubfs/DRIVETHRUiQ-OperationsManual-v3_2026.pdf) (page refused, 403)

**What a manager should do on red** — [A, US, 2017] [HME ZOOM Timer Drive-Thru Actions](https://training.hme.com/documents/ZOOM_Timer_Drive-Thru_Actions.pdf)
- Red at order point: is the greeting short, is the order taker interrupting, are order taking and cash split between people?
- Red at cashier: is change ready, is the card reader working, is time being lost re-checking orders?
- Red at presenter: is food ready to assemble, is a second production side open, are cars being pulled forward when food is not ready, are drinks staffed?
- Example station averages on the sheet are between 0:20 and 0:30, with a total of 3:32.

### Inferences
- A faithful rule is: compare with goal; green clearly under, yellow near it, red over. No maker's page I read gives the exact yellow margin, so the game must choose one.
- Goals differ by store (3:00 and 3:30 both appear in McDonald's-specific demo screens), so a per-level goal is realistic.

### Gaps
- No source describes a beep or alarm on a McDonald's timer specifically. Headset alerts are documented for HME only.
- Yellow/red cut-offs in seconds were not found.
- No real store photo was examined; screens above are makers' demo images.

## 2. Target times by era and country, and free-item guarantees

### Takeaway
About 120 seconds order-end to present-end is the figure crew and trade press repeat today. The famous "60 seconds" promises were limited promotions timed from payment, not from ordering. McDonald's does not publish an official target.

### Cited Findings

**Targets**
- [A, US, one Midwest store] Expected OEPE under two minutes. — [Mental Floss](https://www.mentalfloss.com/culture/jobs/mcdonalds-employees-secrets)
- [B, US, 2026 trade article] Many McDonald's aim to serve a customer in 120 seconds, about 30 cars an hour. — [Restaurant Business](https://www.restaurantbusinessonline.com/technology/making-drive-thru-record)
- [B, US, posters quoted in the press] One former employee says the average must stay under 3.5 minutes (from the speaker); another says their store's target is two. — [Tasting Table](https://www.tastingtable.com/2205258/mcdonalds-drive-thru-two-minute-rule-myth/)
- [A, Australia, 2023, one worker] 30 s order, 25 s pay, 35 s present. — [Yahoo News Australia](https://au.news.yahoo.com/mcdonalds-worker-makes-desperate-plea-to-aussie-customers-085808612.html)
- [C, UK] Ex-worker: food should be passed out 120 s after the order is placed. — [Grimsby Telegraph](https://www.grimsbytelegraph.co.uk/news/news-opinion/worked-mcdonalds-here-answers-your-7108796) (site redirects automated readers to a paid gate; not followed)
- [B, UK] McDonald's UK says it sets no hard limit but watches efficiency internally. Read second-hand in [Tasting Table](https://www.tastingtable.com/2205258/mcdonalds-drive-thru-two-minute-rule-myth/); the [official FAQ](https://www.mcdonalds.com/gb/en-gb/help/faq/do-you-have-a-time-limit-on-serving-time.html) refused access (403).
- [A, Japan, 2025, McDonald's Japan crew magazine] A Toyama store has a restaurant target time plus target times per position. Goals are practised at weekend lunch peak, a "DT coordinator" balances speed against missing items, and recap sessions follow the peak. No seconds are given. — [Smile magazine](https://www.mcdonalds.co.jp/recruit/smile/pc/pdf/vol426_11_en_drivethru.pdf)
- [C, Canada, 2023] Ex-staff: dine-in orders due in 2.5 minutes; drive-thru meals due as the car reaches the second window. — [CBC](https://www.cbc.ca/radio/costofliving/drive-thru-or-order-inside-what-s-the-quickest-way-to-get-your-fast-food-1.6800238) (403)

**Older eras (counter or whole-store service, not drive-thru)**
- [B, US, 1980] Service time including waiting averaged 2:03 at McDonald's against over 4 minutes at Burger King, citing a 1980 Harvard case. — [Vanderbilt teaching case](https://cdn.vanderbilt.edu/t2-main/blogsowen-prd/wp-content/uploads/sites/7/2025/05/McD-v4.pdf)
- [B, US, 2000] Counter service: Wendy's 2:30, McDonald's 2:47, Burger King 2:51, citing the Wall Street Journal / Sparagowski, 18 May 2000. — [same case](https://cdn.vanderbilt.edu/t2-main/blogsowen-prd/wp-content/uploads/sites/7/2025/05/McD-v4.pdf)

**Guarantees**

| Where / when | Promise | Clock | If late | Grade and source |
|---|---|---|---|---|
| Australia, 8 Sep to 9 Nov 2010, 6am-11pm | 3 minutes | order to collection window | free Big Mac or Quarter Pounder voucher | B, [Drag News](https://dragnews.com.au/your-time-starts-now/) |
| Japan, 4-31 Jan 2013 | 60 s | payment done to hand-over; hourglass at counter, a timer in drive-thru | free burger voucher (coffee voucher if on time) | A, [Gigazine](https://gigazine.net/news/20121221-mcdonald-60-seconds) |
| Florida, US, Aug 2014, weekdays noon-1pm | 60 s | from payment; hourglass handed over | coupon for a free sandwich | A, [ABC News](https://abcnews.com/Lifestyle/mcdonalds-60-drive-guarantee/story?id=24865740), [Money](https://money.com/mcdonalds-drive-thru-guarantee-minute-free-food/) |
| New England, US, June-Aug 2015, breakfast | 60 s | from payment | coupon for a free sandwich | A, [CNBC](https://www.cnbc.com/2015/06/02/mcdonalds-60-second-breakfast-or-you-get-free-food.html) |
| Philippines, 5 Jun to 31 Jul 2026 | 2 minutes | payment at Window 1 to full order served; large orders excluded | free medium iced coffee voucher | A, [McDonald's PH](https://mcdonalds.com.ph/press-center/mcdonalds-2-minute-drive-thru-challenge-promo) |

- The US 60-second test was **August 2014, not 2013**. It covered about 800 Florida drive-thrus. End date: 29 August for Miami; ABC says end of September elsewhere.
- [C] Japan's campaign hours were 11am to 2pm. — [SoraNews24](https://soranews24.com/2012/12/23/mcdonalds-japan-guarantees-your-order-in-60-seconds-or-you-get-a-free-burger-employs-actual-hourglass/bf52ec1b/)
- [A, Philippines, 2026] The cashier hands over a physical 2-minute timer with the receipt at Window 1; crew take it back at Window 2. — [McDonald's PH raffle page](https://www.mcdonalds.com.ph/press-center/mcdonalds-drive-thru-byd-raffle-promo)
- [C, Philippines] The challenge also ran in September 2025. — [LionhearTV](https://www.lionheartv.net/2025/09/mcdonalds-drive-thru-challenge-beat-the-2-minute-drive-thru-timer/)

### Inferences
- Australia's 30 + 25 + 35 adds to 90 s at stations, before driving between them. This may be where "90 seconds" comes from; no source says so.

### Gaps
- No 1980s-90s McDonald's drive-thru target in seconds was found. "90 seconds" as an official goal is unconfirmed.
- No official current target for the US, UK, Canada, Australia or Japan.
- No guarantee found for Taiwan, Hong Kong, Korea, Singapore or Malaysia (one search each way, not exhaustive).

## 3. Drive-thru study results (US)

### Takeaway
McDonald's order-to-food time went from about 189 s (2012-13) to 283 s (2019), and has been about 272-291 s since 2022. Total time including the queue peaked near 6:53 in 2023 and was 6:03 in 2025.

### Cited Findings

| Study year | McD service time | McD total time | McD accuracy | McD cars ahead | Grade / source |
|---|---|---|---|---|---|
| 2012 | 188.83 s | - | - | - | C, [QSR](https://www.qsrmagazine.com/growth/fast-casual/how-mcdonalds-plans-reinvent-drive-thru/) (403) |
| 2013 | 189 s (3:09) | - | - | - | A, [NPR/KUER](https://www.kuer.org/2013-10-01/study-fast-food-has-gotten-a-bit-slower) |
| 2016 | 208.2 s | - | - | - | B, [Fortune](https://fortune.com/2017/06/20/mcdonalds-sandwich-fastfood/) |
| 2017 (published Mar 2018; year inferred) | 239.03 s | - | - | - | B, [24/7 Wall St](https://247wallst.com/services/2018/03/22/11-fastest-us-fast-food-drive-thru-joints/) |
| 2018 | 273.29 s | - | - | - | C, [QSR](https://www.qsrmagazine.com/growth/fast-casual/how-mcdonalds-plans-reinvent-drive-thru/) (403) |
| 2019 | 283.05 s | 378.2 s (C) | - | - | A, [CBS](https://www.cbsnews.com/news/fast-food-chain-fastest-drive-thru-chick-fil-a-dunkin) |
| 2020 | - | about 349 s | 2nd best | - | B, [WRAL](https://www.wral.com/archive/19380840/), [Fox](https://www.foxnews.com/food-drink/fast-food-drive-thrus-slower-pandemic-study.print) |
| 2021 | not found | not found | not found | - | - |
| 2022 | 291.30 s | 410.64 s | 89% | 3.48 | A, [Fox 5](https://www.fox5ny.com/news/chick-fil-a-has-slowest-drive-thru-2022-fast-food-report-says), [Intouch 2024](https://intouchinsight.com/hubfs/website/intouch-insight/resources/reports/drive-thru/drive-thru-report-2024.pdf) |
| 2023 | 291.04 s | 413.06 s | 88% | 2.01 | A, [Yahoo](https://www.yahoo.com/lifestyle/study-names-drive-thru-chains-200000849.html), [Intouch 2024](https://intouchinsight.com/hubfs/website/intouch-insight/resources/reports/drive-thru/drive-thru-report-2024.pdf) |
| 2024 | 271.81 s | 375.67 s | 93% | 1.58 | A*, [Intouch 2024](https://intouchinsight.com/hubfs/website/intouch-insight/resources/reports/drive-thru/drive-thru-report-2024.pdf) |
| 2025 | 272.99 s (4:33) | 363.9 s (6:03) | 86%* | 1.35* | A, [Intouch 2025](https://go.intouchinsight.com/hubfs/website/intouch-insight/resources/reports/drive-thru/drive-thru-study-report-2025.pdf), [Motor1](https://www.motor1.com/news/777467/fastest-slowest-fast-food-drive-thrus/), [Tasting Table](https://www.tastingtable.com/2205258/mcdonalds-drive-thru-two-minute-rule-myth/) |
| 2026 | about 32 s under Burger King | about 40 s under Burger King; 4:38 per car in line | 91% | - | B, [Tasting Table](https://www.tastingtable.com/2322679/why-mcdonalds-drive-thru-outshines-burger-king/) |

`*` The Intouch PDFs are charts. I read them from extracted text and matched numbers to brands by position, then checked that wait + service = total and total / cars = per-car time. The 2024 row and starred 2025 values rest on that matching, with no second source in words.

- McDonald's wait before ordering: 119 s (2022), 122 s (2023), 104 s (2024), 1:30 (2025). [A*, same Intouch PDFs]
- McDonald's window time in 2025: about 2:03 by chart position (study average 1:47). Order of labels unverified. [B, [Intouch 2025](https://go.intouchinsight.com/hubfs/website/intouch-insight/resources/reports/drive-thru/drive-thru-study-report-2025.pdf)]
- McDonald's ranked third on total time per car in line in 2024 and second in 2022 and 2023. [A, [Intouch 2024](https://intouchinsight.com/hubfs/website/intouch-insight/resources/reports/drive-thru/drive-thru-report-2024.pdf)]

**Industry averages** [A, [Intouch 2025](https://go.intouchinsight.com/hubfs/website/intouch-insight/resources/reports/drive-thru/drive-thru-study-report-2025.pdf); the 2024 report agrees within rounding]

| | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 |
|---|---|---|---|---|---|---|---|---|
| Total | 4:59 | 5:27 | 5:57 | 6:22 | 6:13 | 5:43 | 5:29 | 5:35 |
| Service | 3:54 | 4:15 | 3:58 | 4:40 | 4:27 | 4:22 | 4:05 | 4:15 |
| Wait | 1:05 | 1:12 | 1:59 | 1:42 | 1:46 | 1:21 | 1:24 | 1:21 |
| Cars ahead | 2.12 | 2.36 | 2.45 | 2.03* | 2.76 | 1.27 | 1.23 | 1.20 |
| Accuracy | 85% | 84% | 87% | 85% | 85% | 86% | 89% | 87% |

`*` The 2025 chart prints 2.76 and 2.03 close together. 2.76 is 2022 (confirmed by the 2024 report and CNBC), so 2.03 is assigned to 2021 by elimination.

- [A, US, 2025] Fastest: Taco Bell 4:16 total, 3:15 service. — [Motor1](https://www.motor1.com/news/777467/fastest-slowest-fast-food-drive-thrus/)
- [A, US, 2025] A clear speaker saved 54 s; not having to repeat the order saved 1:25. Top errors: ice requests 51%, wrong item 25%. — [Intouch 2025](https://go.intouchinsight.com/hubfs/website/intouch-insight/resources/reports/drive-thru/drive-thru-study-report-2025.pdf)
- [B, US, 2019] Breakfast was fastest (238.84 s), late afternoon slowest (274.71 s). — [KSL](https://www.ksl.com/article/46650050)
- [A, US, 2013] Industry average 181 s, up from 173 s. — [Money](https://money.com/mcdonalds-drive-thru-guarantee-minute-free-food/). Conflict: Money and ABC say this includes the wait to order; NPR describes the same study as order to food.
- [C, US] First study, 1998: accuracy ranged 61.8% to 83.9% by brand. Wendy's record about 116 s (sources say 2002 or 2003), when the average was about 190 s. — [QSR](https://www.qsrmagazine.com/forward/node/50631), [QSR study page](https://www.qsrmagazine.com/reports/drive-thru-performance-study?page=2)
- [A, US, 2019] McDonald's said it cut 15 s year on year by June and 20 s by the third quarter. — [Restaurant Business](https://www.restaurantbusinessonline.com/financing/mcdonalds-has-slashed-its-drive-thru-service-times), [Restaurant Dive](https://www.restaurantdive.com/news/mcdonalds-improves-drive-thru-times-by-20-seconds/565577/)

### Inferences
- Shoppers' 4:33 service time and stores' roughly 2:00 OEPE target are not in conflict by definition alone: service time also includes ordering. The rest of the gap means targets are often missed, or parked cars stop the clock early.

### Gaps
- McDonald's figures for 1998-2011, 2014, 2015 and 2021; accuracy before 2022; exact 2026 times. QSR Magazine's own site refused every request (403), which is where most of these live. I did not work around it.

## 4. Cars per hour and share of sales

### Takeaway
Use about 30 cars an hour as a normal goal, 60-70 as a busy hour, and treat 300-400 as record-day territory. About 70% of US sales come through the drive-thru.

### Cited Findings
- [B, US] The 120 s goal equals about 30 cars an hour. — [Restaurant Business, 2026](https://www.restaurantbusinessonline.com/technology/making-drive-thru-record)
- [B, US, 9 Jul 2001] Cheyenne, Wyoming McDonald's served 407 cars from noon to 1pm: two lanes, over 60 staff, about one car every 9 s. — [same](https://www.restaurantbusinessonline.com/technology/making-drive-thru-record)
- [B, US, 2023] A Wichita-area McDonald's served 356 in an hour. — [same](https://www.restaurantbusinessonline.com/technology/making-drive-thru-record)
- [A, makers' demo data] QTimer shows 67 cars in the last hour, and 874 cars in a day; HME shows goal 30, best 41. — [Acrelec](https://acrelec.com/wp-content/uploads/2020/10/QTIMER_McD_US.pdf), [HME](http://hme.com/wp-content/uploads/2026/07/D002347-Rev-F-web.pdf)
- [B, US, 2019] About 9% of McDonald's drive-thrus had six or more cars queued; over a third had three to five. About 60% of the US system had timers. — [Restaurant Dive](https://www.restaurantdive.com/news/mcdonalds-improves-drive-thru-times-by-20-seconds/565577/)
- [A, US] About 70% of sales in 2015 and 2019. — [CNBC](https://www.cnbc.com/2015/06/02/mcdonalds-60-second-breakfast-or-you-get-free-food.html), [Restaurant Business](https://www.restaurantbusinessonline.com/financing/mcdonalds-has-slashed-its-drive-thru-service-times)
- [A, US, Q2 2020] Nearly 90% of sales during the pandemic. — [Restaurant Dive](https://www.restaurantdive.com/news/mcdonalds-drive-thrus-allowed-us-businesses-to-largely-stay-open/582425/)
- [B] 95% of US restaurants and 65% worldwide have a drive-thru (about 2024). — [Vanderbilt case](https://cdn.vanderbilt.edu/t2-main/blogsowen-prd/wp-content/uploads/sites/7/2025/05/McD-v4.pdf)

### Inferences
- Cars overlap in the lane, so 60+ an hour is possible with a 2-minute OEPE if a car leaves each window every 60 s or less. The slowest station sets the pace, hence the "Bottleneck" box.

### Gaps
- No measured average cars-per-hour for an ordinary McDonald's lunch rush. The 60-70 figure rests only on demo data.
- No drive-thru share of sales for the UK, Canada, Australia or Japan.

## 5. Gaming the timer

### Takeaway
The common trick is to pull the car forward off the last sensor so its clock stops. It is also the official remedy when food is not ready, so the line between good practice and cheating is blurred.

### Cited Findings
- [A, US, assistant manager] A car whose order is slow may be sent to a marked spot so the line keeps moving. — [Mental Floss](https://www.mentalfloss.com/culture/jobs/mcdonalds-employees-secrets)
- [A, US, 2017] HME's own coaching sheet asks whether the presenter pulls cars forward when food is not ready. — [HME](https://training.hme.com/documents/ZOOM_Timer_Drive-Thru_Actions.pdf)
- [B, US] Workers say pulling forward gets cars off the loops, "stopping the clock", and lowers the store average. Large and made-fresh orders are the usual candidates. — [Mashed](https://www.mashed.com/1378243/why-fast-food-employees-ask-pull-forward)
- [B, US] Commenters say McDonald's cars are parked even with no queue, to avoid trouble over times. — [Daily Dot](https://dailydot.com/mcdonalds-drive-thru-parking-no-line)
- [B, 2022, Tim Hortons, not McDonald's] An ex-worker described a metal sheet used to trip the window sensor and pull the average down. He said averages ignore order size, so one drink counts the same as a busload. — [Daily Dot](https://dailydot.com/irl/drive-thru-fast-food-metal-sheet-sensors)
- [A, Australia, 2023, one worker] Staff may no longer use the card-reader reaching stick, because it affects the timers. — [Yahoo News Australia](https://au.news.yahoo.com/mcdonalds-worker-makes-desperate-plea-to-aussie-customers-085808612.html)
- [C, UK] A McDonald's worker said cars are parked because stores compete with every other drive-thru in the country, and black discs in the lane are the sensors. — [Mirror via inkl](https://www.inkl.com/news/mcdonald-s-drive-thru-worker-says-drivers-are-spied-on-and-put-on-pause-by-staff) (403)
- Modern timers show parked cars with their own clocks (section 1), so parking does not make the wait invisible. [A, Acrelec and HME guides]

### Inferences
- Why it happens: rankings and averages reward the sensor time, not the customer's real wait. A fair game should keep a parked car's own clock running.

### Gaps
- **"Serving off" / bumping orders early on the kitchen screen: no citable source found.** It is commonly discussed, but I could not verify it here.
- No McDonald's statement on either practice.

## 6. Timer hardware

### Takeaway
Wire loops in the pavement (or, lately, cameras) detect cars; a small processor feeds a wall screen. Older units used LED digits and status lights; current ones draw the lane as a map.

### Cited Findings
- [A, 2025] HME: a Timer Signal Processor takes car detections, a Control Unit drives the screen, and camera-based "Vision AI" can watch parking bays and the area before the menu. — [HME guide](http://hme.com/wp-content/uploads/2026/07/D002347-Rev-F-web.pdf)
- [C, US, about 2000-2002] Phase Research Fast Track 2+2: LCD, status lights for eight stations, thermal printer, bright LED remote displays showing window or total time, loops set in the pavement. — [manual listing](https://manuals.online/phase-research/timer/2000-series-drive-thru-timer-system-22386/user-manual/2sq8p) (403), [Delphi document](https://delphidisplay.zendesk.com/hc/en-us/article_attachments/360010098331/1000_Software_Oct_00.pdf)
- [C, US, 2011] Delphi Display Systems bought Phase Research's assets. — [QSRweb](https://www.qsrweb.com/news/delphi-becomes-largest-provider-of-qsr-drive-thru-technology/)
- [C, US] HyperActive Technologies' "Hyperactive Bob" was a kitchen production-planning system, not a timer; a Zaxby's operator used it. — [Restaurant Business](https://restaurantbusinessonline.com/robot-invasion), [PR.com](https://www.pr.com/company-profile/product/5334)
- [B, US, 2018 brochure] Restaurants with timers are 32 s faster than those without, a vendor claim citing QSRweb. — [Acrelec](https://acrelec.com/wp-content/uploads/2020/10/QTIMER_McD_US.pdf)

### Inferences
- For a DS-era (about 2010) look, LED digits with status lights are plausible; the coloured lane map suits a modern look. The date the lane map first appeared in McDonald's was not found.

### Gaps
- Colours of the Fast Track status lights; what HyperActive's screens looked like; which timer brands McDonald's used in Japan or the UK.

## Suggested game values (inference, for the designer)

| Setting | Value | Basis |
|---|---|---|
| Order station goal | 30 s | Acrelec demo, HME demo, Australian worker |
| Pay station goal | 20-25 s | Acrelec demo 20, Australian worker 25 |
| Present station goal | 30-35 s | Acrelec demo 30, Australian worker 35 |
| OEPE goal, strict | 2:00 | US manager, Restaurant Business |
| OEPE goal, relaxed | 3:00-3:30 | Acrelec demo screens |
| Cars per hour | goal 30, busy 60+ | Restaurant Business, HME; Acrelec demo |
| Bonus event | 60 s from payment, with hourglass | Japan 2013, Florida 2014 |
| Colours | green beat, yellow near, red missed; blue for parked | HME guide, Acrelec demo |

## Access notes
- Refused (403) and left alone: qsrmagazine.com, mcdonalds.com/gb, cbc.ca, macleans.ca, inkl.com, fastcompany.com, manuals.plus, manuals.online, info.dtiq.com. Two UK local papers redirect automated readers to a paid gate.
- Reddit was not opened. Reddit remarks appear only where a news page quoted them.
- Left unopened: a "DT Operations Excellence" checklist on a public template site, because it could be an internal McDonald's document. No leaked manuals were used.
