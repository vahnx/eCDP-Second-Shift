# eCDP Remastered · Continue from Build 16

**Renamed from Stack Shift on 2026-12-24, at the user's request.** The builds are now eCDP-Remastered.exe, eCDP-Remastered.apk and eCDP-Remastered-source.zip. archive\ and the scripts for older builds keep the old name. The Android ID stays org.stackshift.practice, so updates install over the existing app. Scores on the PC are kept in a folder named after the game.

## Start here

**Read RUST-REFERENCE.md next.** Since 2026-12-24 ecdp-rust is the main reference for steps, points, hint costs, touch areas and timings: look them up there instead of measuring. Take facts only, never code.

Work in D:\Work\CheesyFrog Technologies\Projects\Games\eCDP-PC. The active Godot 4.4.1 project is **outputs\source\project.godot**. Edit it in place. The user was concerned about losing progress. Continue the existing implementation. Keep the working releases, sibling localization work and original material intact. No publishing, external uploads, emulator installation or emulation in the product. The player must never need a ROM or save. The target is an independent native reconstruction for Windows and Android with HTML export. Preserve Original, Modern and Sound Test. Keep all language assets replaceable.

Read outputs\README.md for controls and scope. Read outputs\source\main.gd, audio.gd, project.godot and export_presets.cfg. The source folder is the authority. The old Codex workspace contains Build 01 and tools. The ecdp-rust subdirectory is someone else's project, used as reference only. The root is a Git repository since Build 09, pushed at the user's request to the private GitHub repository vahnx/eCDP-Remastered. Keep it private: it holds original game artwork and sound. Builds, archives, snapshots and ecdp-rust are left out by .gitignore. Archive copies are still made for every build.

## Current state

- Original opens the translated main menu. Tap eCDP Exercise twice, Self Study twice, French Fries twice, then check five cards and start. Other menu entries are mostly still art. Self Check runs a separate 10-question fries quiz. My History shows locally saved completions and best scores. No original crew login, progression or DS save import.
- French Fries and Hashbrowns are playable from the Self Study list to FINISH!, Your Score, Try Again (procedure cards) and Finish (eCDP Exercise). Fries lives in main.gd. Hashbrowns is a data table of steps in **hash.gd**; new activities can follow that pattern. Fries controls changed from Build 02: stir four times ending at the top, shake each carton ten times, fast-forward runs 60 clock seconds a second.
- main.gd earn(), fault() and final_score() hold the shared scoring. My History keeps runs and best score for both activities.
- **Build 15 added the original's music.** songs in main.gd holds the song for each screen: 4 on the title, main menu, eCDP Exercise and Self Check; 9 in My History and Self Study, which French Fries keeps; 2 in the SOC Guide; 3 in Eggs, English Muffins, Lot & Lobby, Front Counter and Drive-Thru; 10 in the burgers and Egg McMuffin. The other activities have none, as in the original. Sources: ecdp-rust Docs (RE_NOTES "Sound", SELFSTUDY_RE) and scenes/selfstudy/mod.rs. The numbers are those of archive 1 in our Sound Test, and every song loops to its first note (checked in the supplied game). tunes is a second audio.gd player, so effects do not cut the music. Give a new activity an entry in songs. Ours: Modern is silent, and music through FINISH! and Your Score carries on because the notes name no change there, except Front Counter, which goes silent.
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
- Modern has a five-order pickup game with six invented menu choices. Sound Test uses two supplied banks, 20 music entries and 246 effects across the banks, with approximate event/sample playback. In-game sounds are sparse. No new music is needed.
- Node2D draws at 512 × 768, two stacked screens. The menus and stations rely on captured English frames and cropped regions, with native GDScript input, game state, timing and some animations. This is a partial reconstruction. Static highlights, rough sprite cutouts and approximated gesture thresholds remain. No claim of frame-accurate behavior. The quiz treats the first stored answer as correct before shuffling.
- main.gd contains go, press, move_pointer, release, _process, _draw, draw_station, draw_finish and run_tests. History is a ConfigFile at user://practice.cfg. Tests use separate storage. Main input uses mouse events, relying on Godot touch emulation. audio.gd reads events.dat and samples.dat. en\quiz.dat is UTF-8 JSON. The language button on Home opens a list of 18 (see "Eighteen languages"); en, fr and ja have their own pictures. Matching PNGs, strings.dat, quiz.dat and an optional font.ttf live under each locale with English fallback. Use scene() for station pictures so their labels are drawn, and filled() for text with numbers in it. New text needs an entry in work/b4/words.py (fr, ja) and in work/b16 (the other 15), or the tests fail.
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

