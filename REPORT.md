# Blender vs Forma in Godot

14 December 2026 · Arcade Foundry · [24 measured passes](comparison.csv)

**Both asset sets delivered similar frame times.** The Forma exports saved 35,684 bytes across the two GLBs and loaded about 0.13 ms faster for the gate and 0.34 ms faster for the rotor. For these untextured games, choose Forma if download size matters. The frame measurements give little reason to switch tools for rendering speed alone.

## Visual comparison

[Watch the synchronized 12-second video](media/comparison.mp4) · [Download MP4](https://raw.githubusercontent.com/kaiji123/test-forma/main/media/comparison.mp4)

Blender appears on the left and Forma on the right. The top row shows the same simulation time. The bottom row isolates one model under shared lighting. The video plays at a fixed 30 fps. Use the timing table below to compare performance.

### Sunset Shift

![Sunset Shift gameplay and close-ups of both gates](media/gate.png)

### Pulse Mill

![Pulse Mill gameplay and close-ups of both rotors](media/rotor.png)

The outer edges and hole positions line up closely. The close-ups show slight differences in shading along the hole walls.

## Runtime

Each timing is the median of six pass results. Lower times are better. The range shows the lowest and highest pass means. P95 describes slower frames within a pass.

| Game | Export | Mean frame (ms) | Range (ms) | P95 (ms) | Load (ms) | Draws | Primitives |
|---|---|---:|---:|---:|---:|---:|---:|
| Sunset Shift | Blender | 1.009 | 0.979–1.035 | 1.337 | 1.033 | 186 | 9,472 |
| Sunset Shift | Forma | 1.012 | 0.972–1.072 | 1.359 | 0.904 | 186 | 9,408 |
| Pulse Mill | Blender | 0.924 | 0.917–0.959 | 1.180 | 1.488 | 108 | 35,916 |
| Pulse Mill | Forma | 0.937 | 0.932–1.145 | 1.197 | 1.150 | 108 | 35,148 |

Blender had slightly lower median frame times in both games. The differences were smaller than the variation between runs. One Forma rotor pass reached 3.074 ms P95. The measurements cannot establish the cause of that spike.

## Asset inspection

| Model | Blender bytes | Forma bytes | Reduction | Blender triangles | Forma triangles |
|---|---:|---:|---:|---:|---:|
| Gate | 23,264 | 13,284 | 42.9% | 424 | 420 |
| Rotor | 57,384 | 31,680 | 44.8% | 1,074 | 1,050 |

The paired models have matching bounding dimensions and hole layouts. Both include positions and normals. Only the Blender files include UV coordinates. The shared solid materials do not use UVs. For textured assets, match UV and material requirements before using these file savings to estimate a production budget.

## Test conditions

- Godot 4.7.2 Compatibility, OpenGL 3.3, NVIDIA Quadro K620, 1152 × 648, VSync off. Godot could not write its shader cache during testing.
- Blender 4.5.2 LTS and [Sculta](https://github.com/wrong-nebula/sculta) GLBs generated from the [model recipes](models/). Both sets passed the gameplay smoke test.
- Six rounds alternated the exporter running first. Each pass used 120 warm-up frames and 600 measured frames with a fixed replay. Sunset Shift cycled 16 barriers. Pulse Mill animated 32 rotors.
- Frame intervals, draw calls and rendered primitives cover the entire scene including the HUD. Frame intervals include CPU and presentation overhead. Load time covers reading the GLB, parsing it and generating the scene before duplication. File caching may affect load results.
- These results cover two simple assets on one machine. They do not measure authoring speed, memory usage, isolated GPU time or complex textured scenes.

[Reproduction instructions](README.md#repeat-the-comparison)

## Follow-up with matched vertex attributes

[Harbor Grid](city/README.md) tests 24 building designs across 100 placements with UVs disabled for both exporters. The raw model saving fell to 1.15%, and Blender produced the smallest complete ZIP.
