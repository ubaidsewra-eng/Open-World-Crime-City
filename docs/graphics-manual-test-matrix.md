# Graphics and vehicle manual test matrix

Automated Godot headless import and main-scene smoke tests do not replace these checks. Run these on a desktop build and on a physical Android device after the GLB binaries are installed.

## Asset installation prerequisites

- [ ] Copy `Business_Male_01.glb` to `assets/characters/Business_Male_01.glb` (MIT; preserve its notice).
- [ ] Copy `street-motorcycle.glb` and `extended-cab-pickup.glb` to `assets/vehicles/` (CC BY 4.0; credit vinish.dev).
- [ ] Do not add the white sports car to the public repository until its source and redistribution licence are verified.
- [ ] Reimport the project in Godot 4.3 and confirm no GLB import errors.

## Player model and animation

- [ ] Confirm feet sit on the ground and head clears the camera.
- [ ] Confirm the character faces the same direction as the movement controller.
- [ ] Test idle, walk, sprint, jump, crouch, melee combo, hit reaction and shooting recoil.
- [ ] Check limb bend direction, shoulder/hip twist and foot sliding.
- [ ] Confirm player collision capsule still fits the visible character.
- [ ] Confirm procedural fallback remains visible if the GLB fails to load.

## Car, motorcycle and pickup

- [ ] Confirm each imported model is centred and sits on the road.
- [ ] Confirm imported wheel meshes are visible and procedural duplicate wheels are hidden.
- [ ] Test front/rear wheel spin direction and steering pivot direction.
- [ ] Test suspension travel, bumps, slopes and landing after jumps.
- [ ] Drive into walls, traffic and pedestrians; confirm the existing collision shape blocks correctly.
- [ ] Check body/collision alignment at low and high speed.
- [ ] Test acceleration, braking, reverse, handbrake, steering, damage and repair.
- [ ] Confirm motorcycle has two-wheel visual/handling behaviour and does not inherit four-wheel car assumptions.
- [ ] Confirm pickup width/length do not clip buildings or other vehicles.

## Desktop performance

Record GPU, CPU, resolution, renderer and average/1% low FPS.
- [ ] Benchmark empty street, dense traffic, rain and night lighting.
- [ ] Compare imported models enabled/disabled.
- [ ] Watch VRAM/RAM and frame-time spikes during asset loading.
- [ ] Check materials, shadows, reflections and transparent glass.

## Android performance

Record device model, Android version, renderer, graphics preset and ambient temperature.
- [ ] Export and install a debug APK.
- [ ] Test 10-minute driving and 10-minute on-foot sessions.
- [ ] Record average/1% low FPS, RAM, battery drop and device temperature.
- [ ] Check thermal throttling and sustained FPS after the device warms up.
- [ ] Repeat with low-memory settings and reduced texture/visual quality.

## Results

| Test | Device/build | Result | Notes |
|---|---|---|---|
| Godot import | CI / Godot 4.3 | Pending after binary assets | |
| Player pose review | Desktop | Not run | |
| Vehicle driving | Desktop | Not run | |
| FPS / memory | Desktop | Not run | |
| APK install | Android | Not run | |
| FPS / battery / thermals | Android | Not run | |