- $old\outputs\Build02 holds the preserved EXE, APK, web folder, source ZIP, README and license. $old\outputs\source is the older Build 01. Do not edit either. Build 16 (18 languages) in the current D: outputs folder is the working copy, archived in archive\Build16, with its source in archive\Build16-source; it was exported by work/build16.sh. Build 15 (music and loading screen) is in archive\Build15, with its source in archive\Build15-source; it was exported by work/splash/build.sh. Build 14 is in archive\Build14 with its source in archive\Build14-source, and under the new name in archive\Build14-renamed. Builds 13, 12, 11 and 10 are archived the same way. archive\Build10 and archive\Build10-source hold the build before it. archive\Build09 holds the build before it (source in its ZIP and in Git). archive\Build08 and archive\Build08-source hold the build before it. archive\Build07 and archive\Build07-source hold the build before it. archive\Build06-source is the source before Lot & Lobby. Build 03 is in archive\Build03, and its source with the untouched original pictures is in archive\Build03-source-before-languages, which work/b4 reads. Keep both. Archive each new verified build separately before the next export.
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

- work/b4/words.py holds all wording. work/b4/translate.py removes the old words and writes the pictures, strings.dat and quiz.dat. It is safe to rerun and stops if a text cannot fit. **It overwrites the station pictures in outputs/source/en**, so put changes to that art in the script or its input. Do not rerun work/b3/assets.py, which would bring the old words back.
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
- work/b16: base.py (the numbered list of 412 phrases), lang/<code>.txt (the wording, one phrase a line), build_lang.py (makes strings.dat and quiz.dat), blank.py (makes the wordless pictures and art.dat), shots.sh and sheet.py (screenshots and contact sheets; shots.gd takes the word menus for the menus only), web_lang.cjs, web_table.cjs and web_service.cjs (browser; any language code). patch.py was a one time change and is already applied.
- Verified: editor and packaged Windows tests; all 2026 screens in each of 18 languages with no missing or overflowing text; in the staged web build, device language (German), picking Arabic and reloading, Cheeseburger 100 in Arabic and Front Counter 100 in Korean; APK signed with the same key as Build 15. Not verified: an Android device, the other activities played by hand in the new languages, or review by native readers. The wording was written by Claude.

## Next milestones, suggested

All twenty Self Study activities are done. Do one of these per chat, one at a time, because they edit main.gd:

1. Wire more of the supplied sound effects into the other eighteen activities (FINISH!, misses, timers). They only have menu sounds now; Front Counter and Drive-Thru show how.
2. Have native readers check the wording: French and Japanese in work/b4/words.py, the other 15 in work/b16/lang.
3. Try the APK on a real Android device. No device has been connected for any build so far.

## Ideas for the remastered / remake variant (user's notes, 2026-12-24)

Possibilities for later, not agreed scope and not part of the milestones above. Do not start on them without the user asking.

- Better graphics.
- Menu items the original lacks, modern and old: Grinch shaker fries, modern McFlurries, McDonald's donuts, 1990s McDonald's pizza. Facts, crew steps and sources are in MENU-RESEARCH.md.
- Modern serving items such as wooden spoons and paper straws.
- Maybe anime cutscenes, in the spirit of the 2016 "Join the Crew" (Crew ni Narō) recruitment drive.
- Remastered soundtracks: new versions of the original music, or fan remasters shared free on YouTube. For each fan track, record the maker, link and licence or permission before adding it; free to listen to is not the same as free to reuse.

The user prefers concrete implementation and tested builds. Report remaining gaps plainly, keep the working release recoverable, and do not treat a research note as a request to stop.
