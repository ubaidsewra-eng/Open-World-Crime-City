extends CharacterBody3D
class_name CityPlayer

const MOBILE_CONTROLS_SCRIPT = preload("res://scripts/mobile_controls.gd")
const VISUAL_ASSET_LOADER = preload("res://scripts/visual_asset_loader.gd")
const CUSTOMIZATION_UI_SCRIPT = preload("res://scripts/player_customization_ui.gd")
const SKELETON_RIG_SCRIPT = preload("res://scripts/player_skeleton_rig.gd")

signal health_changed(value: int)
signal player_died
signal ammo_changed(value: int)
signal weapon_changed(name: String, current_ammo: int, capacity: int)
signal stamina_changed(value: float)
signal movement_state_changed(state: String, horizontal_speed: float)
signal interaction_available(target: Node, prompt: String)
signal customization_changed(data: Dictionary)
signal shield_changed(value: float, maximum: float)
signal armor_changed(value: float)
signal damage_received(amount: float, health_lost: int, damage_type: String, source: Node)
signal guard_state_changed(guarding: bool)
signal parry_succeeded(source: Node)
signal reload_started(weapon_name: String, duration: float)
signal reload_completed(weapon_name: String, rounds_loaded: int)
signal reload_cancelled(weapon_name: String)

@export var walk_speed := 6.0
@export var sprint_speed := 9.0
@export var crouch_speed := 3.2
@export var jump_velocity := 5.2
@export var ground_acceleration := 26.0
@export var sprint_acceleration := 32.0
@export var ground_deceleration := 34.0
@export var air_acceleration := 8.0
@export var air_control := 0.55
@export var turn_speed := 12.0
@export var coyote_duration := 0.14
@export var jump_buffer_duration := 0.16
@export var max_stamina := 100.0
@export var sprint_stamina_cost := 22.0
@export var stamina_regeneration := 18.0
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var active := true
var vehicle: Node3D
var camera_pivot: Node3D
var follow_camera: Camera3D
@export var touch_look_sensitivity := 0.006
@export var mouse_look_sensitivity := 0.0025
var health := 100
var max_health := 100
var damage_lock := 0.0
var attack_cooldown := 0.0
var shoot_cooldown := 0.0
var ammo := 12
var weapon_index := 0
var weapon_names: Array[String] = ["PISTOL", "SMG", "SHOTGUN"]
var weapon_capacity: Array[int] = [12, 60, 8]
var weapon_damage: Array[int] = [50, 22, 95]
var weapon_fire_delay: Array[float] = [0.28, 0.11, 0.82]
var weapon_range: Array[float] = [45.0, 38.0, 26.0]
var weapon_ammo: Array[int] = [12, 60, 8]
var weapon_reserve: Array[int] = [48, 180, 24]
var weapon_reload_duration: Array[float] = [1.15, 1.55, 1.35]
var reload_timer := 0.0
var reload_weapon_index := -1
var stamina := 100.0
var weapon_model: Node3D
var respawn_position := Vector3(-3, 0.2, 5)
var dodge_timer := 0.0
var dodge_cooldown := 0.0
var dodge_direction := Vector3.FORWARD
var fall_peak_speed := 0.0
var player_collider: CollisionShape3D
var player_body_mesh: Node3D
var crouching := false
var movement_animation_time := 0.0
var landing_bob := 0.0
var was_on_floor := true
var body_home_y := 0.9
var camera_home_y := 1.55
var weapon_home_position := Vector3(0.48, 1.12, -0.48)
var mobile_controls: CanvasLayer
var customization_ui: CanvasLayer
var procedural_character_root: Node3D
var imported_character_model: Node3D
var imported_character_animation: AnimationPlayer
var imported_character_skeleton: Skeleton3D
var imported_character_bones: Dictionary = {}
var imported_character_base_rotations: Dictionary = {}
var hit_reaction_timer := 0.0
var combo_window_timer := 0.0
var combo_step := 0
var skeleton_rig: CityPlayerSkeletonRig
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var torso_visual: MeshInstance3D
var head_visual: Node3D
var attack_animation_timer := 0.0
var shot_recoil_timer := 0.0
var hit_flash_timer := 0.0
var hit_flash_materials: Array[StandardMaterial3D] = []
var sprint_recovery_lockout := 0.0
var movement_state := "idle"
var current_interaction_target: Node
var interaction_range := 3.0
@export var melee_damage := 35
@export var melee_range := 2.8
@export var melee_height := 1.0
@export var melee_combo_damage_bonus := 5
@export var dodge_speed := 15.0
@export var dodge_duration := 0.22
@export var dodge_stamina_cost := 20.0
@export var dodge_invulnerability := 0.35
@export var dodge_cooldown_duration := 1.15
@export var fall_damage_threshold := 14.0
@export var fall_damage_scale := 3.0
@export var maximum_fall_damage := 45
@export var interaction_line_of_sight := false
@export var interaction_vertical_tolerance := 2.5
@export var max_shield := 100.0
@export var shield_regeneration := 14.0
@export var shield_regeneration_delay := 4.0
@export var health_regeneration := 0.0
@export var health_regeneration_delay := 8.0
@export var armor_rating := 0.0
@export var armor_maximum := 100.0
@export var guard_damage_multiplier := 0.35
@export var guard_stamina_per_second := 12.0
@export var damage_knockback := 4.0
@export var damage_vertical_knockback := 1.2
@export var parry_window_duration := 0.22
@export var parry_stamina_cost := 8.0
@export var parry_damage_multiplier := 0.0
@export var parry_stun_duration := 0.8
@export var damage_resistances: Dictionary = {
	"physical": 0.0,
	"bullet": 0.0,
	"melee": 0.0,
	"explosive": 0.0,
	"fall": 0.0
}
var shield := 100.0
var shield_regeneration_timer := 0.0
var health_regeneration_timer := 0.0
var health_regeneration_accumulator := 0.0
var guarding := false
var guard_timer := 0.0
var parry_window_timer := 0.0
var last_damage_type := "physical"
var last_damage_direction := Vector3.ZERO
var last_damage_source: Node
var character_materials: Dictionary = {}
var character_customization: Dictionary = {
	"jacket": Color(0.055, 0.12, 0.24),
	"shirt": Color(0.12, 0.34, 0.72),
	"pants": Color(0.075, 0.09, 0.12),
	"skin": Color(0.68, 0.47, 0.34),
	"hair": Color(0.025, 0.03, 0.04),
	"eyes": Color(0.018, 0.022, 0.028),
	"footwear": Color(0.025, 0.03, 0.04),
	"belt": Color(0.08, 0.085, 0.095)
}

func _ready() -> void:
	name = "Player"
	add_to_group("city_player")
	var collider := CollisionShape3D.new()
	player_collider = collider
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)
	# This is a transform-only parent for the procedural character parts.
	# A MeshInstance3D with mesh=null caused repeated renderer errors every frame.
	var body_root := Node3D.new()
	body_root.name = "CharacterVisualRoot"
	player_body_mesh = body_root
	body_root.position.y = 0.9
	body_home_y = 0.9
	add_child(body_root)
	skeleton_rig = SKELETON_RIG_SCRIPT.new()
	body_root.add_child(skeleton_rig)
	_build_character_visuals()
	_load_character_customization()
	_load_imported_character_model()
	_apply_imported_character_customization()
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 1.55, 0)
	camera_home_y = 1.55
	add_child(camera_pivot)
	follow_camera = Camera3D.new()
	follow_camera.position = Vector3(0, 2.0, 5.5)
	follow_camera.rotation_degrees.x = -14
	follow_camera.current = true
	camera_pivot.add_child(follow_camera)
	_build_weapon_model()
	if OS.has_feature("mobile"):
		mobile_controls = MOBILE_CONTROLS_SCRIPT.new()
		mobile_controls.name = "MobileControls"
		get_tree().root.add_child(mobile_controls)
		mobile_controls.look_delta.connect(_on_touch_look)
		mobile_controls.customization_requested.connect(_toggle_customization_panel)
	customization_ui = CUSTOMIZATION_UI_SCRIPT.new()
	customization_ui.name = "PlayerCustomizationUI"
	add_child(customization_ui)
	customization_ui.preset_requested.connect(apply_character_preset)
	customization_ui.colors_requested.connect(_on_customization_colors_requested)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8:
		_toggle_customization_panel()
		get_viewport().set_input_as_handled()
		return
	if not active or OS.has_feature("mobile") or follow_camera == null:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_camera_look(event.relative, mouse_look_sensitivity)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_VISIBLE

func _on_touch_look(delta: Vector2) -> void:
	if active:
		_apply_camera_look(delta, touch_look_sensitivity)

func _apply_camera_look(delta: Vector2, sensitivity: float) -> void:
	if camera_pivot == null or not is_finite(delta.x) or not is_finite(delta.y) or not is_finite(sensitivity):
		return
	var safe_sensitivity := clampf(sensitivity, 0.0001, 0.05)
	rotation.y = wrapf(rotation.y - delta.x * safe_sensitivity, -PI, PI)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - delta.y * safe_sensitivity, deg_to_rad(-65.0), deg_to_rad(35.0))

