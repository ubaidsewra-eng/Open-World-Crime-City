# Player Core

The player controller is responsible for on-foot movement, combat, defense, interaction, and the player-facing state API. The implementation lives in `scripts/player.gd`; world persistence and the status HUD are connected in `scripts/world.gd`.

## Controls

| Action | Keyboard / mouse | Mobile |
|---|---|---|
| Move | WASD / configured movement keys | Left movement pad |
| Look | Mouse | Right-side look area |
| Jump | Space | JUMP |
| Sprint | Shift | SPRINT |
| Melee | Q | ATTACK |
| Fire | Left mouse button | FIRE |
| Guard / parry | Hold right mouse button | Hold GUARD |
| Reload | R | RELOAD |
| Next weapon | M | NEXT WEAPON |
| Dodge | X | DODGE |
| Interact | E | USE |
| Crouch | Configured crouch action | CROUCH |

The action map in `project.godot` is the source of truth for keyboard bindings. Mobile buttons send the same InputMap actions.

## Movement

- Acceleration and braking are handled separately for ground and air movement.
- Sprint consumes stamina; stamina regenerates only when not sprinting or guarding.
- Jump buffering and coyote time make jump input more forgiving.
- Dodge is ground-gated, stamina-gated, cooldown-limited, and applies a short damage-lock window.
- Crouch changes the collision capsule and presentation; standing checks for overhead clearance.
- Invalid or non-positive physics delta values are rejected before timers or movement state are changed.
- Vehicle entry clears guard, reload, and dodge state before disabling on-foot physics.

## Combat

### Melee

Melee attacks use a three-position sphere sweep in front of the player. A target is damaged at most once per swing, even if several sweep samples hit it. Collider children are resolved up the node tree to find the damage receiver. A ray check rejects targets hidden behind world geometry.

Damage receivers may implement `apply_damage(amount, damage_type, source)` or the simpler `take_damage(amount)` method. The preferred typed method is used when available.

### Firearms

- Firing validates the active weapon, damage, range, fire delay, ammunition, and player state.
- The camera ray selects the aim point; a second ray from the muzzle prevents shots passing through nearby cover.
- Both rays include body and Area3D collisions and use the player's collision mask.
- Child colliders resolve to their parent damage receiver.
- Typed receivers receive damage type `bullet` and the player as the source.
- Ammunition is deducted from the equipped magazine and synchronized with the weapon slot.

### Reload lifecycle

Reloading is timed rather than instantaneous. The player exposes `begin_reload()`, `is_reloading()`, `get_reload_ratio()`, and `cancel_reload()`. Completion transfers only the missing magazine rounds from reserve ammunition. Firing, melee, weapon switching, incoming applied damage, guarding, deactivation, and vehicle entry cannot silently complete an interrupted reload.

## Defense

The damage pipeline applies configured damage-type resistance, front-facing guard reduction or parry, shield absorption, armor absorption, then health damage. The result dictionary reports health, shield, and armor losses.

- Shield and health regeneration respect their post-hit delays and do not regenerate while guarding.
- Armor can be repaired independently.
- Guard consumes stamina continuously; stamina does not regenerate while guard is held.
- The parry window is opened when guard starts. A successful parry reduces incoming damage and can stun a source that implements `apply_stun(duration)`.
- Health damage applies directional knockback when the player is not in a vehicle.
- Respawn restores health, stamina, shield, armor, movement state, and combat state.

Signals expose health, stamina, shield, armor, guard, parry, damage, reload, weapon, and ammunition changes to UI and other systems.

## Vehicle occupancy

The player vehicle reference is null while on foot and points to the actual vehicle only while seated as its driver. The world must not assign a nearby parked car to the player during spawn. `CityVehicle.enter_vehicle()` establishes the driver and player reference together; `exit_vehicle()` clears the reference before restoring on-foot control. This state is shared by police pursuit logic and vehicle-only side jobs.

## Interaction

Interactables join the `player_interactables` group and implement `interact(player)`. They may also implement `get_interaction_prompt()`. Selection checks distance, vertical tolerance, and optional line of sight. Ray checks accept child colliders belonging to the intended target. The public `can_interact_with()` API applies the same range, height, and line-of-sight rules as normal interaction selection.

## Save and HUD integration

`scripts/world.gd` saves and restores player health, stamina, shield, and armor alongside the existing player and world data. The gameplay HUD displays current shield, armor, and reload progress. The mobile control overlay includes a dedicated hold-to-guard action.

## Regression coverage

The player audit is `tests/player_character_audit.gd`. It covers player initialization and customization, interactions, damage and defense, parry, melee collision, timed reload and interruption, knockback, guard stamina, vehicle-entry cleanup, invalid physics deltas, child-collider resolution, and 100 deterministic core boundary cases.

The release integration audit is `tests/integration_release_audit.gd`. Run the full validation suite with:

```bash
bash tools/validate-godot.sh
```

Use Godot 4.3.x. Source-level checks do not replace running the Godot engine. At the time of this documentation update, recent GitHub Actions jobs have been failing before any job step starts because no runner is allocated; therefore the latest Core changes still require a successful headless engine run and in-game visual/physics verification.
