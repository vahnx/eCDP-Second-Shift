# eCDP: Second Shift · Continue from Build 33

**The goal, confirmed by the user on 2026-12-25: Original is a replica of the DS game, screen for screen.** Our own additions are only the languages, plus Modern and Sound Test on Home. The replica is not finished: see "What the replica still lacks". Do not end a plan or a list of next steps without it, and do not invent replacement screens.

**Renamed to eCDP: Second Shift on 2026-12-26.** New exports use eCDP-Second-Shift.exe, eCDP-Second-Shift.apk and eCDP-Second-Shift-source.zip. Build 29 and earlier archived exports retain their original names. The Android ID stays org.stackshift.practice, so updates install over the existing app. Scores on the PC are kept in a folder named after the game. On Windows, copy `practice.cfg` from `%APPDATA%\Godot\app_userdata\eCDP Remastered` into `%APPDATA%\Godot\app_userdata\eCDP- Second Shift` if the new folder has no save yet.

## Start here

**Read RUST-REFERENCE.md next.** Since 2026-12-24 ecdp-rust is the main reference for steps, points, hint costs, touch areas and timings: look them up there instead of measuring. Take facts only, never code.

Work in D:\Work\CheesyFrog Technologies\Projects\Games\eCDP-PC. The active Godot 4.4.1 project is **outputs\source\project.godot**. Edit it in place. The user was concerned about losing progress. Continue the existing implementation. Keep the working releases, sibling localization work and original material intact. No publishing, external uploads, emulator installation or emulation in the product. The player must never need a ROM or save. The target is an independent native reconstruction for Windows and Android with HTML export. Preserve Original, Modern and Sound Test. Keep all language assets replaceable.

Read outputs\README.md for controls and scope. Read outputs\source\main.gd, audio.gd, project.godot and export_presets.cfg. The source folder is the authority. The old Codex workspace contains Build 01 and tools. The ecdp-rust subdirectory is someone else's project, used as reference only. The root is a Git repository since Build 09, pushed at the user's request to the GitHub repository vahnx/eCDP-Second-Shift, which is PUBLIC now: check what each push contains. Builds, archives, snapshots and ecdp-rust are left out by .gitignore. Archive copies are still made for every build.

## Current state

- **Build 33 translates everything that was still English**: the nine newest Modern activities and the SOC Guide pages: see "Build 33".
- **Builds 30 to 32 added nine Modern activities, McRib to Apple Pies**: see "Build 30".
- **Build 29 adds Personal Pizza to Modern**: see "Build 29".
- **Build 28 gives Modern (the remake) its own menu and two activities, McFlurry and Shaker Fries**: see "Build 28".
- **Build 27 corrects the English of both quizzes and two words in the SOC Guide**: see "Build 27".
- **Build 26 has the page and Advice texts of the SOC Guide in French and Japanese**: see "Build 26".
- **Build 25 has the new Sound Test** (deck.gd): see "Sound Test redesign".
- **Build 24 draws Hashbrowns live with the original's own 3D props** (hash3d.gd): see "Build 24".
- **Build 23 has the logos, all films, the activities' sound effects and the moving menus** (film.gd, noises.gd): see "Build 23".
- **Build 22 has the quiz Challenge the McDonald's** (quiz.gd): see "Build 22".
- **Build 21 has MGR Mode** (mgr.gd, and the manager side of the chart in crew.gd): see "Build 21".
- **Build 20 has the whole SOC Guide** (soc.gd): see "Build 20".
- **Build 19 draws French Fries live with the original's own 3D props** (fries3d.gd, kitchen3d.gd): see "Build 19". Hashbrowns followed in Build 24; the other 15 stations with 3D props still use pictures.
- **Build 18 replaced our French Fries quiz with the original's complete Self Check** (check.gd): twelve categories of ten questions, see "Build 18".
- **Build 17 replaced our own My History list with the original's screens** (crew.gd): graph, crew list and Recognition Chart, plus the two-tap tiles of the main menu. Pictures come straight from the game's files, see "Build 17".
- Original opens the translated main menu. Tap eCDP Exercise twice, Self Study twice, French Fries twice, then check five cards and start. Other menu entries are mostly still art. Self Check is the original one since Build 18. My History and the Recognition Chart are the original ones since Build 17. No original crew login, progression or DS save import.
- French Fries and Hashbrowns are playable from the Self Study list to FINISH!, Your Score, Try Again (procedure cards) and Finish (eCDP Exercise). Fries lives in main.gd. Hashbrowns is a data table of steps in **hash.gd**; new activities can follow that pattern. Fries controls changed from Build 02: stir four times ending at the top, shake each carton ten times, fast-forward runs 60 clock seconds a second.
- main.gd earn(), fault() and final_score() hold the shared scoring. My History keeps runs and best score for both activities.
- **Build 15 added the original's music.** songs in main.gd holds the song for each screen: 4 on the title, main menu, eCDP Exercise and the questions of Self Check; 9 in My History, Self Study and the Self Check list, which French Fries keeps; 2 in the SOC Guide; 3 in Eggs, English Muffins, Lot & Lobby, Front Counter and Drive-Thru; 10 in the burgers and Egg McMuffin. The other activities have none, as in the original. Sources: ecdp-rust Docs (RE_NOTES "Sound", SELFSTUDY_RE) and scenes/selfstudy/mod.rs. The numbers are those of archive 1 in our Sound Test, and every song loops to its first note (checked in the supplied game). tunes is a second audio.gd player, so effects do not cut the music. Give a new activity an entry in songs. Ours: Modern is silent, and music through FINISH! and Your Score carries on because the notes name no change there, except Front Counter, which goes silent.
- **Build 14 added Front Counter and Drive-Thru, so all 20 Self Study activities are playable.** Both are in service.gd: a list of scenes, spoken lines, questions and picture events.
- **Build 13 added Quarter Pounder, Double Quarter Pounder and Egg McMuffin** (qp.gd and emc.gd, both made from the steps in burger.gd).
- **Build 12 added Cheeseburger, Big Mac, Teriyaki McBurger and Filet-O-Fish.** One file, burger.gd, builds the table for all four from shared steps; main.gd makes one act.gd instance for each.
- **Build 11 added Canadian Bacon and Fish Portions** on a general step table, act.gd, with one table each in bacon.gd and fish.gd. Use it for the next activities; see "Adding an activity with act.gd".
- **Build 10 added 10:1, 4:1 and Teriyaki Patty**, and the four penalties for letting go in fries and hashbrowns. KINDS at the top of sau.gd holds what differs between the four grill patties; main.gd makes one instance for each.
- **Build 09 added Sausage Patty** (sau.gd), the first activity at the grill and freezer.
- **Build 08 made the Self Study list scroll and added English Muffins** (muf.gd). study_list in main.gd holds all 20 entries; give an entry a key there, plus choices, reviews, kitchens, stations and My History, to make it playable. All 20 are playable since Build 14.
- **Build 07 added Lot & Lobby** (lot.gd): 18 places to clean in three connected areas, and the SOC Guide chapter ①Cleaning Store with its Advice pages (state "guide"). 
- **Build 06 added Eggs** (egg.gd, a step table like hash.gd). kitchens in main.gd maps a state to its step table; add the next activity there, in reviews, stations, the study menu and My History.
- **Build 05 scores hints like the original.** hint_cost and carton_cost in main.gd and cost in hash.gd hold the prices. Misplacing things is free. A perfect fries run needs each carton filled and racked in one stroke.
- **Build 04 translated every picture.** English, French and Japanese were confirmed by the user on 2026-12-24, who also allowed copying wording from the stackshift-localization project (read only, never edit it). IMAGE-TEXT.md explains where each word lives and how to change it.
- Modern has its own menu since Build 28; Pickup is its five-order game with six invented menu choices. Sound Test (deck.gd) plays both supplied archives with approximate event/sample playback; see "Sound Test redesign". In-game sounds are sparse. No new music is needed.
- Node2D draws at 512 × 768, two stacked screens. The menus and stations rely on captured English frames and cropped regions, with native GDScript input, game state, timing and some animations. This is a partial reconstruction. Static highlights, rough sprite cutouts and approximated gesture thresholds remain. No claim of frame-accurate behavior.
- main.gd contains go, press, move_pointer, release, _process, _draw, draw_station, draw_finish and run_tests. History is a ConfigFile at user://practice.cfg. Tests use separate storage. Main input uses mouse events, relying on Godot touch emulation. audio.gd reads events.dat and samples.dat. check.dat holds the questions, as UTF-8 JSON. The language button on Home opens a list of 18 (see "Eighteen languages"); en, fr and ja have their own pictures. Matching PNGs, strings.dat, check.dat and an optional font.ttf live under each locale with English fallback. Use scene() for station pictures so their labels are drawn, and filled() for text with numbers in it. New text needs an entry in work/b4/words.py (fr, ja) and in work/b16 (the other 15), or the tests fail.
- work\base.gd and work\extend.py, polish.py, cartons.py, readme.py are historical transformations. **Do not rerun them to build.** They can overwrite current edits. work\package.py only zips the source, license and README. The source ZIP omits work scripts, the engine, credentials and original reference.

## Local paths and preservation

Use these variables in PowerShell from the project root. All paths refer to the user's machine.

~~~powershell
Set-Location -LiteralPath 'D:\Work\CheesyFrog Technologies\Projects\Games\eCDP-PC'
$day = 'C:\Users\fishf\Documents\Codex\2026-12-24'
$old = Join-Path $day 'stackshift-native'
$ref = Join-Path $day 'is-2'
$godot = (Get-Item "$old\work\godot\*console.exe").FullName
$env:NODE_PATH = (Resolve-Path "$ref\work\node_modules").Path
~~~