func _physics_process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	damage_lock = maxf(0.0, damage_lock - delta)
	shield_regeneration_timer = maxf(0.0, shield_regeneration_timer - delta)
	health_regeneration_timer = maxf(0.0, health_regeneration_timer - delta)
	guard_timer = maxf(0.0, guard_timer - delta)
	parry_window_timer = maxf(0.0, parry_window_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	_update_reload(delta)
	shoot_cooldown = maxf(0.0, shoot_cooldown - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	attack_animation_timer = maxf(0.0, attack_animation_timer - delta)
	hit_reaction_timer = maxf(0.0, hit_reaction_timer - delta)
	combo_window_timer = maxf(0.0, combo_window_timer - delta)
	if combo_window_timer <= 0.0:
		combo_step = 0
	shot_recoil_timer = maxf(0.0, shot_recoil_timer - delta)
	hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	_update_hit_flash()
	sprint_recovery_lockout = maxf(0.0, sprint_recovery_lockout - delta)
	_update_defensive_regeneration(delta)
	if not active or not is_alive() or is_instance_valid(vehicle):
		return
	if InputMap.has_action("guard"):
		if Input.is_action_pressed("guard"):
			if not guarding:
				start_guard()
		else:
			stop_guard()
	if guarding:
		_set_stamina(stamina - guard_stamina_per_second * delta)
		if stamina <= 0.0:
			stop_guard()

	_set_crouch(Input.is_action_pressed("crouch"))
	if Input.is_action_just_pressed("attack"):
		attack()
	if Input.is_action_pressed("shoot"):
		shoot()
	if Input.is_action_just_pressed("reload"):
		begin_reload()
	if Input.is_action_just_pressed("weapon_next"):
		switch_weapon()

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_duration
	else:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
	if is_on_floor():
		coyote_timer = coyote_duration
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = -0.5

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0 and not crouching:
		try_jump()

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var has_move_input := direction.length_squared() > 0.01
	var sprinting := has_move_input and Input.is_action_pressed("sprint") and stamina > 0.5 and sprint_recovery_lockout <= 0.0 and not crouching and not guarding
	var target_speed := crouch_speed if crouching else (sprint_speed if sprinting else walk_speed)
	var target_velocity := direction * target_speed
	var acceleration := ground_acceleration
	if sprinting:
		acceleration = sprint_acceleration
	if not is_on_floor():
		acceleration = air_acceleration * air_control
	if has_move_input:
		velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
		velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	else:
		var braking := ground_deceleration if is_on_floor() else air_acceleration * 0.35
		velocity.x = move_toward(velocity.x, 0.0, braking * delta)
		velocity.z = move_toward(velocity.z, 0.0, braking * delta)

	if sprinting:
		_set_stamina(stamina - sprint_stamina_cost * delta)
		if stamina <= 0.01:
			sprint_recovery_lockout = maxf(sprint_recovery_lockout, 1.0)
	elif not guarding:
		_set_stamina(stamina + stamina_regeneration * delta)

	if Input.is_action_just_pressed("dodge"):
		try_dodge(direction if has_move_input else -global_transform.basis.z)
	if dodge_timer > 0.0:
		velocity.x = dodge_direction.x * dodge_speed
		velocity.z = dodge_direction.z * dodge_speed

	var falling := not is_on_floor()
	if falling:
		fall_peak_speed = maxf(fall_peak_speed, -velocity.y)
	move_and_slide()
	_update_movement_presentation(delta)
	_update_interaction_hint()
	if falling and is_on_floor():
		if fall_peak_speed > fall_damage_threshold:
			var fall_damage := mini(maximum_fall_damage, int((fall_peak_speed - fall_damage_threshold + 2.0) * fall_damage_scale))
			apply_damage(float(maxi(0, fall_damage)), "fall", null)
		fall_peak_speed = 0.0

	if Input.is_action_just_pressed("interact"):
		if not _try_interact_with_target():
			var nearest: CityVehicle
			var nearest_distance := 4.0
			for candidate in get_tree().get_nodes_in_group("drivable_vehicles"):
				if not is_instance_valid(candidate) or not candidate is CityVehicle:
					continue
				var distance := global_position.distance_to(candidate.global_position)
				if distance < nearest_distance and candidate.driver == null:
					nearest = candidate
					nearest_distance = distance
			if nearest:
				try_enter_vehicle(nearest)

func _set_stamina(value: float) -> void:
	var previous_stamina := stamina
	var next_value := clampf(value, 0.0, maxf(0.0, max_stamina))
	if is_equal_approx(previous_stamina, next_value):
		return
	stamina = next_value
	# Keep the existing HUD update cadence: emit on visible whole-point changes,
	# including the immediate cost of a dodge, without flooding UI listeners.
	if int(previous_stamina) != int(stamina):
		stamina_changed.emit(stamina)


func _set_crouch(should_crouch: bool) -> void:
	if player_collider == null or player_body_mesh == null:
		return
	if should_crouch == crouching:
		return
	if not should_crouch:
		var clearance := KinematicCollision3D.new()
		if test_move(global_transform, Vector3.UP * 0.55, clearance):
			return
	crouching = should_crouch
	var capsule := player_collider.shape as CapsuleShape3D
	capsule.height = 1.2 if crouching else 1.8
	player_collider.position.y = 0.6 if crouching else 0.9
	player_body_mesh.scale.y = 0.67 if crouching else 1.0
	player_body_mesh.position.y = 0.6 if crouching else 0.9
	body_home_y = 0.6 if crouching else 0.9
	camera_home_y = 1.05 if crouching else 1.55
	player_body_mesh.position.y = body_home_y
	camera_pivot.position.y = camera_home_y


func _update_movement_presentation(delta: float) -> void:
	if player_body_mesh == null or camera_pivot == null:
		return
	movement_animation_time += delta
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var grounded := is_on_floor()
	var next_state := "idle"
	if dodge_timer > 0.0:
		next_state = "dodge"
	elif not grounded:
		next_state = "jump" if velocity.y > 0.0 else "fall"
	elif crouching:
		next_state = "crouch_move" if horizontal_speed > 0.35 else "crouch_idle"
	elif horizontal_speed > sprint_speed * 0.82:
		next_state = "sprint"
	elif horizontal_speed > 0.35:
		next_state = "run" if horizontal_speed > walk_speed * 0.82 else "walk"
	if next_state != movement_state:
		movement_state = next_state
		movement_state_changed.emit(movement_state, horizontal_speed)
	if grounded and not was_on_floor:
		landing_bob = minf(landing_bob + 0.16 + horizontal_speed * 0.008, 0.28)
	was_on_floor = grounded
	landing_bob = move_toward(landing_bob, 0.0, delta * 0.9)

	var movement_ratio := clampf(horizontal_speed / maxf(sprint_speed, 0.1), 0.0, 1.0)
	var stride_rate := 7.0 + movement_ratio * 7.0
	var stride := sin(movement_animation_time * stride_rate)
	var bob_amount := 0.0
	if grounded and horizontal_speed > 0.35:
		bob_amount = absf(stride) * (0.025 + movement_ratio * 0.045)
	if crouching:
		bob_amount *= 0.45

	player_body_mesh.position.y = body_home_y + bob_amount - landing_bob * 0.22
	var lean_target := 0.0
	if grounded and horizontal_speed > 0.5:
		lean_target = -clampf(horizontal_speed / sprint_speed, 0.0, 1.0) * 0.07
	player_body_mesh.rotation.z = lerp_angle(player_body_mesh.rotation.z, lean_target, minf(1.0, delta * 9.0))
	var limb_swing := stride * movement_ratio * (0.48 if not crouching else 0.18)
	if not grounded:
		limb_swing = -0.18
	if dodge_timer > 0.0:
		limb_swing = -0.65
	var jump_pose := 0.0 if grounded else clampf(absf(velocity.y) / maxf(jump_velocity, 0.1), 0.0, 1.0)
	if skeleton_rig:
		skeleton_rig.apply_locomotion(movement_state, stride, jump_pose, crouching, delta)
		skeleton_rig.apply_combat(attack_animation_timer / 0.42, shot_recoil_timer / 0.13, delta)
	if left_leg_pivot:
		var leg_target := limb_swing
		var right_leg_target := -limb_swing
		if not grounded:
			leg_target = -0.38
			right_leg_target = -0.18
		left_leg_pivot.rotation.x = lerpf(left_leg_pivot.rotation.x, leg_target, minf(1.0, delta * 14.0))
		right_leg_pivot.rotation.x = lerpf(right_leg_pivot.rotation.x, right_leg_target, minf(1.0, delta * 14.0))
		var left_arm_target := -limb_swing * 0.72
		var right_arm_target := limb_swing * 0.72
		if not grounded:
			left_arm_target = -0.9 * jump_pose
			right_arm_target = -0.75 * jump_pose
		if attack_animation_timer > 0.0:
			right_arm_target = -2.0 * (attack_animation_timer / 0.42)
		elif shot_recoil_timer > 0.0:
			right_arm_target = -0.9 - 0.35 * (shot_recoil_timer / 0.14)
		left_arm_pivot.rotation.x = lerpf(left_arm_pivot.rotation.x, left_arm_target, minf(1.0, delta * 16.0))
		right_arm_pivot.rotation.x = lerpf(right_arm_pivot.rotation.x, right_arm_target, minf(1.0, delta * 18.0))
		left_arm_pivot.rotation.z = lerpf(left_arm_pivot.rotation.z, 0.12 if not grounded else 0.0, minf(1.0, delta * 10.0))
		right_arm_pivot.rotation.z = lerpf(right_arm_pivot.rotation.z, -0.12 if not grounded else 0.0, minf(1.0, delta * 10.0))
		# Keep the visible procedural mesh driven by the same humanoid bone poses.
		if skeleton_rig:
			left_leg_pivot.rotation = skeleton_rig.get_bone_rotation("LeftThigh").get_euler()
			right_leg_pivot.rotation = skeleton_rig.get_bone_rotation("RightThigh").get_euler()
			left_arm_pivot.rotation = skeleton_rig.get_bone_rotation("LeftUpperArm").get_euler()
			right_arm_pivot.rotation = skeleton_rig.get_bone_rotation("RightUpperArm").get_euler()
	if torso_visual:
		var breathing := sin(movement_animation_time * 2.1) * 0.008 if grounded and horizontal_speed < 0.5 else 0.0
		torso_visual.scale.y = lerpf(torso_visual.scale.y, 1.0 + breathing, minf(1.0, delta * 5.0))
	if head_visual:
		var head_yaw := sin(movement_animation_time * 0.75) * 0.035 if grounded and horizontal_speed < 0.5 else 0.0
		head_visual.rotation.y = lerpf(head_visual.rotation.y, head_yaw, minf(1.0, delta * 3.0))
	var camera_bob := bob_amount * 0.45 - landing_bob * 0.35
	camera_pivot.position.y = lerpf(camera_pivot.position.y, camera_home_y + camera_bob, minf(1.0, delta * 10.0))
	if weapon_model:
		var weapon_bob := bob_amount * 0.65
		weapon_model.position.y = lerpf(weapon_model.position.y, weapon_home_position.y + weapon_bob, minf(1.0, delta * 12.0))
	_update_imported_character_animation(horizontal_speed, grounded, delta)


func _build_character_visuals() -> void:
	procedural_character_root = Node3D.new()
	procedural_character_root.name = "ProceduralCharacterFallback"
	player_body_mesh.add_child(procedural_character_root)
	var jacket := _character_material(character_customization["jacket"], 0.05)
	var shirt := _character_material(character_customization["shirt"], 0.0)
	var pants := _character_material(character_customization["pants"], 0.0)
	var skin := _character_material(character_customization["skin"], 0.0)
	var shoes := _character_material(character_customization["footwear"], 0.15)
	var hair_material := _character_material(character_customization["hair"], 0.0)
	var eyes_material := _character_material(character_customization["eyes"], 0.0)
	var belt_material := _character_material(character_customization["belt"], 0.35)
	hit_flash_materials = [jacket, shirt, pants, skin, shoes, hair_material, eyes_material, belt_material]
	character_materials = {"jacket": jacket, "shirt": shirt, "pants": pants, "skin": skin, "hair": hair_material, "eyes": eyes_material, "footwear": shoes, "belt": belt_material}
	torso_visual = MeshInstance3D.new()
	torso_visual.name = "Torso"
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.27
	torso_mesh.height = 0.82
	torso_visual.mesh = torso_mesh
	torso_visual.position.y = 0.12
	torso_visual.material_override = jacket
	procedural_character_root.add_child(torso_visual)

	var chest := MeshInstance3D.new()
	var chest_mesh := BoxMesh.new()
	chest_mesh.size = Vector3(0.48, 0.22, 0.31)
	chest.mesh = chest_mesh
	chest.position = Vector3(0, 0.25, -0.015)
	chest.material_override = shirt
	procedural_character_root.add_child(chest)

	head_visual = Node3D.new()
	head_visual.name = "HeadPivot"
	head_visual.position.y = 0.68
	procedural_character_root.add_child(head_visual)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.17
	head_mesh.height = 0.34
	head.mesh = head_mesh
	head.material_override = skin
	head_visual.add_child(head)
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.023
		eye_mesh.height = 0.045
		eye.mesh = eye_mesh
		eye.position = Vector3(side * 0.065, 0.015, -0.153)
		eye.material_override = eyes_material
		head_visual.add_child(eye)
	var nose := MeshInstance3D.new()
	var nose_mesh := SphereMesh.new()
	nose_mesh.radius = 0.026
	nose_mesh.height = 0.055
	nose.mesh = nose_mesh
	nose.scale = Vector3(0.75, 0.8, 0.7)
	nose.position = Vector3(0.0, -0.035, -0.165)
	nose.material_override = skin
	head_visual.add_child(nose)

	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.176
	hair_mesh.height = 0.18
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 0.11, 0.015)
	hair.material_override = hair_material
	head_visual.add_child(hair)

	left_leg_pivot = _make_limb_pivot(Vector3(-0.145, -0.18, 0), 0.115, 0.68, pants)
	right_leg_pivot = _make_limb_pivot(Vector3(0.145, -0.18, 0), 0.115, 0.68, pants)
	procedural_character_root.add_child(left_leg_pivot)
	procedural_character_root.add_child(right_leg_pivot)
	_add_character_shoe(left_leg_pivot, shoes)
	_add_character_shoe(right_leg_pivot, shoes)
	left_arm_pivot = _make_limb_pivot(Vector3(-0.34, 0.38, 0), 0.095, 0.62, jacket)
	right_arm_pivot = _make_limb_pivot(Vector3(0.34, 0.38, 0), 0.095, 0.62, jacket)
	procedural_character_root.add_child(left_arm_pivot)
	procedural_character_root.add_child(right_arm_pivot)

	var left_hand := MeshInstance3D.new()
	var hand_mesh := SphereMesh.new()
	hand_mesh.radius = 0.09
	left_hand.mesh = hand_mesh
	left_hand.position = Vector3(0, -0.59, -0.01)
	left_hand.material_override = skin
	left_arm_pivot.add_child(left_hand)
	var right_hand := left_hand.duplicate() as MeshInstance3D
	right_arm_pivot.add_child(right_hand)

	var belt := MeshInstance3D.new()
	var belt_mesh := BoxMesh.new()
	belt_mesh.size = Vector3(0.43, 0.09, 0.29)
	belt.mesh = belt_mesh
	belt.position.y = -0.25
	belt.material_override = belt_material
	procedural_character_root.add_child(belt)

func _on_customization_colors_requested(colors: Dictionary) -> void:
	apply_customization(colors, true)


func _toggle_customization_panel() -> void:
	if not is_instance_valid(customization_ui) or not active:
		return
	if customization_ui.visible:
		customization_ui.hide_panel()
	else:
		customization_ui.show_panel(get_customization_data())


func get_customization_data() -> Dictionary:
	return character_customization.duplicate(true)


func apply_customization(data: Dictionary, persist: bool = true) -> void:
	var allowed := ["jacket", "shirt", "pants", "skin", "hair", "eyes", "footwear", "belt"]
	for key in allowed:
		if data.has(key) and data[key] is Color:
			character_customization[key] = data[key]
	for key in character_materials:
		var material := character_materials[key] as StandardMaterial3D
		if material:
			material.albedo_color = character_customization[key]
	_apply_imported_character_customization()
	if persist:
		_save_character_customization()
	customization_changed.emit(get_customization_data())


func apply_character_preset(preset_name: String) -> bool:
	var presets := {
		"street": {"jacket": Color(0.055, 0.12, 0.24), "shirt": Color(0.12, 0.34, 0.72), "pants": Color(0.075, 0.09, 0.12), "hair": Color(0.025, 0.03, 0.04)},
		"urban": {"jacket": Color(0.16, 0.17, 0.19), "shirt": Color(0.82, 0.22, 0.12), "pants": Color(0.12, 0.13, 0.15), "hair": Color(0.035, 0.025, 0.02)},
		"stealth": {"jacket": Color(0.025, 0.045, 0.055), "shirt": Color(0.08, 0.12, 0.13), "pants": Color(0.025, 0.035, 0.04), "hair": Color(0.008, 0.01, 0.012)},
		"coastal": {"jacket": Color(0.12, 0.32, 0.38), "shirt": Color(0.82, 0.72, 0.48), "pants": Color(0.24, 0.28, 0.29), "hair": Color(0.12, 0.07, 0.035)},
		"royal": {"jacket": Color(0.19, 0.055, 0.27), "shirt": Color(0.78, 0.58, 0.16), "pants": Color(0.08, 0.07, 0.13), "hair": Color(0.025, 0.018, 0.012)}
	}
	if not presets.has(preset_name):
		return false
	apply_customization(presets[preset_name], true)
	return true


func _save_character_customization() -> void:
	var config := ConfigFile.new()
	for key in character_customization:
		config.set_value("appearance", key, character_customization[key])
	config.save("user://player_profile.cfg")


func _load_character_customization() -> void:
	var config := ConfigFile.new()
	if config.load("user://player_profile.cfg") != OK:
		return
	var loaded: Dictionary = {}
	for key in character_customization:
		var value = config.get_value("appearance", key, character_customization[key])
		if value is Color:
			loaded[key] = value
	apply_customization(loaded, false)


func _find_nearest_interactable() -> Node:
	var nearest: Node
	var nearest_distance := interaction_range
	for candidate in get_tree().get_nodes_in_group("player_interactables"):
		if not is_instance_valid(candidate) or not candidate is Node3D or not candidate.has_method("interact"):
			continue
		var candidate_3d := candidate as Node3D
		var offset := candidate_3d.global_position - global_position
		if absf(offset.y) > interaction_vertical_tolerance:
			continue
		var distance := offset.length()
		if distance > nearest_distance:
			continue
		if interaction_line_of_sight and not _has_clear_interaction_line(candidate_3d):
			continue
		nearest = candidate
		nearest_distance = distance
	return nearest


func _update_interaction_hint() -> void:
	var nearest := _find_nearest_interactable()
	if nearest == current_interaction_target:
		return
	current_interaction_target = nearest
	var prompt := ""
	if is_instance_valid(nearest):
		prompt = str(nearest.call("get_interaction_prompt")) if nearest.has_method("get_interaction_prompt") else "INTERACT"
	interaction_available.emit(nearest, prompt)


func _try_interact_with_target() -> bool:
	var target := _find_nearest_interactable()
	if not is_instance_valid(target) or not can_act():
		return false
	if not target is Node3D or not target.has_method("interact"):
		return false
	if not can_interact_with(target):
		return false
	target.call("interact", self)
	return true



func _add_character_shoe(parent: Node3D, material: Material) -> void:
	var shoe := MeshInstance3D.new()
	shoe.name = "Footwear"
	var shoe_mesh := BoxMesh.new()
	shoe_mesh.size = Vector3(0.22, 0.12, 0.34)
	shoe.mesh = shoe_mesh
	shoe.position = Vector3(0.0, -0.61, -0.045)
	shoe.material_override = material
	parent.add_child(shoe)


func _update_hit_flash() -> void:
	var flash := hit_flash_timer > 0.0
	for material in hit_flash_materials:
		if is_instance_valid(material):
			material.emission_enabled = flash
			material.emission = Color(0.8, 0.035, 0.025) if flash else Color.BLACK


func _make_limb_pivot(origin: Vector3, radius: float, length: float, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = origin
	var limb := MeshInstance3D.new()
	var limb_mesh := CapsuleMesh.new()
	limb_mesh.radius = radius
	limb_mesh.height = length
	limb.mesh = limb_mesh
	limb.position.y = -length * 0.43
	limb.material_override = material
	pivot.add_child(limb)
	return pivot

func _character_material(color: Color, metallic: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.72
	return material

func set_driving(value: bool) -> void:
	active = not value
	if value:
		cancel_reload()
		stop_guard()
		dodge_timer = 0.0
	if value and is_instance_valid(customization_ui):
		customization_ui.hide_panel()
	visible = not value
	set_physics_process(not value)
	if mobile_controls:
		mobile_controls.visible = true
		mobile_controls.set_driving(value)


# Core action helpers centralize jump, dodge, aiming and interaction rules.
func try_jump() -> bool:
	if not can_act() or crouching or (not is_on_floor() and coyote_timer <= 0.0):
		return false
	velocity.y = clampf(jump_velocity, 1.0, 20.0)
	jump_buffer_timer = 0.0
	coyote_timer = 0.0
	return true

func try_dodge(direction: Vector3 = Vector3.ZERO) -> bool:
	if not can_act() or guarding or not is_on_floor() or dodge_cooldown > 0.0 or dodge_timer > 0.0:
		return false
	if not is_finite(dodge_stamina_cost) or dodge_stamina_cost < 0.0 or stamina < dodge_stamina_cost:
		return false
	var flat_direction := Vector3(direction.x, 0.0, direction.z)
	if flat_direction.length_squared() < 0.0001:
		flat_direction = -global_transform.basis.z
	dodge_direction = flat_direction.normalized()
	dodge_timer = clampf(dodge_duration, 0.05, 1.0)
	dodge_cooldown = clampf(dodge_cooldown_duration, dodge_timer, 10.0)
	_set_stamina(stamina - dodge_stamina_cost)
	damage_lock = maxf(damage_lock, clampf(dodge_invulnerability, 0.0, 1.0))
	return true

func set_combat_tuning(new_melee_damage: int, new_melee_range: float, new_combo_bonus: int) -> bool:
	if new_melee_damage <= 0 or new_combo_bonus < 0 or not is_finite(new_melee_range) or new_melee_range <= 0.0:
		return false
	melee_damage = clampi(new_melee_damage, 1, 10000)
	melee_range = clampf(new_melee_range, 0.5, 6.0)
	melee_combo_damage_bonus = clampi(new_combo_bonus, 0, 1000)
	return true

func set_dodge_tuning(speed: float, duration: float, stamina_cost: float, cooldown: float, invulnerability: float) -> bool:
	for value in [speed, duration, stamina_cost, cooldown, invulnerability]:
		if not is_finite(value):
			return false
	if speed <= 0.0 or duration <= 0.0 or stamina_cost < 0.0 or cooldown < duration or invulnerability < 0.0:
		return false
	dodge_speed = clampf(speed, 1.0, 40.0)
	dodge_duration = clampf(duration, 0.05, 1.0)
	dodge_stamina_cost = clampf(stamina_cost, 0.0, max_stamina)
	dodge_cooldown_duration = clampf(cooldown, dodge_duration, 10.0)
	dodge_invulnerability = clampf(invulnerability, 0.0, 1.0)
	return true

func get_ammo_snapshot() -> Dictionary:
	var result := {}
	for index in range(weapon_names.size()):
		if index >= weapon_ammo.size() or index >= weapon_capacity.size() or index >= weapon_reserve.size():
			continue
		result[weapon_names[index]] = {
			"magazine": clampi(weapon_ammo[index], 0, maxi(0, weapon_capacity[index])),
			"capacity": maxi(0, weapon_capacity[index]),
			"reserve": maxi(0, weapon_reserve[index])
		}
	return result

func get_weapon_count() -> int:
	return mini(weapon_names.size(), mini(weapon_ammo.size(), mini(weapon_capacity.size(), weapon_reserve.size())))

func has_weapon(index: int) -> bool:
	return index >= 0 and index < get_weapon_count() and not weapon_names[index].is_empty()

func get_current_weapon_name() -> String:
	return weapon_names[weapon_index] if has_weapon(weapon_index) else ""

func get_reserve_ammo(index: int = -1) -> int:
	var slot := weapon_index if index < 0 else index
	return maxi(0, weapon_reserve[slot]) if slot >= 0 and slot < weapon_reserve.size() else 0

func get_magazine_ammo(index: int = -1) -> int:
	var slot := weapon_index if index < 0 else index
	return clampi(weapon_ammo[slot], 0, maxi(0, weapon_capacity[slot])) if slot >= 0 and slot < weapon_ammo.size() and slot < weapon_capacity.size() else 0

func set_weapon_ammo(index: int, magazine: int, reserve: int) -> bool:
	if not has_weapon(index) or magazine < 0 or reserve < 0:
		return false
	weapon_ammo[index] = mini(magazine, maxi(0, weapon_capacity[index]))
	weapon_reserve[index] = mini(reserve, maxi(0, weapon_capacity[index]) * 10)
	if index == weapon_index:
		ammo = weapon_ammo[index]
		ammo_changed.emit(ammo)
	return true

func refill_all_ammunition() -> void:
	for index in range(get_weapon_count()):
		weapon_ammo[index] = maxi(0, weapon_capacity[index])
		weapon_reserve[index] = maxi(0, weapon_capacity[index]) * 3
	if has_weapon(weapon_index):
		ammo = weapon_ammo[weapon_index]
		ammo_changed.emit(ammo)

func get_combat_readiness() -> float:
	if not is_alive():
		return 0.0
	var health_part := get_health_ratio() * 0.4
	var stamina_part := get_stamina_ratio() * 0.3
	var ammo_part := 0.2 if has_ammo() else 0.0
	var shield_part := (shield / maxf(0.001, max_shield)) * 0.1 if max_shield > 0.0 else 0.0
	var armor_part := (armor_rating / maxf(0.001, armor_maximum)) * 0.1 if armor_maximum > 0.0 else 0.0
	var guard_part := 0.1 if guarding else 0.0
	return clampf(health_part + stamina_part + ammo_part + shield_part + armor_part + guard_part, 0.0, 1.0)

func is_dodging() -> bool:
	return dodge_timer > 0.0

func is_sprinting() -> bool:
	return can_sprint() and get_horizontal_speed() > walk_speed

func is_crouching() -> bool:
	return crouching

func is_reloading_possible() -> bool:
	return has_weapon(weapon_index) and get_magazine_ammo() < weapon_capacity[weapon_index] and get_reserve_ammo() > 0

func get_attack_damage() -> int:
	return maxi(1, melee_damage + combo_step * melee_combo_damage_bonus)

func get_attack_cooldown_ratio() -> float:
	return clampf(attack_cooldown / 0.55, 0.0, 1.0)

func get_dodge_cooldown_ratio() -> float:
	return clampf(dodge_cooldown / maxf(0.001, dodge_cooldown_duration), 0.0, 1.0)

func get_sprint_energy_seconds() -> float:
	return stamina / maxf(0.001, sprint_stamina_cost)

func set_sprint_tuning(cost_per_second: float, recovery_per_second: float) -> bool:
	if not is_finite(cost_per_second) or not is_finite(recovery_per_second) or cost_per_second <= 0.0 or recovery_per_second < 0.0:
		return false
	sprint_stamina_cost = clampf(cost_per_second, 0.1, 200.0)
	stamina_regeneration = clampf(recovery_per_second, 0.0, 200.0)
	return true

func set_jump_tuning(speed: float, coyote: float, buffer: float) -> bool:
	if not is_finite(speed) or not is_finite(coyote) or not is_finite(buffer) or speed <= 0.0 or coyote < 0.0 or buffer < 0.0:
		return false
	jump_velocity = clampf(speed, 1.0, 20.0)
	coyote_duration = clampf(coyote, 0.0, 0.5)
	jump_buffer_duration = clampf(buffer, 0.0, 0.5)
	return true

func set_fall_damage_tuning(threshold: float, scale: float, maximum: int) -> bool:
	if not is_finite(threshold) or not is_finite(scale) or threshold < 0.0 or scale < 0.0 or maximum < 0:
		return false
	fall_damage_threshold = clampf(threshold, 0.0, 100.0)
	fall_damage_scale = clampf(scale, 0.0, 100.0)
	maximum_fall_damage = clampi(maximum, 0, 100000)
	return true

func _has_clear_interaction_line(target: Node3D) -> bool:
	if not is_instance_valid(target):
		return false
	var origin := global_position + Vector3.UP * 1.0
	var destination := target.global_position + Vector3.UP * 0.8
	var query := PhysicsRayQueryParameters3D.create(origin, destination)
	query.exclude = [get_rid()]
	query.collision_mask = collision_mask
	query.collide_with_areas = true
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return true
	var hit_node := result.get("collider") as Node
	return hit_node == target or _find_damage_receiver(hit_node) == target or _is_descendant_of(hit_node, target)

# Stable public core API. These methods keep gameplay systems from modifying
# player internals directly and make state changes straightforward to audit.
func is_alive() -> bool:
	return health > 0

func can_act() -> bool:
	return active and is_alive() and not is_instance_valid(vehicle)

func try_enter_vehicle(target: CityVehicle) -> bool:
	if target == null or not is_instance_valid(target) or not can_act() or target.driver != null:
		return false
	target.enter_vehicle(self)
	return vehicle == target and target.driver == self

func get_health_ratio() -> float:
	return clampf(float(health) / float(maxi(1, max_health)), 0.0, 1.0)

func get_stamina_ratio() -> float:
	return clampf(stamina / maxf(0.001, max_stamina), 0.0, 1.0)

func set_max_health(value: int, refill: bool = false) -> void:
	max_health = clampi(value, 1, 100000)
	var next_health := max_health if refill else mini(health, max_health)
	set_health(next_health)

func set_max_stamina(value: float, refill: bool = false) -> void:
	if not is_finite(value):
		return
	max_stamina = clampf(value, 1.0, 10000.0)
	_set_stamina(max_stamina if refill else minf(stamina, max_stamina))

func consume_stamina(amount: float) -> bool:
	if not is_finite(amount) or amount < 0.0 or stamina + 0.0001 < amount:
		return false
	_set_stamina(stamina - amount)
	return true

func restore_stamina(amount: float) -> float:
	if not is_finite(amount) or amount <= 0.0:
		return 0.0
	var before := stamina
	_set_stamina(stamina + amount)
	return stamina - before

func set_movement_speeds(walk: float, sprint: float, crouch: float) -> bool:
	if not is_finite(walk) or not is_finite(sprint) or not is_finite(crouch):
		return false
	if walk <= 0.0 or sprint < walk or crouch <= 0.0 or crouch > walk:
		return false
	walk_speed = clampf(walk, 0.5, 30.0)
	sprint_speed = clampf(sprint, walk_speed, 40.0)
	crouch_speed = clampf(crouch, 0.25, walk_speed)
	return true

func set_interaction_range(value: float) -> bool:
	if not is_finite(value) or value <= 0.0:
		return false
	interaction_range = clampf(value, 0.5, 20.0)
	return true

func set_respawn_position(value: Vector3) -> bool:
	if not _is_safe_world_position(value):
		return false
	respawn_position = value
	return true

func teleport_to(value: Vector3, clear_velocity: bool = true) -> bool:
	if not _is_safe_world_position(value):
		return false
	global_position = value
	if clear_velocity:
		velocity = Vector3.ZERO
	fall_peak_speed = 0.0
	return true

func _is_safe_world_position(value: Vector3) -> bool:
	return is_finite(value.x) and is_finite(value.y) and is_finite(value.z) and absf(value.x) <= 100000.0 and absf(value.y) <= 100000.0 and absf(value.z) <= 100000.0

func respawn() -> void:
	if not _is_safe_world_position(respawn_position):
		respawn_position = Vector3(-3.0, 0.2, 5.0)
	teleport_to(respawn_position)
	set_health(maxi(1, max_health))
	_set_stamina(max_stamina)
	set_shield(max_shield)
	set_armor(armor_maximum)
	stop_guard()
	shield_regeneration_timer = 0.0
	health_regeneration_timer = 0.0
	health_regeneration_accumulator = 0.0
	reset_movement_state()
	clear_combat_cooldowns()
	damage_lock = 0.0
	hit_reaction_timer = 0.0
	hit_flash_timer = 0.0
	_update_hit_flash()

func reset_movement_state() -> void:
	velocity = Vector3.ZERO
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	dodge_timer = 0.0
	dodge_cooldown = 0.0
	fall_peak_speed = 0.0
	crouching = false
	movement_state = "idle"
	if player_collider != null:
		var capsule := player_collider.shape as CapsuleShape3D
		if capsule != null:
			capsule.height = 1.8
			player_collider.position.y = 0.9
	if player_body_mesh != null:
		player_body_mesh.scale.y = 1.0
		player_body_mesh.position.y = 0.9
		body_home_y = 0.9
	if camera_pivot != null:
		camera_home_y = 1.55
		camera_pivot.position.y = camera_home_y

func clear_combat_cooldowns() -> void:
	cancel_reload()
	attack_cooldown = 0.0
	shoot_cooldown = 0.0
	combo_window_timer = 0.0
	combo_step = 0
	attack_animation_timer = 0.0
	shot_recoil_timer = 0.0

func set_player_active(value: bool) -> void:
	active = value
	if not value:
		cancel_reload()
		stop_guard()
		velocity = Vector3.ZERO
		jump_buffer_timer = 0.0
		dodge_timer = 0.0

func get_horizontal_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()

func is_grounded() -> bool:
	return is_on_floor()

func can_sprint() -> bool:
	return can_act() and not guarding and stamina > 0.5 and sprint_recovery_lockout <= 0.0 and not crouching

func can_dodge() -> bool:
	return can_act() and not guarding and is_on_floor() and is_finite(dodge_stamina_cost) and stamina >= maxf(0.0, dodge_stamina_cost) and dodge_cooldown <= 0.0

func can_interact_with(target: Node) -> bool:
	if not is_instance_valid(target) or not target is Node3D or not target.has_method("interact"):
		return false
	var target_3d := target as Node3D
	var offset := target_3d.global_position - global_position
	if offset.length() > interaction_range or absf(offset.y) > interaction_vertical_tolerance:
		return false
	if interaction_line_of_sight and not _has_clear_interaction_line(target_3d):
		return false
	return true

func get_weapon_state(index: int = -1) -> Dictionary:
	var slot := weapon_index if index < 0 else index
	if slot < 0 or slot >= weapon_names.size() or slot >= weapon_capacity.size() or slot >= weapon_ammo.size() or slot >= weapon_reserve.size():
		return {}
	return {
		"name": weapon_names[slot],
		"magazine": clampi(weapon_ammo[slot], 0, maxi(0, weapon_capacity[slot])),
		"capacity": maxi(0, weapon_capacity[slot]),
		"reserve": maxi(0, weapon_reserve[slot]),
		"equipped": slot == weapon_index
	}

func has_ammo(index: int = -1) -> bool:
	var state := get_weapon_state(index)
	return not state.is_empty() and int(state["magazine"]) > 0

func add_magazine_ammo(amount: int, index: int = -1) -> int:
	if amount <= 0:
		return 0
	var slot := weapon_index if index < 0 else index
	if slot < 0 or slot >= weapon_ammo.size() or slot >= weapon_capacity.size():
		return 0
	var capacity := maxi(0, weapon_capacity[slot])
	var before := clampi(weapon_ammo[slot], 0, capacity)
	var added := mini(amount, capacity - before)
	weapon_ammo[slot] = before + added
	if slot == weapon_index:
		ammo = weapon_ammo[slot]
		if added > 0:
			ammo_changed.emit(ammo)
	return added

func try_reload_weapon() -> bool:
	var before := ammo
	reload_weapon()
	return ammo > before

func get_movement_snapshot() -> Dictionary:
	return {
		"state": movement_state,
		"horizontal_speed": get_horizontal_speed(),
		"vertical_speed": velocity.y,
		"grounded": is_grounded(),
		"crouching": crouching,
		"sprinting": can_sprint() and get_horizontal_speed() > walk_speed
	}

func get_combat_snapshot() -> Dictionary:
	return {
		"alive": is_alive(),
		"health": health,
		"max_health": maxi(1, max_health),
		"weapon": get_weapon_state(),
		"attack_ready": can_act() and not guarding and not is_reloading() and attack_cooldown <= 0.0,
		"shoot_ready": can_act() and not guarding and not is_reloading() and shoot_cooldown <= 0.0 and has_ammo(),
		"reload_ready": can_act() and not guarding and is_reloading_possible(),
		"dodge_ready": can_dodge(),
		"damage_locked": damage_lock > 0.0,
		"guarding": guarding,
		"reloading": is_reloading(),
		"reload_ratio": get_reload_ratio(),
		"combat_readiness": get_combat_readiness()
	}

func get_player_snapshot() -> Dictionary:
	return {
		"active": active,
		"position": global_position,
		"health_ratio": get_health_ratio(),
		"stamina_ratio": get_stamina_ratio(),
		"defense": get_defense_snapshot(),
		"movement": get_movement_snapshot(),
		"combat": get_combat_snapshot()
}

func take_damage(amount: int) -> void:
	apply_damage(float(amount), "physical", null)

func apply_damage(amount: float, damage_type: String = "physical", source: Node = null) -> Dictionary:
	if not is_finite(amount) or amount <= 0.0 or damage_lock > 0.0 or not is_alive():
		return {"accepted": false, "health_lost": 0, "shield_lost": 0.0, "armor_lost": 0.0}
	var safe_type := damage_type.strip_edges().to_lower()
	if safe_type.is_empty():
		safe_type = "physical"
	var resistance := clampf(float(damage_resistances.get(safe_type, 0.0)), -1.0, 0.9)
	var incoming := amount * (1.0 - resistance)
	var parried := guarding and parry_window_timer > 0.0 and source is Node3D and _is_source_in_front(source as Node3D)
	if parried:
		incoming *= clampf(parry_damage_multiplier, 0.0, 1.0)
		parry_window_timer = 0.0
		_set_stamina(stamina - minf(stamina, parry_stamina_cost))
		parry_succeeded.emit(source)
		if source.has_method("apply_stun"):
			source.call("apply_stun", clampf(parry_stun_duration, 0.0, 5.0))
	elif guarding and (not source is Node3D or _is_source_in_front(source as Node3D)):
		incoming *= clampf(guard_damage_multiplier, 0.0, 1.0)
	var shield_before := shield
	var shield_absorbed := minf(shield, incoming)
	if shield_absorbed > 0.0:
		set_shield(shield - shield_absorbed)
		incoming -= shield_absorbed
		shield_regeneration_timer = maxf(shield_regeneration_timer, shield_regeneration_delay)
	var armor_before := armor_rating
	var armor_absorbed := minf(armor_rating, incoming)
	if armor_absorbed > 0.0:
		set_armor(armor_rating - armor_absorbed)
		incoming -= armor_absorbed
	var health_loss := mini(health, maxi(0, int(ceil(incoming))))
	if health_loss > 0:
		health -= health_loss
		health_changed.emit(health)
		health_regeneration_accumulator = 0.0
		_apply_damage_knockback(source)
	health_regeneration_timer = maxf(health_regeneration_timer, health_regeneration_delay)
	last_damage_type = safe_type
	last_damage_source = source
	hit_reaction_timer = 0.28 if health_loss > 0 else 0.12
	hit_flash_timer = 0.16 if health_loss > 0 else 0.08
	_update_hit_flash()
	damage_lock = 0.7
	var total_applied := (shield_before - shield) + (armor_before - armor_rating) + float(health_loss)
	if total_applied > 0.0:
		cancel_reload()
	damage_received.emit(maxf(0.0, total_applied), health_loss, safe_type, source)
	if health <= 0:
		player_died.emit()
		respawn()
	return {
		"accepted": true,
		"health_lost": health_loss,
		"shield_lost": shield_before - shield,
		"armor_lost": armor_before - armor_rating,
		"parried": parried,
		"remaining_health": health
	}

func _apply_damage_knockback(source: Node) -> void:
	if is_instance_valid(vehicle) or not is_finite(damage_knockback) or damage_knockback <= 0.0:
		return
	var direction := -global_transform.basis.z
	if source is Node3D and is_instance_valid(source):
		direction = global_position - (source as Node3D).global_position
	direction.y = 0.0
	if direction.length_squared() < 0.0001:
		direction = -global_transform.basis.z
	last_damage_direction = direction.normalized()
	velocity.x += last_damage_direction.x * clampf(damage_knockback, 0.0, 30.0)
	velocity.z += last_damage_direction.z * clampf(damage_knockback, 0.0, 30.0)
	if is_finite(damage_vertical_knockback):
		velocity.y = maxf(velocity.y, clampf(damage_vertical_knockback, 0.0, 12.0))

func _is_source_in_front(source: Node3D) -> bool:
	if not is_instance_valid(source):
		return false
	var to_source := source.global_position - global_position
	to_source.y = 0.0
	if to_source.length_squared() < 0.0001:
		return true
	return global_transform.basis.z.dot(to_source.normalized()) < -0.15

func start_guard() -> bool:
	if not can_act() or guarding or stamina <= 0.0:
		return false
	cancel_reload()
	guarding = true
	guard_timer = 0.0
	parry_window_timer = clampf(parry_window_duration, 0.0, 1.0)
	guard_state_changed.emit(true)
	return true

func stop_guard() -> void:
	if not guarding:
		parry_window_timer = 0.0
		return
	guarding = false
	guard_timer = 0.0
	parry_window_timer = 0.0
	guard_state_changed.emit(false)

func _update_defensive_regeneration(delta: float) -> void:
	if is_alive() and not guarding and shield_regeneration_timer <= 0.0 and shield < max_shield and shield_regeneration > 0.0:
		set_shield(shield + shield_regeneration * delta)
	if not guarding and health_regeneration_timer <= 0.0 and health_regeneration > 0.0 and health < max_health and is_alive():
		health_regeneration_accumulator += health_regeneration * delta
		var whole_points := int(floor(health_regeneration_accumulator))
		if whole_points > 0:
			var restored := heal(whole_points)
			health_regeneration_accumulator = maxf(0.0, health_regeneration_accumulator - float(restored))

func set_shield(value: float) -> void:
	if not is_finite(value):
		return
	var next_value := clampf(value, 0.0, maxf(0.0, max_shield))
	if is_equal_approx(next_value, shield):
		return
	shield = next_value
	shield_changed.emit(shield, max_shield)

func set_max_shield(value: float, refill: bool = false) -> bool:
	if not is_finite(value) or value < 0.0:
		return false
	max_shield = clampf(value, 0.0, 100000.0)
	set_shield(max_shield if refill else minf(shield, max_shield))
	return true

func set_armor(value: float) -> void:
	if not is_finite(value):
		return
	var next_value := clampf(value, 0.0, maxf(0.0, armor_maximum))
	if is_equal_approx(next_value, armor_rating):
		return
	armor_rating = next_value
	armor_changed.emit(armor_rating)

func set_armor_maximum(value: float, refill: bool = false) -> bool:
	if not is_finite(value) or value < 0.0:
		return false
	armor_maximum = clampf(value, 0.0, 100000.0)
	set_armor(armor_maximum if refill else minf(armor_rating, armor_maximum))
	return true

func repair_armor(amount: float) -> float:
	if not is_finite(amount) or amount <= 0.0:
		return 0.0
	var before := armor_rating
	set_armor(armor_rating + amount)
	return armor_rating - before

func set_damage_resistance(damage_type: String, resistance: float) -> bool:
	var key := damage_type.strip_edges().to_lower()
	if key.is_empty() or not is_finite(resistance):
		return false
	damage_resistances[key] = clampf(resistance, -1.0, 0.9)
	return true

func set_defense_tuning(shield_rate: float, shield_delay: float, health_rate: float, health_delay: float, armor_cap: float) -> bool:
	for value in [shield_rate, shield_delay, health_rate, health_delay, armor_cap]:
		if not is_finite(value):
			return false
	if shield_rate < 0.0 or shield_delay < 0.0 or health_rate < 0.0 or health_delay < 0.0 or armor_cap < 0.0:
		return false
	shield_regeneration = clampf(shield_rate, 0.0, 1000.0)
	shield_regeneration_delay = clampf(shield_delay, 0.0, 120.0)
	health_regeneration = clampf(health_rate, 0.0, 100.0)
	health_regeneration_delay = clampf(health_delay, 0.0, 120.0)
	return set_armor_maximum(armor_cap)

func get_defense_snapshot() -> Dictionary:
	return {
		"shield": shield,
		"max_shield": max_shield,
		"shield_ratio": shield / maxf(0.001, max_shield),
		"armor": armor_rating,
		"armor_maximum": armor_maximum,
		"guarding": guarding,
		"last_damage_direction": last_damage_direction,
		"parry_window": parry_window_timer,
		"shield_regeneration_delay": shield_regeneration_timer,
		"health_regeneration_delay": health_regeneration_timer
	}

func can_guard() -> bool:
	return can_act() and not guarding and stamina > 0.0

func can_parry() -> bool:
	return guarding and parry_window_timer > 0.0 and stamina >= parry_stamina_cost

func is_guarding() -> bool:
	return guarding

func get_shield_ratio() -> float:
	return clampf(shield / maxf(0.001, max_shield), 0.0, 1.0) if max_shield > 0.0 else 0.0

func get_armor_ratio() -> float:
	return clampf(armor_rating / maxf(0.001, armor_maximum), 0.0, 1.0) if armor_maximum > 0.0 else 0.0

func get_defense_effectiveness() -> float:
	var shield_value := get_shield_ratio() * 0.45
	var armor_value := get_armor_ratio() * 0.35
	var resistance_value := 0.0
	for value in damage_resistances.values():
		resistance_value += clampf(float(value), 0.0, 0.9)
	var resistance_average := resistance_value / maxf(1.0, float(damage_resistances.size()))
	var guard_value := 0.2 if guarding else 0.0
	return clampf(shield_value + armor_value + resistance_average * 0.2 + guard_value, 0.0, 1.0)

func get_damage_resistance(damage_type: String) -> float:
	return clampf(float(damage_resistances.get(damage_type.strip_edges().to_lower(), 0.0)), -1.0, 0.9)


func heal(amount: int) -> int:
	if amount <= 0 or health <= 0:
		return 0
	var previous_health := health
	var missing_health := maxi(0, maxi(1, max_health) - health)
	health += mini(amount, missing_health)
	if health != previous_health:
		health_changed.emit(health)
	return health - previous_health


func set_health(value: int) -> void:
	var next_health := clampi(value, 0, maxi(1, max_health))
	if next_health == health:
		return
	health = next_health
	health_changed.emit(health)


func add_reserve_ammo(amount: int, slot: int = -1) -> int:
	if amount <= 0 or weapon_reserve.is_empty() or weapon_capacity.is_empty():
		return 0
	var target_slot := weapon_index if slot < 0 else slot
	if target_slot < 0 or target_slot >= weapon_reserve.size() or target_slot >= weapon_capacity.size():
		return 0
	var reserve_limit := mini(maxi(0, weapon_capacity[target_slot]), 99999) * 10
	var previous_reserve := clampi(weapon_reserve[target_slot], 0, reserve_limit)
	var added := mini(amount, maxi(0, reserve_limit - previous_reserve))
	weapon_reserve[target_slot] = previous_reserve + added
	return added

func attack() -> void:
	if not can_act() or guarding or is_reloading() or attack_cooldown > 0.0:
		return
	attack_cooldown = 0.55
	if combo_window_timer <= 0.0:
		combo_step = 0
	else:
		combo_step = (combo_step + 1) % 3
	combo_window_timer = 0.82
	attack_animation_timer = 0.42
	_perform_melee_sweep()

func _perform_melee_sweep() -> void:
	var forward := -global_transform.basis.z.normalized()
	var reach := clampf(melee_range, 0.5, 6.0)
	var origin := global_position + Vector3.UP * clampf(melee_height, 0.2, 2.2)
	var sphere := SphereShape3D.new()
	sphere.radius = clampf(0.58 + reach * 0.06, 0.6, 0.95)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.collision_mask = collision_mask
	var hits: Array = []
	for fraction in [0.35, 0.65, 0.95]:
		var sample_position := origin + forward * (reach * float(fraction))
		query.transform = Transform3D(Basis.IDENTITY, sample_position)
		hits.append_array(get_world_3d().direct_space_state.intersect_shape(query, 16))
	var damaged_ids: Dictionary = {}
	for hit in hits:
		var receiver := _find_damage_receiver(hit.get("collider"))
		if receiver == null:
			continue
		if not _has_clear_combat_line(receiver):
			continue
		var receiver_id := receiver.get_instance_id()
		if damaged_ids.has(receiver_id):
			continue
		damaged_ids[receiver_id] = true
		if receiver.has_method("set_combat_target"):
			receiver.call("set_combat_target", self)
		if receiver.has_method("apply_damage"):
			receiver.call("apply_damage", float(get_attack_damage()), "melee", self)
		else:
			receiver.call("take_damage", get_attack_damage())

func _find_damage_receiver(candidate: Object) -> Node:
	if not is_instance_valid(candidate) or not candidate is Node:
		return null
	var current := candidate as Node
	var depth := 0
	while current != null and depth < 5:
		if current.has_method("apply_damage") or current.has_method("take_damage"):
			return current
		current = current.get_parent()
		depth += 1
	return null

func _is_descendant_of(candidate: Node, ancestor: Node) -> bool:
	if not is_instance_valid(candidate) or not is_instance_valid(ancestor):
		return false
	var current := candidate.get_parent()
	var depth := 0
	while current != null and depth < 16:
		if current == ancestor:
			return true
		current = current.get_parent()
		depth += 1
	return false

func _same_shot_target(candidate: Variant, selected: Variant) -> bool:
	if not is_instance_valid(candidate) or not is_instance_valid(selected):
		return false
	if candidate == selected:
		return true
	if not candidate is Node or not selected is Node:
		return false
	var candidate_node := candidate as Node
	var selected_node := selected as Node
	var candidate_receiver := _find_damage_receiver(candidate_node)
	var selected_receiver := _find_damage_receiver(selected_node)
	if candidate_receiver != null and candidate_receiver == selected_receiver:
		return true
	return _is_descendant_of(candidate_node, selected_node) or _is_descendant_of(selected_node, candidate_node)

func _is_valid_muzzle_hit(hit: Dictionary, aim_hit: Dictionary, muzzle_position: Vector3, aim_point: Vector3, endpoint_tolerance: float = 0.2) -> bool:
	if hit.is_empty():
		return false
	var segment := aim_point - muzzle_position
	var segment_length := segment.length()
	if segment_length <= 0.001:
		return false
	var direction := segment / segment_length
	var hit_position: Vector3 = hit.get("position", muzzle_position)
	var distance_along := (hit_position - muzzle_position).dot(direction)
	if distance_along < 0.0:
		return false
	if distance_along <= segment_length + 0.01:
		return true
	if aim_hit.is_empty() or distance_along > segment_length + maxf(endpoint_tolerance, 0.0):
		return false
	return _same_shot_target(hit.get("collider"), aim_hit.get("collider"))

func _has_clear_combat_line(target: Node3D) -> bool:
	if not is_instance_valid(target):
		return false
	var origin := global_position + Vector3.UP * clampf(melee_height, 0.2, 2.2)
	var destination := target.global_position + Vector3.UP * 0.3
	var query := PhysicsRayQueryParameters3D.create(origin, destination)
	query.exclude = [get_rid()]
	query.collision_mask = collision_mask
	query.collide_with_areas = true
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return true
	var hit_node := result.get("collider") as Node
	return hit_node == target or _find_damage_receiver(hit_node) == target or _is_descendant_of(hit_node, target)

func shoot() -> void:
	if not can_act() or guarding or is_reloading() or shoot_cooldown > 0.0 or ammo <= 0:
		return
	if weapon_index < 0 or weapon_index >= weapon_names.size() or weapon_index >= weapon_damage.size() or weapon_index >= weapon_range.size() or weapon_index >= weapon_fire_delay.size() or weapon_index >= weapon_ammo.size():
		return
	if weapon_damage[weapon_index] <= 0 or not is_finite(weapon_range[weapon_index]) or weapon_range[weapon_index] <= 0.0 or not is_finite(weapon_fire_delay[weapon_index]) or weapon_fire_delay[weapon_index] <= 0.0:
		return
	if follow_camera == null and weapon_model == null:
		return
	shoot_cooldown = weapon_fire_delay[weapon_index]
	shot_recoil_timer = 0.13
	ammo -= 1
	weapon_ammo[weapon_index] = ammo
	ammo_changed.emit(ammo)
	var muzzle_position := weapon_model.global_position if weapon_model else global_position + Vector3.UP * 1.25
	var aim_origin := follow_camera.global_position if follow_camera else muzzle_position
	var aim_direction := -follow_camera.global_transform.basis.z if follow_camera else -global_transform.basis.z
	var aim_finish := aim_origin + aim_direction * weapon_range[weapon_index]
	var aim_query := PhysicsRayQueryParameters3D.create(aim_origin, aim_finish)
	aim_query.exclude = [get_rid()]
	aim_query.collision_mask = collision_mask
	aim_query.collide_with_areas = true
	var aim_hit := get_world_3d().direct_space_state.intersect_ray(aim_query)
	var aim_point: Vector3 = aim_hit.position if not aim_hit.is_empty() else aim_finish
	# The camera chooses the target, while a second ray from the weapon prevents shots passing through nearby cover.
	# A tiny extension catches endpoint precision misses, but only the camera-selected target
	# may be hit beyond the original aim point. Other colliders behind it are ignored.
	var muzzle_direction := (aim_point - muzzle_position).normalized()
	var muzzle_finish := aim_point
	if not aim_hit.is_empty():
		muzzle_finish += muzzle_direction * 0.2
	var muzzle_query := PhysicsRayQueryParameters3D.create(muzzle_position, muzzle_finish)
	muzzle_query.exclude = [get_rid()]
	muzzle_query.collision_mask = collision_mask
	muzzle_query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(muzzle_query)
	if not hit.is_empty() and not _is_valid_muzzle_hit(hit, aim_hit, muzzle_position, aim_point, 0.2):
		hit = {}
	var end_point: Vector3 = hit.position if not hit.is_empty() else aim_point
	_show_shot_tracer(muzzle_position, end_point)
	if not hit.is_empty():
		var target := _find_damage_receiver(hit.get("collider"))
		if target != null:
			if target.has_method("set_combat_target"):
				target.call("set_combat_target", self)
			if target.has_method("apply_damage"):
				target.call("apply_damage", float(weapon_damage[weapon_index]), "bullet", self)
			elif target.has_method("take_damage"):
				target.call("take_damage", weapon_damage[weapon_index])

func switch_weapon() -> void:
	if weapon_names.is_empty() or weapon_ammo.size() != weapon_names.size() or weapon_capacity.size() != weapon_names.size():
		return
	set_weapon((weapon_index + 1) % weapon_names.size())


func set_weapon(index: int) -> bool:
	if index < 0 or index >= weapon_names.size():
		return false
	if index >= weapon_ammo.size() or index >= weapon_capacity.size():
		return false
	if index == weapon_index:
		return true
	if is_reloading():
		cancel_reload()
	weapon_index = index
	ammo = clampi(weapon_ammo[weapon_index], 0, maxi(0, weapon_capacity[weapon_index]))
	if weapon_model:
		weapon_model.scale = Vector3(1.0, 1.0, 1.0) if weapon_index == 0 else (Vector3(0.9, 0.9, 1.25) if weapon_index == 1 else Vector3(1.2, 1.0, 1.5))
	weapon_changed.emit(weapon_names[weapon_index], ammo, weapon_capacity[weapon_index])
	ammo_changed.emit(ammo)
	return true


func begin_reload() -> bool:
	if not can_act() or guarding or is_reloading() or not is_reloading_possible():
		return false
	if weapon_index < 0 or weapon_index >= weapon_reload_duration.size():
		return false
	var duration := weapon_reload_duration[weapon_index]
	if not is_finite(duration) or duration <= 0.0:
		return false
	reload_weapon_index = weapon_index
	reload_timer = clampf(duration, 0.1, 8.0)
	reload_started.emit(weapon_names[weapon_index], reload_timer)
	return true

func is_reloading() -> bool:
	return reload_timer > 0.0 and reload_weapon_index >= 0

func get_reload_ratio() -> float:
	if not is_reloading() or reload_weapon_index >= weapon_reload_duration.size():
		return 0.0
	return clampf(1.0 - reload_timer / maxf(0.001, weapon_reload_duration[reload_weapon_index]), 0.0, 1.0)

func cancel_reload() -> bool:
	if not is_reloading():
		reload_timer = 0.0
		reload_weapon_index = -1
		return false
	var label := weapon_names[reload_weapon_index] if reload_weapon_index < weapon_names.size() else "UNKNOWN"
	reload_timer = 0.0
	reload_weapon_index = -1
	reload_cancelled.emit(label)
	return true

func _update_reload(delta: float) -> void:
	if not is_reloading():
		return
	if not can_act() or reload_weapon_index != weapon_index:
		cancel_reload()
		return
	reload_timer = maxf(0.0, reload_timer - delta)
	if reload_timer <= 0.0:
		_finish_reload()

func _finish_reload() -> void:
	if not is_reloading():
		return
	var slot := reload_weapon_index
	if slot < 0 or slot >= weapon_capacity.size() or slot >= weapon_reserve.size() or slot >= weapon_names.size():
		cancel_reload()
		return
	var capacity := maxi(0, weapon_capacity[slot])
	var current_magazine := clampi(weapon_ammo[slot], 0, capacity)
	var loaded := mini(maxi(0, capacity - current_magazine), maxi(0, weapon_reserve[slot]))
	weapon_ammo[slot] = current_magazine + loaded
	weapon_reserve[slot] -= loaded
	ammo = weapon_ammo[slot]
	var label := weapon_names[slot]
	reload_timer = 0.0
	reload_weapon_index = -1
	ammo_changed.emit(ammo)
	reload_completed.emit(label, loaded)

func reload_weapon() -> void:
	if is_reloading():
		return
	if weapon_index < 0 or weapon_index >= weapon_capacity.size() or weapon_index >= weapon_reserve.size():
		return
	var capacity := maxi(0, weapon_capacity[weapon_index])
	ammo = clampi(ammo, 0, capacity)
	var missing_rounds: int = capacity - ammo
	if missing_rounds <= 0 or weapon_reserve[weapon_index] <= 0:
		return
	var loaded_rounds: int = mini(missing_rounds, weapon_reserve[weapon_index])
	ammo += loaded_rounds
	weapon_reserve[weapon_index] -= loaded_rounds
	weapon_ammo[weapon_index] = ammo
	ammo_changed.emit(ammo)


func _load_imported_character_model() -> void:
	var candidate_paths := [
		"res://assets/characters/player.glb",
		"res://assets/characters/Business_Male_01.glb"
	]
	for candidate_path in candidate_paths:
		if not ResourceLoader.exists(candidate_path):
			continue
		var candidate := VISUAL_ASSET_LOADER.attach_optional_model(player_body_mesh, candidate_path, null, 1.8)
		if candidate == null:
			continue
		var candidate_animation := VISUAL_ASSET_LOADER.find_animation_player(candidate)
		var skeleton_nodes := candidate.find_children("*", "Skeleton3D", true, false)
		var candidate_skeleton: Skeleton3D = skeleton_nodes[0] as Skeleton3D if not skeleton_nodes.is_empty() else null
		if candidate_animation == null and candidate_skeleton == null:
			candidate.queue_free()
			push_warning("Character GLB has neither animation clips nor a humanoid skeleton; keeping procedural player: " + candidate_path)
			continue
		imported_character_model = candidate
		imported_character_animation = candidate_animation
		imported_character_skeleton = candidate_skeleton
		if imported_character_skeleton:
			_cache_imported_character_bones()
		if imported_character_animation == null and imported_character_bones.is_empty():
			candidate.queue_free()
			imported_character_model = null
			imported_character_skeleton = null
			push_warning("Character skeleton has no supported humanoid limb names; keeping procedural player: " + candidate_path)
			continue
		if procedural_character_root:
			procedural_character_root.visible = false
		return

func _cache_imported_character_bones() -> void:
	imported_character_bones.clear()
	imported_character_base_rotations.clear()
	if imported_character_skeleton == null:
		return
	var supported_bones := [
		"Bip01 L Thigh", "Bip01 R Thigh",
		"Bip01 L Calf", "Bip01 R Calf",
		"Bip01 L UpperArm", "Bip01 R UpperArm",
		"Bip01 L Forearm", "Bip01 R Forearm",
		"Bip01 Spine2"
	]
	for bone_name in supported_bones:
		var bone_index := imported_character_skeleton.find_bone(bone_name)
		if bone_index >= 0:
			imported_character_bones[bone_name] = bone_index
			imported_character_base_rotations[bone_name] = imported_character_skeleton.get_bone_pose_rotation(bone_index)

func _set_imported_bone_pose(bone_name: String, axis: Vector3, angle: float) -> void:
	if imported_character_skeleton == null or not imported_character_bones.has(bone_name):
		return
	var bone_index: int = imported_character_bones[bone_name]
	var base_rotation: Quaternion = imported_character_base_rotations[bone_name]
	var pose_delta := Quaternion(axis.normalized(), angle)
	imported_character_skeleton.set_bone_pose_rotation(bone_index, base_rotation * pose_delta)

func _update_imported_character_animation(horizontal_speed: float, grounded: bool, delta: float) -> void:
	if imported_character_animation:
		var requested := "idle"
		if hit_reaction_timer > 0.0:
			requested = "hit"
		elif attack_animation_timer > 0.0:
			requested = "attack"
		elif shot_recoil_timer > 0.0:
			requested = "shoot"
		elif not grounded:
			requested = "jump"
		elif crouching:
			requested = "crouch"
		elif horizontal_speed > sprint_speed * 0.72:
			requested = "run"
		elif horizontal_speed > 0.25:
			requested = "walk"
		VISUAL_ASSET_LOADER.play_matching_animation(imported_character_animation, requested, "idle")
		return
	if imported_character_skeleton == null:
		return
	# The supplied MIT-licensed Business_Male_01 rig has no embedded clips.
	# Drive its humanoid bones procedurally using the same state as the player controller.
	var move_ratio := clampf(horizontal_speed / maxf(0.1, sprint_speed), 0.0, 1.0)
	var gait_speed := 5.0 + move_ratio * 7.5
	var gait_phase := float(Time.get_ticks_msec()) * 0.001 * gait_speed
	var swing := sin(gait_phase) * move_ratio * (0.55 if horizontal_speed < sprint_speed * 0.72 else 0.9)
	var left_leg := swing
	var right_leg := -swing
	var left_arm := -swing * 0.72
	var right_arm := swing * 0.72
	var left_knee := maxf(0.0, -swing) * 0.72
	var right_knee := maxf(0.0, swing) * 0.72
	if not grounded:
		left_leg = -0.28
		right_leg = 0.38
		left_arm = -0.72
		right_arm = -0.72
		left_knee = 0.28
		right_knee = 0.28
	if crouching:
		left_leg = -0.52
		right_leg = -0.52
		left_knee = 0.95
		right_knee = 0.95
		left_arm = -0.25
		right_arm = -0.25
	if attack_animation_timer > 0.0:
		var attack_phase := 1.0 - attack_animation_timer / 0.42
		var punch := sin(clampf(attack_phase, 0.0, 1.0) * PI)
		right_arm += punch * 1.25
		left_arm -= punch * 0.28
	if shot_recoil_timer > 0.0:
		right_arm += (shot_recoil_timer / 0.13) * 0.32
	if hit_reaction_timer > 0.0:
		var hit_pose := hit_reaction_timer / 0.28
		left_arm -= hit_pose * 0.45
		right_arm -= hit_pose * 0.45
	var blend := clampf(delta * 14.0, 0.0, 1.0)
	for pose in [
		["Bip01 L Thigh", Vector3.RIGHT, left_leg],
		["Bip01 R Thigh", Vector3.RIGHT, right_leg],
		["Bip01 L Calf", Vector3.RIGHT, left_knee],
		["Bip01 R Calf", Vector3.RIGHT, right_knee],
		["Bip01 L UpperArm", Vector3.RIGHT, left_arm],
		["Bip01 R UpperArm", Vector3.RIGHT, right_arm],
		["Bip01 L Forearm", Vector3.RIGHT, -0.12 if shot_recoil_timer > 0.0 else 0.0],
		["Bip01 R Forearm", Vector3.RIGHT, 0.18 if shot_recoil_timer > 0.0 else 0.0],
		["Bip01 Spine2", Vector3.RIGHT, -0.08 if horizontal_speed > 0.3 else 0.0]
	]:
		var bone_name: String = pose[0]
		var target_angle: float = pose[2]
		if imported_character_bones.has(bone_name):
			var bone_index: int = imported_character_bones[bone_name]
			var base_rotation: Quaternion = imported_character_base_rotations[bone_name]
			var current_rotation := imported_character_skeleton.get_bone_pose_rotation(bone_index)
			var axis: Vector3 = pose[1]
			var target_rotation := base_rotation * Quaternion(axis.normalized(), target_angle)
			imported_character_skeleton.set_bone_pose_rotation(bone_index, current_rotation.slerp(target_rotation, blend))

func _apply_imported_character_customization() -> void:
	if not is_instance_valid(imported_character_model):
		return
	var part_tokens := {
		"jacket": ["jacket", "coat", "torso", "body"],
		"shirt": ["shirt", "undershirt"],
		"pants": ["pants", "trouser", "jeans"],
		"skin": ["skin", "face", "head", "hand"],
		"hair": ["hair"],
		"eyes": ["eye"],
		"footwear": ["shoe", "boot", "footwear"],
		"belt": ["belt"]
	}
	for node in imported_character_model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var surface_name: String = mesh_instance.mesh.surface_get_name(surface_index).to_lower()
			var match_text: String = (mesh_instance.name + " " + surface_name).to_lower()
			for part in part_tokens:
				var matched := false
				for token in part_tokens[part]:
					if match_text.contains(token):
						matched = true
						break
				if not matched:
					continue
				var source_material := mesh_instance.get_active_material(surface_index)
				if source_material is StandardMaterial3D:
					var material_copy := source_material.duplicate() as StandardMaterial3D
					material_copy.albedo_color = character_customization[part]
					mesh_instance.set_surface_override_material(surface_index, material_copy)
				break



func _build_weapon_model() -> void:
	weapon_model = Node3D.new()
	weapon_model.position = weapon_home_position
	add_child(weapon_model)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.16, 0.18, 0.42)
	body.mesh = body_mesh
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.12, 0.14, 0.17)
	metal.metallic = 0.8
	body.material_override = metal
	weapon_model.add_child(body)
	var barrel := MeshInstance3D.new()
	var barrel_mesh := CylinderMesh.new()
	barrel_mesh.top_radius = 0.035
	barrel_mesh.bottom_radius = 0.035
	barrel_mesh.height = 0.28
	barrel.mesh = barrel_mesh
	barrel.rotation_degrees.x = 90
	barrel.position.z = -0.3
	barrel.material_override = metal
	weapon_model.add_child(barrel)

func _show_shot_tracer(start_point: Vector3, end_point: Vector3) -> void:
	var tracer := MeshInstance3D.new()
	var line := ImmediateMesh.new()
	line.surface_begin(Mesh.PRIMITIVE_LINES)
	line.surface_add_vertex(to_local(start_point))
	line.surface_add_vertex(to_local(end_point))
	line.surface_end()
	tracer.mesh = line
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1.0, 0.78, 0.25)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.48, 0.08)
	tracer.material_override = glow
	add_child(tracer)
	get_tree().create_timer(0.07).timeout.connect(tracer.queue_free)


## Public character-equipment API. Equipment follows the live humanoid skeleton.
func attach_character_equipment(item: Node3D, bone_name: String = "RightHand") -> bool:
	if skeleton_rig == null:
		return false
	return skeleton_rig.attach_to_bone(item, bone_name)


func get_character_bone_names() -> PackedStringArray:
	if skeleton_rig == null:
		return PackedStringArray()
	return skeleton_rig.get_humanoid_bone_names()
