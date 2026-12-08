# Vehicle models and driving polish — Department 4

## Existing architecture retained

- Reuse `CityVehicle`, `CityMotorcycle`, `CityTruck`, and the existing `CityFleetManager`.
- Keep the existing garage selection, driver entry/exit, vehicle groups, damage, fuel, camera, and mobile-control paths.
- Do not add another fleet manager.

## Changes in this branch

- Imported chassis models now receive smoothed pitch, roll, and suspension response while being driven.
- The imported chassis response is tuned by vehicle kind: motorcycles lean more, trucks roll less and have a slightly heavier suspension response.
- Existing imported wheel spin and front-wheel steering logic is retained.
- The fleet audit now checks imported chassis motion, wheel animation hooks, speed-responsive camera behaviour, and distinct motorcycle/truck handling values.

## Model asset status — blocking visual integration

The current `main` branch contains no vehicle GLB binaries under `assets/vehicles`; it contains the asset README only. The README records three previously inspected local candidates:

- `street-motorcycle.glb` — CC BY 4.0 attribution recorded as vinish.dev.
- `extended-cab-pickup.glb` — CC BY 4.0 attribution recorded as vinish.dev.
- `white-sports-car-with-rear-wing.glb` — source and redistribution licence unknown; do not commit or redistribute until verified.

These files are not present in the repository branch or available in this working session, so this PR does not claim to integrate them. The runtime loader already maps the motorcycle, pickup and sports-car filenames and fits collision bounds from imported mesh geometry. Add the licensed files to `assets/vehicles/` before enabling model-based visual acceptance.

## Validation status

- Repository-level implementation review: completed.
- Existing fleet architecture and mobile control paths: inspected; no duplicate manager or mobile-control rewrite introduced.
- Automated fleet audit: extended, but not executed in this environment.
- Godot editor visual inspection, city driving test, Android touch test, FPS/memory/thermal profiling: not performed here.

## Required acceptance tests

1. Run `godot --headless --path . --script res://tests/fleet_audit.gd`.
2. Import the licensed GLBs and inspect each model's forward axis, scale, wheel pivot names, ground clearance and collision fit.
3. Drive car, motorcycle and truck through the actual city; check acceleration, braking, steering, suspension, wheel rotation and camera.
4. Enter/exit each type and verify garage selection and save/load.
5. Test mobile throttle, brake, steering/lean and boost controls on a touch device.
6. Profile Android frame time, memory, temperature and battery after a sustained drive.

No desktop or Android runtime test is reported as passed until it has actually been run.
