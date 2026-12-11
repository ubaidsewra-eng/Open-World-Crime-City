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


const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const SHOP_INTERACTABLE_SCRIPT = preload("res://scripts/player_shop_interactable.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var player = PLAYER_SCRIPT.new()
	root.add_child(player)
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

	print("PLAYER CHARACTER AUDIT PASSED")
	print("Verified: player initialization, expanded 22-bone humanoid Skeleton3D, hand/head/foot equipment sockets, player equipment API, blended locomotion, crouch/dodge poses, articulated combat forearms, neutral-pose reset, procedural mesh animation, customization panel, preset wiring, profile persistence, generic interaction, and shop purchase routing.")
	quit(0)

func _fail(message: String) -> void:
	push_error("PLAYER CHARACTER AUDIT FAILED: " + message)
	quit(1)