- $old\outputs\Build02 holds the preserved EXE, APK, web folder, source ZIP, README and license. $old\outputs\source is the older Build 01. Do not edit either. The newest build in the D: outputs folder is the working copy. Every build NN since 17 is archived in archive\BuildNN, its source in archive\BuildNN-source, exported by work/buildNN.sh; since 20 work/release.sh NN does the copying. Build 18 (Self Check) is in archive\Build18, with its source in archive\Build18-source. Build 17 (My History) is in archive\Build17, with its source in archive\Build17-source. Build 16 (18 languages) is in archive\Build16, with its source in archive\Build16-source; it was exported by work/build16.sh. Build 15 (music and loading screen) is in archive\Build15, with its source in archive\Build15-source; it was exported by work/splash/build.sh. Build 14 is in archive\Build14 with its source in archive\Build14-source, and under the new name in archive\Build14-renamed. Builds 13, 12, 11 and 10 are archived the same way. archive\Build10 and archive\Build10-source hold the build before it. archive\Build09 holds the build before it (source in its ZIP and in Git). archive\Build08 and archive\Build08-source hold the build before it. archive\Build07 and archive\Build07-source hold the build before it. archive\Build06-source is the source before Lot & Lobby. Build 03 is in archive\Build03, and its source with the untouched original pictures is in archive\Build03-source-before-languages, which work/b4 reads. Keep both. Archive each new verified build separately before the next export.
- $ref\outputs\Original.html is the playable original reference including the user's snapshot. Use locally only as a comparison tool. $ref\outputs\StackShift.html is the earlier launcher. $ref\outputs\StackShift contains the earlier web prototype, content.json, audio.json and site. $ref\work has parsing and testing scripts. $old\work has Godot portable editor, matching templates, local signing setup and earlier captures. Keep private keys and credentials out of code, logs and deliverables.
- Supplied game, translation and save are in C:\Users\fishf\Downloads\Kurutore eCDP (Japan) (Not for Resale) (T-En by KabanFriends v1.1.2) (i). Use an explicit trusted path only if needed. No need to open or copy them for normal builds. Rights to game content and translation have not been cleared for redistribution.
- ecdp-rust is Buck9874/ecdp-rust at reported commit 8550f32861b17b748f8ed83928aa6f380e8683bb. It is the main reference for rules, as RUST-REFERENCE.md explains (the user's decision, passed on by another session). No published license was found: do not run, vendor, copy or translate its code. Its claim of 20 passing games was not verified here. Use the supplied game for pictures, and when something looks wrong or disagrees with an earlier measurement. Avoid automatic ROM discovery or third-party extraction tools.

## Build and verify

~~~powershell
& $godot --headless --path outputs/source --import
& $godot --headless --path outputs/source -- --test
# After changes, update README and Android version code/name, then export from Git Bash:
# sh work/b14/test.sh   (the same tests; stops at the first failed assert, where Godot would wait forever; about 3 seconds)
# sh work/b14/test.sh 60 work/b14/stage/eCDP-Remastered.exe   (the same in the exported build)
# sh work/b14/shots.sh   (every screen in three languages, about 80 seconds)
# sh work/b16/shots.sh   (every screen in all 18 languages, or only those named)
# sh work/build16.sh   (all three into work/b16/stage; about 5 minutes, run it in the background)
node .\work\b14\web_table.cjs en bacon   # bacon, fish, cheese, big, mcteri, filet, qp, dq or emc; expect 100; add the word drop to expect 94 (bacon), 98 (fish) or 100 (the others)
node .\work\b14\web_service.cjs en counter   # counter or drive; expect 100; add wrong to expect 90, late to expect 80
node .\work\b14\web_fries_one.cjs fr   # en, fr or ja; expect 100
node .\work\b14\web_hash.cjs ja   # expect 100
node .\work\b14\web_egg.cjs en   # expect 100; add the word drop to expect 94
node .\work\b14\web_muf.cjs en   # expect 100; add the word drop to expect 90
node .\work\b14\web_grill.cjs en ten   # ten, four or teri; expect 100; add the word drop to expect 92
node .\work\b14\web_sau.cjs en   # expect 100; add the word drop to expect 92
node .\work\b14\web_lot.cjs en   # expect 100, takes about 3 minutes; add the word guide for the SOC Guide
~~~

The older work/build.ps1 and work/browser.cjs still match Build 02 controls. That build script writes outputs\StackShift.exe, StackShift.apk, web\index.html and companion files, then StackShift-source.zip. It uses the local portable Godot, Windows x64 and single-thread Web release exports, Android debug export, Microsoft JDK 17 and Android SDK build-tools 35.0.0. It overwrites the working release files. It checks the APK signature and starts the Windows executable headlessly. Check all three exit codes, logs and timestamps because native command failure may not stop PowerShell. Keep the signing setup local. Debug signing is for personal testing. Never install over an existing phone app or clear its data without authorization.

Expected source test output includes "PASS fries, hashbrowns, lot & lobby, eggs, muffins, all four grill patties, canadian bacon, fish portions, six burgers and egg mcmuffin to 100, scrolling list, SOC guide, penalties, score screen, modern, sound, quiz, languages, history round trip". Inspect errors as well as the PASS line. Godot release assertions can be compiled out, so run editor tests too. Build 02 passed editor and packaged headless runs. APK signing verified, no Android runtime test. Web requires HTTP serving. browser.cjs uses locally installed Playwright Core and Edge, binds to loopback, plays touch taps plus mouse drags and saves work\test0.png through test16.png. Inspect the captures, as visual failures may still exit zero. Build 02 ended on test15 completion and test16 My History with one run. There was no full desktop interactive or audio fidelity test.

## What was measured on the supplied game (Build 03)

Read from the two adjacent counters (points, mistakes) in local emulator snapshots while replaying frame-timed gestures.

- Final score = points − mistakes, limited to 40–100. 90 shows GoodJob!, 89 shows Try Again. Seen for 40, 84, 85, 87, 88, 89, 90, 95, 97 and 100.
- Fries points: each pouring round 3, hanging 6, slide 3, lower 3, timer 3, reaching 2:25 3, lift and shake 6, lower 3, alarm 3, lift 3 and full drain 5, holding timer 3, tip 3, hang 4, salt 13, stir 12, cartons 21 added at the end. Total 100.
- **Mistakes come from hints, not from misplacing things.** When a step takes about 300 frames (5 seconds) without progress the original flashes a hint, and the cost is taken when that step is finished. Dropping the bag, basket, tongs or sleeve in the wrong place costs nothing. Confirmed by quick runs with misses (0) and slow runs without (charged).
- Fries hint costs: each pouring round 1, hanging 1, slide 1, lower 1, timer 1, alarm 1, drain 1, holding timer 2, tip 2, return and hang 2, salt 3, stir 5. Fast-forward, shaking, moving to the table and pressing Right are free.
- Fries cartons, each charged once per run and added when the third is racked: a hint before picking one up 10, more than about 5 seconds filling one 5, letting go between filling and racking 2. All three together were predicted at 19 total mistakes and seen at 19.
- Fries gestures: a plain up and down shake salts as well as tracing the arches. Stirring fails at 3 strokes and works at 4, and must end at the top. Cartons need 10 shakes; 9 is not enough.
- Hashbrowns points: basket 5 + 5, lower 5, timer 5, alarm 5, lift 5, drain 5, holding timer 5, tip 5, hang 4, then 2 + 5 + 5 + 5 for each sleeve. Total 100. Hint costs: bag 1, lower 3, timer 2, alarm 1, drain 3, holding timer 2, tip 2, return and hang 1, and for every sleeve: sleeve 1, tongs 4, pull 3, rack 3.
- Fast-forward is one clock second per frame.

Inferred, not seen: the exact hit radii; the hashbrown fill animation; whether letting go of a half filled carton costs anything. The LED digits 2 and 6 are flipped from 5 and 9, and some colours are remapped.

Builds 03 and 04 used guessed miss penalties and no carton charge. Build 05 has the rules above. work/b3/hint_patch.py is the one time change that did it; it is already applied.

## Eggs, measured for Build 06

Counters: points 0x24f1fc, mistakes 0x24f200. Points (hint cost): open lid 4 (1), oil 3 (2), three eggs 3 each (2 each), clean hands 4 (4), scraper into the right ring 4 (3), three turns 4 each (3 each, a hint while moving to the next ring is charged on that turn), close lid 4 (2), water 4 (2), timer 4 (2), tray 8 (1), stop timer 4 (0), open 4 (2), lift rings 4 (2), each egg onto the turner 4 (3) and into the tray 4 (3), tray into the cabinet 4 (2), EGG timer 4 (2). Total 100, no clean deduction.

Tools act as soon as they arrive; no release needed. Letting go of anything midway shows the hint at once and costs the same as waiting, so the turner must stay down for all three eggs. Confirmed: one stroke 0, letting go after each egg 6. Eggs land middle, left, right. The scraper works right, middle, left.

Approximate in egg.gd: hit areas, animation lengths (oil 3.6 s, original about 5 to 7), swipe length for the turn, what happens if a turn is let go halfway (free here, not measured). The tiny MUFF, SAUS and EGG lights on the cabinet are part of the picture and stay English in every language.

## Lot & Lobby, measured for Build 07

Score cell 0x24def8, places done in the current area 0x2d8b50. The score starts at 100 and only goes down.

- Two cards (Courtesy to Customers), then START. Lobby, WC and OUT have 6 places each. WC and OUT are both reached from the lobby. Tapping a place shows a ring for about 45 frames, then an explanation until about frame 477. It cannot be skipped.
- About five idle seconds, or a tap on nothing, shows a hint. The next place tapped then costs 3, even a place that is already clean, and the hint is gone. Several stray taps still cost 3. The hint stays due when moving to another area. Waiting in a finished area is free. Seen: 100, 97, 94, 91.
- All six give "How clean & pretty!", all 18 give "You cleaned everything." and FINISH!, then Your Score.
- The SOC Guide button also shows FINISH!, then opens the guide without a score. Back there returns to START and progress is lost.

Approximate in lot.gd: the edges of the touch areas (34 probed points agree and are in test_lot), and which place a hint points at (the original varies, here it is the next one in the list). The original counter text is cut off at "1 cleane"; here it stays "clean".

## Self Study list and English Muffins, measured for Build 08

The list has 20 entries, four visible: French Fries, Hashbrowns, Lot & Lobby, Eggs, English Muffins, Sausage Patty, Canadian Bacon, 10:1 Patty, 4:1 Patty, Teriyaki Patty, Egg McMuffin, Cheeseburger, Big Mac, Quarter Pounder, Double Quarter Pounder, Teriyaki McBurger, Filet-O-Fish, Fish Portions, Front Counter, Drive-Thru. An arrow moves one row per tap and does not repeat while held for 1.5 seconds. The knob follows the pen, 13.25 pixels a row. The bar itself and dragging the rows do nothing. The choice scrolls along and stays chosen. An arrow is grey at its end of the list.

Muffin counters: points 0x24e7fc, mistakes 0x24e800. Points (hint cost): each muffin off the rack 5 (1), onto the plate 4 for the first and 5 for the others (3 each), plate down 4 (2) and up into the slot 4 (2), left knob 4 (1), pull out and push into the lower slot 4 together (2), tray 10 (1), left knob 5 (2), pull out and push up one slot 5 together (3), pull out again 5 (3), lift to the top 5 (4), oil 5 (4), first halves into the tray 5 (3), other halves 5 (3), tray into the MUFF shelf 5 (2), MUFF timer 5 (2). Total 100. One run without mistakes gave 100.

Letting go shows the hint at once for a muffin on the counter, the oil, the tray, and the plate from the second pull until it is at the top; those three moves in one stroke cost 0, letting go at each stop cost 3, 3 and 4. Letting go before the lower slot is free. The plate needs more than 60 pixels down and about 20 up. The oil only works at the right muffin.

Not measured, taken from the pattern: how the first plate move splits its points and costs between down and up. Approximate in muf.gd: hit areas, animation lengths, and that a half finished pull goes back to its start. The pink success ring of the original is left out. Lighter text and the message for entries that are not playable yet are ours.

## Sausage Patty, measured for Build 09

Counters: points 0x24f75c, mistakes 0x24f760. Points (hint cost): green button 3 (1), Right 0, freezer 4 (1), patties off the left edge 0, onto the grill 4 (3), green button 3 (1), clean hands 4 (4), tray off the stack 4 and down 4 (1 when waiting first, 1 more for letting go), then for each of the two columns: turner under the front row 8 (4), next row 8 (4), next row 8 (4), lift 4 (4), into the tray 4 (4). Towel 4 (2), SAUS shelf 3 (1), SAUS timer 3 (1). Total 100. One run reached 100 points.

- A hint before Right is charged at the freezer, one before or during the slide to the left on the grill.
- Letting go halfway shows the hint at once and costs the same: patties, tray, turner before or during a push, lifted stack, turner on the way to the towel. Letting go is free only while the turner is still moving after a push.
- Looked up in ecdp-rust: a hint while carrying the tray down costs 1; touching next to the turner between pushes, or next to the lifted stack, shows the hint; a hint while already rubbing the towel costs 5 instead of 2. Also the lengths of laying (1.67 s), cleaning hands (2 s), cooking (3 s) and a push (0.9 s).
- **ecdp-rust differs for the cabinet.** For Sausage it puts the SAUS slot around x 352, y 532 and the timer at x 316, y 448. The supplied game ignored a drop there and took it near x 146 to 180, y 560, and the timer at x 128 to 138, y 454 to 458. grill.rs says it uses the default cabinet layout, so check the cabinet positions of every activity on the supplied game.
- The front row needs the turner below the patties and about 20 pixels up. The towel needs three rubs. The grill lifts by itself when the tray is down; there is no clock and no fast-forward.

Approximate in sau.gd: hit areas, the grill plate taking 1.9 s, 30 pixels for the later pushes (ecdp-rust: about 44), and the tray turning in three pictures. The pink success ring is left out.

### Entries that share this station

Played with the sausage gestures up to the second push, same counter cells:

- **Teriyaki Patty**: same grill, freezer and steps as far as played, including the turner. Points differ, see grill.rs.
- **10:1 Patty and 4:1 Patty**: same up to the tray. Then a seasoning shaker and a napkin come before the turner. 4:1 has six patties, 10:1 eight. Points differ (10:1: green button 2, freezer 4, grill 2, button 3, hands 4, tray 8; 4:1: 4, 4, 4, 4, 4, 8).
- **Canadian Bacon** is different: it uses the Egg Cooker station.

Built in Build 10. Captures of their first cards and steps are work/b9/cap/O_ten*, O_four*, O_teri* and O_bacon*.

## Build 03 tools

- work/b3/ref.cjs starts the reference in Edge on 127.0.0.1 and takes JS over POST through work/b3/run.sh; pre.js has frame-timed gestures (g, t), checkpoints (save, ld) and score probes (mark for fries, hm for Hashbrowns). Needs NODE_PATH as above. Each instance needs about 1 GB of memory. Some checkpoints fail in a freshly started instance; replay instead. A fresh instance stays paused until its first click.
- **work/b3/*.state.gz contain the user's game snapshot. Keep them local and out of releases.**
- work/b3/assets.py rebuilds the Build 03 pictures from captures. work/build3.sh Web, Windows or Android exports to work/b3/stage. Check there, then copy to outputs, run work/package.py and archive.
- work/b3/web_fries.cjs and web_hash.cjs play the staged web build and save work/b3/w_*.png. Expect 99 for fries (one deliberate bag drop) and 100 for Hashbrowns.
- A failed assert in a called function does not stop run_tests. Return true from sub-tests and assert it, and read the whole output.
- archive holds Build02-source, HANDOFF-Build02.md, Build03, Build03-source-before-languages, HANDOFF-Build03.md and Build04. The older Codex folder still holds Build 02 releases.

## Build 04 tools

- work/b4/words.py holds all wording. work/b4/translate.py removes the old words and writes the pictures, strings.dat. It is safe to rerun and stops if a text cannot fit. **It overwrites the station pictures in outputs/source/en**, so put changes to that art in the script or its input. Do not rerun work/b3/assets.py, which would bring the old words back.
- work/b4/shots.gd draws 127 screens per language and lists missing or overflowing text. work/b4/wall.py makes contact sheets.
- work/build4.sh exports all three builds at once from separate project copies in work/b4/copies, which can be deleted.
- Verified for Build 04: editor and packaged Windows tests, both activities played in all three languages in the staged web build (99 and 100), APK signature and contents. Not verified: an Android device, and review by a native French or Japanese reader.

## Build 05

- work/b5 has the current copies of the Build 04 browser scripts and shots.gd, with hint timing at five seconds. Use these, not the b4 ones.
- Verified: editor and packaged Windows tests, fries 98 (en) and 100 (fr), Hashbrowns 100 (ja) in the staged web build, 381 screens with no text problems, APK signature. Not verified: an Android device, or playing the Windows build by hand.
- archive holds Build03, Build04, Build05, Build04-source and earlier handoffs.

## Build 06

- work/b6: assets.py (egg art from the captures), translate_eggs.py (egg menu and cards in three languages, plus strings.dat; wording is in work/b4/words.py), shots.gd (211 screens per language), browser scripts. patch_main.py was a one time change and is already applied. Use these, not the b5 ones.
- work/b6/steps.js and q.sh replay Eggs in the reference. Checkpoints egg0 and eggA to eggQ are in work/b3; keep them private.
- Verified: editor and packaged Windows tests; in the staged web build Eggs 100 (en) and 94 when letting go of the turner (ja), fries 100 (fr), Hashbrowns 100 (en); 633 screens with no text problems; APK signature. Not verified: an Android device, or playing the Windows build by hand.

## Build 07

- work/b7: assets.py (art from the captures), translate_lot.py (menu picture and cards, plus strings.dat; wording is in work/b4/words.py), shots.gd (268 screens per language), web_*.cjs, and work/build7.sh. patch_main.py and add_words.py were one time changes and are already applied. Use these, not the b6 ones.
- work/b7/q.sh and steps.js replay Lot & Lobby in the reference. Checkpoints are work/b3/lot*.state.gz; keep them private.
- Verified: editor and packaged Windows tests; in the staged web build Lot & Lobby 100 (en), the SOC Guide (ja), Eggs 100 (fr), fries 100 (en), Hashbrowns 100 (fr); 804 screens with no text problems; APK signature. Not verified: an Android device, or playing the Windows build by hand.

## Build 08

- work/b8: assets.py (list and muffin art from work/b8/cap), translate_muf.py (menu picture and cards, plus strings.dat; wording is in work/b4/words.py), shots.gd (364 screens per language, takes a language as second argument so three can run at once), web_*.cjs, and work/build8.sh. patch_main.py, add_words.py and docs.py were one time changes and are already applied. Use these, not the b7 ones.
- work/b8/q.sh and steps.js replay English Muffins in the reference. C() and cap() pause it while taking pictures, into work/b8/cap. Checkpoints are work/b3/muf*.state.gz; keep them private. Windows ignores case in file names, so a capture N_C replaces n_c.
- Two reference drivers fit in memory. Set NODE_PATH before boot.sh, and click a fresh one once (p.mouse.click(514,190)) or it stays paused and every wait hangs.
- Verified: editor and packaged Windows tests; in the staged web build English Muffins 100 (en) and 90 when letting go of the plate (fr), Eggs 100 (en), fries 100 (ja), Hashbrowns 100 (en), Lot & Lobby 100 (ja); 1092 screens with no text problems; APK signature. Not verified: an Android device, or playing the Windows build by hand.

## Build 09

- work/b9: assets.py (art from work/b9/cap), translate_sau.py (menu picture and cards, plus strings.dat; wording is in work/b4/words.py), shots.gd (471 screens per language), web_*.cjs, test.sh, wall.py (contact sheets) and work/build9.sh. patch_main.py, add_words.py and docs.py were one time changes and are already applied. Use these, not the b8 ones.
- work/b9/q.sh, lib.js and steps.js replay Sausage Patty in the reference. S holds each step, Q measures a hint, P and E report where points change, film() takes pictures, other() tries the gestures on another entry. Checkpoints are work/b3/sau*.state.gz; keep them private.
- docs2.py is also already applied.
- Verified: editor and packaged Windows tests; in the staged web build Sausage Patty 100 (en) and 92 when letting go of the two stacks (fr), English Muffins 100 (en), Eggs 100 (en), fries 100 (ja), Hashbrowns 100 (fr), Lot & Lobby 100 (ja); 1413 screens with no text problems; APK signature. Not verified: an Android device, or playing the Windows build by hand.

## Build 10

- work/b10: assets.py (art from work/b10/cap), translate_grill.py (menu pictures and cards, plus strings.dat), shots.gd (785 screens per language), web_*.cjs, test.sh, wall.py and work/build10.sh. penalties.py, patch_sau.py, patch_main.py and docs.py were one time changes and are already applied. Use these, not the b9 ones.
- web_grill.cjs plays the three new patties: node work/b10/web_grill.cjs en ten [drop], with ten, four or teri.
- Points, hint costs, shaker spots and turner strokes are from grill.rs. The points after every step, the shelves and the timers were seen on the supplied game. Letting go of the shaker, and the hint costs, were not measured there.
- grill.js, lib.js, steps.js and q.sh replay the patties in the reference. Checkpoints are work/b3/ten*, four* and teri*.state.gz; keep them private.
- The hint for a tray or shaker now circles the item itself, as grill.rs has it. In Build 09 it circled the middle of the grill.
- The falling grains under the shaker are drawn by us.
- Verified: editor and packaged Windows tests; in the staged web build 10:1 100 (en) and 92 when letting go of the two stacks (fr), 4:1 100 (fr), Teriyaki 100 (ja), Sausage Patty 100 (en), English Muffins 100 (fr), Eggs 100 (ja), fries 100 (fr), Hashbrowns 100 (ja), Lot & Lobby 100 (en); 2355 screens with no text problems; APK signature. Not verified: an Android device, or playing the Windows build by hand.

## Build 11

- Rules, points and hint costs are from bacon.rs and fish.rs. On the supplied game a perfect run gave the same points after every step up to 100. Hint costs and letting go were not measured there.
- work/b11: act.js, bacon.js, fish.js and q.sh (captures), assets.py (art), translate_cards.py (menu pictures and cards, plus strings.dat), shots.gd and shots.sh (1007 screens per language), web_*.cjs, web_table.cjs, test.sh, wall.py and parts.py (contact sheets) and work/build11.sh. add_words.py, patch_main.py and docs.py were one time changes and are already applied. Use these, not the b10 ones.
- Points and mistakes in memory: Canadian Bacon 0x24c7dc, Fish Portions 0x24df5c, mistakes 4 bytes further. Checkpoints are work/b3/bacon_* and fish_*.state.gz; keep them private.
- My History makes its rows from study_list and lowers them as more are added. There is room for all 20.
- Approximate: the length of the animations, baskets that do not turn while they move, and the missing pink success ring.
- Verified: editor and packaged Windows tests, including every hint cost and letting go in both new activities; in the staged web build Canadian Bacon and Fish Portions 100 in en, fr and ja, 94 and 98 when letting go of two slices or of the full basket (en), Lot & Lobby, Eggs and 10:1 100 (fr), Sausage Patty, English Muffins and 4:1 100 (ja), fries, Hashbrowns and Teriyaki 100 (en); 3021 screens with no text problems; APK signature. Not verified: an Android device, playing the Windows build by hand, or review by a native French or Japanese reader.
- web_all.sh plays all of these, three lanes at a time, in about 4 minutes; run it in the background.

## Build 12

- Rules, points and hint costs are from the four burger files of ecdp-rust. All four were played to the end on the supplied game and the points after every step matched. Teriyaki McBurger and Filet-O-Fish read 100 at the end; for the other two 100 is the sum of the steps. One real mistake cost 5, as in Rust. The other hint costs were not measured there.
- burger.gd: table("c"), ("g"), ("y") or ("o"). buns() is the start up to the prep table, then piece, squeeze, gun, shake, along, middle, tray, tongs, shut, turned and wrapping. The Quarter Pounders can reuse most of them.
- act.gd learned: tap steps that an arrow key also finishes (side), food that cooks meanwhile (mark and kind wait), sliding along the table (rows, grab, span), things that turn over (turn), flicks (flick), and touches that are free (safe). All are explained at its top. main.gd forwards the left key too.
- work/b12 has the same tools as b11 plus burgers.js, clean.js, clean2.js and look.js (captures) and sheet.py (contact sheets of the drawn screens). Use these, not the b11 ones. add_words.py, patch_main.py and docs.py were one time changes and are already applied.
- Points in memory for all four: 0x25da5c, mistakes 4 bytes further. Checkpoints are work/b3/cb_*, bm_*, tb_* and ff_*.state.gz; keep them private.
- Capturing: the success ring covers the picture, so take a loose part after a detour. The meat hangs about 45 pixels above the finger that holds the tongs. A tap at x above 240 changes the station.
- Approximate: the length of the animations and the missing pink success ring.
- Verified: editor and packaged Windows tests, including every hint cost and letting go in the four burgers; in the staged web build all four burgers 100 in en, fr and ja, and 100 with letting go four times in each (en); Canadian Bacon and Fish Portions 100 in three languages, 94 and 98 with letting go (en); Lot & Lobby, Eggs and 10:1 100 (fr), Sausage Patty, English Muffins and 4:1 100 (ja), fries, Hashbrowns and Teriyaki Patty 100 (en); 4545 screens with no text problems; APK signature. Not verified: an Android device, playing the Windows build by hand, or review by a native French or Japanese reader.
- web_all.sh plays every run, four browsers at a time; a pattern as its argument picks some of them, for example `sh work/b12/web_all.sh 'table en big'`. Run it in the background.

## Build 13

- Rules, points and hint costs are from qp.rs and emc.rs. All three were played to the end on the supplied game: the points after every step matched, up to 100. Hint costs were not measured there.
- work/b13 has the same tools as b12 plus qps.js and emc.js (captures) and look.py (contact sheets of the finished art). Use these, not the b12 ones. add_words.py, patch_main.py and docs.py were one time changes and are already applied.
- see() in qps.js picks an item up, holds still until the original shows its hint and takes four pictures: the quickest way to find a goal. cells() in act.js finds the points cell from two checkpoints with known points.
- Points in memory: Quarter Pounders 0x2554fc, Egg McMuffin 0x2502fc, mistakes 4 bytes further. Checkpoints are work/b3/qp_*, dq_* and em_*.state.gz; keep them private.
- Approximate: the length of the animations, the lift of the second patty (it is simply up afterwards) and the missing pink success ring.
- Verified: editor and packaged Windows tests, including every hint cost and letting go in the three new activities; in the staged web build all three 100 in en, fr and ja, and 100 with letting go four times in each (en); all fifteen older activities at their expected scores; 5598 screens with no text problems; APK signature. Not verified: an Android device, playing the Windows build by hand, or review by a native French or Japanese reader.
- web_table.cjs taps the home screen 4.2 seconds after opening the page. When several browsers start at once that can be too early and the run ends in the Sound Test; run it again before looking for a bug.

## Build 14

- The order of the steps, the 90 seconds and the lost points are from service.rs, frontcounter.rs and drivethru.rs, and were played on the supplied game: both reach 100, a missed question costs 5 once however often it is missed, and running out of time costs 20 at the end while the service goes on.
- service.gd counts frames, 60 a second. visits holds the scenes: a number asks for that card, [who, line] is spoken, a word plays an entry of events (length, pictures, sounds, a line). The clock stops during the white change of scene. The counter customer is a woman or a man at random; the driver is always the same.
- service_art.gd (positions of the v_* pictures) is written by work/b14/assets.py; do not edit it by hand. Then run translate_cards.py and import the project.
- Letters on the pictures are only on the cards; every other word is drawn by the game. The reading time of a line goes by its English length in all languages, as in the original.
- work/b14 has the same tools as b13 plus film.js (timed captures), dump.py (the order of events), mem.py and mem2.py (memory) and web_service.cjs, which finds the right card by comparing the screen with the card pictures. Use these, not the b13 ones. add_words.py, patch_main.py and docs.py were one time changes and are already applied.
- Memory of the supplied game, main RAM: 0x223f9bc (+5 customer, +0x10 seconds, +0x14 score). Checkpoints are work/b3/fc_* and dt_*.state.gz; keep them private. After film the game is paused: `await hold(1)` before waiting for anything.
- The numbers of the sound effects in the original are those of archive 1, effects, in our Sound Test. So these two activities have their sounds, and the same numbers can be used for the older ones.
- In these two activities our back button sits lower (back_top() in main.gd), because at the top it covered the crew member's lines. Look at the drawn screens, not only at the PROBLEM count of shots.sh: it cannot see things that cover each other.
- The web tests of b14 wait 7 seconds for the page instead of 4.2, and web_all.sh runs six browsers at a time.
- Ours, not from the original: a wrong card turns grey for a third of a second (the original only plays a sound). Approximate: the white change of scene and the lettering of the spoken lines. The SOC Guide is not offered during these two, as in the supplied game.
- Verified: editor and packaged Windows tests (a perfect run, one, two and all questions missed, time running out); in the staged web build both 100 in en, fr and ja, both 90 with two questions missed (en), Drive-Thru 80 after the clock ran out (fr); all eighteen older activities at their expected scores; 6072 screens with no text problems; APK signature. Not verified: an Android device, playing the Windows build by hand, or review by a native French or Japanese reader.

### Loading screen (added 2026-12-24, in Build 15)

- splash.png replaces the Godot splash on Windows, Android and Web (boot_splash in project.godot). Its top half is the home screen picture, so the menu appears under it without a jump. If the top half of the home screen changes, run shots.sh and then `python work/splash/make.py`, which also draws the Android icons icon_fg, icon_bg and icon_mono.
- The Web download bar is styled by html/head_include in export_presets.cfg and sits in the gap above the loading words.
- work/splash/build.sh makes test exports in work/splash/stage without touching the numbered builds.
- Not verified: an Android device.

### Sound Test redesign (2026-12-25, in Build 25)

- deck.gd is the whole screen: tabs, scrolling list, the panel with the track playing, loop, previous, play/stop, next, volume. Mouse wheel, arrow keys and Enter work too.
- The game has no song titles, only numbers. SONGS, EFFECTS and GROUPS in deck.gd hold **our own titles**, after where ecdp-rust or our screens play each number. Songs 0, 1 and 7 are "Unknown Song": no use was found. The screen says that titles are not official.
- Archive 2 repeats archive 1. Only its entries whose recordings differ are listed, under Spare versions (SPARE: songs 0 to 4 and 29 effects). The original never opens that archive.
- Landscape: deck.adapt() switches the window's content_scale_size to 960 x 540 while the Sound Test is open in a wide window, and back to 512 x 768 on leaving. Phones stay upright, as project.godot still locks the orientation.
- Wording: work/b25/words.py. **Run it last, after build_lang.py, translate.py and the other words scripts**, which would drop it. Written by Claude, not checked by native readers.
- Checks: work/b25/test.sh (test_deck in main.gd) and shots.sh (every title in both layouts, 18 languages).
- work/build25.sh exports; with the .godot folders of the last build copied into work/b25/copies first it took 4 minutes. NODE_PATH as above, then node work/b25/web_deck.cjs tall (or wide) plays the staged web build.
- Verified: editor and packaged Windows tests; the Sound Test in the staged web build, upright and wide; APK signed with the same key as Build 24. Not verified: listening to it by ear, playing the Windows build by hand, or an Android device.

### Adding an activity with act.gd

1. **Rules.** Read its file in ecdp-rust and write the table: one line per state, places as at(x, y) and box(x, y, w, h) with the numbers from Rust. The fields are explained at the top of act.gd; bacon.gd, fish.gd, burger.gd, qp.gd and emc.gd are examples. A step that needs something new gets a new kind in act.gd.
2. **Captures.** Write the sample gestures as steps like work/b13/qps.js. `openAct(name, row, cards)` takes the menu picture and cards and saves the start; row counts from 0. `act(name, from, steps)` plays from a checkpoint and takes pictures before, during (legs) and after (film) each step. Pipe it into `sh work/b13/q.sh 8791`, at most two instances side by side, and keep each call under 110 seconds. Set ADR to the points cell to log points. To find that cell, compare the save states of a few checkpoints with known points, 4 bytes at a time. A pink ring covers the picture for 15 frames after each success: use hold:18 before a film.
3. **Art.** assets.py: patch() puts empty places together from several captures, loose() cuts out an item by comparing it with the empty place and prints its grab point. solid=False keeps gaps see-through (baskets, turner).
4. **Words.** Add them to work/b4/words.py and a line to CARDS in translate_cards.py.
5. **Wiring in main.gd:** reviews, study_list, choices, ends, stations (picture names per label), bars and skips if needed, a variable, kitchens, and the lists in test_languages. Input, drawing and My History follow by themselves.
6. **Tests.** Add the strokes, points and costs to test_tables, the names to shots.gd and the strokes to web_table.cjs.

## Android layout plan

Direction discussed with the user on 2026-12-24. Nothing here is built yet. The user is still open on how far Original should be enhanced, so show them layouts before building.

- **Original keeps the two DS screens.** Improve the space around the pictures, not inside them: stations are fixed captures with touch areas tied to them, so moving things inside means new art and redoing each activity.
  - Portrait: the current stack. On a 20:9 phone about a third of the height is empty; use it for larger Back, Fast Fwd and hints.
  - Landscape: info screen (top) on the left, touch screen (bottom) on the right, with the touch screen at full height and the info screen smaller. By calculation for 20:9, that makes the touch screen about a third larger than in portrait; two equal halves would gain only about 10%. Proposed option: swap sides for left-handed players.
- **Modern gets its own phone layout**, not two screens: orders along the top, food in the middle, large buttons in thumb reach. Real stations in Modern would be a much larger, separate job because of the art.

Technical starting points:

- Keep the 512 × 768 coordinates for activities. Draw the halves (y 0 to 384 and 384 to 768) as two separately placed, clipped views, and map touches back in _input in main.gd, so the activity files should not need changes. Check drags that leave the touch half and anything drawn across y 384.
- Home, Self Check, Sound Test, My History and Modern are drawn across both halves and need their own landscape layouts. Check the finish and result screens too.
- project.godot locks the orientation to portrait (window/handheld/orientation=1). Change that only once landscape works.

Order: try the current portrait APK on the user's phone (are small drag targets such as the fry cartons comfortable?), then Original landscape, then Modern. Where this fits among the activity batches below is not decided.

### Eighteen languages (added 2026-12-24, in Build 16)

- Asked for by the user: the same set as neon-glow-racing and chrome-lead. New: zh, zh-TW, hi, es, ar, bn, pt, ru, ur, id, de, ko, it, tr, pl.
- The language button on Home opens a list (state langs). The choice is kept in user://practice.cfg, settings/language. Without one, match_locale picks from the device language.
- The 15 new ones have no pictures of their own. They share outputs/source/blank (pictures without words, plus art.dat with the place, size and colour of each word), and words_on in main.gd writes the words, shrinking and wrapping them to fit. en, fr and ja are unchanged (the list called drawn).
- Fonts: scripts in main.gd names the font for each script, in outputs/source/fonts. All but round.ttf come from inside Godot 4.4.1. Keep loaded fonts referenced (loaded_fonts), or their text draws as solid blocks.
- Arabic and Urdu are shaped right to left by Godot. build_lang.py wraps number pairs such as 1 / 5 so they keep their order.
- work/b16: base.py (the numbered list of 412 phrases), lang/<code>.txt (the wording, one phrase a line), build_lang.py (makes strings.dat), blank.py (makes the wordless pictures and art.dat), shots.sh and sheet.py (screenshots and contact sheets; shots.gd takes the word menus for the menus only), web_lang.cjs, web_table.cjs and web_service.cjs (browser; any language code). patch.py was a one time change and is already applied.
- Verified: editor and packaged Windows tests; all 2026 screens in each of 18 languages with no missing or overflowing text; in the staged web build, device language (German), picking Arabic and reloading, Cheeseburger 100 in Arabic and Front Counter 100 in Korean; APK signed with the same key as Build 15. Not verified: an Android device, the other activities played by hand in the new languages, or review by native readers. The wording was written by Claude.

## Build 17

- **work/b17/nds.py reads the supplied game's own picture files** (NCLR, NCGR, NCER, NANR, NSCR, LZ). Use it instead of screenshots for every menu, SOC Guide, Self Check, MGR and Challenge picture. Our own code; formats only. `python work/b17/look.py list tit_` lists files, `look.py out.png data/x.NCER data/x.NCGR data/x.NCLR data/x.NANR` makes a sheet of every animation. Colours equal the game's. The user's game file stays in Downloads and is only read.
- work/b17/assets.py writes outputs/source/en/w_*.png and crew_art.gd (safe to rerun). ART in crew.gd holds each sprite's frames and origin, so positions from ecdp-rust can be used as they are, in DS pixels. Lower slot numbers there lie on top.
- work/b17/words.py adds the wording of Build 17 to all strings.dat. **Run it after work/b16/build_lang.py or work/b4/translate.py**, which would drop it.
- Progress is in user://practice.cfg: sections crew0 to crew9 (name, avatar, ses0-19, sec0-11, soc0-10, status0-11, passed0-11), and crew/now. ensure() makes one crew member (no name, shown as Crew, avatar 0) who takes over the best scores of earlier builds. status: 1 ready, 2 signed off, 3 seen; Take-Off 0x11 sent, 0x12 read. MGR Mode has to write passed and status 2.
- from_chart in main.gd makes everything opened from the chart lead back to it. Rows without content yet, eCDP Ranking, MGR Mode and Challenge say that they are not ready.
- As in ecdp-rust, any crew member can be picked without a password. The fan translation leaves empty places blank; we write Not registered, as the Japanese game does.
- work/b17/shots.sh draws the crew screens in all 18 languages in half a minute; test.sh runs the tests; work/build17.sh exports.

## Build 18

- **check.gd is the whole Self Check**: category list, START!, countdown, questions, FINISH!, Your Score, and the tile on the eCDP Exercise menu. Pictures: work/b18/assets.py writes en/x_*.png, start_word.png, stop_word.png and check_art.gd (safe to rerun).
- Questions: check.dat in each language, [category][question] = [question, right answer, three others]. The first stored answer is the right one; three categories were played on the supplied game to confirm it, one of them to 100. work/b18/build_check.py writes check.dat and the new entries of strings.dat from work/b18/lang (15 languages) and frja.py (French and Japanese, wording from stackshift-localization). **Run it after build_lang.py, translate.py and b17/words.py.** quiz.dat is gone from all languages.
- The supplied game and the notes of ecdp-rust differ; the supplied game was followed: START! is not dimmed, "Q1" stands under the icon, only question 8 of Assembly (Day) has a picture (the UHC), one tap answers, one tap on Try Again starts the countdown, a wrong answer does not show the right one, and there is no Back during a test. The device's own back key gives up a test.
- Lengths in 1/60 s: 60 for each number of the countdown, 1872 for a question, 180 for O or X, 170 for FINISH!.
- Your Score of all activities now has the lettering, lines and buttons of the original.
- Not checked on the supplied game: where Back on START! leads when it was opened from the Recognition Chart. Ours goes to the list, then the chart, as in ecdp-rust.
- Checks: work/b18/test.sh (tests; every category to 100), shots.sh (all 120 questions and the other screens in 18 languages, 40 seconds; reports text that is missing or does not fit), sheets.py (contact sheets), web_check.cjs (plays the staged web build). ref.cjs and s.sh drive the supplied game for comparison. work/build18.sh exports. The .state.gz files in work/b18/ref hold the user's snapshot: keep them local.
- Verified: editor and packaged Windows tests; in the staged web build a Self Check to 100, one of 30, Try Again, Finish, the chart row and the score after a reload; 18 languages with no text problems; side by side with captures of the supplied game; APK signature. Not verified: an Android device, playing the Windows build by hand, or the wording by native readers.

## Build 19

- **French Fries is drawn live with the 3D props of the supplied game**, with their own shapes, textures and movements. The user left the choice between that and modelling by hand to us ("do whatever makes most sense"). Everything about it, with traps and how to do the next kitchen, is in work/blender/station/README.md.
- work/blender/station/g3d.py is our own reader for the DS 3D files (nsbmd, nsbca, nsbva); export.py packs one kitchen into a .dat file. kitchen3d.gd draws any kitchen at 256 x 192 in a SubViewport; fries3d.gd only decides which prop is where. Steps, points and touch areas are still in main.gd.
- **As in the original a step goes on as soon as the prop is where it belongs**, without lifting the finger (arrived() in fries3d.gd). Lifting it there still works, so do the penalties for letting go. The bag pours on reaching the next basket in order.
- Edit fries3d.gd and kitchen3d.gd in outputs/source now. work/blender/station/add, hook.py and sync.sh were for joining it to Build 18 and are done.
- Not like the original: the pink ring on touching and the four arrows on a held prop are missing; hints use our own ring. The slide between two kitchens takes our 0.23 s.
- editor and packaged Windows tests, including French Fries played with one touch that is never lifted; the staged web build played to 100 in English and Japanese, and Hashbrowns in English; every step beside stills and six replayed films of the supplied game; 59 to 61 frames a second in Edge, also with the processor slowed six times (measured on the private copy just before joining); APK signature. Not verified: an Android device, or playing the Windows build by hand.

## Build 20

- **soc.gd is the original's SOC Guide**: category list, item lists, 622 pages with 299 pictures, 672 pages of Advice, and the tile on eCDP Exercise. The old chapter in lot.gd is gone; the pink book of Lot & Lobby and the soc rows of the Recognition Chart open the right place and lead back.
- **ui.gd is the base of all screens made since then**: sprites from one sheet per feature at the DS's size, positions in DS pixels, lettering. work/b20/pack.py packs the sheets from the supplied game's files.
- Text: en/soc.dat holds chapters, items and pages. The other languages have a soc.dat with English text to translation; anything missing shows English. work/b20/build_soc.py writes them from titles.txt and text/<language>.txt. **Run it after work/b18/build_check.py.**
- Translations: see "Build 33".
- Some page pictures contain Japanese words, as in the original with the English patch.
- Leaving an item list records the chapter as read for the current crew member.
- Checks: work/b20/test.sh, shots.sh (18 languages), cmp.py (beside captures of the supplied game), node work/web.cjs b20 en work/b20/web_steps.cjs (plays the staged web build; web.cjs works for every later build). Verified: editor and packaged Windows tests, all 18 languages, the web build in English, French and Japanese, APK signature.

## Build 21

- **mgr.gd is MGR Mode**: menu, Crew Entry (register and delete), Store Layout, Wi-Fi Network and the eCDP Ranking screen. **Verification is crew.gd's Recognition Chart with manager = true**: change of crew, SOC Passed, Take-Off message.
- Records: crewN has id, age and store besides name and face; passed and status as in RUST-REFERENCE.md (Take-Off: sent 2, seen 3). crew/started says that crew entry has been used, so having no crew member at all is possible; without it the default crew member is made as before. shop holds prep, bagging, arch and any. As in the original, the layout settings change nothing in the activities.
- Two or more crew members: scores go to the one chosen in My History. Existing scores belong to the default crew member and stay.
- Wording: work/b21/words.txt (17 languages, order of keys.json) through build_mgr.py. **Run it after work/b20/build_soc.py.** Japanese is the original's wording, the rest are drafts. Art: work/b21/assets.py. patch.py and patch2.py were one-time changes.
- Approximations: the supplied game waits forever for a connection in the emulator, so the last Wi-Fi page (service ended) and the eCDP Ranking page follow ecdp-rust and the game's own texts, not a capture. The original asks for a manager password first; left out on purpose.
- Checks: work/b21/test.sh, shots.sh (18 languages), captures of the original in work/b20/ref. Verified: editor and packaged Windows tests, APK signature, browser play in English, French and Japanese with a restart in between. Not checked: a real Android device, play by hand on Windows.

## Build 22

- **quiz.gd is Challenge the McDonald's**: course choice, dialog, countdown, ten questions, result. Order and texts from ecdp-rust (challenge.rs), all times and sounds from captures and the overlay's own calls: 64 frames per countdown number, START! 48, one letter every 3.3 frames, 1280 frames per question, O or X 19, then three blinks, FINISH! 100. Effects: 110 on the tenth question, 111 every 64 frames in the last 320, 118 next question, 119 right, 120 wrong.
- quiz.dat in each language, [course][50] = [question, picture or -1, right, wrong, wrong]. The answers are shuffled in the game. work/b22/lang/<code>.txt has a translation in the order of questions.txt, "/" separates nothing there: plain text, four fields with |.
- **Order of the text builders: work/b20/build_soc.py, work/b21/build_mgr.py, work/b22/build_quiz.py.** Art: work/b22/assets.py.
- Tools: work/b22/cast.js saves every emulator frame with its time, changes.py and regions.py read the timing out of it, find.py finds a sprite in a capture.
- Checks: test.sh, shots.sh (18 languages), web_steps.cjs. Verified: editor and packaged Windows tests, APK signature, a full round in the browser in English, French and Japanese. Not checked: a real Android device, play by hand on Windows.

## Build 23

- **film.gd** holds the opening (state opening), the film player of the SOC Guide (state film) and the figures and stars of the menus (menu_top, exercise_top, tile). The opening plays once per start of the program, on the first tap on Original, and any tap ends it. Our own choice: the original plays it at power-on, but our Home comes first.
- Times: logo 8+60+8 frames, 43 white frames, film out of the white in 16; music 4 with the film, fading at film picture 616, sound 122 at 680, the M below fades in at the start and out at the end. All changes go through white. Checked frame by frame against the supplied game (work/b22/cast.js).
- **Films**: films/adv.ogv and films/soc<page id>.ogv, 22 MB together (110 MB in the game file), 256x192 at 24 pictures a second, no sound track, as in the original. work/b23/extract.py takes them out of the supplied game, work/b23/films.sh converts them with the FFmpeg 9.0.2 already on this PC (it reads MODS and Mobiclip by itself; the filter does the YCgCo colours). Nothing was installed. data/salt.mods is not used by the original either. Godot cannot seek in Theora, only start again.
- **noises.gd** gives each step's sound effect, found by its hint, by "activity|hint" or by "picture|hint". main.gd: noise(step) at the end or the beginning of a step, bell(number, frames later) for one sound; several can sound at once. Numbers are from ecdp-rust. French Fries: FRIES in noises.gd and the calls in main.gd. Every step that earns points also has OK (8), FINISH! is 12.
- A wrong tap has no sound in the original's activities, only the hint. Lot & Lobby does have one (3).
- Menu taps use the original's numbers now: 1 open, 2 select, 3 back, 5 row of a list.
- Art: work/b23/assets.py. Words: build_film.py after build_quiz.py; film_titles.py after build_soc.py.
- run_tests checks the opening, opens and plays all 24 films, and that every hint in noises.gd belongs to a step. It also prints "never played" for a kitchen sound that no activity made; it prints none now, and leaves out 0x15, 0x2d, 0x2e, 0x49 and 0x4a on purpose.
- Size against Build 22: Windows 166 to 188 MB, Android 144 to 167 MB, browser 107 to 129 MB, all from the films.
- Verified: editor and packaged Windows tests, APK signature, browser play with films in English, French and Japanese, pictures in 18 languages. Not checked: a real Android device, the sounds by ear side by side with the original.

## Build 24

- **Hashbrowns is drawn live with the 3D props of the supplied game**, like French Fries in Build 19. hash3d.gd decides which prop is where, hash3d.dat holds the props, kitchen3d.gd is unchanged. Steps, points, hint costs and touch areas are still in hash.gd. The backgrounds are those of French Fries (blank/k_*.png), plus k_bars.png: the rack's front bars, drawn over the sleeves.
- A step goes on as soon as the prop is where it belongs, without lifting the finger; lifting still works. The tongs stay in the hand from picking up to filling, and the basket from draining to the table.
- Timings from the original: each of the eight patties takes 15 frames to drop in, tipping takes 120 frames.
- noises.gd: one sound as each patty lands (it had six in the first second), and the basket's closing sound only once it is full, not again after draining. Both from hash.rs.
- Edit hash3d.gd in outputs/source now. work/hash3d has the tools, traps and measurements; its hook.py, sync.sh and add/ were for the joining and are done.
- Not like the original: the pink ring on touching and the four arrows on a held prop are missing, as in French Fries. Our touch areas differ in size at the tip, sleeve, box and rack, so some steps go on a few frames earlier or later.
- Checks: work/b24/test.sh, node work/hash3d/web_hash.cjs en work/b24/stage, node work/b24/web_fries.cjs en (work/b24/opening.cjs takes any play script past the opening film). work/build24.sh exports; copying the .godot folders of the last build into work/b24/copies first cut the export to about 5 minutes.
- Verified: editor and packaged Windows tests, with Hashbrowns played with touches that are never lifted at the goal; the staged web build to 100 in Hashbrowns (English and Japanese) and French Fries (English), 60 frames a second in Edge; 19 filmed parts of the supplied game beside ours; APK signature. Not checked: a real Android device, playing the Windows build by hand, the sounds by ear, the other languages by eye.

## Build 26

- Only wording: all 942 page and Advice texts of the SOC Guide in French and Japanese. No code changed.
- Source: work/b26/text/titles.txt (English|French|Japanese headlines), fr*.txt and ja*.txt ("number text": | begins a new point, \ a plain new line, a leading - leaves the square out, =n takes the text of n). work/b23/todo.txt has the numbers with the English texts.
- After a change run, in this order: work/b26/build_pages.py, work/b20/build_soc.py, work/b21/build_mgr.py, work/b22/build_quiz.py, work/b23/build_film.py, work/b23/film_titles.py, work/b25/words.py. For another language, add it to the loop in build_pages.py and a column to titles.txt.
- Metric units only: °F, ounces and inches of the English texts are left out. Where the English has slips, the translation follows the sense: "1/14th patties" are 4:1 patties, and "remove the eggs" in Canadian Bacon is the bacon.
- Written by Claude, not the original Japanese wording (the supplied game file has only English), and not checked by native readers.
- work/b26/look.sh measures all pages and Advices (none smaller than 23 of 24) and draws a selection.
- Verified: editor and packaged Windows tests, the SOC Guide in the browser build in French and Japanese, APK signature. Not checked: a real Android device.

## Build 27

- Only wording: the English of Challenge the McDonald's and Self Check (words cut in the middle, misspellings), and "tranfser" and "autmatically" in the SOC Guide. No code changed.
- The corrections are in work/b22/slips.py (both quizzes; used by work/b22/assets.py and work/b18/build_check.py) and at the end of work/b20/assets.py (SOC Guide). Add new ones there. The SOC Guide's English texts are the keys of the other languages' soc.dat: change them there too.
- All 220 quiz questions were proofread in English, French and Japanese and drawn in English.
- Tools: work/build27.sh, work/b27/test.sh, node work/web.cjs b27 en work/b27/web_steps.cjs (a round of the Challenge, past the opening film; the b22 steps are older than that film). Three exports at once can log "Cannot remove packtmp" at the end: harmless, the files were checked.
- Verified: editor and packaged Windows tests, the corrected texts inside all three builds, a round of the Challenge in the browser build in English, APK signed with the same key as Build 26. Not checked: a real Android device, playing the Windows build by hand.

## After Build 27, not exported yet: Challenge questions and film titles in 15 languages

- Only wording: all 100 questions of Challenge the McDonald's (work/b22/lang/<code>.txt, then build_quiz.py) and the titles of the 24 films (W in work/b23/film_titles.py) in zh, zh-TW, hi, es, ar, bn, pt, ru, ur, id, de, ko, it, tr and pl. No game code changed. Written by Claude, not checked by native readers.
- The four word scripts were run in this order: build_quiz.py, build_film.py, film_titles.py, work/b25/words.py. strings.dat came out unchanged.
- Arabic and Urdu: temperatures, percentages and ounces stand between invisible signs (U+2066, U+2069), and a Latin word or such a number has U+200F before it. Without that, a line that begins with one runs in the wrong direction. Do the same in new texts.
- work/b28/check.py compares every language with the English: nothing left in English, three different answers, the same numbers. It lists answers spelled as in English (names, Happy Meal, Made For You and the like); the five NUMBERS lines it prints are right.
- work/b28/shots.sh draws all 100 questions and all film titles of each language as contact sheets into work/b28/shots and prints what does not fit and the smallest lettering (none under 23 of 24). About 40 seconds for 15 languages.
- Verified: editor tests; all questions and titles measured in the 15 languages; looked at: the photo questions and titles in all 15, and all 100 questions in Arabic, Urdu, Hindi and Bengali. Not checked: exported builds, a browser round.

## After Build 27, not exported yet: SOC Guide pages in Spanish, Portuguese and Italian

- Only wording: all 942 page and Advice texts in es, pt and it. No game code changed. Source: work/b26/text/es*.txt, pt*.txt and it*.txt, in the format of fr*.txt (es9, pt9 and it9 hold the =n lines). titles.txt is now English|French|Japanese|Spanish|Portuguese|Italian; new languages go at the end.
- Metric only, as in French and Japanese. Written by Claude, not checked by native readers.
- build_pages.py puts a no-break space between a number and its unit (s, min, g, cm and so on) in es, pt and it, so a line never begins with the unit. French and Japanese were left as they were.
- The word scripts were run in the order given under Build 26. They can write the other languages' soc.dat with the lines in another order and the same content; those files were put back, so only es, pt and it differ.
- `sh work/b26/look.sh es pt it` measures and draws only the named languages; without names it does all five.
- Verified: editor tests; all pages and Advices measured in the three languages (all at the full size, 24); a script found none still in English; work/b28/check.py clean; about 60 pages and Advices of each language looked at. Not checked: exported builds, a browser round.

## Rule for new Modern games and activities: translate last

Agreed with the user on 2026-12-25.

1. Build it in English only and let the user play it.
2. Tweak it until the user is happy with it.
3. Then translate all its text into the other 17 languages in one go, before the build counts as finished.

- While it is being built, the tests should only list missing Modern text, not fail on it. Built with Personal Pizza: `drafts` in main.gd names the activities still being tweaked, and the tests print "NOT TRANSLATED YET".
- For a finished build empty `drafts`, so missing text fails the tests again (try it early with `FINAL=--final sh work/b29/test.sh`). work/release.sh refuses a build with drafts. Never release with untranslated text.
- Original is always strict: its new or changed text is translated at once.
- McFlurry and Shaker Fries are already translated. If their wording changes, redo only those lines in work/b28/remake/words.py.

## Build 28

- Asked for by the user on 2026-12-25: new games for the remake, from MENU-RESEARCH.md, a McFlurry one among them, in the original's graphics. **They confirmed that new things go into Modern only and Original stays true to the DS game.** Original's files are untouched; main.gd only got hooks (remakes, state "modern" for the menu, "pickup" for the old exercise).
- **shift.gd** is the base for Modern activities: cards, three customers (the first is a free lesson), the trainer with the order, sliding stations, mistakes, help after five idle seconds (2 points), serving. **flurry.gd** and **shaker.gd** hold the steps, touches, drawing and their own tests; **modern.gd** is the menu. For a new activity: copy the shape of shaker.gd, add it to LIST in modern.gd and to remakes, drafts, kitchens and songs in main.gd, the back table there, and make an r_small_ icon.
- Art: work/b28/remake/assets.py edits copies of DS stations (drinks station, prep table, drive-thru bag) and draws the machines, spoons, scoops, packets and icons at DS size into outputs/source/en/r_*.png. The cartons of Shaker Fries are the DS's 3D props from fries3d.dat. The cup is drawn by code.
- Facts from the research: 2 or 3 shots, 6 seconds of blending up and down, the 1990s spoon against today's metal mixer and wooden spoon, the machine that is cleaning. Ours: points, flavours, gestures, and the crew shaking the bag instead of the customer.
- Records are in practice.cfg under flurry and shaker, apart from the crew records of Original. The spoon choice is settings/classic_spoon.
- Words: work/b28/remake/words.py, run last of the word scripts. By Claude, not checked by native readers.
- Tools: work/build28.sh, work/b28/test.sh, `sh work/b28/remake/look.sh [language ...]` (pictures of every step, and text that is missing or does not fit; 18 languages in about 45 seconds).

- Also in this build: the wording listed below as "After Build 27, not exported yet".
- Verified: editor and packaged Windows tests, 18 languages without text problems, the first order of both activities played in the browser build with real pointer input (work/b28/web_steps.cjs), APK signature. Not checked: a real Android device, the Windows build by hand, sounds by ear (they were chosen by number).

## Build 29: Personal Pizza

- Asked for by the user on 2026-12-25, and translated the same day at the user's word. `drafts` is empty and the version in export_presets.cfg is 29. Moved into outputs and archived as archive/Build29 on 2026-12-26, at the user's word. Not checked: a real Android device, sounds by ear. The final web export starts in a browser without errors. **Web version on other devices:** the user asked for it on 2026-12-26; privately with Tailscale Serve from outputs/web, port 8447 (8443 to 8446 and 443 belong to other games). The user runs the command in an administrator terminal. Not an artifact: index.pck is 92 MB, over the limit.
- Words: work/b29/pizza/words.py, 33 texts in 17 languages, run last of all word scripts. It also changes "Put it on the tray" in fr, de, es, it and ar to name the order, because "it" had the wrong gender for the bag and the box. By Claude, not checked by native readers.
- **The box and the cheese follow photos** (the first draft did not, and had a red box). The user sent another photo (open box with a Canadian cheese pizza, and the lid) and said this is what it looked like: smooth pale cheese with brown blisters, sauce showing at the edge, four slices, printing on the sides of the lid. The bake time stays 5:30; the user does not know the real one. Links and what they show: MENU-RESEARCH.md, "McPizza". Drawn by us after the photos, nothing copied. No photo of the oven or the kitchen was found, so the oven is still ours. If an export crashes while importing into a new copy (it did once, for Web, at the fonts), mirror outputs/source/.godot into that copy and run it again.
- `python work/b29/pizza/langs.py` makes a sheet of the same steps in several languages.
- **pizza.gd**, on the base shift.gd: crust on the pan, sauce, cheese, toppings on their marks, oven with 5:30 on the timer, Fast Forward, two cuts, box, tray. First order Pepperoni, then two of Cheese, Sausage, Deluxe, Ham & Pineapple.
- Facts from MENU-RESEARCH.md: the early version assembled in the store, the toppings, under 6 minutes, four slices, small square box. **Ours, as nothing was found:** number of pieces, exactly 5:30, look of the oven and its window, gestures, points. The research has both a quick oven with hot air (US) and a belt oven (Canada); ours is both in one. Left out: family size and "please park" at the Drive-Thru.
- Mistakes: wrong topping 5, wrong order of sauce, cheese and toppings 4, letting go before the crust is covered 3 (85 % is enough, and what is spread stays), off the cutting line 4, stopping halfway 3, help 2.
- The pizza is painted pixel by pixel by the game (shade and paint), so it always shows what the player did. Other art: work/b29/pizza/assets.py, all our own drawing except the DS's Fast Forward button.
- The menu of Modern now has four rows, closer together, with smaller icons (r_small_*.png, also made by that script).
- Tools: work/b29/test.sh, `sh work/b29/pizza/look.sh` (pictures of every step), work/b29/pizza/wall.py, `sh work/build29.sh [Web] [Windows] [Android]`. work/b29/patch_main.py is already applied.

## Build 30: McRib, Hotcakes, Happy Meal, Drive-Thru Rush

- Asked for by the user on 2026-12-26, with deep research for each. Built at the same time in four chats and merged into outputs/source the same day. **Translated in Build 33.**
- **mcrib.gd, hotcakes.gd, happy.gd, rush.gd**, on shift.gd. How each plays, points, fact against invention, files and what is unchecked: work/b30/NAME/NOTES.md. Sources: work/b30/NAME/RESEARCH.md.
- Drive-Thru Rush uses McFlurry, Shaker Fries and Personal Pizza, and draws with the code of McFlurry and Personal Pizza: after changing those run `sh work/b30/rush/check.sh`. How to add McRib, Hotcakes and Happy Meal to it is in its NOTES.md.
- Modern's menu has two pages now, four rows each (sheet, PREV and NEXT in modern.gd). The hooks came from work/b30/patch.py, already applied.
- Fixed: the McFlurry test failed about one time in four, because it relied on which machine head the run before had used. Only the test was wrong.
- Tools: work/b30/test.sh (whole project), `sh work/b30/sync.sh NAME pull|test|push` (a separate copy for each activity, for several chats at once: each changes only NAME's own files), work/b30/NAME/look.sh (pictures of every step), work/b30/menu.gd (the menu).
- Verified: editor tests on the merged project, four times; pictures of the steps. Not checked: played by hand or on a touch screen, sounds by ear, exported builds.

### Second batch: Chicken McNuggets, Drinks & Coffee, Donuts

- Asked for by the user on 2026-12-26, one chat for each. The hooks are in main.gd and modern.gd (work/b31/patch.py, already applied); until a chat pushes its file, the activity is a "Coming soon" card.
- `sh work/b31/sync.sh NAME pull|test|push` with NAME nuggets, drinks or donuts; `sh work/b31/test.sh` tests the whole project. Notes and sources: work/b31/NAME/. Modern's menu has three pages now.

### Third batch: Snack Wraps, Apple Pies

- Asked for by the user on 2026-12-26, one chat for each. The hooks are in main.gd and modern.gd (work/b32/patch.py, already applied); until a chat pushes its file, the activity is a "Coming soon" card.
- `sh work/b32/sync.sh NAME pull|test|push` with NAME wraps or pies; `sh work/b32/test.sh` tests the whole project. Notes and sources: work/b32/NAME/. Modern's menu has four pages now.
- **Both pushed on 2026-12-26**, translated in Build 33. The whole-project tests pass with both. Not checked: played by hand or on a phone, sounds by ear, exported builds.

## Build 33: everything translated (2026-12-26)

Asked for by the user on 2026-12-26. **No English may be left in any of the 18 languages**, and as far as known none is. Version 0.33 (code 33).

- The nine Modern activities McRib to Apple Pies: 447 phrases in 17 languages. `drafts` in main.gd is empty. Wording: work/b33/modern/<code>.txt in the order of work/b33/keys.json, written into strings.dat by work/b33/build_modern.py. **Run it last of all the word scripts.**
- SOC Guide: 942 page and Advice texts in the 12 languages that lacked them (de pl id tr ru ko zh zh-TW hi bn ar ur). Wording: work/b26/text/<code>1.txt (numbers 0 to 502) and <code>2.txt (503 to 984), same.txt for the shared =n lines, titles/<code>.txt for the 138 headlines. `python work/b26/build_pages.py [code ...]`, then the scripts named under "Build 26", then b28/remake/words.py, b29/pizza/words.py and b33/build_modern.py.
- build_soc.py rewrites soc.dat of all languages. In fr, ja, es, pt and it only the order changes: `git checkout` those five afterwards.
- zh-TW is made from zh: change zh1.txt, zh2.txt or titles/zh.txt, then run work/b33/zh_tw.py (characters by Windows, Taiwanese words from its own list; column and row are swapped).
- ar and ur are written without direction signs; rtl() in build_pages.py adds them. wrapped() in main.gd starts every further line with a right-to-left mark, so a line beginning with HLZ does not turn round.
- Drinks & Coffee: DECAF and the cup sizes S, M, L are drawn by the game, not part of the picture.
- Checks: `sh work/b26/look.sh <codes>` measures every SOC page; `python work/b33/look.py [--shots] [--only mcrib,pies] [codes]` plays the nine activities (340 runs, about 2 minutes without pictures); `FINAL=--final sh work/b32/test.sh 110` is the strict test.
- Written by Claude, **not checked by native readers**. Exports: `FAST=<folder on C:> sh work/build33.sh`, about 5 minutes. It copies the asset cache along and works on the SSD; on D: (a hard drive), without the cache, it was still importing after 10 minutes. The exe passes the strict test; the APK was checked for version and signing key, not played on a device. The pictures of the README on GitHub are in docs/.

## To do: graphics quality setting, Original or Remastered (asked for by the user, 2026-12-26)

For the remastered game: a **Graphics quality** option that switches between **Original** and **Remastered**. Not started.

- Remastered: the better graphics (see "Ideas for the remastered / remake variant").
- Original: also needs a simpler, lower-quality version of the graphics we make ourselves, so they match the look of the DS game. Any new remastered art therefore needs a matching Original version.

## What the replica still lacks

In the agreed order. Steps that edit main.gd go one at a time, one per chat. ecdp-rust has all of them, see the files named.

1. ~~SOC Guide~~: done in Build 20, except the page translations in 12 languages.
2. ~~MGR Mode~~: done in Build 21.
3. ~~Challenge the McDonald's~~: done in Build 22.
4. ~~Opening logos, opening film and 24 SOC films~~: done in Build 23.
5. ~~Sound effects in the activities, and the moving figures and stars of the menus~~: done in Build 23.
6. Kitchens in real 3D instead of still pictures: 15 left. French Fries (Build 19) and Hashbrowns (Build 24) are done. See work/blender/station/README.md and work/hash3d/README.md.

Also open: native readers for the wording (work/b4/words.py, work/b16/lang, work/b17/words.py, work/b18/lang), and a real Android device.

## Small fixes to do

- Older Urdu texts (52 lines, and 3 in Arabic) begin with Latin letters without U+200F and probably run in the wrong direction, for example "M بیگ". Found 2026-12-25 by counting, not looked at on screen. See "After Build 27" for the cure; the sources are in work/b16, b18, b20 and later lang or words files.

- ~~Quiz typos in Challenge the McDonald's and Self Check~~ (reported and fixed 2026-12-25, in Build 27). The game's own English text cuts lines in the middle of words and has misspellings. All 220 English questions were proofread. The corrections are in work/b22/slips.py, which work/b22/assets.py and work/b18/build_check.py also apply; add new ones there. Full-width digits in Self Check became normal ones, and "1/10 patty" became 10:1. French and Japanese were read and needed nothing.
- Seen, not changed: Self Check, Breakfast Meat question 9 has wrong °F values in the wrong answers (85°C is 185°F, 93°C is 199°F, 60°C is 140°F).

## Ideas for the remastered / remake variant (user's notes, 2026-12-24)

Possibilities for later, not agreed scope and not part of the milestones above. Do not start on them without the user asking.

- Better graphics. See "To do: graphics quality setting" above.
- Menu items the original lacks, modern and old: Grinch shaker fries, modern McFlurries, McDonald's donuts, 1990s McDonald's pizza. Facts, crew steps and sources are in MENU-RESEARCH.md.
- Modern serving items such as wooden spoons and paper straws.
- Maybe anime cutscenes, in the spirit of the 2016 "Join the Crew" (Crew ni Narō) recruitment drive.
- Remastered soundtracks: new versions of the original music, or fan remasters shared free on YouTube. For each fan track, record the maker, link and licence or permission before adding it; free to listen to is not the same as free to reuse.
- Main menu theme: an orchestral remake with a male choir, as an optional theme the player can choose (added 2026-12-25). The original is song 4 in main.gd, also used on the title, eCDP Exercise and the Self Check questions.

The user prefers concrete implementation and tested builds. Report remaining gaps plainly, keep the working release recoverable, and do not treat a research note as a request to stop.
