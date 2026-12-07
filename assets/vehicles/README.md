# Vehicle model drop-in

The runtime loader checks these optional chassis files:
- `compact.glb`
- `sedan.glb`
- `sports.glb`
- `suv.glb`
- `offroad.glb`
- `supercar.glb`
- `motorcycle.glb`
- `truck.glb`

## Export contract
- Export a body/chassis model only, centred on the vehicle origin, front facing Godot's -Z axis.
- Keep wheel geometry separate from the chassis; the current vehicle controller supplies steerable wheels, suspension and lights.
- For motorcycles, include the tank, frame, seat, fork and fairings; keep wheels separate if the controller owns them.
- Recommended PBR maps: base colour, normal, roughness, metallic and ambient occlusion.
- Keep textures at 1K–2K for mobile; use mesh LODs and compressed textures before shipping.
- The loader normalizes the imported chassis to a 1.65 metre height. Existing procedural visuals remain active if a GLB is missing.

No third-party vehicle binary is committed yet. Record asset source, creator and redistribution license before adding any downloaded model.


## Uploaded development candidates (2026-12-07)

The following files were inspected locally in the development conversation. They are not yet committed as binary assets in this repository:

| Intended slot | Local filename | Import notes |
|---|---|---|
| Sports car | `white-sports-car-with-rear-wing.glb` | 35.2 MB; wheel meshes are named `wheel_FL`, `wheel_FR`, `wheel_RL`, `wheel_RR`; source/licence unknown, local testing only |
| Motorcycle | `street-motorcycle.glb` | 3.66 MB; front/rear wheel nodes included; source metadata identifies CC BY 4.0, credit vinish.dev |
| Pickup truck | `extended-cab-pickup.glb` | 4.24 MB; four wheel nodes included; source metadata identifies CC BY 4.0, credit vinish.dev |

Copy the two CC BY 4.0 assets into this folder using their exact filenames above before enabling them in a build. The vehicle loader checks these filenames for matching vehicle labels and hides duplicate procedural wheel meshes when an imported model supplies its own wheels. Existing vehicle collision shapes and raycast suspension remain active; they are not automatically resized to the visual mesh. Imported wheel spin, steering axis, model scale, collision fit and handling still require in-editor/manual verification.

Do not commit or redistribute the sports car until its original source and licence are identified. The three vehicle GLBs are currently conversation uploads, not repository binaries. The player GLB is separately documented in `assets/characters/README.md`.
