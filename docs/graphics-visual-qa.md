# Graphics & animation QA plan

## Automated checks
The `Godot 4.3 graphics validation` workflow imports the project, parses scripts and starts the main scene headlessly for a short smoke run. A green run is required before merge.

## Desktop visual pass
- Run the main scene at 1280×720 and 1920×1080.
- Check sunrise, midday, sunset and night transitions.
- Cycle clear, fog and rain; confirm puddles only appear during rain and stars/moon are hidden in fog/day.
- Drive compact, sedan, sports and supercar vehicles; inspect headlights, body deformation, steering, suspension and repair reset.
- Perform the three-hit player combo, jump, crouch, sprint, dodge and receive damage; ensure fallback character stays visible when no GLB is installed.
- Capture average FPS after a 60-second warm-up, plus minimum/1% low if available.

## Android device pass
- Export with the project's Godot 4.3 Android export template and test on a physical device.
- Run the same weather, time-of-day, combat and vehicle scenarios.
- Record average FPS, 1% low, peak memory, device temperature and battery drain after 10 minutes.
- Verify touch controls, visibility and that low FPS reduces only decorative MultiMesh density.
- Confirm gameplay collision, missions and vehicle handling are unchanged by visual quality scaling.

## Acceptance targets
- Desktop: stable 60 FPS on a mid-range discrete GPU at 1080p.
- Android: target stable 30 FPS on the minimum supported device; target 45–60 FPS on mid-range devices.
- No persistent script errors, missing resource errors or visual flicker.
- No measurable collision or mission regressions.

## Current limitation
No physical desktop/Android device run is recorded by this repository change. No imported GLB character or vehicle binaries are bundled yet; the loader keeps the existing procedural visuals until correctly licensed assets are added under `assets/characters` and `assets/vehicles`.
