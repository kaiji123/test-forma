# Arcade Foundry

Run play.cmd on Windows. It looks for the Godot 4.7.2 executable one directory above the project, then godot on PATH. Open project.godot directly to skip generation. See [the comparison report](REPORT.md) and [raw measurements](comparison.csv).

The Forma slot uses [Sculta](https://github.com/wrong-nebula/sculta). For missing GLBs the launcher runs sculta on PATH or uses npx to download and run sculta-3d. First use of npx needs Node.js and internet access. The source recipes are included. Both Sculta GLBs are now included and tested. The games never substitute Blender geometry for a missing Forma file.

## Play

- 1 selects Sunset Shift. Press Space and move with A/D or the arrow keys. Be in the opening when each barrier reaches the car. Clear 20 rows.
- 2 selects Pulse Mill. Press Space and click the mint rotor 15 times within 20 seconds. It moves on each hit and every second.
- R restarts. Tab changes the model source and resets the game. Escape exits.

## Compare

Check both sources visually with Tab before measuring. B replays Blender followed by Forma in the selected game. P profiles the selected source alone. Each pass uses 120 warm-up frames and 600 measured frame intervals with fixed animation steps, shared materials, a fixed camera, 1152 x 648 viewport and VSync off. The runner cycles 16 barrier instances. The board spins 32 rotors. The recipes match dimensions and hole positions and allow each tool to generate its own topology.

Results append to foundry.csv in the project directory. Frame times include the entire scene and HUD. They measure elapsed time between frame callbacks, not GPU-only time. The 95th percentile shows slower frames. Draw counts and primitives include the whole viewport. Load time covers file reading, GLB parsing and scene generation before duplication. Caches and run order can affect results. Repeat several times under the same conditions. The included Blender baseline used Godot 4.7.2 Compatibility on a Quadro K620 with shader cache writing unavailable.

## Rebuild from the project folder

~~~powershell
& D:\Blender\blender.exe --background --factory-startup --python-exit-code 1 --python models/build.py
npx.cmd --yes sculta-3d eval --strict --out assets/forma_gate.glb models/gate.sculta
npx.cmd --yes sculta-3d eval --strict --out assets/forma_rotor.glb models/rotor.sculta
& ..\Godot_v4.7.2-stable_win64_console.exe --headless --quit-after 25 -- --smoke
& ..\Godot_v4.7.2-stable_win64_console.exe -- --baseline
~~~

Use self-contained static GLBs with centered geometry. The gate lies flat before the game rotates it upright. Its footprint is 2.4 by 1.4 metres with 0.36 metre thickness. The rotor lies flat with radius 1 metre and thickness 0.3 metres. Use glTF Y-up coordinates. Keep each pair at matching scale. The game overrides materials to isolate geometry costs.

## Repeat the comparison

Run `..\Godot_v4.7.2-stable_win64_console.exe -- --compare` in PowerShell. This appends 24 measurements to comparison.csv across six rounds, alternating the source order each round. Keep the window in focus and wait for it to close. The report covers the original 24 rows.

## Comparison media

[Watch the 12-second comparison](media/comparison.mp4) or open the [illustrated report](REPORT.md). Blender is on the left and Forma is on the right.

![Sunset Shift side by side](media/gate.png)
![Pulse Mill side by side](media/rotor.png)

To recreate the media, create the cache and media folders if missing. From the project root run Godot with `--script capture.gd`, then run `./encode.ps1` with FFmpeg on PATH. The capture writes 720 PNG frames into cache. Encoding replaces the comparison images and MP4.

## City experiment

[Harbor Grid report and screenshots](city/README.md) compare 100 buildings using prebuilt Blender GLBs, prebuilt Forma GLBs and first-launch generation. The report includes full Windows ZIP sizes and memory measurements.
