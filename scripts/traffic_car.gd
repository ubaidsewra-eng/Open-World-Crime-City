extends Node3D
class_name CityTrafficCar

@export var speed := 7.0
@export_enum("Compact", "Sedan", "Sports", "SUV", "Van", "Truck") var vehicle_class := 1
@export var travel_axis := Vector3.FORWARD
@export var travel_limit := 570.0
var start_position := Vector3.ZERO
var impact_cooldown := 0.0
var near_miss_cooldown := 0.0
var stopped_for_signal := false
@export var traffic_acceleration := 3.2
@export var traffic_braking := 8.5
@export var following_distance := 5.0
@export var decision_interval := 0.25
@export var lane_width := 5.0
@export var lane_change_duration := 2.4
@export var lane_change_cooldown := 5.0
# Current avenues have one lane per direction; passing is disabled until same-direction overtaking lanes exist.
@export var lane_change_enabled := false
var current_speed := 0.0
var target_speed := 0.0
var decision_timer := 0.0
var cached_traffic: Array = []
var cached_lights: Array = []
var cached_police: Array = []
var emergency_yielding := false
var emergency_yield_offset := 0.0
var emergency_yield_target := 0.0
var traffic_director: Node
var lane_offset := 0.0
var lane_change_from := 0.0
var lane_change_to := 0.0
var lane_change_elapsed := 0.0
var lane_change_wait := 2.0
var lane_change_active := false
var turn_cooldown := 0.0
var turn_active := false
var turn_elapsed := 0.0
var turn_duration := 1.8
var turn_start := Vector3.ZERO
var turn_control_a := Vector3.ZERO
var turn_control_b := Vector3.ZERO
var turn_finish := Vector3.ZERO
var turn_new_axis := Vector3.ZERO

signal near_miss(reward: int)
var brake_lamp_left: MeshInstance3D
var brake_lamp_right: MeshInstance3D
var rng := RandomNumberGenerator.new()
var vehicle_length := 3.5
var vehicle_width := 1.8
var vehicle_height := 0.8

func _ready() -> void:
	add_to_group("city_traffic")
	start_position = position
	traffic_director = get_tree().get_first_node_in_group("city_traffic_directors")
	rng.randomize()
	_apply_vehicle_profile()
	current_speed = speed
	target_speed = speed
	decision_timer = rng.randf_range(0.0, decision_interval)
	rotation.y = atan2(-travel_axis.normalized().x, -travel_axis.normalized().z)
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(vehicle_width, vehicle_height, vehicle_length)
	body.mesh = mesh
	body.position.y = vehicle_height * 0.5 + 0.25
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(rng.randf_range(0.08,0.85), rng.randf_range(0.12,0.75), rng.randf_range(0.18,0.9))
	paint.metallic = 0.35
	body.material_override = paint
	add_child(body)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(vehicle_width * 0.78, 0.55, vehicle_length * 0.48)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, vehicle_height + 0.55, -0.1)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.06, 0.12, 0.16)
	roof.material_override = glass
	add_child(roof)
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(1.0, 0.9, 0.62)
	head_mat.emission_enabled = true
	head_mat.emission = Color(0.65, 0.5, 0.2)
	for side in [-1, 1]:
		var headlamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.34, 0.13, 0.06)
		headlamp.mesh = lamp_mesh
		headlamp.position = Vector3(side * vehicle_width * 0.32, vehicle_height * 0.58, -vehicle_length * 0.5 - 0.03)
		headlamp.material_override = head_mat
		add_child(headlamp)
	var brake_mat := StandardMaterial3D.new()
	brake_mat.albedo_color = Color(0.95, 0.025, 0.01)
	brake_mat.emission_enabled = true
	brake_mat.emission = Color(0.55, 0.005, 0.0)
	brake_lamp_left = MeshInstance3D.new()
	brake_lamp_right = MeshInstance3D.new()
	var brake_mesh := BoxMesh.new()
	brake_mesh.size = Vector3(0.3, 0.12, 0.06)
	brake_lamp_left.mesh = brake_mesh
	brake_lamp_right.mesh = brake_mesh
	brake_lamp_left.position = Vector3(-vehicle_width * 0.32, vehicle_height * 0.5, vehicle_length * 0.5 + 0.03)
	brake_lamp_right.position = Vector3(vehicle_width * 0.32, vehicle_height * 0.5, vehicle_length * 0.5 + 0.03)
	brake_lamp_left.material_override = brake_mat
	brake_lamp_right.material_override = brake_mat
	brake_lamp_left.visible = false
	brake_lamp_right.visible = false
	add_child(brake_lamp_left)
	add_child(brake_lamp_right)
	var near_area := Area3D.new()
	near_area.name = "TrafficNearMissArea"
	near_area.collision_layer = 0
	near_area.collision_mask = 1
	var near_shape := CollisionShape3D.new()
	var near_box := BoxShape3D.new()
	near_box.size = Vector3(vehicle_width + 3.0, 1.6, vehicle_length + 2.7)
	near_shape.shape = near_box
	near_shape.position.y = vehicle_height * 0.5 + 0.25
	near_area.add_child(near_shape)
	near_area.body_entered.connect(_on_near_miss_body_entered)
	add_child(near_area)
	var hit_area := Area3D.new()
	hit_area.name = "TrafficImpactArea"
	hit_area.collision_layer = 0
	hit_area.collision_mask = 1
	var hit_shape := CollisionShape3D.new()
	var hit_box := BoxShape3D.new()
	hit_box.size = Vector3(vehicle_width + 0.5, vehicle_height + 0.4, vehicle_length + 0.5)
	hit_shape.shape = hit_box
	hit_shape.position.y = vehicle_height * 0.5 + 0.25
	hit_area.add_child(hit_shape)
	hit_area.body_entered.connect(_on_traffic_body_entered)
	add_child(hit_area)

