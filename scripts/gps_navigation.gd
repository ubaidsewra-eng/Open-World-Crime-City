extends Node3D
class_name CityGPSNavigation

const ROAD_NETWORK_SCRIPT = preload("res://scripts/road_network.gd")

signal target_changed(target_name: String)
signal arrived(target_name: String)

var player: Node3D
var destinations: Array[Dictionary] = []
var target_index := -1
var target_position := Vector3.ZERO
var target_name := "NONE"
var custom_target_index := -1
var marker: MeshInstance3D
var marker_time := 0.0
var road_network: CityRoadNetwork
var route_points := PackedVector2Array()
var route_waypoint_index := 0
var off_route_time := 0.0
const OFF_ROUTE_DISTANCE := 45.0
const REROUTE_DELAY := 1.25

func _ready() -> void:
	if road_network == null:
		road_network = ROAD_NETWORK_SCRIPT.new()
	marker = MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.top_radius = 1.35
	ring.bottom_radius = 1.35
	ring.height = 0.18
	marker.mesh = ring
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.92, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.02, 0.62, 0.95)
	marker.material_override = mat
	marker.visible = false
	add_child(marker)

func set_destinations(items: Array[Dictionary]) -> void:
	destinations = items.duplicate(true)

func set_custom_target(position: Vector3, display_name: String = "MAP WAYPOINT") -> void:
	var entry := {"name": display_name, "position": position}
	if custom_target_index >= 0 and custom_target_index < destinations.size():
		destinations[custom_target_index] = entry
	else:
		destinations.append(entry)
		custom_target_index = destinations.size() - 1
	target_index = custom_target_index
	target_name = display_name
	target_position = position
	_refresh_route()
	marker.position = target_position + Vector3.UP * 0.25
	marker.visible = true
	target_changed.emit(target_name)

func cycle_target() -> void:
	if destinations.is_empty():
		return
	select_target((target_index + 1) % destinations.size())


func select_target(index: int) -> bool:
	if index < 0 or index >= destinations.size():
		return false
	target_index = index
	target_name = str(destinations[target_index]["name"])
	target_position = destinations[target_index]["position"]
	_refresh_route()
	marker.position = target_position + Vector3.UP * 0.25
	marker.visible = true
	target_changed.emit(target_name)
	return true

func clear_target() -> void:
	target_index = -1
	target_name = "NONE"
	route_points = PackedVector2Array()
	route_waypoint_index = 0
	marker.visible = false
	target_changed.emit("NONE")

func has_target() -> bool:
	return target_index >= 0 and target_index < destinations.size()

func get_distance() -> float:
	if player == null or not has_target():
		return 0.0
	if route_points.is_empty():
		# Never present a straight-line shortcut as a drivable GPS route.
		return -1.0
	if route_waypoint_index >= route_points.size():
		return -1.0
	var player_point := Vector2(player.global_position.x, player.global_position.z)
	var distance := player_point.distance_to(route_points[route_waypoint_index])
	for index in range(route_waypoint_index, route_points.size() - 1):
		distance += route_points[index].distance_to(route_points[index + 1])
	# The road route terminates at the closest street node. Keep the final
	# destination approach as a separate distance instead of drawing a
	# straight shortcut through buildings or terrain.
	distance += route_points[route_points.size() - 1].distance_to(
		Vector2(target_position.x, target_position.z)
	)
	return distance

func get_target_distance() -> float:
	if player == null or not has_target():
		return 0.0
	return player.global_position.distance_to(target_position)


func get_eta_seconds() -> int:
	if not has_target() or route_points.is_empty():
		return 0
	var estimated_speed := 8.0
	if player != null:
		var active_vehicle: Variant = player.get("vehicle")
		if active_vehicle is Object and is_instance_valid(active_vehicle) and active_vehicle.get("driver") == player:
			# Vehicle current_speed is stored in metres per second.
			estimated_speed = maxf(absf(float(active_vehicle.get("current_speed"))), 3.0)
		elif player is CharacterBody3D:
			var horizontal_velocity := Vector2(player.velocity.x, player.velocity.z).length()
			estimated_speed = maxf(horizontal_velocity, 1.6)
	return ceili(get_distance() / estimated_speed)


func get_next_instruction_distance() -> float:
	if route_points.size() < 3 or route_waypoint_index >= route_points.size() - 2 or player == null:
		return -1.0
	var player_point := Vector2(player.global_position.x, player.global_position.z)
	var distance_to_turn := player_point.distance_to(route_points[route_waypoint_index])
	for index in range(route_waypoint_index, route_points.size() - 2):
		var first_direction := (route_points[index + 1] - route_points[index]).normalized()
		var second_direction := (route_points[index + 2] - route_points[index + 1]).normalized()
		var turn_angle := absf(rad_to_deg(atan2(
			first_direction.x * second_direction.y - first_direction.y * second_direction.x,
			first_direction.dot(second_direction)
		)))
		if turn_angle >= 28.0:
			return distance_to_turn
		distance_to_turn += route_points[index + 1].distance_to(route_points[index + 2])
	return -1.0


