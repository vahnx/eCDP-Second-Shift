# One-time doc edit for Build 23. Already applied.
import sys;sys.path[:0]=['work/b21']
from docs import sub
if __name__=='__main__':
 sub('outputs/README.md',[('Native practice 22','Native practice 23'),
('* Tap Original. Select','* The first time you tap Original after starting the game, the original\'s two logos and its opening film play. Tap anywhere, press Escape or Android Back to skip them.\n* Tap Original. Select'),
('The original\'s 24 films are not in yet: their Movie button says so.','Movie on 24 of the pages plays the original\'s training film: Play and Pause on the right, Back to Top on the left, and Back returns to the page. The films have no sound of their own, as in the original.'),
('* The original music plays on','* The activities have the original\'s sound effects: OK for every step, the kitchen\'s own noises and timers, and FINISH!.\n* The original music plays on'),
('Godot is MIT licensed.','The films were converted once from the supplied game to Ogg Theora with FFmpeg (GPL build with libtheora, https://ffmpeg.org), which is not part of this build. Godot plays them with its own Theora decoder.\n\nGodot is MIT licensed.')])
 sub('HANDOFF.md',[('Continue from Build 22','Continue from Build 23'),('- **Build 22 has the quiz','- **Build 23 has the logos, all films, the activities\' sound effects and the moving menus** (film.gd, noises.gd): see "Build 23".\n- **Build 22 has the quiz'),
('## Texts still in English','''## Build 23

- **film.gd** holds the opening (state opening), the film player of the SOC Guide (state film) and the figures and stars of the menus (menu_top, exercise_top, tile). The opening plays once per start of the program, on the first tap on Original, and any tap ends it. Our own choice: the original plays it at power-on, but our Home comes first.
- Times: logo 8+60+8 frames, 43 white frames, film out of the white in 16; music 4 with the film, fading at film picture 616, sound 122 at 680, the M below fades in at the start and out at the end. All changes go through white. Checked frame by frame against the supplied game (work/b22/cast.js).
- **Films**: films/adv.ogv and films/soc<page id>.ogv, 22 MB together (110 MB in the game file), 256x192 at 24 pictures a second, no sound track, as in the original. work/b23/extract.py takes them out of the supplied game, work/b23/films.sh converts them with the FFmpeg 9.0.2 already on this PC (it reads MODS and Mobiclip by itself; the filter does the YCgCo colours). Nothing was installed. data/salt.mods is not used by the original either. Godot cannot seek in Theora, only start again.
- **noises.gd** gives each step's sound effect, found by its hint, by "activity|hint" or by "picture|hint". main.gd: noise(step) at the end or the beginning of a step, bell(number, frames later) for one sound; several can sound at once. Numbers are from ecdp-rust. French Fries: FRIES in noises.gd and the calls in main.gd. Every step that earns points also has OK (8), FINISH! is 12.
- A wrong tap has no sound in the original\'s activities, only the hint. Lot & Lobby does have one (3).
- Menu taps use the original\'s numbers now: 1 open, 2 select, 3 back, 5 row of a list.
- Art: work/b23/assets.py. Words: build_film.py after build_quiz.py; film_titles.py after build_soc.py.
- run_tests checks the opening, opens and plays all 24 films, and that every sound in noises.gd belongs to a step and was played.
- Verified: editor and packaged Windows tests, APK signature, browser play with films in English, French and Japanese, pictures in 18 languages. Not checked: a real Android device, the sounds by ear side by side with the original.

## Texts still in English'''),
('4. Opening logos, opening film and 24 SOC films (boot.rs, movie.rs).','4. ~~Opening logos, opening film and 24 SOC films~~: done in Build 23.'),
('5. Sound effects in the other eighteen activities (FINISH!, misses, timers), and the moving figures and stars of the menus.','5. ~~Sound effects in the activities, and the moving figures and stars of the menus~~: done in Build 23.'),
('except its films (4) and page translations','except the page translations'),
('- The 100 questions of','- The titles of the 24 films in the 15 languages other than English, French and Japanese.\n- The 100 questions of')])