func _apply_vehicle_profile() -> void:
	match vehicle_class:
		0: # Compact
			vehicle_width = 1.55
			vehicle_height = 0.72
			vehicle_length = 3.0
			speed *= 0.92
			traffic_acceleration *= 1.15
			following_distance = 4.2
		1: # Sedan
			pass
		2: # Sports
			vehicle_width = 1.85
			vehicle_height = 0.72
			vehicle_length = 4.0
			speed *= 1.35
			traffic_acceleration *= 1.35
			traffic_braking *= 1.2
			following_distance = 6.0
		3: # SUV
			vehicle_width = 2.0
			vehicle_height = 1.05
			vehicle_length = 4.2
			speed *= 0.88
			traffic_acceleration *= 0.82
			following_distance = 6.5
		4: # Van
			vehicle_width = 1.95
			vehicle_height = 1.35
			vehicle_length = 4.6
			speed *= 0.82
			traffic_acceleration *= 0.78
			following_distance = 7.0
		5: # Truck
			vehicle_width = 2.25
			vehicle_height = 1.5
			vehicle_length = 6.0
			speed *= 0.68
			traffic_acceleration *= 0.62
			traffic_braking *= 0.78
			following_distance = 9.0

func _process(delta: float) -> void:
	impact_cooldown = maxf(0.0, impact_cooldown - delta)
	near_miss_cooldown = maxf(0.0, near_miss_cooldown - delta)
	decision_timer -= delta
	if decision_timer <= 0.0:
		decision_timer = decision_interval
		if is_instance_valid(traffic_director):
			cached_traffic = traffic_director.nearby_cars(global_position, 24.0)
			cached_lights = traffic_director.nearby_lights(global_position, 24.0)
			cached_police = traffic_director.nearby_police(global_position, 30.0)
		else:
			cached_traffic = get_tree().get_nodes_in_group("city_traffic")
			cached_lights = get_tree().get_nodes_in_group("city_traffic_lights")
			cached_police = get_tree().get_nodes_in_group("police_vehicles")
		_update_driving_decision()
	var acceleration_rate := traffic_braking if target_speed < current_speed else traffic_acceleration
	current_speed = move_toward(current_speed, target_speed, acceleration_rate * delta)
	var forward := travel_axis.normalized()
	emergency_yield_offset = move_toward(emergency_yield_offset, emergency_yield_target, delta * 2.4)
	var braking := current_speed < speed * 0.92 or emergency_yielding
	if brake_lamp_left:
		brake_lamp_left.visible = braking
		brake_lamp_right.visible = braking
	if turn_active:
		_update_intersection_turn(delta)
	else:
		position += forward * current_speed * delta
		_update_lane_change(delta, forward)
		var yield_side := Vector3(-forward.z, 0.0, forward.x)
		var road_lane_position := start_position + forward * (global_position - start_position).dot(forward) + yield_side * lane_offset
		var emergency_lane_position := road_lane_position + yield_side * emergency_yield_offset
		global_position.x = lerpf(global_position.x, emergency_lane_position.x, minf(1.0, delta * 3.0))
		global_position.z = lerpf(global_position.z, emergency_lane_position.z, minf(1.0, delta * 3.0))
		_try_start_intersection_turn()
	turn_cooldown = maxf(0.0, turn_cooldown - delta)
	# Keep avenue traffic circulating inside the expanded playable city.
	if absf(position.z) > travel_limit:
		position.z = -signf(position.z) * travel_limit
	if absf(position.x) > travel_limit:
		position.x = -signf(position.x) * travel_limit