func get_next_turn_direction() -> String:
	if route_points.size() < 3 or route_waypoint_index >= route_points.size() - 2:
		return "NO TURN"
	for index in range(route_waypoint_index, route_points.size() - 2):
		var first_direction := (route_points[index + 1] - route_points[index]).normalized()
		var second_direction := (route_points[index + 2] - route_points[index + 1]).normalized()
		var cross_value := first_direction.x * second_direction.y - first_direction.y * second_direction.x
		var dot_value := clampf(first_direction.dot(second_direction), -1.0, 1.0)
		var turn_angle := absf(rad_to_deg(atan2(cross_value, dot_value)))
		if turn_angle >= 28.0:
			return "TURN RIGHT" if cross_value > 0.0 else "TURN LEFT"
	return "NO TURN"


func get_direction() -> String:
	if player == null or not has_target():
		return "--"
	var waypoint := Vector2(target_position.x, target_position.z)
	if route_waypoint_index < route_points.size():
		waypoint = route_points[route_waypoint_index]
		var final_road_point := route_waypoint_index == route_points.size() - 1
		if final_road_point and Vector2(player.global_position.x, player.global_position.z).distance_to(waypoint) <= 12.0:
			waypoint = Vector2(target_position.x, target_position.z)
	var offset := waypoint - Vector2(player.global_position.x, player.global_position.z)
	if absf(offset.x) > absf(offset.y):
		return "EAST" if offset.x > 0.0 else "WEST"
	return "SOUTH" if offset.y > 0.0 else "NORTH"


func get_next_instruction() -> String:
	if player == null or not has_target():
		return "NO DESTINATION"
	if route_points.is_empty():
		return "NO ROAD ROUTE"
	var player_point := Vector2(player.global_position.x, player.global_position.z)
	var waypoint := route_points[min(route_waypoint_index, route_points.size() - 1)]
	if route_waypoint_index == route_points.size() - 1 and player_point.distance_to(waypoint) <= 12.0:
		return "FINAL APPROACH"
	var desired := waypoint - player_point
	if desired.length_squared() < 0.01:
		return "CONTINUE"
	desired = desired.normalized()
	var heading_basis: Basis = player.global_transform.basis
	var active_vehicle: Variant = player.get("vehicle")
	if active_vehicle is Object and is_instance_valid(active_vehicle) and active_vehicle.get("driver") == player:
		heading_basis = active_vehicle.global_transform.basis
	var forward := Vector2(-heading_basis.z.x, -heading_basis.z.z).normalized()
	if forward.length_squared() < 0.01:
		return "CONTINUE"
	var dot_value := clampf(forward.dot(desired), -1.0, 1.0)
	var cross_value := forward.x * desired.y - forward.y * desired.x
	var angle_degrees := rad_to_deg(acos(dot_value))
	if angle_degrees > 156.0:
		return "TURN AROUND"
	var turn_distance := get_next_instruction_distance()
	var upcoming_turn := get_next_turn_direction()
	if turn_distance >= 0.0 and turn_distance > 12.0 and upcoming_turn != "NO TURN":
		if angle_degrees < 35.0:
			return "STRAIGHT - %s IN %dm" % [upcoming_turn, roundi(turn_distance)]
	if angle_degrees < 24.0:
		return "STRAIGHT"
	return "TURN RIGHT" if cross_value > 0.0 else "TURN LEFT"

func _refresh_route() -> void:
	route_points = PackedVector2Array()
	route_waypoint_index = 0
	off_route_time = 0.0
	if player == null or road_network == null:
		return
	var start := Vector2(player.global_position.x, player.global_position.z)
	var finish := Vector2(target_position.x, target_position.z)
	route_points = road_network.get_route(start, finish)
	# Keep the A-star route strictly on the road graph. The final approach
	# to an off-road destination is handled separately by the direction and
	# distance readouts, never as a false straight road segment.

func _distance_to_remaining_route(point: Vector2) -> float:
	if route_points.is_empty():
		return INF
	if route_waypoint_index >= route_points.size() - 1:
		return point.distance_to(route_points[route_points.size() - 1])
	var nearest_distance := INF
	for index in range(route_waypoint_index, route_points.size() - 1):
		var start := route_points[index]
		var finish := route_points[index + 1]
		var segment := finish - start
		var denominator := maxf(segment.length_squared(), 0.001)
		var weight := clampf((point - start).dot(segment) / denominator, 0.0, 1.0)
		var nearest := start + segment * weight
		nearest_distance = minf(nearest_distance, point.distance_to(nearest))
	return nearest_distance

func _process(delta: float) -> void:
	if not has_target() or marker == null:
		return
	if not is_instance_valid(player):
		return
	marker_time += delta
	marker.rotate_y(delta * 1.5)
	while route_waypoint_index < route_points.size() - 1:
		var waypoint := route_points[route_waypoint_index]
		var player_point := Vector2(player.global_position.x, player.global_position.z)
		if player_point.distance_to(waypoint) > 12.0:
			break
		route_waypoint_index += 1
	var current_point := Vector2(player.global_position.x, player.global_position.z)
	if route_points.is_empty() or _distance_to_remaining_route(current_point) > OFF_ROUTE_DISTANCE:
		off_route_time += delta
		if off_route_time >= REROUTE_DELAY:
			_refresh_route()
	else:
		off_route_time = 0.0
	marker.position.y = target_position.y + 0.25 + sin(marker_time * 2.2) * 0.12
	if get_target_distance() < 8.0:
		var reached_name := target_name
		clear_target()
		arrived.emit(reached_name)
