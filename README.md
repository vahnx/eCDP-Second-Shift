# eCDP: Second Shift

## Quick start

### Windows, macOS, and Linux

1. Install the standard edition for your operating system. [Godot 4.4.1 downloads](https://godotengine.org/download/archive/4.4.1-stable/)
2. Clone this repository or download and unzip it. In the Godot Project Manager, click **Import** and select [`outputs/source/project.godot`](outputs/source/project.godot).
3. Wait for the first import to finish. In the editor, click **Run Project** (▶) or press **F5**.

If you already have the local Windows Build 29, double-click `eCDP-Remastered.exe` to play directly. The macOS and Linux instructions use the Godot editor.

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

Copy `outputs/eCDP-Second-Shift.apk` to your Android device, tap it in Files, and follow the install prompt. If you already have the local Build 29 APK, you can install `outputs/eCDP-Remastered.apk` the same way.

GitHub contains the Godot project and its assets. The EXE and APK are local builds.

[Controls and rebuild notes](outputs/README.md)