func _update_driving_decision() -> void:
	var forward := travel_axis.normalized()
	var safe_speed := speed
	var blocked_ahead := false
	var emergency_distance := 999.0
	var emergency_approaching := false
	var forward_for_emergency := travel_axis.normalized()
	for police_unit in cached_police:
		if not is_instance_valid(police_unit) or not bool(police_unit.get("siren_active")):
			continue
		var relative_to_police: Vector3 = police_unit.global_position - global_position
		var distance_to_police := relative_to_police.length()
		if distance_to_police < emergency_distance and distance_to_police < 24.0:
			emergency_distance = distance_to_police
			emergency_approaching = relative_to_police.dot(forward_for_emergency) < 16.0
	emergency_yielding = emergency_approaching
	emergency_yield_target = 1.65 if emergency_yielding else 0.0
	if emergency_yielding:
		safe_speed = minf(safe_speed, speed * clampf((emergency_distance - 4.0) / 15.0, 0.12, 0.48))
	var nearest_blocker := 999.0
	stopped_for_signal = false
	for other in cached_traffic:
		if other == self or not is_instance_valid(other):
			continue
		var offset: Vector3 = other.global_position - global_position
		var ahead := offset.dot(forward)
		var lateral := absf(offset.cross(forward).y)
		if ahead > 0.0 and ahead < 22.0 and lateral < 2.8:
			blocked_ahead = true
			nearest_blocker = minf(nearest_blocker, ahead)
			var gap_ratio := clampf((ahead - following_distance) / 13.0, 0.0, 1.0)
			safe_speed = minf(safe_speed, speed * gap_ratio)
	for light in cached_lights:
		if not is_instance_valid(light):
			continue
		if absf(forward.dot(light.direction_axis.normalized())) < 0.8:
			continue
		var to_light: Vector3 = light.global_position - global_position
		var ahead := to_light.dot(forward)
		var lateral := absf(to_light.cross(forward).y)
		if ahead > 0.0 and ahead < 16.0 and lateral < 3.0 and not light.traffic_go:
			safe_speed = 0.0
			stopped_for_signal = true
			break
	if lane_change_enabled and blocked_ahead and nearest_blocker < 13.0 and not lane_change_active and lane_change_wait <= 0.0:
		_try_lane_change(forward)
	target_speed = safe_speed

func _try_lane_change(forward: Vector3) -> void:
	var side := Vector3(-forward.z, 0.0, forward.x)
	var candidates := [-lane_width, lane_width]
	for offset in candidates:
		var clear := true
		for other in cached_traffic:
			if other == self or not is_instance_valid(other):
				continue
			var relative: Vector3 = other.global_position - global_position
			var ahead := relative.dot(forward)
			var lateral: float = relative.dot(side) - float(offset)
			if absf(lateral) < 2.6 and ahead > -7.0 and ahead < 18.0:
				clear = false
				break
		if clear:
			lane_change_from = lane_offset
			lane_change_to = lane_offset + offset
			lane_change_elapsed = 0.0
			lane_change_active = true
			lane_change_wait = lane_change_cooldown
			return

