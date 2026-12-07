extends Control
var player_position := Vector3.ZERO
var garage_position := Vector3(0, 0, 20)
var safehouse_position := Vector3(-40, 0, 40)
var bank_position := Vector3(40, 0, 40)
var player_rotation := 0.0
var gps: Node
var road_buckets: Dictionary = {}
const ROAD_CELL_SIZE := 160.0
const MAP_SCALE := 0.38

func _ready() -> void:
	clip_contents = true

func set_road_network(network: CityRoadNetwork) -> void:
	road_buckets.clear()
	if network == null:
		return
	var graph: AStar2D = network.graph
	for point_id in graph.get_point_ids():
		var start: Vector2 = graph.get_point_position(point_id)
		for connected_id in graph.get_point_connections(point_id):
			if int(point_id) >= int(connected_id):
				continue
			var finish: Vector2 = graph.get_point_position(connected_id)
			var midpoint := (start + finish) * 0.5
			var bucket := Vector2i(floori(midpoint.x / ROAD_CELL_SIZE), floori(midpoint.y / ROAD_CELL_SIZE))
			if not road_buckets.has(bucket):
				road_buckets[bucket] = []
			road_buckets[bucket].append(PackedVector2Array([start, finish]))

func get_indexed_road_segment_count() -> int:
	var total := 0
	for bucket in road_buckets.values():
		total += (bucket as Array).size()
	return total

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.04, 0.055, 0.9), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0.75, 0.85), false, 2.0)
	var center := size * 0.5
	var world_center := Vector2(player_position.x, player_position.z)
	if road_buckets.is_empty():
		for i in range(-15, 16):
			var road_x := center.x + (float(i * 40) - player_position.x) * MAP_SCALE
			var road_y := center.y + (float(i * 40) - player_position.z) * MAP_SCALE
			if road_x >= 0.0 and road_x <= size.x:
				draw_line(Vector2(road_x, 0), Vector2(road_x, size.y), Color(0.35, 0.4, 0.45, 0.7), 3.0)
			if road_y >= 0.0 and road_y <= size.y:
				draw_line(Vector2(0, road_y), Vector2(size.x, road_y), Color(0.35, 0.4, 0.45, 0.7), 3.0)
	else:
		var center_cell := Vector2i(floori(world_center.x / ROAD_CELL_SIZE), floori(world_center.y / ROAD_CELL_SIZE))
		for cell_x in range(center_cell.x - 2, center_cell.x + 3):
			for cell_y in range(center_cell.y - 2, center_cell.y + 3):
				var segments: Array = road_buckets.get(Vector2i(cell_x, cell_y), [])
				for segment in segments:
					var a: Vector2 = center + (segment[0] - world_center) * MAP_SCALE
					var b: Vector2 = center + (segment[1] - world_center) * MAP_SCALE
					draw_line(a, b, Color(0.38, 0.48, 0.52, 0.88), 2.0)
	if gps and gps.has_target():
		var route: PackedVector2Array = gps.route_points
		for route_index in range(route.size() - 1):
			var a := center + (route[route_index] - world_center) * MAP_SCALE
			var b := center + (route[route_index + 1] - world_center) * MAP_SCALE
			draw_line(a, b, Color(0.08, 0.92, 1.0, 0.98), 2.6)
		var target: Vector3 = gps.target_position
		var target_point := center + Vector2(target.x - player_position.x, target.z - player_position.z) * MAP_SCALE
		draw_circle(target_point, 4.0, Color(1.0, 0.22, 0.18))
	var garage_point := center + Vector2(garage_position.x - player_position.x, garage_position.z - player_position.z) * MAP_SCALE
	if Rect2(Vector2.ZERO, size).has_point(garage_point):
		draw_circle(garage_point, 4.0, Color(0.1, 0.85, 0.95))
	var safe_point := center + Vector2(safehouse_position.x - player_position.x, safehouse_position.z - player_position.z) * MAP_SCALE
	var bank_point := center + Vector2(bank_position.x - player_position.x, bank_position.z - player_position.z) * MAP_SCALE
	var landmarks := [Vector3(0, 0, -1250), Vector3(1120, 0, -1120), Vector3(1250, 0, 0), Vector3(1120, 0, 1120), Vector3(0, 0, 1250), Vector3(-1120, 0, 1120), Vector3(-1250, 0, 0), Vector3(-1120, 0, -1120), Vector3(180, 0, -220), Vector3(-220, 0, -220), Vector3(180, 0, 180), Vector3(-220, 0, 180), Vector3(220, 0, 220), Vector3(220, 0, 20), Vector3(-220, 0, 220), Vector3(-220, 0, 20), Vector3(0, 0, -420), Vector3(0, 0, 420), Vector3(420, 0, 0), Vector3(-420, 0, 0), Vector3(420, 0, -440), Vector3(420, 0, 440), Vector3(-420, 0, 440), Vector3(-420, 0, -440)]
	if Rect2(Vector2.ZERO, size).has_point(safe_point):
		draw_circle(safe_point, 4.0, Color(0.15, 0.95, 0.35))
	if Rect2(Vector2.ZERO, size).has_point(bank_point):
		draw_circle(bank_point, 4.0, Color(0.2, 0.65, 1.0))
	var location_grid := [-14, -12, -9, -7, -4, -2, 1, 3, 8, 13]
	for block_x in location_grid:
		for block_z in location_grid:
			var location_position := Vector3(block_x * 40.0 + 20.0, 0, block_z * 40.0 + 20.0)
			var location_point := center + Vector2(location_position.x - player_position.x, location_position.z - player_position.z) * MAP_SCALE
			if Rect2(Vector2.ZERO, size).has_point(location_point):
				draw_circle(location_point, 2.0, Color(0.35, 0.85, 1.0))
	for landmark in landmarks:
		var landmark_point := center + Vector2(landmark.x - player_position.x, landmark.z - player_position.z) * MAP_SCALE
		if Rect2(Vector2.ZERO, size).has_point(landmark_point):
			draw_circle(landmark_point, 3.2, Color(1.0, 0.72, 0.22))
	draw_circle(center, 5.0, Color(0.2, 1.0, 0.35))
	var heading := Vector2(-sin(player_rotation), -cos(player_rotation))
	draw_line(center, center + heading * 11.0, Color.WHITE, 2.5)
	draw_string(ThemeDB.fallback_font, Vector2(7, 15), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)
