extends Control
## Compact driving radar: nearby roads, the selected GPS route and three essential services.
var player_position := Vector3.ZERO
var garage_position := Vector3(0, 0, 20)
var safehouse_position := Vector3(-40, 0, 40)
var bank_position := Vector3(40, 0, 40)
var player_rotation := 0.0
var gps: Node
var road_buckets: Dictionary = {}
const ROAD_CELL_SIZE := 160.0
const MAP_SCALE := 0.38
const ROAD_RADIUS_CELLS := 2

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_road_network(network: CityRoadNetwork) -> void:
	road_buckets.clear()
	if network == null:
		queue_redraw()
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
			# Every segment belongs in its bucket; do not discard later roads in the same cell.
			(road_buckets[bucket] as Array).append(PackedVector2Array([start, finish]))
	queue_redraw()

func get_indexed_road_segment_count() -> int:
	var total := 0
	for bucket in road_buckets.values():
		total += (bucket as Array).size()
	return total

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	draw_rect(bounds, Color(0.018, 0.028, 0.040, 0.94), true)
	draw_rect(bounds, Color(0.20, 0.75, 0.85, 0.95), false, 2.0)
	var center := size * 0.5
	var world_center := Vector2(player_position.x, player_position.z)

	# Only nearby road cells are drawn, keeping the radar fast and readable.
	if road_buckets.is_empty():
		for index in range(-3, 4):
			var offset := float(index * 80)
			var x := center.x + (offset - player_position.x) * MAP_SCALE
			var y := center.y + (offset - player_position.z) * MAP_SCALE
			if x >= 0.0 and x <= size.x:
				draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.27, 0.35, 0.40, 0.55), 1.5)
			if y >= 0.0 and y <= size.y:
				draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.27, 0.35, 0.40, 0.55), 1.5)
	else:
		var center_cell := Vector2i(floori(world_center.x / ROAD_CELL_SIZE), floori(world_center.y / ROAD_CELL_SIZE))
		for cell_x in range(center_cell.x - ROAD_RADIUS_CELLS, center_cell.x + ROAD_RADIUS_CELLS + 1):
			for cell_y in range(center_cell.y - ROAD_RADIUS_CELLS, center_cell.y + ROAD_RADIUS_CELLS + 1):
				var segments: Array = road_buckets.get(Vector2i(cell_x, cell_y), [])
				for segment in segments:
					var a: Vector2 = center + (segment[0] - world_center) * MAP_SCALE
					var b: Vector2 = center + (segment[1] - world_center) * MAP_SCALE
					draw_line(a, b, Color(0.48, 0.58, 0.62, 0.92), 1.8)

	# The route follows the same connected road graph as the GPS.
	if gps and gps.has_target():
		var route: PackedVector2Array = gps.route_points
		for route_index in range(maxi(0, route.size() - 1)):
			var a := center + (route[route_index] - world_center) * MAP_SCALE
			var b := center + (route[route_index + 1] - world_center) * MAP_SCALE
			draw_line(a, b, Color(0.08, 0.92, 1.0, 1.0), 2.8)
		var target: Vector3 = gps.target_position
		var target_point := center + Vector2(target.x - player_position.x, target.z - player_position.z) * MAP_SCALE
		if bounds.has_point(target_point):
			draw_circle(target_point, 4.5, Color(1.0, 0.22, 0.18))
			draw_arc(target_point, 7.0, 0.0, TAU, 20, Color.WHITE, 1.0)

	# Keep only the three useful service markers; no random block dots or distant clutter.
	var service_markers := [
		{"position":garage_position,"color":Color(0.12,0.88,0.98)},
		{"position":safehouse_position,"color":Color(0.18,0.96,0.42)},
		{"position":bank_position,"color":Color(0.30,0.62,1.0)}
	]
	for service in service_markers:
		var location: Vector3 = service.position
		var point := center + Vector2(location.x - player_position.x, location.z - player_position.z) * MAP_SCALE
		if bounds.has_point(point):
			draw_circle(point, 3.5, service.color)

	# Player always remains fixed at the centre with a clear direction indicator.
	draw_circle(center, 5.0, Color(0.18, 1.0, 0.42))
	draw_arc(center, 8.0, 0.0, TAU, 24, Color.WHITE, 1.0)
	var heading := Vector2(-sin(player_rotation), -cos(player_rotation))
	draw_line(center, center + heading * 13.0, Color.WHITE, 2.2)
	draw_string(ThemeDB.fallback_font, Vector2(6, 14), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.88, 0.94, 0.98))
	draw_string(ThemeDB.fallback_font, Vector2(6, size.y - 6), "GPS  •  YOU  •  SERVICES", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.80, 0.89, 0.92))
