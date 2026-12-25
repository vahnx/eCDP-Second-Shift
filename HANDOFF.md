# Stack Shift / eCDP · Continue from Build 08

## Start here

Work in D:\Work\CheesyFrog Technologies\Projects\Games\eCDP-PC. The active Godot 4.4.1 project is **outputs\source\project.godot**. Edit it in place. The user was concerned about losing progress. Continue the existing implementation. Keep the working releases, sibling localization work and original material intact. No publishing, external uploads, emulator installation or emulation in the product. The player must never need a ROM or save. The target is an independent native reconstruction for Windows and Android with HTML export. Preserve Original, Modern and Sound Test. Keep all language assets replaceable.

Read outputs\README.md for controls and scope. Read outputs\source\main.gd, audio.gd, project.godot and export_presets.cfg. The source folder is the authority. The old Codex workspace contains Build 01 and tools. The ecdp-rust subdirectory is an unrelated research checkout. The root has no Git history to fall back on.

## Current state

- Original opens the translated main menu. Tap eCDP Exercise twice, Self Study twice, French Fries twice, then check five cards and start. Other menu entries are mostly still art. Self Check runs a separate 10-question fries quiz. My History shows locally saved completions and best scores. No original crew login, progression or DS save import.
- French Fries and Hashbrowns are playable from the Self Study list to FINISH!, Your Score, Try Again (procedure cards) and Finish (eCDP Exercise). Fries lives in main.gd. Hashbrowns is a data table of steps in **hash.gd**; new activities can follow that pattern. Fries controls changed from Build 02: stir four times ending at the top, shake each carton ten times, fast-forward runs 60 clock seconds a second.
- main.gd earn(), fault() and final_score() hold the shared scoring. My History keeps runs and best score for both activities.
- **Build 08 made the Self Study list scroll and added English Muffins** (muf.gd). study_list in main.gd holds all 20 entries; give an entry a key there, plus choices, reviews, kitchens, stations and My History, to make it playable. The first five are.
- **Build 07 added Lot & Lobby** (lot.gd): 18 places to clean in three connected areas, and the SOC Guide chapter ①Cleaning Store with its Advice pages (state "guide"). 
- **Build 06 added Eggs** (egg.gd, a step table like hash.gd). kitchens in main.gd maps a state to its step table; add the next activity there, in reviews, stations, the study menu and My History.
- **Build 05 scores hints like the original.** hint_cost and carton_cost in main.gd and cost in hash.gd hold the prices. Misplacing things is free. A perfect fries run needs each carton filled and racked in one stroke.
- **Build 04 translated every picture.** English, French and Japanese were confirmed by the user on 2026-12-24, who also allowed copying wording from the stackshift-localization project (read only, never edit it). IMAGE-TEXT.md explains where each word lives and how to change it.
- Modern has a five-order pickup game with six invented menu choices. Sound Test uses two supplied banks, 20 music entries and 246 effects across the banks, with approximate event/sample playback. In-game sounds are sparse. No new music is needed.
- Node2D draws at 512 × 768, two stacked screens. The menus and stations rely on captured English frames and cropped regions, with native GDScript input, game state, timing and some animations. This is a partial reconstruction. Static highlights, rough sprite cutouts and approximated gesture thresholds remain. No claim of frame-accurate behavior. The quiz treats the first stored answer as correct before shuffling.
- main.gd contains go, press, move_pointer, release, _process, _draw, draw_station, draw_finish and run_tests. History is a ConfigFile at user://practice.cfg. Tests use separate storage. Main input uses mouse events, relying on Godot touch emulation. audio.gd reads events.dat and samples.dat. en\quiz.dat is UTF-8 JSON. Locale selector cycles en/fr/ja, all complete. Matching PNGs, strings.dat, quiz.dat and an optional font.ttf live under each locale with English fallback. Use scene() for station pictures so their labels are drawn, and filled() for text with numbers in it. New text needs an entry in work/b4/words.py or the tests fail.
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

