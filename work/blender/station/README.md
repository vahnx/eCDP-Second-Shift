# French Fries with the original's 3D props, live

The whole station, made on 2026-12-25 after the Blender test in the folder above. With the user's agreement ("do whatever
makes most sense") our own reader takes the props from the supplied game file, as Build 17 did for menu pictures. So shapes, textures
and movements are the original's, not modelled by eye. Players need no ROM. The exported file is original artwork: keep the repository private.

**Joined to the game in Build 19.** Edit `outputs/source/fries3d.gd` and `kitchen3d.gd` from now on; `add/`, `hook.py` and `sync.sh` are the way it was joined to Build 18.

## Files

- `g3d.py`: our reader for the DS 3D files (models, textures, joint movements, visibility). `list.py NAME_l` shows what a file holds.
- `export.py ope_flypotato r add/fries3d.dat`: packs one kitchen's props into one file for the game (0.7 MB). Run from the project root. Use the `r` files: our layout is the mirrored one.
- `add/`: everything new for the game.
  - `kitchen3d.gd`: draws the props of any kitchen at DS size, without perspective. Nothing in it is about fries.
  - `fries3d.gd`: the fries station: which prop is where in each step. Steps, points and touch areas stay in main.gd.
  - `fries3d.dat`, `blank/k_*.png`: props, the three empty kitchens, small sprites (salt, drops, bubbles).
- `hook.py main.gd`: puts the calls into main.gd and stops if a line it needs has changed.
- `sync.sh`: fresh private copy of outputs/source in `game/`, hooked. `test.sh`, `look.sh`, `films.sh`, `build.sh [Web] [Android] [Windows]`, `web_fries.cjs LANG [slowdown]` all use that copy.

## What changed in how it plays

- As in the original, a step goes on as soon as the prop reaches its goal, without waiting for the finger to lift. Letting go there still works.
- The bag pours when it reaches the next basket in order, and can then move on without lifting the finger. Dropping it on any other basket still works.
- Points and penalties are untouched.

## Checks

- `look.sh`: every step beside the stills, and a search for the best whole-pixel place of every prop. All sit within one pixel, except basket places that depend on where the finger was in the still.
- `films.sh`: the filmed pen movements (cap/salt, stir, carton, fillbag, lift, tip) replayed frame for frame.

## Traps

- The DS replaces the root node's own place, turn and size with the ones the kitchen gives.
- Shine uses half of (light + view) without making it length 1. Otherwise the steel is far too bright.
- A model without lights shows its full colour (the salt arches).
- Visibility must be off (show = -1) for a full carton: the filling movement ends without its fries.
- A step can start again without its name changing (carton 1, 2, 3 are all "bag"). Watch the carton number too.
- The scoop is held still in the hand: only its first frame of movement 1 is used.

## The next kitchens

Export with `export.py` (hashpotato, egg, englishmuffin, canadianbacon, fishpotion, grillproduct, assembleday, assembledayqp, assemblebf_em),
write one small view like `fries3d.gd` with the places from ecdp-rust's notes, then fit with a copy of `look3d.gd`. No modelling needed.
