# eCDP: Second Shift for the Nintendo DS

Modern as its own DS game, in C++ (BlocksDS). Every activity is a port of the Godot file of the same name in `outputs/source`.

| | |
|---|---|
| `include/eng.h`, `source/eng.cpp` | drawing, text, sound, screens. Same names as main.gd |
| `include/shift.h`, `source/shift.cpp` | the shift of three customers (shift.gd) |
| `source/NAME.cpp` | one activity. `include/pizza.h` is the pattern |
| `source/menu.cpp` | the menu and Pickup |
| `tools/convert.py` | pictures, fonts and sounds from `outputs/source` into `nitro/` |
| `art/` | pictures made for the DS only, at twice the DS size (put them here, run `convert.py t`) |

Tools on this PC: BlocksDS in WSL (`/opt/wonderful`), DeSmuME for Python in `~/.dstools`.

## Commands (Git Bash, from the project's root)

- `sh ds/pc.sh NAME test`: the activity's own tests on the PC, in seconds, with memory checks on.
- `sh ds/pc.sh NAME shots`: a sheet with a picture of every step, `ds/shots/NAME.png`. 
- `sh ds/build.sh NAME`: a DS ROM with only that activity, `ds/out/NAME.nds`. Without a name: the whole game.
- `sh ds/build.sh autotest`, then `python ds/tools/autotest.py`: every activity runs its own tests on the emulated DS; the results are in `ds/shots/autotest.png`.
- `sh ds/tools/emu.sh NAME wait 120 tap 150 100 shot ...`: plays that ROM in the emulator, see tools/emu.py. Places are DS pixels of the lower screen. `new pictures` of 60 frames shows the speed; 30 is the aim, 20 the least.

## Porting an activity

1. Read `include/eng.h`, `include/shift.h`, `include/pizza.h` (and pizza.gd beside it), then your NAME.gd. Put everything in one anonymous namespace (Personal Pizza, McFlurry and Shaker Fries: in `include/NAME.h`, in a namespace called NAME, because Drive-Thru Rush uses them too); end with `Activity*make_NAME(){return new Name;}`.
2. Port line by line: same rules, points, texts, places, sounds. English only. Port `test()` and add `shots()`, inside `#ifdef PC`.
3. `match step` becomes `if(step=="...")`. A Step holds string literals only. Lists that never change: `static const`.
4. Places in `g.draw_*` are those of the PC game (512 x 768), `pic`, `dot`, `pos`, `item` are DS pixels, as in GDScript.
5. Call `g.picture(name)` each time you draw; do not keep its pointer. Pictures you paint yourself are `Image` (DS pixels), a texture right away.
6. `goal(V2&at)` returns false for null. `deal()` fills your own list of three orders. The tests' `g.go("NAME")` restarts the same object.
7. In `draw()` change nothing: it can run twice for one picture. Everything drawn into the upper screen is only redrawn when it changes.

The DS: 67 MHz, **no floating point unit**, 4 MB of memory for everything. So no sin, sqrt or float division for each pixel: work it out once in `prepare()` and keep whole numbers, or paint only the part that changed. Some hundred float operations in each frame are fine. No `Image` bigger than it has to be, and free what is not needed.
