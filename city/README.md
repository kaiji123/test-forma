# Harbor Grid | Three ways to ship a miniature city

**For this city, ship the prebuilt Blender models.** Their ZIP was the smallest, although the 31,878-byte difference from prebuilt Forma was only 0.08%. The procedural recipes compressed extremely well. Bundling the generator outweighed that saving, even with Node.js already installed.

[Blender capture](Blender.png) · [Forma capture](Forma.png) · [Generated capture](Procedural.png) · [All nine runs](results.json)

![Harbor Grid with Blender buildings](Blender.png)

## Distribution and storage

These are measured Windows x64 builds. MB means 1,000,000 bytes. Installed size sums file lengths after generation, excluding logs, screenshots and filesystem overhead.

| Pipeline | Models or recipes, bytes | Compressed model or recipe data, bytes | Complete ZIP, MB | Installed, MB |
|---|---:|---:|---:|---:|
| Blender GLBs | 529,132 | 104,960 | 38.179 | 109.804 |
| Forma GLBs | 523,068 | 136,838 | 38.211 | 109.798 |
| Forma scripts with bundled Node.js | 13,026 | 1,889 | 73.826 | 205.343 |
| Forma scripts with existing Node.js | 13,026 | 1,889 | 38.726 | 111.398 |

The shared-Node installed figure subtracts the 93,944,648-byte Node executable from the standalone file total. Both procedural packages include Sculta 0.4.6, its WASM engine and the launcher. Generation writes 523,068 bytes of GLBs to disk and retains them. The recipes alone save 97.5% of raw Forma model bytes. The corresponding compressed data column sums ZIP member bodies before directory headers.

All variants share a 109,268,480-byte Godot executable, a 6,080-byte PCK and the layout. The models are external files loaded through the same runtime GLB reader. ZIP uses DEFLATE level 6. The smaller raw Forma geometry saved 1.15% against Blender, far less than in the [earlier two-model experiment](../REPORT.md). Both city exporters provide positions and normals without UVs. Different geometry and exporters also changed between experiments, so the earlier gap cannot be attributed solely to UVs.

## Runtime

Medians of three runs per pipeline, with each pipeline taking each position in the run order once. The city contains 100 building placements sharing 24 distinct meshes. Streets, roofs, glass, trees and doors use identical Godot geometry. Each run includes 120 warm-up frames and 600 measured frames on a fixed camera route. VSync off, 1152 × 648, Godot 4.7.2 Compatibility, Quadro K620.

| Pipeline | GLB load, ms | Scene ready, ms | FPS | P95 frame, ms | Peak process RAM, MB | Godot video memory, MB |
|---|---:|---:|---:|---:|---:|---:|
| Blender | 19.18 | 63.04 | 247.84 | 4.77 | 156.07 | 13.65 |
| Forma | 19.13 | 63.33 | 248.92 | 4.73 | 156.36 | 13.64 |
| Generated Forma, cached | 19.25 | 64.10 | 249.55 | 4.74 | 156.22 | 13.64 |

Scene ready includes GLB loading and scene construction from the start of Godot's ready callback. It excludes engine startup, generation and first presentation. RAM is the Windows peak working set sampled while the game ran. Video memory is Godot's end-of-run estimate and excludes allocations the renderer does not track. All versions averaged 1,309 draw calls per frame. The two Forma variants render identical files, so their small timing difference illustrates run-to-run variation.

**First launch adds a generation step.** Running Node.js three times took 2.75, 0.99 and 1.04 seconds, with about 80 MB of peak working set in the separate generator process. The first run created the cache, and the other two regenerated the same files. Normal subsequent launches skip generation. A separate clean extraction reproduced every Forma GLB byte for byte.

## Visual check

| Blender | Forma GLBs | Forma generated on first launch |
|---|---|---|
| ![Blender city](Blender.png) | ![Forma city](Forma.png) | ![Generated city](Procedural.png) |

At the same camera position, 67 of 746,496 RGB pixels differed between Blender and Forma (0.009%). Both Forma screenshots were byte-identical. All 24 matched pairs had equal bounds to four decimal places. The unique meshes totaled 14,478 triangles in Blender and 14,328 in Forma. A single view cannot establish equivalence from every angle.

## What could scale

If the generator is already part of the game, the compressed recipes save about 103 KB versus the Blender meshes for this set. More placements of these 24 designs already reuse the same files. More **unique** designs could spread the generator cost over more assets. A smaller native generator might change that trade-off. This test covers untextured modular architecture with a first-launch cache. It does not represent the texture, audio, animation, streaming or LOD costs of a large commercial game.

## Run locally

In the prepared workspace, extract a ZIP from the work folder into its own writable directory. Launch Harbor.exe for Blender or Forma and play.cmd for either procedural version. The shared-Node ZIP requires Node.js on PATH. Space toggles free flight. WASD moves, Q/E changes altitude, arrow keys look around and Esc exits. The procedural launcher assumes an intact cache after successful generation.

## Rebuild on Windows

Use Blender 4.5.2, Godot 4.7.2 with the Windows release templates, Python with psutil and Pillow 12.3, and Node.js with npm. Set BLENDER to the executable path if it differs from the default in build.py. Run from this folder with the Godot executable on PATH. Start with a fresh work directory for a cold generation measurement.

~~~powershell
python build.py
godot --headless --path game --script pack.gd
python measure.py
python verify.py
~~~

The scripts recreate the local ZIPs, captures and results.json. These packages are local benchmark artifacts. The source tree excludes the engine and third-party binary bundles.
