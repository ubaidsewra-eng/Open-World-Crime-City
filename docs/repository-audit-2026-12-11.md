# Repository Technical Audit — 11 December 2026

## Scope

This is a source-level review of the current `main` branch. The review covered the main scene and startup order, player movement and action gating, vehicle ownership and enter/exit flow, police pursuit references, side-job vehicle requirements, save/load lifecycle, mobile controls and performance management, validation workflows, and the existing regression suite.

This report is not a substitute for a successful Godot 4.3 import, runtime test, visual review, or physical Android test.

## Critical issue found and fixed

### Parked vehicle was incorrectly assigned as the player's active vehicle

Before this audit, `world.gd` assigned the spawned parked red car to `player.vehicle` during player creation. The player controller uses a valid `vehicle` reference to indicate that the player is currently driving. Its `can_act()` and physics update therefore treated the player as seated immediately after spawning, preventing normal on-foot movement and actions.

The fix now establishes one consistent ownership contract:

- On foot: `player.vehicle == null`.
- Entering a vehicle: the vehicle sets `driver = player` and `player.vehicle = self`.
- Exiting a vehicle: the vehicle clears its driver and clears `player.vehicle` before restoring on-foot control.
- A vehicle rejects entry if it is occupied or the player is not currently able to act on foot.

This also makes the existing police on-foot detection, driving side-job checks, and world/mobile vehicle-state checks use the actual occupied vehicle instead of a nearby parked car.

Regression coverage was added for the initial on-foot state, entering a vehicle, and exiting a vehicle. The release integration audit now checks the ownership contract.

## Source-level verification

The post-change static audit checked 12 ownership, lifecycle, test, and documentation markers. All 12 were present and consistent in the fetched source.

The new Godot regression test has been committed but has **not** been executed by the Godot engine yet.

## Validation status and CI blocker

The repository has a shared validation script at `tools/validate-godot.sh`. It performs:

1. Godot 4.3 editor import.
2. Headless main-scene startup.
3. Sixteen regression audits covering maps, gameplay, achievements, careers, factions, missions, mobile performance, saves, fleet, graphics, player behavior, and release integration.

The latest workflows triggered by the follow-up audit correction were:

- Godot project validation: run `48827542223`.
- Godot 4.3 graphics validation: run `48827542384`.

Both runs failed with no job steps executed and no runner assigned. This is a GitHub Actions runner-allocation failure, not a reported GDScript compile or test failure. It means the code has not been validated by those runs. Do not treat the workflow failure as a passing test or as proof of a source-code defect.

The Android workflow is configured to export a debug APK and install it in an emulator after Godot validation. No successful current APK artifact or physical-device result is established by this audit.

## Asset and presentation findings

The tracked `assets/characters`, `assets/vehicles`, and `assets/textures` folders currently contain README files rather than imported binary model/texture assets. The game therefore relies on procedural visuals and optional asset-loading paths. The graphics audit explicitly allows the procedural character fallback when no optional GLB is present.

This is a significant release-quality gap: functional systems and procedural geometry do not by themselves provide the visual quality of a finished open-world title. Licensed character, vehicle, environment, animation, and audio assets still need to be selected, integrated, and visually reviewed.

## Other known implementation limitations

- Some street decoration is visual-only and does not have individual collision or interaction.
- Traffic lane changing is deliberately disabled until same-direction overtaking lanes exist.
- Automated headless checks cannot prove visual alignment, camera feel, collision quality, vehicle handling feel, or stable frame rates on a physical phone.
- Android emulator installation is a packaging/startup check, not a substitute for physical-device performance, thermal, battery, GPU-driver, or lifecycle testing.

## Recommended order of work

1. **Restore a working validation runner.** Retry or run the existing Godot 4.3 validation script in an environment with Godot installed. Do not add features while core runtime status is unknown.
2. **Fix every engine/import/audit failure.** Work from the actual logs and rerun the complete suite after each meaningful fix.
3. **Run gameplay integration scenarios.** Verify on-foot movement, entering/exiting all vehicle types, police pursuit, missions, side jobs, combat, death/respawn, and save recovery together.
4. **Integrate production-quality assets.** Replace the procedural character/vehicle/environment placeholders with correctly licensed assets and verify skeleton/animation compatibility.
5. **Profile and optimize Android.** Establish an APK build, emulator smoke test, then physical-device FPS, memory, thermal, battery, touch, and lifecycle measurements.
6. **Release hardening.** Resolve remaining gameplay and UI issues, verify complete mission flows, and produce a signed release build only after the debug pipeline is reliable.

## DeepSeek/player-movement handoff

No replacement player movement script is currently required. The repository already contains a substantial movement controller with acceleration, air control, sprint stamina, jump buffering, coyote time, crouch clearance, dodge, camera look, and movement presentation. The immediate blocker was the incorrect vehicle-occupancy reference, now fixed.

Only request external movement code if a successful runtime test exposes a specific remaining movement defect. Any replacement should be reviewed and integrated selectively; do not overwrite the existing controller wholesale.


## Follow-up audit correction — 11 December 2026

A deeper read of `tests/integration_release_audit.gd` found that the occupied-vehicle ownership check referenced `world_source` before the local variable was declared. The world source was being loaded later in the function, so the release audit itself had an invalid declaration/use order.

Corrected in commit `a3b9443ab8cd9fb11461067f34b2f9bc1f20a1c2` by loading `world_source` before the ownership check and removing the later duplicate declaration. A post-commit source verification confirmed that both source variables are declared before their first use, the world variable is declared exactly once, and the mobile lifecycle checks remain present.

The new workflows triggered by this correction still failed before starting any steps: both jobs report an empty runner name and zero executed steps. Godot engine validation therefore remains outstanding. The source-order verification is not represented as a Godot runtime test.