func _update_lane_change(delta: float, forward: Vector3) -> void:
	lane_change_wait = maxf(0.0, lane_change_wait - delta)
	if not lane_change_active:
		return
	lane_change_elapsed += delta
	var progress := clampf(lane_change_elapsed / lane_change_duration, 0.0, 1.0)
	var eased := progress * progress * (3.0 - 2.0 * progress)
	lane_offset = lerpf(lane_change_from, lane_change_to, eased)
	var side := Vector3(-forward.z, 0.0, forward.x)
	var base_lane_position := start_position + forward * (global_position - start_position).dot(forward)
	var desired_position := base_lane_position + side * lane_offset
	global_position.x = lerpf(global_position.x, desired_position.x, minf(1.0, delta * 5.0))
	global_position.z = lerpf(global_position.z, desired_position.z, minf(1.0, delta * 5.0))
	if progress >= 1.0:
		lane_change_active = false


func _try_start_intersection_turn() -> void:
	if turn_active or turn_cooldown > 0.0 or current_speed < 2.0:
		return
	var forward := travel_axis.normalized()
	var intersection := global_position
	intersection.x = roundf(global_position.x / 40.0) * 40.0
	intersection.z = roundf(global_position.z / 40.0) * 40.0
	var distance_to_crossing := (intersection - global_position).dot(forward)
	if distance_to_crossing < 0.0 or distance_to_crossing > 4.5:
		return
	# Keep most vehicles straight; occasional cars take a proper 90-degree turn.
	if rng.randf() > 0.16:
		turn_cooldown = 2.0
		return
	for other in cached_traffic:
		if other == self or not is_instance_valid(other):
			continue
		var crossing_offset: Vector3 = other.global_position - intersection
		if crossing_offset.length() < 8.0 and absf(crossing_offset.dot(forward)) < 5.0:
			return
	var turn_sign := -1.0 if rng.randf() < 0.5 else 1.0
	var side := Vector3(-forward.z, 0.0, forward.x)
	turn_new_axis = side * turn_sign
	var right_of_new := Vector3(turn_new_axis.z, 0.0, -turn_new_axis.x)
	turn_start = global_position
	turn_finish = intersection + turn_new_axis * 12.0 + right_of_new * 2.5
	turn_control_a = turn_start + forward * 5.0
	turn_control_b = intersection + turn_new_axis * 5.0
	turn_elapsed = 0.0
	turn_duration = clampf(turn_start.distance_to(turn_finish) / maxf(current_speed, 3.0), 1.4, 3.2)
	turn_active = true
	lane_change_active = false

func _update_intersection_turn(delta: float) -> void:
	turn_elapsed += delta
	var t := clampf(turn_elapsed / turn_duration, 0.0, 1.0)
	var one_minus := 1.0 - t
	var curve_position := turn_start * (one_minus * one_minus * one_minus)
	curve_position += turn_control_a * (3.0 * one_minus * one_minus * t)
	curve_position += turn_control_b * (3.0 * one_minus * t * t)
	curve_position += turn_finish * (t * t * t)
	global_position = curve_position
	var tangent := turn_control_a - turn_start
	tangent = (turn_control_a - turn_start) * (3.0 * one_minus * one_minus)
	tangent += (turn_control_b - turn_control_a) * (6.0 * one_minus * t)
	tangent += (turn_finish - turn_control_b) * (3.0 * t * t)
	if tangent.length_squared() > 0.001:
		rotation.y = atan2(-tangent.x, -tangent.z)
	if t >= 1.0:
		turn_active = false
		travel_axis = turn_new_axis
		start_position = turn_finish
		lane_offset = 0.0
		turn_cooldown = 24.0
		rotation.y = atan2(-travel_axis.x, -travel_axis.z)

func _on_near_miss_body_entered(body: Node3D) -> void:
	if near_miss_cooldown > 0.0 or not (body is CityVehicle or body is CityMotorcycle):
		return
	if body.driver != null and absf(body.current_speed) > 18.0 and global_position.distance_to(body.global_position) > 3.0:
		near_miss.emit(15)
		near_miss_cooldown = 2.0

func _on_traffic_body_entered(body: Node3D) -> void:
	if impact_cooldown > 0.0:
		return
	if body is CityPlayer:
		body.take_damage(12)
		impact_cooldown = 1.0
	elif body is CityVehicle or body is CityMotorcycle:
		body.take_damage(18)
		body.current_speed *= 0.7
		impact_cooldown = 1.0