- $old\outputs\Build02 holds the preserved EXE, APK, web folder, source ZIP, README and license. $old\outputs\source is the older Build 01. Do not edit either. Build 08 in the current D: outputs folder is the working copy, archived in archive\Build08. archive\Build07 and archive\Build07-source hold the build before it. archive\Build06-source is the source before Lot & Lobby. Build 03 is in archive\Build03, and its source with the untouched original pictures is in archive\Build03-source-before-languages, which work/b4 reads. Keep both. Archive each new verified build separately before the next export.
- $ref\outputs\Original.html is the playable original reference including the user's snapshot. Use locally only as a comparison tool. $ref\outputs\StackShift.html is the earlier launcher. $ref\outputs\StackShift contains the earlier web prototype, content.json, audio.json and site. $ref\work has parsing and testing scripts. $old\work has Godot portable editor, matching templates, local signing setup and earlier captures. Keep private keys and credentials out of code, logs and deliverables.
- Supplied game, translation and save are in C:\Users\fishf\Downloads\Kurutore eCDP (Japan) (Not for Resale) (T-En by KabanFriends v1.1.2) (i). Use an explicit trusted path only if needed. No need to open or copy them for normal builds. Rights to game content and translation have not been cleared for redistribution.
- ecdp-rust is Buck9874/ecdp-rust at reported commit 8550f32861b17b748f8ed83928aa6f380e8683bb. No published license was found. Read documentation for research leads only. Do not run, vendor or copy its code. Docs/SELFSTUDY_RE.md, Docs/RE_NOTES.md, Docs/RESUME.md and tools/selfstudy_scripts/ give leads on gestures, scoring and other activities. Claims of 20 passing games were not independently verified. Prefer direct observations of the supplied game. Avoid automatic ROM discovery or third-party extraction tools.

## Build and verify

~~~powershell
& $godot --headless --path outputs/source --import
& $godot --headless --path outputs/source -- --test
# After changes, update README and Android version code/name, then export from Git Bash:
# sh work/build8.sh   (all three into work/b8/stage)
node .\work\b8\web_fries_one.cjs fr   # en, fr or ja; expect 100
node .\work\b8\web_hash.cjs ja   # expect 100
node .\work\b8\web_egg.cjs en   # expect 100; add the word drop to expect 94
node .\work\b8\web_muf.cjs en   # expect 100; add the word drop to expect 90
node .\work\b8\web_lot.cjs en   # expect 100, takes about 3 minutes; add the word guide for the SOC Guide
~~~

The older work/build.ps1 and work/browser.cjs still match Build 02 controls. That build script writes outputs\StackShift.exe, StackShift.apk, web\index.html and companion files, then StackShift-source.zip. It uses the local portable Godot, Windows x64 and single-thread Web release exports, Android debug export, Microsoft JDK 17 and Android SDK build-tools 35.0.0. It overwrites the working release files. It checks the APK signature and starts the Windows executable headlessly. Check all three exit codes, logs and timestamps because native command failure may not stop PowerShell. Keep the signing setup local. Debug signing is for personal testing. Never install over an existing phone app or clear its data without authorization.

Expected source test output includes "PASS fries, hashbrowns, lot & lobby, eggs and muffins to 100, scrolling list, SOC guide, penalties, score screen, modern, sound, quiz, languages, history round trip". Inspect errors as well as the PASS line. Godot release assertions can be compiled out, so run editor tests too. Build 02 passed editor and packaged headless runs. APK signing verified, no Android runtime test. Web requires HTTP serving. browser.cjs uses locally installed Playwright Core and Edge, binds to loopback, plays touch taps plus mouse drags and saves work\test0.png through test16.png. Inspect the captures, as visual failures may still exit zero. Build 02 ended on test15 completion and test16 My History with one run. There was no full desktop interactive or audio fidelity test.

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

## Next milestones, suggested

Do one activity per chat, one at a time, because they all edit main.gd.

1. Next activity: Sausage Patty, the entry below English Muffins.
2. Wire more of the supplied sound effects into all five activities (FINISH!, misses, timers). Only menu taps have sound now.
3. Have a native reader check the French and Japanese in work/b4/words.py.
4. Try the APK on a real Android device. No device has been connected for any build so far.

The user prefers concrete implementation and tested builds. Report remaining gaps plainly, keep the working release recoverable, and do not treat a research note as a request to stop.
