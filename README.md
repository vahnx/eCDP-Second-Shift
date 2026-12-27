# eCDP: Second Shift

Original game built in. The new modern version also includes: McFlurry, Shaker Fries, Personal Pizza, McRib, Hotcakes, Happy Meal, Chicken McNuggets, Drinks & Coffee, Li’l Donuts, Snack Wraps, and Apple Pies!

An unofficial fan project for Windows, Android and Nintendo DS. The Windows and Android versions are in 18 languages; the translations have not been checked by native readers. The Nintendo DS version has the modern game only, in English.

## Trailer

[![Watch the trailer on YouTube](docs/trailer.jpg)](https://www.youtube.com/watch?v=qkg99yaAFco)

## Screenshots

| Original: grill | Original: Filet-O-Fish | Modern: Personal Pizza | Modern: Li'L Donuts |
| :---: | :---: | :---: | :---: |
| <img src="docs/original-grill.png" width="200" alt="Seasoning patties on the grill"> | <img src="docs/original-filet-o-fish.png" width="200" alt="Putting together a Filet-O-Fish"> | <img src="docs/modern-pizza.png" width="200" alt="Putting pepperoni on a personal pizza"> | <img src="docs/modern-donuts.png" width="200" alt="Dipping a donut in sprinkles"> |

## Download

- **Windows (64-bit):** [eCDP-Second-Shift-Windows-x64.exe](https://github.com/vahnx/eCDP-Second-Shift/releases/download/preview-2026-12-26/eCDP-Second-Shift-Windows-x64.exe). Double-click it to play. The file is unsigned, so Windows may show a warning.
- **Android:** [eCDP-Second-Shift-Android.apk](https://github.com/vahnx/eCDP-Second-Shift/releases/download/preview-2026-12-26/eCDP-Second-Shift-Android.apk). Open it on your device and allow installs from that source if asked.
- **Nintendo DS (preview):** [eCDP-Second-Shift-DS.nds](https://github.com/vahnx/eCDP-Second-Shift/releases/download/preview-nds-2026-12-26/eCDP-Second-Shift-DS.nds). Open it in a DS emulator such as [melonDS](https://melonds.kuribo64.net), or copy it to a DS flash card. Tested in emulators, not on a real DS.

[All releases](https://github.com/vahnx/eCDP-Second-Shift/releases)

## Run or build from source

### Windows, macOS, and Linux

1. Install the standard edition for your operating system. [Godot 4.4.1 downloads](https://godotengine.org/download/archive/4.4.1-stable/)
2. Clone this repository or download and unzip it. In the Godot Project Manager, click **Import** and select [`outputs/source/project.godot`](outputs/source/project.godot).
3. Wait for the first import to finish. In the editor, click **Run Project** (▶) or press **F5**.

### Android

#### Build the APK from source

1. Install **Godot 4.4.1** and import [`outputs/source/project.godot`](outputs/source/project.godot). In **Editor → Manage Export Templates**, download and install the matching **4.4.1.stable** templates.
2. Install **OpenJDK 17** and the Android SDK packages for Godot 4.4. In **Editor Settings → Export → Android**, set **Java SDK Path** to the JDK folder and **Android SDK Path** to the SDK folder. [Godot Android SDK setup](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html)
3. Open **Project → Export**, select the existing **Android** preset, and click **Export Project**. Leave **Export With Debug** checked and save the APK as `outputs/eCDP-Second-Shift.apk`.

After setup, you can also build from the repository root. Use the full path to the Godot editor executable if `godot` is unavailable in your terminal. [Godot command-line export options](https://docs.godotengine.org/en/4.4/tutorials/editor/command_line_tutorial.html#exporting)

```sh
godot --headless --path outputs/source --export-debug Android ../eCDP-Second-Shift.apk
```

#### Install the APK

Copy `outputs/eCDP-Second-Shift.apk` to your Android device, tap it in Files, and follow the install prompt.

### Nintendo DS

The DS version is a separate C++ program in [`ds`](ds), built with [BlocksDS](https://blocksds.skylyrac.net). [Build and test commands](ds/README.md)

GitHub contains the Godot project, the DS source and their assets. The built EXE, APK and NDS files are on the [Releases page](https://github.com/vahnx/eCDP-Second-Shift/releases).

[Controls and rebuild notes](outputs/README.md)
