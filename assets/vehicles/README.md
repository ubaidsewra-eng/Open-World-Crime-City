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

Copy licensed assets into this folder using their exact filenames above. The vehicle loader now checks these filenames for the matching vehicle labels and suppresses the extra procedural wheel meshes when the imported model supplies its own wheels. Existing raycast-based suspension remains active. Imported wheel spin and model scale still require visual/manual verification in Godot.

Do not commit or redistribute the sports car until its original source and licence are identified. The uploaded character file is not ready for player replacement because it contains a rig but no animation clips; the game deliberately retains its animated procedural player until an animated character GLB is supplied.
