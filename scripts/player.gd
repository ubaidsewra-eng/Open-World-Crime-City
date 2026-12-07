extends CharacterBody3D
class_name CityPlayer

const MOBILE_CONTROLS_SCRIPT = preload("res://scripts/mobile_controls.gd")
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
var skeleton_rig: CityPlayerSkeletonRig
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var torso_visual: MeshInstance3D
var head_visual: Node3D
var attack_animation_timer := 0.0
var shoot_recoil_timer := 0.0
var hit_flash_timer := 0.0
var hit_flash_materials: Array[StandardMaterial3D] = []
var sprint_recovery_lockout := 0.0
var movement_state := "idle"
var current_interaction_target: Node
var interaction_range := 3.0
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
	rotation.y -= delta.x * sensitivity
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - delta.y * sensitivity, deg_to_rad(-55.0), deg_to_rad(25.0))

func _physics_process(delta: float) -> void:
	damage_lock = maxf(0.0, damage_lock - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	shoot_cooldown = maxf(0.0, shoot_cooldown - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	attack_animation_timer = maxf(0.0, attack_animation_timer - delta)
	shoot_recoil_timer = maxf(0.0, shoot_recoil_timer - delta)
	hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	_update_hit_flash()
	sprint_recovery_lockout = maxf(0.0, sprint_recovery_lockout - delta)
	if not active:
		return

	_set_crouch(Input.is_action_pressed("crouch"))
	if Input.is_action_just_pressed("attack"):
		attack()
	if Input.is_action_pressed("shoot"):
		shoot()
	if Input.is_action_just_pressed("reload"):
		reload_weapon()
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
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var has_move_input := direction.length_squared() > 0.01
	var sprinting := has_move_input and Input.is_action_pressed("sprint") and stamina > 0.5 and sprint_recovery_lockout <= 0.0 and not crouching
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
		var target_rotation := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_rotation, minf(1.0, turn_speed * delta))
	else:
		var braking := ground_deceleration if is_on_floor() else air_acceleration * 0.35
		velocity.x = move_toward(velocity.x, 0.0, braking * delta)
		velocity.z = move_toward(velocity.z, 0.0, braking * delta)

	if sprinting:
		_set_stamina(stamina - sprint_stamina_cost * delta)
		if stamina <= 0.01:
			sprint_recovery_lockout = maxf(sprint_recovery_lockout, 1.0)
	else:
		_set_stamina(stamina + stamina_regeneration * delta)

	if Input.is_action_just_pressed("dodge") and dodge_cooldown <= 0.0 and stamina >= 20.0 and is_on_floor():
		dodge_direction = direction if has_move_input else -global_transform.basis.z
		dodge_timer = 0.22
		dodge_cooldown = 1.15
		_set_stamina(stamina - 20.0)
		damage_lock = maxf(damage_lock, 0.35)
	if dodge_timer > 0.0:
		velocity.x = dodge_direction.x * 15.0
		velocity.z = dodge_direction.z * 15.0

	var falling := not is_on_floor()
	if falling:
		fall_peak_speed = maxf(fall_peak_speed, -velocity.y)
	move_and_slide()
	_update_movement_presentation(delta)
	_update_interaction_hint()
	if falling and is_on_floor():
		if fall_peak_speed > 14.0:
			take_damage(mini(45, int((fall_peak_speed - 12.0) * 3.0)))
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
				vehicle = nearest
				nearest.enter_vehicle(self)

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
		skeleton_rig.apply_combat(attack_animation_timer / 0.24, shoot_recoil_timer / 0.14, delta)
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
			right_arm_target = -2.0 * (attack_animation_timer / 0.24)
		elif shoot_recoil_timer > 0.0:
			right_arm_target = -0.9 - 0.35 * (shoot_recoil_timer / 0.14)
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


func _build_character_visuals() -> void:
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
	player_body_mesh.add_child(torso_visual)

	var chest := MeshInstance3D.new()
	var chest_mesh := BoxMesh.new()
	chest_mesh.size = Vector3(0.48, 0.22, 0.31)
	chest.mesh = chest_mesh
	chest.position = Vector3(0, 0.25, -0.015)
	chest.material_override = shirt
	player_body_mesh.add_child(chest)

	head_visual = Node3D.new()
	head_visual.name = "HeadPivot"
	head_visual.position.y = 0.68
	player_body_mesh.add_child(head_visual)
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
	player_body_mesh.add_child(left_leg_pivot)
	player_body_mesh.add_child(right_leg_pivot)
	_add_character_shoe(left_leg_pivot, shoes)
	_add_character_shoe(right_leg_pivot, shoes)
	left_arm_pivot = _make_limb_pivot(Vector3(-0.34, 0.38, 0), 0.095, 0.62, jacket)
	right_arm_pivot = _make_limb_pivot(Vector3(0.34, 0.38, 0), 0.095, 0.62, jacket)
	player_body_mesh.add_child(left_arm_pivot)
	player_body_mesh.add_child(right_arm_pivot)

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
	player_body_mesh.add_child(belt)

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
		var distance := global_position.distance_to((candidate as Node3D).global_position)
		if distance <= nearest_distance:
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
	if not is_instance_valid(target):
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
	if value and is_instance_valid(customization_ui):
		customization_ui.hide_panel()
	visible = not value
	set_physics_process(not value)
	if mobile_controls:
		mobile_controls.visible = true
		mobile_controls.set_driving(value)

func take_damage(amount: int) -> void:
	if damage_lock > 0.0 or health <= 0:
		return
	health = maxi(0, health - amount)
	hit_flash_timer = 0.16
	_update_hit_flash()
	damage_lock = 0.7
	health_changed.emit(health)
	if health == 0:
		player_died.emit()
		global_position = respawn_position
		health = max_health
		health_changed.emit(health)

func attack() -> void:
	if attack_cooldown > 0.0 or not active:
		return
	attack_cooldown = 0.55
	attack_animation_timer = 0.24
	var start := global_position + Vector3.UP * 1.0
	var finish := start - global_transform.basis.z * 2.8
	var query := PhysicsRayQueryParameters3D.create(start, finish)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.has_method("take_damage"):
		if hit.collider.has_method("set_combat_target"):
			hit.collider.set_combat_target(self)
		hit.collider.take_damage(35)

func shoot() -> void:
	if shoot_cooldown > 0.0 or ammo <= 0 or not active:
		return
	shoot_cooldown = weapon_fire_delay[weapon_index]
	shoot_recoil_timer = 0.14
	ammo -= 1
	weapon_ammo[weapon_index] = ammo
	ammo_changed.emit(ammo)
	var muzzle_position := weapon_model.global_position if weapon_model else global_position + Vector3.UP * 1.25
	var aim_origin := follow_camera.global_position if follow_camera else muzzle_position
	var aim_direction := -follow_camera.global_transform.basis.z if follow_camera else -global_transform.basis.z
	var aim_finish := aim_origin + aim_direction * weapon_range[weapon_index]
	var aim_query := PhysicsRayQueryParameters3D.create(aim_origin, aim_finish)
	aim_query.exclude = [get_rid()]
	var aim_hit := get_world_3d().direct_space_state.intersect_ray(aim_query)
	var aim_point: Vector3 = aim_hit.position if not aim_hit.is_empty() else aim_finish
	# The camera chooses the target, while a second ray from the weapon prevents shots passing through nearby cover.
	var muzzle_query := PhysicsRayQueryParameters3D.create(muzzle_position, aim_point)
	muzzle_query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(muzzle_query)
	var end_point: Vector3 = hit.position if not hit.is_empty() else aim_point
	_show_shot_tracer(muzzle_position, end_point)
	if not hit.is_empty() and hit.collider.has_method("take_damage"):
		if hit.collider.has_method("set_combat_target"):
			hit.collider.set_combat_target(self)
		hit.collider.take_damage(weapon_damage[weapon_index])

func switch_weapon() -> void:
	weapon_index = (weapon_index + 1) % weapon_names.size()
	ammo = weapon_ammo[weapon_index]
	if weapon_model:
		weapon_model.scale = Vector3(1.0, 1.0, 1.0) if weapon_index == 0 else (Vector3(0.9, 0.9, 1.25) if weapon_index == 1 else Vector3(1.2, 1.0, 1.5))
	weapon_changed.emit(weapon_names[weapon_index], ammo, weapon_capacity[weapon_index])
	ammo_changed.emit(ammo)

func reload_weapon() -> void:
	var missing_rounds: int = weapon_capacity[weapon_index] - ammo
	if missing_rounds <= 0 or weapon_reserve[weapon_index] <= 0:
		return
	var loaded_rounds: int = mini(missing_rounds, weapon_reserve[weapon_index])
	ammo += loaded_rounds
	weapon_reserve[weapon_index] -= loaded_rounds
	weapon_ammo[weapon_index] = ammo
	ammo_changed.emit(ammo)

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
