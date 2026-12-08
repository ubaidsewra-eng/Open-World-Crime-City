extends CharacterBody3D
class_name CityPedestrian

var direction := Vector3.FORWARD
var change_timer := 0.0
var speed := 1.7
var rng := RandomNumberGenerator.new()
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var health := 70
var panic_timer := 0.0
var panic_direction := Vector3.ZERO
var wander_direction := Vector3.FORWARD
var sidewalk_axis := Vector3.FORWARD
var home_position := Vector3.ZERO
var walk_sign := 1.0
var crossing_target := Vector3.ZERO
var crossing_active := false
var perception_timer := 0.0
var crossing_decision_timer := 0.0
var cached_threat: Node3D
var cached_vehicle_threat: Node3D
var cached_pedestrians: Array = []
var animation_clock := 0.0
var body_visual: MeshInstance3D
var panic_cooldown := 0.0
var traffic_director: Node
var hit_reaction_timer := 0.0
var faction_name := ""
var faction_color := Color(0.55,0.7,0.75)
var routine_timer := 0.0
var routine_state := "COMMUTE"
var routine_target := Vector3.ZERO
var routine_speed_scale := 1.0

signal cash_dropped(drop_position: Vector3, amount: int)

func _ready() -> void:
	rng.randomize()
	home_position = global_position
	routine_target = home_position
	add_to_group("city_pedestrians")
	# Reuse the world's single spatial index; do not create a pedestrian-side manager.
	traffic_director = get_tree().get_first_node_in_group("city_traffic_directors")
	var block_center := Vector3(floor((global_position.x - 20.0) / 40.0) * 40.0 + 20.0, 0.0, floor((global_position.z - 20.0) / 40.0) * 40.0 + 20.0)
	sidewalk_axis = Vector3.FORWARD if absf(global_position.x - block_center.x) > absf(global_position.z - block_center.z) else Vector3.RIGHT
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.32
	mesh.height = 1.65
	body.mesh = mesh
	body_visual = body
	body.position.y = 0.82
	var mat := StandardMaterial3D.new()
	mat.albedo_color = faction_color if not faction_name.is_empty() else Color(rng.randf_range(0.2,0.9), rng.randf_range(0.2,0.9), rng.randf_range(0.2,0.9))
	body.material_override = mat
	add_child(body)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.82
	add_child(collision)

func _physics_process(delta: float) -> void:
	perception_timer -= delta
	crossing_decision_timer -= delta
	routine_timer -= delta
	panic_cooldown = maxf(0.0, panic_cooldown - delta)
	hit_reaction_timer = maxf(0.0, hit_reaction_timer - delta)
	if routine_timer <= 0.0:
		routine_timer = 4.0
		_update_daily_routine()
	if perception_timer <= 0.0:
		perception_timer = 0.28
		_refresh_perception()
	if cached_threat and is_instance_valid(cached_threat):
		panic_timer = 1.5
		panic_direction = (global_position - cached_threat.global_position).normalized()
	elif panic_timer > 0.0:
		panic_timer = maxf(0.0, panic_timer - delta)
	if cached_vehicle_threat and is_instance_valid(cached_vehicle_threat) and panic_timer <= 0.0:
		var away := global_position - cached_vehicle_threat.global_position
		away.y = 0.0
		if away.length_squared() > 0.01:
			var road_axis: Vector3 = cached_vehicle_threat.get("travel_axis") if cached_vehicle_threat.get("travel_axis") != null else Vector3.FORWARD
			var side := Vector3(-road_axis.z, 0.0, road_axis.x).normalized()
			var step_side := side if away.dot(side) >= 0.0 else -side
			panic_direction = (step_side * 0.9 + away.normalized() * 0.35).normalized()
			panic_timer = 0.85
			panic_cooldown = 0.85
	if panic_timer > 0.0:
		direction = panic_direction
		speed = 4.8
		crossing_active = false
	elif crossing_active:
		direction = (crossing_target - global_position).normalized()
		speed = 2.3 * routine_speed_scale
		if global_position.distance_to(crossing_target) < 0.8:
			crossing_active = false
	elif crossing_decision_timer <= 0.0:
		crossing_decision_timer = 0.65
		if _try_start_crossing():
			direction = (crossing_target - global_position).normalized()
			speed = 2.3 * routine_speed_scale
		else:
			_update_sidewalk_wander(delta)
	else:
		_update_sidewalk_wander(delta)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if direction.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), minf(1.0, delta * 7.0))
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()
	animation_clock += delta
	if body_visual:
		var moving := Vector2(velocity.x, velocity.z).length()
		body_visual.position.y = 0.82 + sin(animation_clock * (5.0 + moving * 1.5)) * 0.035 * clampf(moving / 2.0, 0.0, 1.0)
		body_visual.rotation.z = lerpf(body_visual.rotation.z, -clampf(direction.x, -1.0, 1.0) * 0.06, minf(1.0, delta * 5.0))
		var hit_squash := 0.12 if hit_reaction_timer > 0.0 else 0.0
		body_visual.scale = Vector3(1.0 + hit_squash * 0.35, 1.0 - hit_squash, 1.0 + hit_squash * 0.35)

