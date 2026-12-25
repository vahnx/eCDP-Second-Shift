# Blender test: the fries basket

> **Overtaken the same day:** the real station uses the original's own models, read from the supplied game file. See `station/README.md`.
> The advice to draw live still holds. The advice below to model props by hand does not.

Test of 2026-12-25: can the moving 3D parts of Self Study be rebuilt in Blender closely enough for all activities?
Tested on one stretch of French Fries: lift and drain, carry to the tray, tip, pour, turn back.

**Answer: yes, go ahead, by drawing the models live in Godot. Do not pre-render frames.**
Next step before all stations: finish French Fries in the real game and try it on a real Android phone.

- `out/comparison.png`: original, Blender and Godot side by side
- `out/comparison.mp4`: the same as a 13 second film (original, Blender, Godot), the pour once at full and once at quarter speed

## What the original really does

- **The kitchens are flat pictures.** Only the things you handle are 3D: basket, fries, bag, scoop, cartons, shaker. The backgrounds we have can stay.
- 17 activities use 3D props. Lot & Lobby, Front Counter and Drive-Thru use flat art (from ecdp-rust's notes), so they need none of this.
- The camera has no perspective: one screen is 24 x 18 units, 256 x 192 pixels, looking straight ahead.
- The basket leans 7 degrees and turns about 16 degrees while it crosses the screen (x / 16 - 8 in this kitchen). Our cutouts cannot do that.
- While draining, the basket follows the finger only sideways.
- The pour is a fixed animation of about 1.6 seconds that starts at the tray, whatever the finger does.
- The oil drops, pink ring and hint marks are flat sprites.

## How close it is

The basket's shape was calculated from corner points in four original pictures (1.0 pixel average error, in DS pixels).
Its motion was then followed by script through 142 filmed pictures, every single frame of the pour.

| Part | Pictures | Same outline as the original | Colour difference (of 255, blurred) |
|---|---|---|---|
| Drain, Blender | 42 | 74% | 21 |
| Carry, Blender | 13 | 80% | 19 |
| Pour, Blender | 81 | 68% (lowest 48%) | 19 |
| Carry, live in Godot, DS size | 13 | 80% | 19 |
| Pour, live in Godot, DS size | 81 | 68% (lowest 51%) | 19 |

"Same outline" compares single DS pixels, so every wire of the mesh that is one pixel off counts against it. Use the pictures to judge, the numbers to compare versions.
Pictures with the pink ring over the basket were left out (first 4 frames of the pour, first 20 of the drain).

### Differences you can still see

- Falling fries: the original drops them as one thick clump; ours scatter more. Weakest between frames 8 and 24.
- The heap has the right place and size, but ours is flatter, with less dark red between the fries.
- Fries in the basket are brighter and more even than the original's.
- The wire mesh has the right density but not the same speckles.
- The grip is slightly blockier.
- Not made: oil drops, the slide between stations, and the step into the tip before the first filmed frame.

At DS size (256 x 192, enlarged) it looks clearly closer to the original than at 2x size, which is sharper than the DS ever was.
Use DS size for Original mode.

## Pre-rendered or live

| | Pre-rendered frames | Live model in Godot |
|---|---|---|
| Closeness | the same | the same |
| Dragging | needs a set of pictures for every angle and every filling | follows the finger in the same frame; any angle |
| Size | 563 KB for this one pour, 8 MB of graphics memory | 213 KB for model, texture and pour; more movements add little |
| Changing a colour or shape | render everything again | export one file again |
| Risk | none on old phones | needs a check on a real phone |

Speed of the live version, one basket with 40 loose fries, 742 triangles, 42 extra draw calls:

- This PC (RTX 3060 Ti): 0.5 ms a frame, against 0.24 ms without it. Twelve baskets at once: 1.9 ms.
- Web build in Edge on this PC: 60 frames a second. With the processor slowed 6 times: still 60 with one basket, 59 with four, 38 to 53 with twelve in two runs. The graphics chip was not slowed, so this is not a phone test.
- **Android: not tested.** The load is small and I expect it to be fine, but that is an expectation.
- Cheap improvement: join the 40 fries into about 8 clumps. Fewer draw calls, and closer to how the original falls.

## Making it again

Blender 5.2.0 LTS is in `C:\Program Files\Blender Foundation\Blender 5.2`. It renders from the command line, about 0.1 s a picture after 15 s of start-up.
From `work/blender` in Git Bash:

    B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
    "$B" -b --factory-startup -P build.py -- all          # renders, out/basket.blend, out/basket.glb
    "$B" -b --factory-startup -P build.py -- render pour 0-42   # one part; run several at once to save time
    "$B" -b --factory-startup -P build.py -- glb
    python compare.py score            # also: score live, score live_ds
    python compare.py sheet; python compare.py clip       # need the renders, cap/ and the Godot pictures

Only needed for new measurements, in this order:

1. `tools/capture.sh`, from the project root: films the original (see the top of the file). It reads the checkpoints in work/b3 and writes only here.
2. `python tools/raw.py`: clean backgrounds and raw pictures.
3. `tools/fit.py`: shape from corner points, into fit.json. This and the next two run with Blender's own Python (`5.2/python/bin/python.exe`), which has numpy.
4. `tools/track.py a`, `b`, `c`, `d`: motion. Run the four at once; about a minute and a half.
5. `tools/merge.py`: motion.json, which build.py reads.

`godot_test/` is a separate small project, not part of the game. Copy `out/basket.glb` into it after a new export and import it once.
Started without options you can drag the basket and pour it with the mouse; `-- --ds` shows DS size; `--shots`, `--follow` and `--speed` are the tests.

Traps found:

- Blender must write the animation with ACTIVE_ACTIONS. With SCENE every object gets its own animation and Godot plays only one.
- The shader writes plain screen values and lights both sides of each face. Otherwise the steel is far too dark.
- Godot's importer can print `Parameter "t" is null` once when the glb is new. The result was fine.

## What the other stations need

- One model file per family, not per activity: fryer (fries, hashbrowns, fish), grill (four patties), egg cooker (eggs, bacon), muffin toaster, burger table (four burgers), Quarter Pounders, Egg McMuffin. Tray, tongs and turner can be shared.
- For each prop: a handful of pictures from different angles for the shape, and a film of each fixed animation. The capture, fit, track and compare scripts are reusable, but `fit.py` and `track.py` now know only a tapered box with a handle. Boxes and trays are a small change. Round or soft things (eggs, patties, wrapping paper) must be modelled by eye.
- In the game: one transparent SubViewport per screen, drawn between the kitchen picture and the front cutouts. main.gd draws everything in one `_draw`, so the view's texture goes in at the right moment there. Not tried yet.
- Things in front of a 3D prop must be cutouts or models themselves. Here the scoop is a cutout.
- Touch areas, points and timings stay as they are.

Only facts were taken from ecdp-rust. For this test no game file was opened for models or textures: shapes and colours were read from pictures, and the texture is painted by build.py. The comparison picture and film do show original art, so keep them private.
