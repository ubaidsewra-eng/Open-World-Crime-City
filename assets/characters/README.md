# Character model and texture drop-in

The player loader looks for `res://assets/characters/player.glb`.

## Export contract
- Export one humanoid GLB with its origin at the feet and forward facing Godot's -Z axis.
- Keep a single root Node3D and include an AnimationPlayer.
- Include clips whose names contain: `idle`, `walk`, `run`, `jump`, `crouch`, `attack`, and optionally `shoot`.
- Use a humanoid skeleton with skin weights; keep texture images embedded in the GLB or stored beside it.
- Recommended texture set: base colour, normal, roughness/metallic and ambient-occlusion maps. Keep texture dimensions at 1K–2K for mobile builds.
- Keep the model height close to 1.8 metres; runtime loader normalizes the height and preserves a procedural fallback.

The uploaded `Business_Male_01.glb` candidate is MIT-licensed (Copyright (c) 2020 Microsoft). Preserve the embedded MIT notice when redistributing it.


## Current uploaded candidate

`Business_Male_01.glb` was inspected on 2026-12-07. It is a GLB 2.0 file with one skinned mesh, an 80-joint skin and three materials, but no animation clips. The runtime loader recognises this filename but deliberately rejects it as the active player visual until animation clips are added. This prevents the moving player from becoming a static pose while preserving the procedural animated fallback.
