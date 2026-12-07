extends CharacterBody3D
class_name CityPlayer

const MOBILE_CONTROLS_SCRIPT = preload("res://scripts/mobile_controls.gd")
const VISUAL_ASSET_LOADER = preload("res://scripts/visual_asset_loader.gd")

signal health_changed(value: int)
signal player_died
signal ammo_changed(value: int)
signal weapon_changed(name: String, current_ammo: int, capacity: int)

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
var attack_animation_timer := 0.0
var hit_reaction_timer := 0.0
var combo_window_timer := 0.0
var combo_step := 0
var procedural_character_root: Node3D
var shot_recoil_timer := 0.0
var landing_bob := 0.0
var was_on_floor := true
var body_home_y := 0.9
var camera_home_y := 1.55
var weapon_home_position := Vector3(0.48, 1.12, -0.48)
var mobile_controls: CanvasLayer
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var imported_character_model: Node3D
var imported_character_animation: AnimationPlayer
var imported_character_skeleton: Skeleton3D
var imported_character_bones: Dictionary = {}
var imported_character_base_rotations: Dictionary = {}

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
	_build_character_visuals()
	_load_imported_character_model()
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

func _unhandled_input(event: InputEvent) -> void:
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
	hit_reaction_timer = maxf(0.0, hit_reaction_timer - delta)
	combo_window_timer = maxf(0.0, combo_window_timer - delta)
	if combo_window_timer <= 0.0:
		combo_step = 0
	shot_recoil_timer = maxf(0.0, shot_recoil_timer - delta)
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
	var sprinting := has_move_input and Input.is_action_pressed("sprint") and stamina > 0.5 and not crouching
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
		stamina = maxf(0.0, stamina - sprint_stamina_cost * delta)
	else:
		stamina = minf(100.0, stamina + stamina_regeneration * delta)

	if Input.is_action_just_pressed("dodge") and dodge_cooldown <= 0.0 and stamina >= 20.0 and is_on_floor():
		dodge_direction = direction if has_move_input else -global_transform.basis.z
		dodge_timer = 0.22
		dodge_cooldown = 1.15
		stamina -= 20.0
		damage_lock = maxf(damage_lock, 0.35)
	if dodge_timer > 0.0:
		velocity.x = dodge_direction.x * 15.0
		velocity.z = dodge_direction.z * 15.0

	var falling := not is_on_floor()
	if falling:
		fall_peak_speed = maxf(fall_peak_speed, -velocity.y)
	move_and_slide()
	_update_movement_presentation(delta)
	if falling and is_on_floor():
		if fall_peak_speed > 14.0:
			take_damage(mini(45, int((fall_peak_speed - 12.0) * 3.0)))
		fall_peak_speed = 0.0

	if Input.is_action_just_pressed("interact"):
		var nearest: CityVehicle
		var nearest_distance := 4.0
		for candidate in get_tree().get_nodes_in_group("drivable_vehicles"):
			var distance := global_position.distance_to(candidate.global_position)
			if distance < nearest_distance and candidate.driver == null:
				nearest = candidate
				nearest_distance = distance
		if nearest:
			vehicle = nearest
			nearest.enter_vehicle(self)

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
	var body_pitch := 0.0
	if attack_animation_timer > 0.0:
		body_pitch = -sin(clampf(1.0 - attack_animation_timer / 0.42, 0.0, 1.0) * PI) * 0.10
	if hit_reaction_timer > 0.0:
		body_pitch = maxf(body_pitch, (hit_reaction_timer / 0.28) * 0.16)
	player_body_mesh.rotation.x = lerpf(player_body_mesh.rotation.x, body_pitch, minf(1.0, delta * 15.0))
	var limb_swing := stride * movement_ratio * (0.48 if not crouching else 0.18)
	if not grounded:
		limb_swing = -0.18
	if dodge_timer > 0.0:
		limb_swing = -0.65
	if left_leg_pivot:
		left_leg_pivot.rotation.x = lerpf(left_leg_pivot.rotation.x, limb_swing, minf(1.0, delta * 14.0))
		right_leg_pivot.rotation.x = lerpf(right_leg_pivot.rotation.x, -limb_swing, minf(1.0, delta * 14.0))
		var left_arm_target := -limb_swing * 0.72
		var right_arm_target := limb_swing * 0.72
		if attack_animation_timer > 0.0:
			var attack_phase := 1.0 - attack_animation_timer / 0.42
			var punch_arc := sin(clampf(attack_phase, 0.0, 1.0) * PI)
			if combo_step == 1:
				left_arm_target += punch_arc * 1.4
				right_arm_target -= punch_arc * 0.25
			elif combo_step == 2:
				right_arm_target += punch_arc * 1.25
				left_arm_target -= punch_arc * 0.9
			else:
				right_arm_target += punch_arc * 1.45
				left_arm_target -= punch_arc * 0.32
		if hit_reaction_timer > 0.0:
			var hit_pose := hit_reaction_timer / 0.28
			left_arm_target -= hit_pose * 0.48
			right_arm_target -= hit_pose * 0.48
		elif shot_recoil_timer > 0.0:
			var recoil_strength := shot_recoil_timer / 0.13
			right_arm_target += recoil_strength * 0.38
			left_arm_target -= recoil_strength * 0.08
		left_arm_pivot.rotation.x = lerpf(left_arm_pivot.rotation.x, left_arm_target, minf(1.0, delta * 18.0))
		right_arm_pivot.rotation.x = lerpf(right_arm_pivot.rotation.x, right_arm_target, minf(1.0, delta * 20.0))
	var camera_bob := bob_amount * 0.45 - landing_bob * 0.35
	camera_pivot.position.y = lerpf(camera_pivot.position.y, camera_home_y + camera_bob, minf(1.0, delta * 10.0))
	if weapon_model:
		var weapon_bob := bob_amount * 0.65
		weapon_model.position.y = lerpf(weapon_model.position.y, weapon_home_position.y + weapon_bob, minf(1.0, delta * 12.0))
	_update_imported_character_animation(horizontal_speed, grounded, delta)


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


