extends SceneTree

const ROAD_NETWORK_SCRIPT = preload("res://scripts/road_network.gd")
const WORLD_HALF_EXTENT := 1600.0

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var network = ROAD_NETWORK_SCRIPT.new()
	var graph: AStar2D = network.graph
	var ids: PackedInt64Array = graph.get_point_ids()
	if ids.is_empty():
		_fail("Navigation graph is empty")
		return

	var expected_counts := {
		"city business destinations": [network.get_city_business_destination_count(), 1000],
		"regional trade destinations": [network.get_regional_trade_destination_count(), 1000],
		"residential home destinations": [network.get_regional_residential_home_count(), 1000],
		"regional arterial junctions": [network.get_regional_arterial_junction_count(), 2000],
		"regional arterial road links": [network.get_regional_arterial_road_link_count(), 3720],
		"regional rail stations": [network.get_regional_rail_station_count(), 8]
	}
	for label in expected_counts:
		var values: Array = expected_counts[label]
		if int(values[0]) != int(values[1]):
			_fail(label + " count mismatch: " + str(values[0]))
			return

	for point_id in ids:
		var position: Vector2 = graph.get_point_position(point_id)
		if absf(position.x) > WORLD_HALF_EXTENT or absf(position.y) > WORLD_HALF_EXTENT:
			_fail("Navigation point outside 3.2 km map: id=" + str(point_id) + " position=" + str(position))
			return

	# A single breadth-first traversal verifies every GPS node belongs to the
	# same drivable network, rather than checking only a handful of sample routes.
	var visited: Dictionary = {0: true}
	var queue: Array[int] = [0]
	while not queue.is_empty():
		var current_id: int = queue.pop_front()
		for connected_id in graph.get_point_connections(current_id):
			var next_id := int(connected_id)
			if not visited.has(next_id):
				visited[next_id] = true
				queue.append(next_id)
	if visited.size() != ids.size():
		var unreachable: Array[int] = []
		for point_id in ids:
			if not visited.has(int(point_id)):
				unreachable.append(int(point_id))
				if unreachable.size() >= 20:
					break
		_fail("Disconnected GPS graph: " + str(ids.size() - visited.size()) + " nodes unreachable; examples=" + str(unreachable))
		return

	for region_index in range(8):
		var access_id := 35000 + region_index
		if not graph.has_point(access_id):
			_fail("Missing arterial highway access node " + str(access_id))
			return
		if graph.get_id_path(0, access_id).is_empty():
			_fail("No city-to-highway route for regional town " + str(region_index))
			return
		var station_id := 34000 + region_index
		if not graph.has_point(station_id) or graph.get_id_path(0, station_id).is_empty():
			_fail("Regional rail station is not reachable: " + str(region_index))
			return

	print("MAP AUDIT PASSED")
	print("Navigation points: " + str(ids.size()))
	print("All GPS points connected to central city: " + str(visited.size()))
	print("World bounds checked: +/-" + str(WORLD_HALF_EXTENT) + " metres")
	print("Verified: 1,000 city, 1,000 trade, 1,000 home destinations; 2,000 arterial junctions; 3,720 arterial links; 8 stations and 8 highway access roads.")
	quit(0)

func _fail(message: String) -> void:
	push_error("MAP AUDIT FAILED: " + message)
	quit(1)
