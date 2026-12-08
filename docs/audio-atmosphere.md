# Department 8 — Audio, Visual Effects & Atmosphere

## Repository audit

- The project had no audio asset files or existing central audio-director script.
- `scripts/vehicle.gd` already synthesizes a continuous engine tone with an `AudioStreamGenerator`; it was not necessary to add another engine player.
- `scripts/game_menu.gd` already provides a persisted master-volume slider.
- Police vehicles already have alternating red/blue visual beacons, but no siren sound.
- Existing visual effects include rain particles, drifting tyre smoke, damaged-vehicle smoke, nitro exhaust and damage sparks.

## Changes in this branch

- Added one shared `CityAudioDirector` with an eight-voice 3D one-shot pool. This bounds simultaneous one-shot voices and reuses players rather than creating a player for every event.
- Added original runtime-synthesized short effects for gunshots, melee impacts, reloads, horns, generic impacts and police siren sweeps.
- Connected player melee, firing and reload actions to the shared audio director.
- Connected vehicle horn input to the shared audio director.
- Differentiated the existing procedural engine tone by vehicle class: motorcycles use a higher-frequency profile and trucks a lower-frequency profile. The existing per-vehicle engine generator remains the only engine player.
- Added spatial police siren sweeps while a pursuit/search siren is active, rate-limited per police vehicle.
- Instantiated the audio director once from the world startup sequence.

## Asset origin and licensing

No third-party audio or music files were imported. All new short SFX are generated from mathematical waveforms at runtime and are original project-generated audio. There are no external music tracks in this change, so no copyrighted music is bundled.

## Existing VFX retained

The branch does not duplicate the existing rain, tyre-smoke, vehicle-damage-smoke, nitro-exhaust or spark particle systems. Their current mobile particle caps remain in place.

## Validation status

- Source-level integration reviewed for the shared director, player combat hooks, vehicle horn/engine profile hooks and police siren hook.
- Automated Godot parse/import, in-game playback, volume persistence, transition, Android performance and physical-device tests have **not** been run from this change.
- This pull request is intentionally draft until Godot 4.3 CI and in-game tests pass.
- Master volume continues to use the existing settings slider. Separate music/SFX sliders, footsteps, traffic ambience, weapon variants, collision-specific layers and a licensed/original music bed remain follow-up work.
