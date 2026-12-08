extends CharacterBody3D
class_name CityPoliceVehicle

var target: Node3D
var wanted_level := 1
var speed := 15.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var attack_timer := 0.0
var siren_time := 0.0
var red_light: MeshInstance3D
var blue_light: MeshInstance3D
var engine_health := 180
var siren_active := false
var response_slot := 0
var search_position := Vector3.ZERO
var search_phase := 0.0
var search_mode := false
var siren_audio_cooldown := 0.0

func _ready() -> void:
	add_to_group("police_vehicles")
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.1, 1.1, 4.3)
	collision.shape = shape
	collision.position.y = 0.65
	add_child(collision)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.85, 4.1)
	body.mesh = body_mesh
	body.position.y = 0.65
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.07, 0.09, 0.14)
	paint.metallic = 0.55
	body.material_override = paint
	add_child(body)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(1.55, 0.55, 1.8)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 1.28, -0.1)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.18, 0.24)
	roof.material_override = glass
	add_child(roof)
	red_light = _make_siren(Color(1.0, 0.025, 0.015), Vector3(-0.45, 1.65, -0.1))
	blue_light = _make_siren(Color(0.025, 0.2, 1.0), Vector3(0.45, 1.65, -0.1))

func _make_siren(color: Color, at: Vector3) -> MeshInstance3D:
	var light := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.42, 0.16, 0.3)
	light.mesh = mesh
	light.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color * 1.8
	light.material_override = mat
	add_child(light)
	return light

func _physics_process(delta: float) -> void:
	siren_time += delta
	siren_audio_cooldown = maxf(0.0, siren_audio_cooldown - delta)
	if siren_active and siren_audio_cooldown <= 0.0:
		var audio_director := get_tree().get_first_node_in_group("city_audio_director")
		if audio_director and audio_director.has_method("play_event"):
			audio_director.call("play_event", "siren", global_position, -7.0)
		siren_audio_cooldown = 2.4
	attack_timer = maxf(0.0, attack_timer - delta)
	if red_light:
		red_light.visible = sin(siren_time * 14.0) > 0.0
	if blue_light:
		blue_light.visible = sin(siren_time * 14.0) <= 0.0
	if target == null or not is_instance_valid(target):
		siren_active = search_mode
		if search_mode:
			search_phase += delta * 0.32
			var search_point := search_position + Vector3(cos(search_phase) * 12.0, 0.0, sin(search_phase) * 12.0)
			var search_direction := search_point - global_position
			search_direction.y = 0.0
			if search_direction.length() > 3.0:
				var direction := search_direction.normalized()
				rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 1.5)
				var forward_search := -global_transform.basis.z
				velocity.x = move_toward(velocity.x, forward_search.x * 7.0, 10.0 * delta)
				velocity.z = move_toward(velocity.z, forward_search.z * 7.0, 10.0 * delta)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
				velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
	else:
		search_mode = false
		siren_active = true
		var offset := target.global_position - global_position
		var flat := Vector3(offset.x, 0.0, offset.z)
		# Aim slightly ahead of moving targets so cruisers intercept instead of
		# steering forever toward the player's previous position.
		var target_velocity := Vector3.ZERO
		if target is CharacterBody3D:
			target_velocity = (target as CharacterBody3D).velocity
		var lead_time := clampf(flat.length() / maxf(speed + float(wanted_level), 1.0), 0.25, 1.15)
		var pursuit_point := target.global_position + Vector3(target_velocity.x, 0.0, target_velocity.z) * lead_time
		if flat.length() > 14.0 and response_slot > 0:
			var target_right := target.global_transform.basis.x
			var target_forward := -target.global_transform.basis.z
			var flank_side := -1.0 if response_slot % 2 == 0 else 1.0
			var flank_distance := 4.0 + float((response_slot - 1) / 2) * 3.0
			pursuit_point += target_right * flank_side * flank_distance
			pursuit_point -= target_forward * (3.0 + float(response_slot % 3) * 1.5)
		var pursuit_offset := pursuit_point - global_position
		var pursuit_flat := Vector3(pursuit_offset.x, 0.0, pursuit_offset.z)
		if flat.length() > 3.5:
			var direction := (pursuit_flat if flat.length() > 14.0 else flat).normalized()
			var desired_yaw := atan2(-direction.x, -direction.z)
			rotation.y = lerp_angle(rotation.y, desired_yaw, delta * (1.7 + wanted_level * 0.12))
			var forward := -global_transform.basis.z
			var distance_factor := clampf(flat.length() / 18.0, 0.48, 1.0)
			var chase_speed := (speed + float(wanted_level) * 1.5) * distance_factor
			velocity.x = move_toward(velocity.x, forward.x * chase_speed, 22.0 * delta)
			velocity.z = move_toward(velocity.z, forward.z * chase_speed, 22.0 * delta)
		elif attack_timer <= 0.0 and target.has_method("take_damage"):
			target.take_damage(10 if target is CityPlayer else 16)
			attack_timer = 1.4
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()

func take_damage(amount: int) -> void:
	engine_health = maxi(0, engine_health - amount)
	if engine_health == 0:
		queue_free()
