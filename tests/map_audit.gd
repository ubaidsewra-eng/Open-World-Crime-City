extends SceneTree

const ROAD_NETWORK_SCRIPT = preload("res://scripts/road_network.gd")
const GPS_SCRIPT = preload("res://scripts/gps_navigation.gd")
const MINIMAP_SCRIPT = preload("res://scripts/minimap.gd")
const WORLD_HALF_EXTENT := 1600.0

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var map_script = load("res://scripts/world_map.gd")
	if map_script == null or not map_script.can_instantiate():
		_fail("World map script failed to compile")
		return
	var world_script = load("res://scripts/world.gd")
	if world_script == null or not world_script.can_instantiate():
		_fail("World builder script failed to compile")
		return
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

	var minimap_test = MINIMAP_SCRIPT.new()
	minimap_test.size = Vector2(165, 165)
	root.add_child(minimap_test)
	minimap_test.set_road_network(network)
	var expected_segment_count := 0
	for point_id in ids:
		for connected_id in graph.get_point_connections(point_id):
			if int(point_id) < int(connected_id):
				expected_segment_count += 1
	if minimap_test.get_indexed_road_segment_count() != expected_segment_count:
		_fail("Minimap road index dropped segments: expected " + str(expected_segment_count) + ", got " + str(minimap_test.get_indexed_road_segment_count()))
		return
	minimap_test.gps = GPS_SCRIPT.new()
	minimap_test.queue_redraw()
	minimap_test.queue_free()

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
		for region_index in range(8):
			print("REGION ",region_index,
				" trade_access=",visited.has(26000 + region_index),
				" estate_access=",visited.has(30000 + region_index),
				" arterial_access=",visited.has(35000 + region_index),
				" station=",visited.has(34000 + region_index))
		var trade_region_counts := {}
		var arterial_region_counts := {}
		var other_ids: Array[int] = []
		for point_id in ids:
			var id := int(point_id)
			if visited.has(id):
				continue
			if id >= 22000 and id < 24000:
				var region_key := int((id - 22000) / 200)
				trade_region_counts[region_key] = int(trade_region_counts.get(region_key,0)) + 1
			elif id >= 24000 and id < 25000:
				var region_key := int((id - 24000) / 125)
				trade_region_counts[region_key] = int(trade_region_counts.get(region_key,0)) + 1
			elif id >= 32000 and id < 35008:
				var region_key := int((id - 32000) / 250)
				arterial_region_counts[region_key] = int(arterial_region_counts.get(region_key,0)) + 1
			elif other_ids.size() < 100:
				other_ids.append(id)
		print("UNREACHABLE TRADE BY REGION: ",trade_region_counts)
		print("UNREACHABLE ARTERIAL BY REGION: ",arterial_region_counts)
		print("UNREACHABLE OTHER IDS: ",other_ids)
		var unreachable: Array[int] = []
		var range_counts := {"trade_streets":0,"trade_sites":0,"homes":0,"estate_streets":0,"arterial":0,"other":0}
		for point_id in ids:
			var id := int(point_id)
			if visited.has(id):
				continue
			if id >= 22000 and id < 24000:
				range_counts["trade_streets"] += 1
			elif id >= 24000 and id < 25000:
				range_counts["trade_sites"] += 1
			elif id >= 28000 and id < 29000:
				range_counts["estate_streets"] += 1
			elif id >= 29000 and id < 30000:
				range_counts["homes"] += 1
			elif id >= 32000 and id < 35008:
				range_counts["arterial"] += 1
			else:
				range_counts["other"] += 1
			if unreachable.size() < 20:
				unreachable.append(id)
		_fail("Disconnected GPS graph: " + str(ids.size() - visited.size()) + " nodes unreachable; ranges=" + str(range_counts) + "; examples=" + str(unreachable))
		return

	# Verify representative routes across every major map layer, not just graph connectivity.
	var route_sample_ids: Array[int] = [
		0, 6000, 6020, 6040, 6060,
		2000, 2001, 2002, 2003, 2004, 2005, 2006, 2007,
		10000, 10025, 10050, 10075,
		13000, 13007, 13015,
		20000, 20450, 20999,
		22000, 22400, 22800, 23200, 23400,
		24000, 24250, 24500, 24750, 24999,
		28000, 28400, 28740, 29000, 29500, 29999,
		32000, 32500, 33000, 33500, 33999,
		34000, 34001, 34002, 34003, 34004, 34005, 34006, 34007,
		35000, 35001, 35002, 35003, 35004, 35005, 35006, 35007
	]
	for sample_id in route_sample_ids:
		if not graph.has_point(sample_id):
			_fail("Missing expected GPS route sample node " + str(sample_id))
			return
		var destination: Vector2 = graph.get_point_position(sample_id)
		var route: PackedVector2Array = network.get_route(Vector2.ZERO, destination)
		if route.is_empty():
			_fail("GPS route failed from central city to node " + str(sample_id))
			return
		if route[route.size() - 1].distance_to(destination) > 0.1:
			_fail("GPS route ended at the wrong node for " + str(sample_id))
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

	# Exercise the real GPS component: custom map pins must route and reuse one slot.
	var gps_test = GPS_SCRIPT.new()
	gps_test.road_network = network
	var gps_test_player := CharacterBody3D.new()
	root.add_child(gps_test_player)
	gps_test.player = gps_test_player
	root.add_child(gps_test)
	var test_destinations: Array[Dictionary] = [
		{"name": "AUDIT DESTINATION", "position": Vector3(400, 0, 400)}
	]
	gps_test.set_destinations(test_destinations)
	gps_test.set_custom_target(Vector3(1500, 0, 1500), "AUDIT MAP WAYPOINT")
	if not gps_test.has_target() or gps_test.route_points.is_empty():
		_fail("GPS custom map waypoint did not create a route")
		return
	var first_route_destination: Vector2 = gps_test.route_points[gps_test.route_points.size() - 1]
	if first_route_destination.distance_to(Vector2(1500, 1500)) < 1.0:
		_fail("GPS road route incorrectly draws a straight off-road destination leg")
		return
	var expected_road_end: Vector2 = graph.get_point_position(graph.get_closest_point(Vector2(1500, 1500)))
	if first_route_destination.distance_to(expected_road_end) > 0.1:
		_fail("GPS road route does not terminate at the nearest connected road node")
		return
	var custom_destination_count: int = gps_test.destinations.size()
	gps_test.set_custom_target(Vector3(-1500, 0, -1500), "AUDIT MAP WAYPOINT 2")
	if gps_test.destinations.size() != custom_destination_count:
		_fail("GPS custom waypoint created duplicate destination entries")
		return
	var final_route_point: Vector2 = gps_test.route_points[gps_test.route_points.size() - 1]
	var expected_final_road: Vector2 = graph.get_point_position(graph.get_closest_point(Vector2(-1500, -1500)))
	if final_route_point.distance_to(expected_final_road) > 0.1:
		_fail("GPS custom map waypoint route did not end at the nearest road node")
		return
	# Moving far from the route must trigger a fresh route from the player's
	# current area, without changing the selected destination.
	gps_test_player.global_position = Vector3(1500, 0, -1500)
	gps_test._process(2.0)
	var reroute_start: Vector2 = gps_test.route_points[0]
	var expected_reroute_start: Vector2 = graph.get_point_position(graph.get_closest_point(Vector2(1500, -1500)))
	if reroute_start.distance_to(expected_reroute_start) > 0.1:
		_fail("GPS off-route recovery did not rebuild the route from the player's area")
		return
	if gps_test.target_name != "AUDIT MAP WAYPOINT 2":
		_fail("GPS rerouting changed the selected destination")
		return
	if not gps_test.select_target(0) or gps_test.target_name != "AUDIT DESTINATION":
		_fail("GPS direct destination selection failed")
		return
	if gps_test.target_position.distance_to(Vector3(400, 0, 400)) > 0.1:
		_fail("GPS direct destination selection chose the wrong coordinates")
		return
	if gps_test.get_eta_seconds() <= 0:
		_fail("GPS ETA did not return a positive arrival estimate")
		return
	var instruction := gps_test.get_next_instruction()
	if instruction.is_empty() or instruction == "NO DESTINATION":
		_fail("GPS turn-by-turn instruction returned an invalid state: " + instruction)
		return
	var next_turn := gps_test.get_next_turn_direction()
	if next_turn not in ["TURN LEFT", "TURN RIGHT", "NO TURN"]:
		_fail("GPS upcoming turn direction returned an invalid state: " + next_turn)
		return
	var turn_distance := gps_test.get_next_instruction_distance()
	if turn_distance < -1.0:
		_fail("GPS upcoming turn distance returned an invalid negative value")
		return
	gps_test_player.velocity = Vector3.ZERO
	var slow_eta := gps_test.get_eta_seconds()
	gps_test_player.velocity = Vector3(0, 0, 8)
	var moving_eta := gps_test.get_eta_seconds()
	if moving_eta > slow_eta:
		_fail("GPS ETA did not improve when the player moved faster")
		return
	var map_test = map_script.new()
	root.add_child(map_test)
	map_test.map_center = Vector2(100, 200)
	map_test._set_zoom(2.0)
	if not is_equal_approx(map_test.zoom_level, 2.0):
		_fail("World map zoom control did not apply the requested zoom")
		return
	map_test.size = Vector2(1000, 700)
	var shared_area: Rect2 = map_test._get_map_area()
	if shared_area.position != Vector2(20.0, 60.0) or shared_area.size != Vector2(960.0, 616.0):
		_fail("World map draw/input viewport rectangle is not consistent")
		return
	var probe_world := Vector2(-735.0, 428.0)
	var probe_scale := 0.37
	var probe_screen: Vector2 = map_test._world_to_map(probe_world, shared_area, probe_scale)
	var recovered_world: Vector2 = map_test._screen_to_world_map(probe_screen, shared_area, probe_scale)
	if recovered_world.distance_to(probe_world) > 0.01:
		_fail("World map click-to-world coordinate conversion is not reversible")
		return
	if map_test._format_route_distance(850.0) != "850 m" or map_test._format_route_distance(1250.0) != "1.3 km" or map_test._format_route_distance(-1.0) != "NO ROAD ROUTE":
		_fail("World map GPS distance summary formatting is incorrect")
		return
	if not map_test._get_route_summary().begins_with("GPS: NO DESTINATION"):
		_fail("World map does not show a safe no-destination GPS state")
		return
	var test_area := Rect2(Vector2(20, 68), Vector2(960, 608))
	var center_pixel: Vector2 = map_test._world_to_map(Vector2(100, 200), test_area, 0.25 * map_test.zoom_level)
	if center_pixel.distance_to(test_area.get_center()) > 0.01:
		_fail("World map player-centred coordinate transform is incorrect")
		return
	var zoomed_pixel: Vector2 = map_test._world_to_map(Vector2(140, 200), test_area, 0.25 * map_test.zoom_level)
	if zoomed_pixel.distance_to(test_area.get_center()) < 0.01:
		_fail("World map zoom did not change map coordinate scale")
		return
	if map_test._get_scale_bar_distance(0.25) != 600:
		_fail("World map scale bar did not select a readable real-world distance")
		return
	if map_test._get_scale_bar_distance(0.0) != 0:
		_fail("World map scale bar did not safely handle a zero scale")
		return
	map_test._set_zoom(100.0)
	if not is_equal_approx(map_test.zoom_level, 4.0):
		_fail("World map zoom exceeded its maximum limit")
		return
	map_test._set_zoom(0.1)
	if not is_equal_approx(map_test.zoom_level, 1.0):
		_fail("World map zoom went below its minimum limit")
		return
	map_test.queue_free()
	var no_route_test = GPS_SCRIPT.new()
	root.add_child(no_route_test)
	no_route_test.road_network = null
	no_route_test.player = gps_test_player
	no_route_test.set_destinations(test_destinations)
	if not no_route_test.select_target(0):
		_fail("GPS could not select a destination for no-route handling audit")
		return
	if no_route_test.get_distance() != -1.0 or no_route_test.get_next_instruction() != "NO ROAD ROUTE" or no_route_test.get_eta_seconds() != 0:
		_fail("GPS no-route state incorrectly reports a drivable route or ETA")
		return
	no_route_test.queue_free()
	gps_test.queue_free()
	gps_test_player.queue_free()

	print("MAP AUDIT PASSED")
	print("Navigation points: " + str(ids.size()))
	print("All GPS points connected to central city: " + str(visited.size()))
	print("Representative GPS routes checked: " + str(route_sample_ids.size()))
	print("World bounds checked: +/-" + str(WORLD_HALF_EXTENT) + " metres")
	print("Verified: 1,000 city, 1,000 trade, 1,000 home destinations; 2,000 arterial junctions; 3,720 arterial links; 8 stations and 8 highway access roads.")
	quit(0)

func _fail(message: String) -> void:
	push_error("MAP AUDIT FAILED: " + message)
	quit(1)
