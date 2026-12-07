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