func _build_character_visuals() -> void:
	procedural_character_root = Node3D.new()
	procedural_character_root.name = "ProceduralCharacterFallback"
	player_body_mesh.add_child(procedural_character_root)
	var jacket := _character_material(Color(0.055, 0.12, 0.24), 0.05)
	var shirt := _character_material(Color(0.12, 0.34, 0.72), 0.0)
	var pants := _character_material(Color(0.075, 0.09, 0.12), 0.0)
	var skin := _character_material(Color(0.68, 0.47, 0.34), 0.0)
	var shoes := _character_material(Color(0.025, 0.03, 0.04), 0.15)
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.27
	torso_mesh.height = 0.82
	torso.mesh = torso_mesh
	torso.position.y = 0.12
	torso.material_override = jacket
	procedural_character_root.add_child(torso)

	var chest := MeshInstance3D.new()
	var chest_mesh := BoxMesh.new()
	chest_mesh.size = Vector3(0.48, 0.22, 0.31)
	chest.mesh = chest_mesh
	chest.position = Vector3(0, 0.25, -0.015)
	chest.material_override = shirt
	procedural_character_root.add_child(chest)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.17
	head_mesh.height = 0.34
	head.mesh = head_mesh
	head.position.y = 0.68
	head.material_override = skin
	procedural_character_root.add_child(head)

	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.176
	hair_mesh.height = 0.18
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 0.79, 0.015)
	hair.material_override = shoes
	procedural_character_root.add_child(hair)

	left_leg_pivot = _make_limb_pivot(Vector3(-0.145, -0.18, 0), 0.115, 0.68, pants)
	right_leg_pivot = _make_limb_pivot(Vector3(0.145, -0.18, 0), 0.115, 0.68, pants)
	procedural_character_root.add_child(left_leg_pivot)
	procedural_character_root.add_child(right_leg_pivot)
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
	belt.material_override = shoes
	procedural_character_root.add_child(belt)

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
	visible = not value
	set_physics_process(not value)
	if mobile_controls:
		mobile_controls.visible = true
		mobile_controls.set_driving(value)

func take_damage(amount: int) -> void:
	if damage_lock > 0.0 or health <= 0:
		return
	health = maxi(0, health - amount)
	damage_lock = 0.7
	hit_reaction_timer = 0.28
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
	if combo_window_timer <= 0.0:
		combo_step = 0
	else:
		combo_step = (combo_step + 1) % 3
	combo_window_timer = 0.82
	attack_animation_timer = 0.42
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
