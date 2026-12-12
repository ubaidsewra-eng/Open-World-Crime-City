# Department-owned regression coverage for the live player controller and customization UI.
extends SceneTree

class TestShopWorld extends Node:
	var purchases := 0
	func _use_city_shop() -> void:
		purchases += 1

class TestInteractable extends Node3D:
	var interacted := false

	func get_interaction_prompt() -> String:
		return "OPEN"

	func interact(_player: Node) -> void:
		interacted = true

class TestParryTarget extends Node3D:
	var stun_duration := 0.0

	func apply_stun(duration: float) -> void:
		stun_duration = duration

class TestMeleeTarget extends StaticBody3D:
	var damage_received := 0.0
	var damage_kind := ""

	func apply_damage(amount: float, kind: String = "physical", _source: Node = null) -> Dictionary:
		damage_received += amount
		damage_kind = kind
		return {"accepted": true}


const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle.gd")
const SHOP_INTERACTABLE_SCRIPT = preload("res://scripts/player_shop_interactable.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var player = PLAYER_SCRIPT.new()
	root.add_child(player)
	if not InputMap.has_action("guard"):
		_fail("Player guard input action is missing")
		return
	await process_frame

	# A parked vehicle must not disable the player's on-foot controller.
	if player.vehicle != null or not player.can_act() or not player.is_physics_processing():
		_fail("New player did not initialize in the on-foot state")
		return
	var test_vehicle := VEHICLE_SCRIPT.new() as CityVehicle
	root.add_child(test_vehicle)
	await process_frame
	if not player.try_enter_vehicle(test_vehicle):
		_fail("Player vehicle-entry interaction failed before occupancy was established")
		return
	if test_vehicle.driver != player or player.vehicle != test_vehicle or player.can_act() or player.is_physics_processing():
		_fail("Entering a vehicle did not establish the occupied-vehicle state")
		return
	test_vehicle.exit_vehicle()
	if test_vehicle.driver != null or player.vehicle != null or not player.can_act() or not player.is_physics_processing():
		_fail("Exiting a vehicle did not restore the on-foot player state")
		return
	test_vehicle.queue_free()
	await process_frame

	if not player.has_method("apply_character_preset") or not player.has_method("get_customization_data"):
		_fail("Player customization API is missing")
		return
	if not player.apply_character_preset("stealth"):
		_fail("Known character preset was rejected")
		return
	if player.apply_character_preset("not-a-real-preset"):
		_fail("Unknown character preset was accepted")
		return
	var appearance: Dictionary = player.get_customization_data()
	if not appearance.has("jacket") or not appearance.has("shirt") or not appearance.has("pants") or not appearance.has("skin") or not appearance.has("hair"):
		_fail("Character appearance data is incomplete")
		return
	var custom_color := Color(0.8, 0.1, 0.25)
	player.apply_customization({"shirt": custom_color}, true)
	if player.get_customization_data()["shirt"] != custom_color:
		_fail("Custom clothing colour did not apply")
		return

	var restored_player = PLAYER_SCRIPT.new()
	root.add_child(restored_player)
	await process_frame
	if restored_player.get_customization_data()["shirt"] != custom_color:
		_fail("Saved character appearance did not load for a new player instance")
		return

	player.global_position = Vector3.ZERO
	var interactable := TestInteractable.new()
	root.add_child(interactable)
	interactable.global_position = Vector3(0.0, 0.0, 1.0)
	interactable.add_to_group("player_interactables")
	if player._find_nearest_interactable() != interactable:
		_fail("Nearby interactable was not detected")
		return
	if not player._try_interact_with_target() or not interactable.interacted:
		_fail("Nearby interactable did not receive the player interaction")
		return
	if not player.can_interact_with(interactable):
		_fail("Public interaction API rejected a valid nearby target")
		return
	interactable.global_position.y = player.interaction_vertical_tolerance + 2.0
	if player.can_interact_with(interactable):
		_fail("Public interaction API accepted a target outside vertical tolerance")
		return
	interactable.global_position.y = 0.0
	var shop_world := TestShopWorld.new()
	root.add_child(shop_world)
	var shop_interactable := SHOP_INTERACTABLE_SCRIPT.new()
	shop_interactable.world = shop_world
	shop_interactable.shop_name = "TEST MARKET"
	root.add_child(shop_interactable)
	shop_interactable.global_position = Vector3(0.0, 0.0, 2.0)
	if shop_interactable.get_interaction_prompt() != "BUY AT TEST MARKET":
		_fail("Shop interaction prompt was not generated")
		return
	shop_interactable.interact(player)
	if shop_world.purchases != 1:
		_fail("Shop interaction did not call the existing world purchase system")
		return

	if player.stamina < 0.0 or player.stamina > player.max_stamina:
		_fail("Initial stamina is outside the supported range")
		return
	var stamina_events: Array[float] = []
	player.stamina_changed.connect(func(value: float) -> void: stamina_events.append(value))
	player._set_stamina(35.0)
	if not is_equal_approx(player.stamina, 35.0) or stamina_events.size() != 1:
		_fail("Stamina changes did not update the value and notify the HUD")
		return
	player._set_stamina(-25.0)
	if not is_zero_approx(player.stamina) or stamina_events.size() != 2:
		_fail("Stamina did not clamp safely at zero or emit its update")
		return
	player.max_stamina = 120.0
	player._set_stamina(150.0)
	if not is_equal_approx(player.stamina, 120.0) or stamina_events.size() != 3:
		_fail("Configurable maximum stamina was not enforced")
		return
	player.max_stamina = 100.0
	player._set_stamina(100.0)
	if player.health != player.max_health:
		_fail("Player health did not initialize at maximum")
		return

	# Core health/combat regression coverage: invalid damage, healing, clamps and respawn.
	player.take_damage(-50)
	if player.health != player.max_health:
		_fail("Negative damage incorrectly healed or changed player health")
		return
	player.take_damage(25)
	if player.health != player.max_health - 25:
		_fail("Valid incoming damage was not applied")
		return
	player.damage_lock = 0.0
	if player.heal(10) != 10 or player.health != player.max_health - 15:
		_fail("Player healing did not restore the requested health")
		return
	if player.heal(999) != 15 or player.health != player.max_health:
		_fail("Player healing exceeded maximum health")
		return
	player.set_health(-100)
	if player.health != 0:
		_fail("Explicit health setter did not clamp to zero")
		return
	player.set_health(999)
	if player.health != player.max_health:
		_fail("Explicit health setter did not clamp to maximum health")
		return
	var death_events := [0]
	player.player_died.connect(func() -> void: death_events[0] += 1)
	player.damage_lock = 0.0
	player.take_damage(999999)
	if death_events[0] != 1 or player.health != player.max_health or player.global_position != player.respawn_position:
		_fail("Lethal damage did not emit death and restore the player at the respawn point")
		return

	# Combat ray endpoint guard: blockers before the aim point remain valid,
	# but unrelated colliders behind the selected point must never be hit.
	var ray_start := Vector3.ZERO
	var ray_end := Vector3(0.0, 0.0, -10.0)
	var ray_target := TestMeleeTarget.new()
	root.add_child(ray_target)
	var ray_target_child := Node3D.new()
	ray_target.add_child(ray_target_child)
	var selected_ray_hit := {"collider": ray_target_child}
	var endpoint_hit := {"collider": ray_target_child, "position": Vector3(0.0, 0.0, -10.1)}
	if not player._is_valid_muzzle_hit(endpoint_hit, selected_ray_hit, ray_start, ray_end, 0.2):
		_fail("Muzzle ray rejected a small endpoint precision hit on the selected target")
		return
	var unrelated_behind_target := Node3D.new()
	root.add_child(unrelated_behind_target)
	var unrelated_hit := {"collider": unrelated_behind_target, "position": Vector3(0.0, 0.0, -10.1)}
	if player._is_valid_muzzle_hit(unrelated_hit, selected_ray_hit, ray_start, ray_end, 0.2):
		_fail("Muzzle ray accepted an unrelated collider behind the camera-selected target")
		return
	var blocker_before_target := {"collider": unrelated_behind_target, "position": Vector3(0.0, 0.0, -8.0)}
	if not player._is_valid_muzzle_hit(blocker_before_target, selected_ray_hit, ray_start, ray_end, 0.2):
		_fail("Muzzle ray incorrectly ignored an obstruction before the selected aim point")
		return
	var excessive_endpoint_hit := {"collider": ray_target_child, "position": Vector3(0.0, 0.0, -10.25)}
	if player._is_valid_muzzle_hit(excessive_endpoint_hit, selected_ray_hit, ray_start, ray_end, 0.2):
		_fail("Muzzle ray accepted a selected-target hit beyond the endpoint tolerance")
		return
	ray_target.queue_free()
	unrelated_behind_target.queue_free()
	await process_frame

	# Weapon inventory must reject invalid slots and never exceed bounded reserves.
	if player.add_reserve_ammo(-10, 1) != 0 or player.add_reserve_ammo(5, 99) != 0:
		_fail("Invalid reserve-ammo requests were accepted")
		return
	if player.add_reserve_ammo(5, 1) != 5:
		_fail("Valid reserve-ammo pickup was not added")
		return
	if player.set_weapon(99):
		_fail("Invalid weapon slot was accepted")
		return
	if not player.set_weapon(1) or player.ammo != player.weapon_capacity[1]:
		_fail("Valid weapon selection did not synchronize the active magazine")
		return
	player.ammo = 50
	player.reload_weapon()
	if player.ammo != 60 or player.weapon_reserve[1] != 175:
		_fail("Weapon reload did not transfer reserve ammunition correctly")
		return
	# Timed reload lifecycle: firing lock, completion and weapon-switch cancellation.
	if not player.set_weapon_ammo(0, 2, 20) or not player.begin_reload():
		_fail("Timed reload could not start")
		return
	if not player.is_reloading() or player.get_reload_ratio() != 0.0:
		_fail("Timed reload did not enter its initial state")
		return
	player.shoot()
	if player.ammo != 2:
		_fail("Firing was not blocked during reload")
		return
	player._update_reload(2.0)
	if player.is_reloading() or player.ammo != 12 or player.weapon_reserve[0] != 10:
		_fail("Timed reload did not transfer the correct ammunition")
		return
	if not player.set_weapon_ammo(0, 2, 20) or not player.begin_reload():
		_fail("Reload interruption scenario could not start")
		return
	if not player.set_weapon(1) or player.is_reloading() or player.weapon_reserve[0] != 20:
		_fail("Weapon switching did not safely cancel an active reload")
		return
	if not player.set_weapon(0):
		_fail("Primary weapon could not be restored after reload test")
		return
	if not player.set_weapon_ammo(0, 2, 20) or not player.begin_reload():
		_fail("Reload interruption by damage scenario could not start")
		return
	player.damage_lock = 0.0
	player.apply_damage(5.0, "physical")
	if player.is_reloading() or player.weapon_reserve[0] != 20:
		_fail("Incoming damage did not interrupt reload without consuming reserve ammo")
		return
	player.set_shield(player.max_shield)
	player.set_armor(player.armor_maximum)
	player.damage_lock = 0.0

	if not player.set_weapon(0):
		_fail("Player could not switch back to the primary weapon")
		return
	if player.player_body_mesh == null or player.camera_pivot == null:
		_fail("Player visual or camera hierarchy failed to initialize")
		return
	if player.torso_visual == null or player.head_visual == null or player.left_leg_pivot == null or player.right_leg_pivot == null:
		_fail("Procedural character animation rig is incomplete")
		return
	if player.skeleton_rig == null or player.skeleton_rig.skeleton == null:
		_fail("Humanoid Skeleton3D animation rig did not initialize")
		return
	if not player.skeleton_rig.has_required_humanoid_bones():
		_fail("Humanoid skeleton is missing required body bones")
		return
	if player.skeleton_rig.skeleton.get_bone_count() < 22:
		_fail("Expanded humanoid skeleton is missing hand, foot, clavicle or toe bones")
		return
	for socket_bone in ["RightHand", "LeftHand", "Head", "LeftFoot", "RightFoot"]:
		if player.skeleton_rig.get_attachment_socket(socket_bone) == null:
			_fail("Humanoid equipment socket could not be created for " + socket_bone)
			return
	var test_equipment := Node3D.new()
	if not player.attach_character_equipment(test_equipment, "RightHand"):
		_fail("Player equipment API could not attach an item to the right hand")
		return
	if test_equipment.get_parent() != player.skeleton_rig.get_attachment_socket("RightHand"):
		_fail("Attached equipment is not parented to its requested bone socket")
		return
	player.skeleton_rig.apply_locomotion("sprint", 0.8, 0.0, false, 1.0 / 60.0)
	player.skeleton_rig.apply_combat(1.0, 0.0, 1.0 / 60.0)
	if player.skeleton_rig.animation_state != "sprint":
		_fail("Humanoid skeleton did not accept locomotion animation state")
		return
	if player.skeleton_rig.skeleton.get_bone_pose_rotation(player.skeleton_rig.skeleton.find_bone("RightUpperArm")) == Quaternion.IDENTITY:
		_fail("Humanoid skeleton combat pose did not animate the arm bone")
		return
	if player.skeleton_rig.skeleton.get_bone_pose_rotation(player.skeleton_rig.skeleton.find_bone("RightForearm")) == Quaternion.IDENTITY:
		_fail("Humanoid skeleton combat pose did not articulate the forearm")
		return
	player.skeleton_rig.reset_pose()
	player.skeleton_rig.apply_locomotion("sprint", 0.8, 0.0, false, 0.1)
	var locomotion_arm_pose: Quaternion = player.skeleton_rig.skeleton.get_bone_pose_rotation(player.skeleton_rig.skeleton.find_bone("LeftUpperArm"))
	player.skeleton_rig.apply_combat(0.0, 0.0, 0.1)
	var layered_arm_pose: Quaternion = player.skeleton_rig.skeleton.get_bone_pose_rotation(player.skeleton_rig.skeleton.find_bone("LeftUpperArm"))
	if absf(locomotion_arm_pose.dot(layered_arm_pose)) < 0.9999:
		_fail("Neutral combat layer incorrectly erased the locomotion arm pose")
		return
	player.skeleton_rig.reset_pose()
	player.skeleton_rig.apply_locomotion("crouch_idle", 0.0, 0.0, true, 0.1)
	if player.skeleton_rig.skeleton.get_bone_pose_rotation(player.skeleton_rig.skeleton.find_bone("Spine")) == Quaternion.IDENTITY:
		_fail("Humanoid skeleton did not blend into a crouched torso pose")
		return
	player.skeleton_rig.reset_pose()
	player.skeleton_rig.apply_locomotion("dodge", 0.0, 0.0, false, 0.1)
	if player.skeleton_rig.skeleton.get_bone_pose_rotation(player.skeleton_rig.skeleton.find_bone("LeftThigh")) == Quaternion.IDENTITY:
		_fail("Humanoid skeleton did not animate the dodge pose")
		return
	player.skeleton_rig.reset_pose()
	if player.skeleton_rig.skeleton.get_bone_pose_rotation(player.skeleton_rig.skeleton.find_bone("LeftThigh")) != Quaternion.IDENTITY:
		_fail("Humanoid skeleton reset did not restore the neutral pose")
		return
	if player.hit_flash_materials.size() < 5:
		_fail("Player damage feedback materials were not registered")
		return
	if player.customization_ui == null:
		_fail("In-game character customization panel was not initialized")
		return
	player.customization_ui.show_panel(player.get_customization_data())
	if not player.customization_ui.visible:
		_fail("Character customization panel did not open")
		return
	player.customization_ui.hide_panel()
	if player.customization_ui.visible:
		_fail("Character customization panel did not close")
		return
	player.customization_ui._select_preset("urban")
	if player.get_customization_data()["shirt"] != Color(0.82, 0.22, 0.12):
		_fail("Customization UI preset selection was not connected to the player")
		return
	if not player.apply_character_preset("street"):
		_fail("Street preset could not be restored")
		return


	# Expanded public core API regression coverage.
	if not player.is_alive() or not player.can_act():
		_fail("Living active player should be able to act")
		return
	if not is_equal_approx(player.get_health_ratio(), 1.0) or not is_equal_approx(player.get_stamina_ratio(), 1.0):
		_fail("Player health or stamina ratio is incorrect at full resources")
		return
	player.set_max_health(150, true)
	if player.max_health != 150 or player.health != 150:
		_fail("Maximum health increase/refill was not applied")
		return
	player.set_max_health(80)
	if player.health != 80 or player.max_health != 80:
		_fail("Maximum health reduction did not clamp current health")
		return
	player.set_max_stamina(150.0, true)
	if not is_equal_approx(player.max_stamina, 150.0) or not is_equal_approx(player.stamina, 150.0):
		_fail("Maximum stamina increase/refill was not applied")
		return
	player.set_max_stamina(80.0)
	if player.stamina > 80.0:
		_fail("Maximum stamina reduction did not clamp current stamina")
		return
	if player.consume_stamina(200.0) or not player.consume_stamina(20.0):
		_fail("Stamina consumption did not enforce available stamina")
		return
	if player.restore_stamina(10.0) <= 0.0 or player.restore_stamina(-1.0) != 0.0:
		_fail("Stamina restoration did not reject invalid amounts")
		return
	if player.set_movement_speeds(0.0, 10.0, 2.0) or player.set_movement_speeds(8.0, 7.0, 2.0):
		_fail("Invalid movement speed profiles were accepted")
		return
	if not player.set_movement_speeds(5.0, 9.0, 2.5) or player.walk_speed != 5.0 or player.sprint_speed != 9.0:
		_fail("Valid movement speed profile was not applied")
		return
	if player.set_interaction_range(-2.0) or not player.set_interaction_range(4.5):
		_fail("Interaction range validation failed")
		return
	if player.set_respawn_position(Vector3(INF, 0.0, 0.0)) or not player.set_respawn_position(Vector3(2.0, 0.5, 3.0)):
		_fail("Respawn position safety validation failed")
		return
	if player.teleport_to(Vector3(NAN, 0.0, 0.0)) or not player.teleport_to(Vector3(7.0, 1.0, 9.0)):
		_fail("Safe teleport validation failed")
		return
	if player.global_position != Vector3(7.0, 1.0, 9.0) or player.velocity != Vector3.ZERO:
		_fail("Teleport did not update position and clear velocity")
		return
	if player.get_weapon_state(999).size() != 0 or not player.has_ammo(0):
		_fail("Weapon state query did not validate slots or detect ammunition")
		return
	var pistol_before: int = player.get_weapon_state(0)["magazine"]
	if player.add_magazine_ammo(-5, 0) != 0 or player.add_magazine_ammo(999, 0) <= 0:
		_fail("Magazine ammunition pickup did not validate or clamp")
		return
	if int(player.get_weapon_state(0)["magazine"]) > int(player.get_weapon_state(0)["capacity"]):
		_fail("Magazine ammunition exceeded weapon capacity")
		return
	player.set_weapon(0)
	if not player.try_reload_weapon() and player.ammo < player.weapon_capacity[0]:
		_fail("Reload API reported failure despite a successful reload")
		return
	if player.get_movement_snapshot().is_empty() or player.get_combat_snapshot().is_empty() or player.get_player_snapshot().is_empty():
		_fail("Player diagnostic snapshots were not generated")
		return
	player.set_player_active(false)
	if player.can_act():
		_fail("Inactive player was still allowed to act")
		return
	player.set_player_active(true)
	if not player.can_act():
		_fail("Reactivated player could not act")
		return
	player.velocity = Vector3(3.0, 4.0, 5.0)
	player.reset_movement_state()
	if player.velocity != Vector3.ZERO or player.crouching:
		_fail("Movement reset did not clear velocity and crouch state")
		return
	player.attack_cooldown = 3.0
	player.shoot_cooldown = 3.0
	player.clear_combat_cooldowns()
	if player.attack_cooldown != 0.0 or player.shoot_cooldown != 0.0:
		_fail("Combat cooldown reset did not clear active cooldowns")
		return
	player.set_respawn_position(Vector3(-3.0, 0.2, 5.0))
	player.health = 1
	player.damage_lock = 0.0
	player.take_damage(999)
	if player.health != player.max_health or player.global_position != player.respawn_position or player.stamina != player.max_stamina:
		_fail("Respawn did not restore core health, stamina and position")
		return
	if player._is_safe_world_position(Vector3(100001.0, 0.0, 0.0)):
		_fail("Out-of-bounds world position was accepted")
		return
	if player.get_horizontal_speed() < 0.0 or player.get_health_ratio() > 1.0 or player.get_stamina_ratio() > 1.0:
		_fail("Player diagnostic ratios or speed returned invalid values")
		return


	# Defense pipeline regression coverage: shield, armor, resistances, guard and parry.
	player.set_health(100)
	player.set_max_shield(100.0, true)
	player.set_armor_maximum(50.0, true)
	player.damage_lock = 0.0
	var defense_events := [0]
	player.shield_changed.connect(func(_value: float, _maximum: float) -> void: defense_events[0] += 1)
	var shield_hit: Dictionary = player.apply_damage(30.0, "bullet")
	if not shield_hit.get("accepted", false) or not is_equal_approx(player.shield, 70.0) or player.health != 100:
		_fail("Shield did not absorb incoming bullet damage before health")
		return
	if defense_events[0] != 1:
		_fail("Shield change did not notify defense HUD listeners")
		return
	player.damage_lock = 0.0
	player.set_shield(0.0)
	var armor_hit: Dictionary = player.apply_damage(20.0, "physical")
	if float(armor_hit.get("armor_lost", 0.0)) != 20.0 or player.health != 100:
		_fail("Armor did not absorb incoming damage")
		return
	player.damage_lock = 0.0
	player.set_armor(0.0)
	if not player.set_damage_resistance("explosive", 0.5):
		_fail("Valid damage resistance was rejected")
		return
	player.apply_damage(20.0, "explosive")
	if player.health != 90:
		_fail("Damage resistance multiplier was not applied correctly")
		return
	player.damage_lock = 0.0
	player.set_health(100)
	player.set_shield(0.0)
	player.set_armor(0.0)
	player.velocity = Vector3.ZERO
	var knockback_source := Node3D.new()
	root.add_child(knockback_source)
	knockback_source.global_position = player.global_position + Vector3.RIGHT
	player.apply_damage(10.0, "physical", knockback_source)
	if player.velocity.x >= 0.0 or player.last_damage_direction.x >= 0.0:
		_fail("Damage from the right did not apply directional knockback")
		return
	knockback_source.queue_free()
	player.damage_lock = 0.0
	player.set_health(100)
	player.velocity = Vector3.ZERO
	player.set_shield(0.0)
	player.set_damage_resistance("physical", 0.0)
	if not player.start_guard() or not player.guarding:
		_fail("Player could not enter the guard state")
		return
	var guard_snapshot: Dictionary = player.get_combat_snapshot()
	if bool(guard_snapshot.get("attack_ready", true)) or bool(guard_snapshot.get("shoot_ready", true)) or player.can_sprint():
		_fail("Combat readiness snapshot did not reflect the active guard state")
		return
	var guarded_hit: Dictionary = player.apply_damage(20.0, "physical")
	if int(guarded_hit.get("health_lost", 0)) != 7:
		_fail("Guard damage reduction did not mitigate frontal/unsourced damage")
		return
	player.stop_guard()
	if player.guarding or player.parry_window_timer > 0.0:
		_fail("Stopping guard did not clear the parry window")
		return
	if not player.set_weapon_ammo(0, 2, 20) or not player.begin_reload():
		_fail("Could not start reload before entering guard")
		return
	if not player.start_guard() or player.is_reloading():
		_fail("Entering guard did not interrupt the active reload")
		return
	player.stop_guard()
	player._set_stamina(50.0)
	player.stamina_regeneration = 100.0
	player.guard_stamina_per_second = 12.0
	Input.action_press("guard")
	player._physics_process(0.25)
	Input.action_release("guard")
	player.stop_guard()
	if player.stamina >= 50.0:
		_fail("Guarding incorrectly regenerated stamina instead of draining it")
		return
	player.stamina_regeneration = 18.0
	if not player.set_weapon_ammo(0, 2, 20) or not player.begin_reload():
		_fail("Could not start reload before simulated vehicle entry")
		return
	player.start_guard()
	player.set_driving(true)
	if player.is_reloading() or player.guarding:
		_fail("Vehicle entry did not clear reload and guard states")
		return
	player.set_driving(false)
	player.guard_stamina_per_second = 12.0
	if not player.set_defense_tuning(20.0, 3.0, 0.0, 8.0, 75.0):
		_fail("Valid defense tuning profile was rejected")
		return
	if player.armor_maximum != 75.0 or player.shield_regeneration != 20.0:
		_fail("Defense tuning profile did not update shield and armor limits")
		return
	if player.get_defense_snapshot().is_empty() or player.get_damage_resistance("explosive") != 0.5:
		_fail("Defense diagnostics or resistance lookup failed")
		return
	if player.get_shield_ratio() < 0.0 or player.get_shield_ratio() > 1.0 or player.get_armor_ratio() < 0.0 or player.get_armor_ratio() > 1.0:
		_fail("Shield or armor ratio escaped the normalized range")
		return
	if player.get_defense_effectiveness() < 0.0 or player.get_defense_effectiveness() > 1.0:
		_fail("Defense effectiveness score escaped the normalized range")
		return
	if not player.can_guard() or player.can_parry() or player.is_guarding():
		_fail("Guard readiness diagnostics are incorrect before guarding")
		return
	if not player.start_guard() or not player.is_guarding() or not player.can_parry():
		_fail("Guard and parry readiness diagnostics are incorrect during the parry window")
		return
	player.stop_guard()
	if player.set_max_shield(-1.0) or player.set_armor_maximum(-1.0):
		_fail("Negative shield or armor maximum was accepted")
		return
	if player.set_damage_resistance("", 0.5) or player.set_damage_resistance("physical", NAN):
		_fail("Invalid damage resistance input was accepted")
		return
	player.stop_guard()
	player.set_shield(0.0)
	player.set_armor(0.0)
	player.set_health(100)
	player.damage_lock = 0.0
	var parry_target := TestParryTarget.new()
	root.add_child(parry_target)
	parry_target.global_position = player.global_position + Vector3(0.0, 0.0, -1.0)
	if not player.start_guard():
		_fail("Player could not open a parry window")
		return
	var parry_result: Dictionary = player.apply_damage(40.0, "melee", parry_target)
	if not parry_result.get("parried", false) or player.health != 100 or parry_target.stun_duration <= 0.0:
		_fail("Timed frontal parry did not negate damage and stun the attacker")
		return
	player.stop_guard()
	parry_target.queue_free()
	player.set_shield(0.0)
	player.set_armor(0.0)
	player.set_max_shield(100.0, true)
	player.set_armor_maximum(50.0, true)
	player.set_health(100)
	player.damage_lock = 0.0

	# Melee sweep must resolve a physics collider to its damage receiver.
	player.global_position = Vector3.ZERO
	player.rotation = Vector3.ZERO
	var melee_target := TestMeleeTarget.new()
	var melee_shape := CollisionShape3D.new()
	var melee_sphere := SphereShape3D.new()
	melee_sphere.radius = 0.4
	melee_shape.shape = melee_sphere
	melee_target.add_child(melee_shape)
	root.add_child(melee_target)
	melee_target.global_position = Vector3(0.0, 1.0, -1.7)
	await physics_frame
	player.attack()
	if melee_target.damage_received != float(player.get_attack_damage()) or melee_target.damage_kind != "melee":
		_fail("Melee shape sweep did not damage the target collider")
		return
	# Physics guards must ignore invalid frame deltas without mutating timers.
	var saved_attack_cooldown := player.attack_cooldown
	var saved_stamina := player.stamina
	player._physics_process(NAN)
	if player.attack_cooldown != saved_attack_cooldown or player.stamina != saved_stamina:
		_fail("Invalid physics delta changed player state")
		return

	# Physics child colliders must resolve to their parent combat receiver.
	var nested_receiver := TestMeleeTarget.new()
	var nested_area := Area3D.new()
	var nested_shape := CollisionShape3D.new()
	var nested_sphere := SphereShape3D.new()
	nested_sphere.radius = 0.35
	nested_shape.shape = nested_sphere
	nested_area.add_child(nested_shape)
	nested_receiver.add_child(nested_area)
	root.add_child(nested_receiver)
	if player._find_damage_receiver(nested_area) != nested_receiver:
		_fail("Child Area3D collider did not resolve to its parent damage receiver")
		return
	nested_receiver.queue_free()

	# A solid obstacle between the player and a melee target must block the hit.
	var melee_blocker := StaticBody3D.new()
	var blocker_shape := CollisionShape3D.new()
	var blocker_sphere := SphereShape3D.new()
	blocker_sphere.radius = 0.5
	blocker_shape.shape = blocker_sphere
	melee_blocker.add_child(blocker_shape)
	root.add_child(melee_blocker)
	melee_blocker.global_position = Vector3(0.0, 1.0, -0.8)
	await physics_frame
	if player._has_clear_combat_line(melee_target):
		_fail("Melee line-of-sight check allowed an intervening obstacle")
		return
	melee_blocker.queue_free()
	melee_target.queue_free()

	# 100 deterministic boundary and round-trip cases for the player core API.
	var core_case_count := 0
	for case_index in range(20):
		var health_limit := 60 + case_index * 5
		player.set_max_health(health_limit, true)
		var health_target := int(float(health_limit) * float(case_index + 1) / 20.0)
		player.set_health(health_target)
		if player.health != health_target or player.get_health_ratio() < 0.0 or player.get_health_ratio() > 1.0:
			_fail("Core health boundary case %d failed" % case_index)
			return
		core_case_count += 1

		var stamina_limit := 50.0 + float(case_index) * 3.0
		player.set_max_stamina(stamina_limit, true)
		var stamina_cost := stamina_limit / float(case_index + 2)
		if not player.consume_stamina(stamina_cost):
			_fail("Core stamina consumption case %d failed" % case_index)
			return
		player.restore_stamina(stamina_cost)
		if player.stamina > player.max_stamina or player.stamina < 0.0:
			_fail("Core stamina bounds case %d failed" % case_index)
			return
		core_case_count += 1

		var walk_value := 3.0 + float(case_index) * 0.25
		var sprint_value := walk_value + 2.0 + float(case_index) * 0.1
		var crouch_value := walk_value * 0.4
		if not player.set_movement_speeds(walk_value, sprint_value, crouch_value):
			_fail("Core movement profile case %d was rejected" % case_index)
			return
		if not is_equal_approx(player.walk_speed, walk_value) or player.sprint_speed < player.walk_speed or player.crouch_speed > player.walk_speed:
			_fail("Core movement profile case %d produced invalid speeds" % case_index)
			return
		core_case_count += 1

		var range_value := 1.0 + float(case_index) * 0.5
		if not player.set_interaction_range(range_value) or not is_equal_approx(player.interaction_range, range_value):
			_fail("Core interaction range case %d failed" % case_index)
			return
		core_case_count += 1

		var safe_position := Vector3(float(case_index) - 10.0, 0.5 + float(case_index) * 0.1, 10.0 - float(case_index))
		if not player.set_respawn_position(safe_position) or not player.teleport_to(safe_position):
			_fail("Core position round-trip case %d failed" % case_index)
			return
		if player.global_position.distance_to(safe_position) > 0.001:
			_fail("Core position round-trip case %d did not preserve position" % case_index)
			return
		core_case_count += 1

	if core_case_count != 100:
		_fail("Expected 100 core boundary cases, ran %d" % core_case_count)
		return

	print("PLAYER CHARACTER AUDIT PASSED: melee sweep, timed reload, damage knockback, defense/parry, and 100 core boundary cases")
	print("Verified: player initialization, expanded 22-bone humanoid Skeleton3D, hand/head/foot equipment sockets, player equipment API, blended locomotion, crouch/dodge poses, articulated combat forearms, neutral-pose reset, procedural mesh animation, customization panel, preset wiring, profile persistence, generic interaction, and shop purchase routing.")
	quit(0)

func _fail(message: String) -> void:
	push_error("PLAYER CHARACTER AUDIT FAILED: " + message)
	quit(1)
