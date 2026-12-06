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
var marker: MeshInstance3D
var marker_time := 0.0
var road_network: CityRoadNetwork
var route_points := PackedVector2Array()
var route_waypoint_index := 0

func _ready() -> void:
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

func cycle_target() -> void:
	if destinations.is_empty():
		return
	target_index = (target_index + 1) % destinations.size()
	target_name = str(destinations[target_index]["name"])
	target_position = destinations[target_index]["position"]
	_refresh_route()
	marker.position = target_position + Vector3.UP * 0.25
	marker.visible = true
	target_changed.emit(target_name)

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
	return player.global_position.distance_to(target_position)

func get_direction() -> String:
	if player == null or not has_target():
		return "--"
	var waypoint := Vector2(target_position.x, target_position.z)
	if route_waypoint_index < route_points.size():
		waypoint = route_points[route_waypoint_index]
	var offset := waypoint - Vector2(player.global_position.x, player.global_position.z)
	if absf(offset.x) > absf(offset.y):
		return "EAST" if offset.x > 0.0 else "WEST"
	return "SOUTH" if offset.y > 0.0 else "NORTH"

func _refresh_route() -> void:
	route_points = PackedVector2Array()
	route_waypoint_index = 0
	if player == null or road_network == null:
		return
	var start := Vector2(player.global_position.x, player.global_position.z)
	var finish := Vector2(target_position.x, target_position.z)
	route_points = road_network.get_route(start, finish)
	# The route ends at the nearest street intersection. GPS then guides
	# the player from that intersection to the actual destination.
	if route_points.size() > 0:
		if route_points[route_points.size() - 1].distance_to(finish) > 1.0:
			route_points.append(finish)

func _process(delta: float) -> void:
	if not has_target() or marker == null:
		return
	marker_time += delta
	marker.rotate_y(delta * 1.5)
	while route_waypoint_index < route_points.size() - 1:
		var waypoint := route_points[route_waypoint_index]
		var player_point := Vector2(player.global_position.x, player.global_position.z)
		if player_point.distance_to(waypoint) > 12.0:
			break
		route_waypoint_index += 1
	marker.position.y = target_position.y + 0.25 + sin(marker_time * 2.2) * 0.12
	if get_distance() < 8.0:
		var reached_name := target_name
		clear_target()
		arrived.emit(reached_name)