func _update_daily_routine() -> void:
	var clock_value: Variant = get_parent().get("world_clock") if get_parent() != null else null
	var hour := float(clock_value) * 24.0 if clock_value != null else 12.0
	var next_state := "WORK"
	var target_offset := 4.0
	var speed_scale := 1.0
	if hour >= 6.0 and hour < 9.0:
		next_state = "COMMUTE"
		target_offset = 8.0
		speed_scale = 1.12
	elif hour >= 9.0 and hour < 17.0:
		next_state = "WORK"
		target_offset = 3.5
		speed_scale = 0.92
	elif hour >= 17.0 and hour < 21.0:
		next_state = "SOCIAL"
		target_offset = -6.0
		speed_scale = 1.05
	else:
		next_state = "HOME"
		target_offset = 0.0
		speed_scale = 0.72
	if next_state != routine_state:
		routine_state = next_state
		walk_sign = -1.0 if routine_state == "SOCIAL" else 1.0
	routine_speed_scale = speed_scale
	routine_target = home_position + sidewalk_axis * target_offset * walk_sign

func _refresh_perception() -> void:
	cached_threat = null
	var nearest_threat := 10.0
	var player_node := get_tree().get_first_node_in_group("city_player") as Node3D
	if player_node:
		var distance := global_position.distance_to(player_node.global_position)
		if distance < nearest_threat:
			nearest_threat = distance
			cached_threat = player_node
	var police_node := get_tree().get_first_node_in_group("city_police") as Node3D
	if police_node:
		var distance := global_position.distance_to(police_node.global_position)
		if distance < nearest_threat and distance < 8.0:
			nearest_threat = distance
			cached_threat = police_node
	var nearby_police: Array = traffic_director.nearby_police(global_position, 9.0) if is_instance_valid(traffic_director) else get_tree().get_nodes_in_group("police_vehicles")
	for police_car in nearby_police:
		if not is_instance_valid(police_car) or not bool(police_car.get("siren_active")):
			continue
		var distance := global_position.distance_to(police_car.global_position)
		if distance < nearest_threat and distance < 9.0:
			nearest_threat = distance
			cached_threat = police_car
	cached_vehicle_threat = null
	var nearest_vehicle := 7.5
	var nearby_traffic: Array = traffic_director.nearby_cars(global_position, 7.5) if is_instance_valid(traffic_director) else get_tree().get_nodes_in_group("city_traffic")
	for vehicle in nearby_traffic:
		if not is_instance_valid(vehicle):
			continue
		var distance := global_position.distance_to(vehicle.global_position)
		if distance < nearest_vehicle:
			nearest_vehicle = distance
			cached_vehicle_threat = vehicle
	cached_pedestrians.clear()
	var nearby_people: Array = traffic_director.nearby_pedestrians(global_position, 3.0) if is_instance_valid(traffic_director) else get_tree().get_nodes_in_group("city_pedestrians")
	for pedestrian in nearby_people:
		if pedestrian != self and is_instance_valid(pedestrian) and global_position.distance_squared_to(pedestrian.global_position) < 9.0:
			cached_pedestrians.append(pedestrian)

func _update_sidewalk_wander(delta: float) -> void:
	speed = 1.7 * routine_speed_scale
	var to_routine := routine_target - global_position
	to_routine.y = 0.0
	if to_routine.length() > 1.4:
		direction = to_routine.normalized()
		return
	change_timer -= delta
	if change_timer <= 0.0:
		change_timer = rng.randf_range(2.0, 5.0)
		walk_sign = -1.0 if rng.randf() < 0.5 else 1.0
	var along_home := (global_position - home_position).dot(sidewalk_axis)
	var routine_limit := 10.0 if routine_state == "COMMUTE" else 7.0
	if routine_state == "HOME":
		routine_limit = 2.5
	if absf(along_home) > routine_limit:
		walk_sign = -signf(along_home)
	wander_direction = sidewalk_axis * walk_sign
	for other in cached_pedestrians:
		var offset: Vector3 = global_position - other.global_position
		if offset.length_squared() < 2.0 and offset.length_squared() > 0.01:
			wander_direction = (wander_direction + offset.normalized() * 0.8).normalized()
	direction = wander_direction

func _try_start_crossing() -> bool:
	if rng.randf() > 0.025:
		return false
	var nearby_lights: Array = traffic_director.nearby_lights(global_position, 18.0) if is_instance_valid(traffic_director) else get_tree().get_nodes_in_group("city_traffic_lights")
	for light in nearby_lights:
		if light.traffic_go:
			continue
		var offset: Vector3 = global_position - light.global_position
		var cross_direction := Vector3.ZERO
		if absf(offset.x) <= 5.0 and absf(offset.z) >= 5.5 and absf(offset.z) <= 11.5:
			cross_direction = Vector3(0, 0, -signf(offset.z))
		elif absf(offset.z) <= 5.0 and absf(offset.x) >= 5.5 and absf(offset.x) <= 11.5:
			cross_direction = Vector3(-signf(offset.x), 0, 0)
		else:
			continue
		var blocked := false
		var nearby_vehicles: Array = traffic_director.nearby_cars(global_position, 7.0) if is_instance_valid(traffic_director) else get_tree().get_nodes_in_group("city_traffic")
		for vehicle in nearby_vehicles:
			if vehicle.global_position.distance_to(global_position) < 7.0:
				blocked = true
				break
		if blocked:
			return false
		crossing_target = global_position + cross_direction * 14.0
		crossing_active = true
		return true
	return false

func set_combat_target(attacker: Node3D) -> void:
	if not is_instance_valid(attacker):
		return
	var away := global_position - attacker.global_position
	away.y = 0.0
	if away.length_squared() > 0.01:
		panic_direction = away.normalized()
	else:
		panic_direction = -global_transform.basis.z
	panic_timer = 4.0
	panic_cooldown = 1.0
	crossing_active = false

func take_damage(amount: int) -> void:
	health = maxi(0, health - maxi(0, amount))
	hit_reaction_timer = 0.2
	panic_timer = maxf(panic_timer, 3.5)
	if health <= 0:
		cash_dropped.emit(global_position, rng.randi_range(10, 35))
		queue_free()
