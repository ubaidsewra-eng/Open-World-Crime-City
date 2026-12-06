extends Control
## Full-screen overview of the complete 3.2 km world.
var world: Node
var map_open := false
var map_button: Button
var previous_m_key := false
var destination_search: LineEdit
var destination_picker: OptionButton
var destination_option_indices: Array[int] = []
var zoom_level := 1.0
var map_center := Vector2.ZERO
var zoom_in_button: Button
var zoom_out_button: Button
var recenter_button: Button
var last_drag_position := Vector2.ZERO
var map_press_position := Vector2.ZERO
var map_pointer_down := false
var map_dragged := false
var redraw_timer := 0.0
var cached_road_lines := PackedVector2Array()
var cached_road_map_center := Vector2(INF, INF)
var cached_road_zoom := -1.0
var cached_road_area_size := Vector2.ZERO
var cached_road_graph_id := 0
const WORLD_HALF := 1600.0
const REGIONAL_DISCOVERIES_SCRIPT = preload("res://scripts/regional_discoveries.gd")
const SETTLEMENT_POINTS := [
	{"name":"TRAILWATCH","pos":Vector2(-82,-1230)}, {"name":"TIMBERLINE","pos":Vector2(82,-1270)},
	{"name":"BLUEWATER","pos":Vector2(1060,-1150)}, {"name":"NORTHSHORE","pos":Vector2(1175,-1050)},
	{"name":"QUARRYSIDE","pos":Vector2(1190,-70)}, {"name":"SUMMIT PASS","pos":Vector2(1310,70)},
	{"name":"CANYON GATE","pos":Vector2(1050,1110)}, {"name":"MESA CROSSING","pos":Vector2(1180,1180)},
	{"name":"PELICAN KEY","pos":Vector2(-75,1200)}, {"name":"CORAL POINT","pos":Vector2(80,1300)},
	{"name":"REEDWATER","pos":Vector2(-1150,1050)}, {"name":"MARSHLIGHT","pos":Vector2(-1050,1180)},
	{"name":"SANDRIFT","pos":Vector2(-1300,-70)}, {"name":"CACTUS WELLS","pos":Vector2(-1190,75)},
	{"name":"MILLBROOK","pos":Vector2(-1190,-1180)}, {"name":"ORCHARD BEND","pos":Vector2(-1040,-1080)}
]
const FACILITY_POINTS := [
	{"name":"DUSTLAND AIRFIELD","pos":Vector2(-1250,-245),"color":Color(0.98,0.88,0.42)},
	{"name":"SILVERMIST HARBOUR","pos":Vector2(-1000,1300),"color":Color(0.35,0.86,1.0)}
]
const SERVICE_POINTS := [
	{"name":"PINEWOOD RANGER STATION","pos":Vector2(0,-1535)},
	{"name":"MIRROR LAKE SERVICE LODGE","pos":Vector2(1405,-1120)},
	{"name":"REDSTONE MOUNTAIN RESCUE","pos":Vector2(1535,0)},
	{"name":"GRAND CANYON VISITOR CENTRE","pos":Vector2(1405,1120)},
	{"name":"SUNCOAST FERRY TERMINAL","pos":Vector2(0,1535)},
	{"name":"SILVERMIST RESEARCH STATION","pos":Vector2(-1405,1120)},
	{"name":"DUSTLAND TRUCK STOP","pos":Vector2(-1535,0)},
	{"name":"GREENHAVEN FARM CO-OP","pos":Vector2(-1405,-1120)}
]
const REGION_POINTS := [
	{"name":"PINEWOOD FOREST","pos":Vector2(0, -1250)},
	{"name":"MIRROR LAKE","pos":Vector2(1120, -1120)},
	{"name":"REDSTONE MOUNTAINS","pos":Vector2(1250, 0)},
	{"name":"GRAND CANYONLAND","pos":Vector2(1120, 1120)},
	{"name":"SUNCOAST ISLANDS","pos":Vector2(0, 1250)},
	{"name":"SILVERMIST WETLANDS","pos":Vector2(-1120, 1120)},
	{"name":"DUSTLAND DESERT","pos":Vector2(-1250, 0)},
	{"name":"GREENHAVEN FARMS","pos":Vector2(-1120, -1120)}
]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_button = Button.new()
	map_button.text = "MAP"
	map_button.position = Vector2(18, 18)
	map_button.size = Vector2(92, 46)
	map_button.z_index = 20
	map_button.pressed.connect(toggle_map)
	add_child(map_button)
	destination_search = LineEdit.new()
	destination_search.name = "GPSDestinationSearch"
	destination_search.placeholder_text = "SEARCH GPS DESTINATIONS"
	destination_search.clear_button_enabled = true
	destination_search.visible = false
	destination_search.text_changed.connect(_on_destination_search_changed)
	add_child(destination_search)
	destination_picker = OptionButton.new()
	destination_picker.name = "GPSDestinationPicker"
	destination_picker.visible = false
	destination_picker.item_selected.connect(_on_destination_selected)
	add_child(destination_picker)
	zoom_in_button = Button.new()
	zoom_in_button.text = "+"
	zoom_in_button.size = Vector2(42, 42)
	zoom_in_button.visible = false
	zoom_in_button.pressed.connect(_zoom_in)
	add_child(zoom_in_button)
	zoom_out_button = Button.new()
	zoom_out_button.text = "−"
	zoom_out_button.size = Vector2(42, 42)
	zoom_out_button.visible = false
	zoom_out_button.pressed.connect(_zoom_out)
	add_child(zoom_out_button)
	recenter_button = Button.new()
	recenter_button.text = "CENTER"
	recenter_button.size = Vector2(86, 42)
	recenter_button.visible = false
	recenter_button.pressed.connect(_recenter_map)
	add_child(recenter_button)
	set_process(true)

func toggle_map() -> void:
	map_open = not map_open
	map_button.text = "CLOSE MAP" if map_open else "MAP"
	mouse_filter = Control.MOUSE_FILTER_STOP if map_open else Control.MOUSE_FILTER_IGNORE
	destination_search.visible = map_open
	destination_picker.visible = map_open
	zoom_in_button.visible = map_open
	zoom_out_button.visible = map_open
	recenter_button.visible = map_open
	if map_open:
		if world and is_instance_valid(world.player):
			map_center = Vector2(world.player.global_position.x, world.player.global_position.z)
		_populate_destination_options(destination_search.text)
	queue_redraw()

func _process(delta: float) -> void:
	var pressed := Input.is_key_pressed(KEY_M)
	if pressed and not previous_m_key:
		toggle_map()
	previous_m_key = pressed
	if map_open:
		var picker_width := minf(250.0, maxf(150.0, size.x * 0.58))
		destination_search.position = Vector2(size.x - picker_width - 18.0, 70.0)
		destination_search.size = Vector2(picker_width, 36.0)
		destination_picker.position = Vector2(size.x - picker_width - 18.0, 112.0)
		destination_picker.size = Vector2(picker_width, 38.0)
		zoom_in_button.position = Vector2(22.0, size.y - 112.0)
		zoom_out_button.position = Vector2(70.0, size.y - 112.0)
		recenter_button.position = Vector2(118.0, size.y - 112.0)
		redraw_timer += delta
		if redraw_timer >= 0.1:
			redraw_timer = 0.0
			queue_redraw()

func _set_zoom(value: float) -> void:
	zoom_level = clampf(value, 1.0, 4.0)
	queue_redraw()


func _zoom_in() -> void:
	_set_zoom(zoom_level * 1.35)


func _zoom_out() -> void:
	_set_zoom(zoom_level / 1.35)


func _recenter_map() -> void:
	if world and is_instance_valid(world.player):
		map_center = Vector2(world.player.global_position.x, world.player.global_position.z)
	zoom_level = 1.0
	queue_redraw()


func _on_destination_search_changed(query: String) -> void:
	_populate_destination_options(query)


func _populate_destination_options(query: String) -> void:
	destination_picker.clear()
	destination_option_indices.clear()
	if world == null or world.gps == null:
		return
	var normalized_query := query.strip_edges().to_lower()
	var result_limit := 80 if normalized_query.is_empty() else 100
	var matched_count := 0
	for index in range(world.gps.destinations.size()):
		var destination: Dictionary = world.gps.destinations[index]
		var destination_name := str(destination.get("name", "UNKNOWN"))
		if normalized_query.is_empty() or destination_name.to_lower().contains(normalized_query):
			matched_count += 1
			if destination_option_indices.size() < result_limit:
				destination_picker.add_item(destination_name)
				destination_option_indices.append(index)
	if matched_count == 0:
		destination_picker.add_item("NO MATCHES")
		destination_picker.set_item_disabled(0, true)
	elif matched_count > result_limit:
		destination_picker.add_item("REFINE SEARCH TO NARROW RESULTS")
		destination_picker.set_item_disabled(destination_picker.get_item_count() - 1, true)

func _on_destination_selected(option_index: int) -> void:
	if world == null or world.gps == null:
		return
	if option_index < 0 or option_index >= destination_option_indices.size():
		return
	world.gps.select_target(destination_option_indices[option_index])
	queue_redraw()


func _world_to_map(point: Vector2, area: Rect2, scale: float) -> Vector2:
	return area.get_center() + (point - map_center) * scale


func _get_cached_road_lines(area: Rect2, scale: float) -> PackedVector2Array:
	if world == null or world.gps == null or world.gps.road_network == null:
		return PackedVector2Array()
	var graph: AStar2D = world.gps.road_network.graph
	var graph_id: int = world.gps.road_network.get_instance_id()
	if cached_road_graph_id == graph_id and cached_road_map_center == map_center and is_equal_approx(cached_road_zoom, zoom_level) and cached_road_area_size == area.size:
		return cached_road_lines
	cached_road_lines = PackedVector2Array()
	for point_id in graph.get_point_ids():
		var road_start: Vector2 = graph.get_point_position(point_id)
		for connected_id in graph.get_point_connections(point_id):
			if int(point_id) >= int(connected_id):
				continue
			cached_road_lines.append(_world_to_map(road_start, area, scale))
			cached_road_lines.append(_world_to_map(graph.get_point_position(connected_id), area, scale))
	cached_road_graph_id = graph_id
	cached_road_map_center = map_center
	cached_road_zoom = zoom_level
	cached_road_area_size = area.size
	return cached_road_lines

func _gui_input(event: InputEvent) -> void:
	if not map_open:
		return
	var area := Rect2(Vector2(20, 68), size - Vector2(40, 92))
	var scale := minf(area.size.x, area.size.y) / (WORLD_HALF * 2.0) * zoom_level
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_set_zoom(zoom_level * 1.15)
			accept_event()
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_set_zoom(zoom_level / 1.15)
			accept_event()
			return
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		if event.pressed:
			map_pointer_down = true
			map_dragged = false
			map_press_position = event.position
			last_drag_position = event.position
		else:
			if map_pointer_down and not map_dragged:
				_set_waypoint_from_screen(event.position, area, scale)
			map_pointer_down = false
		return
	if event is InputEventMagnifyGesture:
		_set_zoom(zoom_level * event.factor)
		accept_event()
		return
	if event is InputEventMouseMotion and map_pointer_down:
		if event.position.distance_to(map_press_position) > 5.0:
			map_dragged = true
		if map_dragged:
			map_center = (map_center - event.relative / maxf(scale, 0.0001)).clamp(Vector2(-WORLD_HALF, -WORLD_HALF), Vector2(WORLD_HALF, WORLD_HALF))
			queue_redraw()
			accept_event()
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			map_pointer_down = true
			map_dragged = false
			map_press_position = event.position
			last_drag_position = event.position
		else:
			if map_pointer_down and not map_dragged:
				_set_waypoint_from_screen(event.position, area, scale)
			map_pointer_down = false
		return
	if event is InputEventScreenDrag and map_pointer_down:
		if event.position.distance_to(map_press_position) > 5.0:
			map_dragged = true
		if map_dragged:
			map_center = (map_center - event.relative / maxf(scale, 0.0001)).clamp(Vector2(-WORLD_HALF, -WORLD_HALF), Vector2(WORLD_HALF, WORLD_HALF))
			queue_redraw()
			accept_event()


func _set_waypoint_from_screen(screen_position: Vector2, area: Rect2, scale: float) -> void:
	if not area.has_point(screen_position) or world == null or world.gps == null or scale <= 0.0:
		return
	var map_point := map_center + (screen_position - area.get_center()) / scale
	var waypoint_name := "MAP WAYPOINT %d, %d" % [roundi(map_point.x), roundi(map_point.y)]
	world.gps.set_custom_target(Vector3(map_point.x, 0.0, map_point.y), waypoint_name)
	toggle_map()
	accept_event()
func _draw() -> void:
	if not map_open:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.022, 0.035, 0.97), true)
	draw_string(ThemeDB.fallback_font, Vector2(22, 48), "OPEN WORLD MAP  •  3.2 KM × 3.2 KM  •  ZOOM %.1fx" % zoom_level, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.8, 0.94, 1.0))
	var area := Rect2(Vector2(20, 68), size - Vector2(40, 92))
	var scale := minf(area.size.x, area.size.y) / (WORLD_HALF * 2.0) * zoom_level
	draw_rect(area, Color(0.12, 0.19, 0.16), true)
	draw_rect(area, Color(0.35, 0.65, 0.68), false, 2.0)

	# Central city road grid and the cross-country highway network.
	# The central-city streets stop at the real city boundary (±600 m).
	for road in range(-15, 16):
		var offset := float(road) * 40.0 * scale
		var cx := area.get_center().x + offset
		var cy := area.get_center().y + offset
		var city_top := _world_to_map(Vector2(0,-600),area,scale).y
		var city_bottom := _world_to_map(Vector2(0,600),area,scale).y
		var city_left := _world_to_map(Vector2(-600,0),area,scale).x
		var city_right := _world_to_map(Vector2(600,0),area,scale).x
		draw_line(Vector2(cx,city_top),Vector2(cx,city_bottom),Color(0.42,0.48,0.5,0.8),1.0)
		draw_line(Vector2(city_left,cy),Vector2(city_right,cy),Color(0.42,0.48,0.5,0.8),1.0)
	var center := area.get_center()
	draw_line(Vector2(center.x, area.position.y), Vector2(center.x, area.end.y), Color(0.93, 0.77, 0.32), 3.0)
	draw_line(Vector2(area.position.x, center.y), Vector2(area.end.x, center.y), Color(0.93, 0.77, 0.32), 3.0)
	for side in [-1.0, 1.0]:
		var p1 := _world_to_map(Vector2(side * 1000.0, -1000.0), area, scale)
		var p2 := _world_to_map(Vector2(side * 1000.0, 1000.0), area, scale)
		var p3 := _world_to_map(Vector2(-1000.0, side * 1000.0), area, scale)
		var p4 := _world_to_map(Vector2(1000.0, side * 1000.0), area, scale)
		draw_line(p1, p2, Color(0.75, 0.78, 0.72), 2.0)
		draw_line(p3, p4, Color(0.75, 0.78, 0.72), 2.0)
	# All 100 named city sites.
	var grid := [-14, -12, -9, -7, -4, -2, 1, 3, 8, 13]
	for x in grid:
		for z in grid:
			var point := _world_to_map(Vector2(float(x) * 40.0 + 20.0, float(z) * 40.0 + 20.0), area, scale)
			draw_circle(point, 2.4, Color(0.34, 0.86, 1.0))
	# Draw each settlement's access road to its nearest regional hub.
	for settlement in SETTLEMENT_POINTS:
		var settlement_pos: Vector2 = _world_to_map(settlement.pos, area, scale)
		var nearest_region: Vector2 = REGION_POINTS[0].pos
		var nearest_distance: float = settlement.pos.distance_to(nearest_region)
		for region in REGION_POINTS:
			var region_position: Vector2 = region.pos
			var region_distance: float = settlement.pos.distance_to(region_position)
			if region_distance < nearest_distance:
				nearest_region = region_position
				nearest_distance = region_distance
		var hub_pos: Vector2 = _world_to_map(nearest_region, area, scale)
		draw_line(settlement_pos, hub_pos, Color(0.65, 0.72, 0.68, 0.8), 1.5)
		draw_circle(settlement_pos, 3.8, Color(0.3, 1.0, 0.78))

	# Eight regional distributor loops and their four hub access roads.
	for region in REGION_POINTS:
		var hub: Vector2 = region.pos
		var ring: Array[Vector2] = []
		for point_index in range(16):
			var angle := float(point_index) * TAU / 16.0
			ring.append(hub + Vector2(cos(angle),sin(angle)) * 270.0)
		for point_index in range(16):
			var a := _world_to_map(ring[point_index], area, scale)
			var b := _world_to_map(ring[(point_index + 1) % 16], area, scale)
			draw_line(a,b,Color(0.82,0.88,0.78,0.95),1.7)
		for point_index in [0,4,8,12]:
			draw_line(_world_to_map(hub,area,scale),_world_to_map(ring[point_index],area,scale),Color(0.82,0.88,0.78,0.95),1.5)
		for point_index in [0,4,8,12]:
			draw_circle(_world_to_map(ring[point_index],area,scale),2.2,Color(0.98,0.83,0.42))

	# Regional service compounds and their physical access roads.
	for service in SERVICE_POINTS:
		var service_pos: Vector2 = service.pos
		var nearest_region: Vector2 = REGION_POINTS[0].pos
		var nearest_distance: float = service_pos.distance_to(nearest_region)
		for region in REGION_POINTS:
			var region_position: Vector2 = region.pos
			var region_distance: float = service_pos.distance_to(region_position)
			if region_distance < nearest_distance:
				nearest_region = region_position
				nearest_distance = region_distance
		draw_line(_world_to_map(nearest_region, area, scale), _world_to_map(service_pos, area, scale), Color(0.93,0.73,0.34,0.95), 1.8)
		var marker := _world_to_map(service_pos, area, scale)
		draw_rect(Rect2(marker - Vector2(3.2,3.2), Vector2(6.4,6.4)), Color(1.0,0.77,0.3), true)
	# Draw the two existing local streets inside each of the 16 settlements.
	for settlement in SETTLEMENT_POINTS:
		var town: Vector2 = settlement.pos
		var town_center := _world_to_map(town, area, scale)
		var north := _world_to_map(town + Vector2(0, -70), area, scale)
		var south := _world_to_map(town + Vector2(0, 70), area, scale)
		var west := _world_to_map(town + Vector2(-43, 0), area, scale)
		var east := _world_to_map(town + Vector2(43, 0), area, scale)
		draw_line(north, south, Color(0.62, 0.68, 0.66, 0.9), 1.1)
		draw_line(west, east, Color(0.62, 0.68, 0.66, 0.9), 1.1)
		draw_circle(town_center, 2.0, Color(0.82, 0.9, 0.85))

	# New perimeter loops and four feeder links for all 16 settlements.
	for settlement in SETTLEMENT_POINTS:
		var town: Vector2 = settlement.pos
		var ring := [
			town + Vector2(0, -95), town + Vector2(70, -95),
			town + Vector2(70, 0), town + Vector2(70, 95),
			town + Vector2(0, 95), town + Vector2(-70, 95),
			town + Vector2(-70, 0), town + Vector2(-70, -95)
		]
		for ring_index in range(ring.size()):
			var ring_start := _world_to_map(ring[ring_index], area, scale)
			var ring_end := _world_to_map(ring[(ring_index + 1) % ring.size()], area, scale)
			draw_line(ring_start, ring_end, Color(0.76, 0.82, 0.77, 0.95), 1.15)
		var feeders := [
			[town + Vector2(0, -75), town + Vector2(0, -95)],
			[town + Vector2(0, 75), town + Vector2(0, 95)],
			[town + Vector2(-46, 0), town + Vector2(-70, 0)],
			[town + Vector2(46, 0), town + Vector2(70, 0)]
		]
		for feeder in feeders:
			draw_line(
				_world_to_map(feeder[0], area, scale),
				_world_to_map(feeder[1], area, scale),
				Color(0.76, 0.82, 0.77, 0.95), 1.0
			)
	# The airfield and harbour now have physical roads to their nearest regional hubs.
	var facility_roads := [
		[Vector2(-1250, -225), Vector2(-1250, 0)],
		[Vector2(-1000, 1275), Vector2(-1120, 1120)]
	]
	for facility_road in facility_roads:
		var road_start: Vector2 = _world_to_map(facility_road[0], area, scale)
		var road_end: Vector2 = _world_to_map(facility_road[1], area, scale)
		draw_line(road_start, road_end, Color(0.9, 0.78, 0.48, 0.95), 1.8)
	# One hundred new regional discovery locations.
	for discovery in REGIONAL_DISCOVERIES_SCRIPT.get_points():
		var discovery_position: Vector3 = discovery.position
		var marker := _world_to_map(Vector2(discovery_position.x, discovery_position.z), area, scale)
		var region_center: Vector2 = REGIONAL_DISCOVERIES_SCRIPT.REGIONS[int(discovery.region)].center
		var inward := (region_center - Vector2(discovery_position.x, discovery_position.z)).normalized()
		var road_end := _world_to_map(region_center - inward * 18.0, area, scale)
		draw_line(marker, road_end, Color(0.82, 0.76, 0.58, 0.85), 1.2)
		draw_circle(marker, 2.8, Color(0.98, 0.78, 0.3))
	# Regional civic and industrial destinations, with matching physical access spurs.
	var district_types := ["CLINIC","FREIGHT","CIVIC","EQUIPMENT"]
	for region_index in range(REGION_POINTS.size()):
		var hub: Vector2 = REGION_POINTS[region_index].pos
		for point_index in [1,3,5,7]:
			var angle := float(point_index) * TAU / 16.0
			var direction := Vector2(cos(angle),sin(angle))
			var junction := hub + direction * 270.0
			var site := hub + direction * 370.0
			draw_line(_world_to_map(junction,area,scale),_world_to_map(site,area,scale),Color(0.92,0.78,0.48,0.95),1.6)
			var marker := _world_to_map(site,area,scale)
			draw_rect(Rect2(marker - Vector2(2.7,2.7),Vector2(5.4,5.4)),Color(0.48,0.88,0.98),true)
			draw_string(ThemeDB.fallback_font,marker + Vector2(4,-3),district_types[int((point_index - 1) / 2)],HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color(0.88,0.95,0.96))
	# Outer region markers and names.
	for region in REGION_POINTS:
		var point: Vector2 = _world_to_map(region.pos, area, scale)
		draw_circle(point, 5.0, Color(1.0, 0.69, 0.24))
		draw_string(ThemeDB.fallback_font, point + Vector2(7, -7), region.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.9, 0.7))
	# The eight short radial connectors shown here match the physical regional access roads.
	for region in REGION_POINTS:
		var hub: Vector2 = region.pos
		var radial := hub.normalized()
		var spoke_start := _world_to_map(hub - radial * 180.0, area, scale)
		var spoke_end := _world_to_map(hub + radial * 180.0, area, scale)
		draw_line(spoke_start, spoke_end, Color(0.86, 0.78, 0.55, 0.9), 2.0)
	# New regional transport facilities.
	for facility in FACILITY_POINTS:
		var facility_pos: Vector2 = _world_to_map(facility.pos, area, scale)
		draw_circle(facility_pos, 5.5, facility.color)
		draw_string(ThemeDB.fallback_font, facility_pos + Vector2(7, 13), facility.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.9, 0.95, 1.0))
	# 1000 city business and civic destinations, matching physical premises and GPS graph.
	var business_index := 0
	for x in range(-15,15):
		for z in range(-15,15):
			if business_index >= 900:
				break
			var business_pos := _world_to_map(Vector2(float(x) * 40.0 + 20.0,float(z) * 40.0 + 20.0),area,scale)
			draw_rect(Rect2(business_pos - Vector2(1.3,1.3),Vector2(2.6,2.6)),Color(0.25,0.82,0.91),true)
			business_index += 1
		if business_index >= 900:
			break
	for index in range(100):
		var row := int(index / 10)
		var column := index % 10
		var side := -1.0 if row % 2 == 0 else 1.0
		var civic_pos := _world_to_map(Vector2(-560.0 + float(column) * 124.0,side * (690.0 + float(row) * 42.0)),area,scale)
		draw_rect(Rect2(civic_pos - Vector2(2.0,2.0),Vector2(4.0,4.0)),Color(1.0,0.72,0.28),true)
	# Eight new regional trade towns, their complete street grids and highway access roads.
	var trade_district_names := ["PINEWOOD TRADE","MIRROR LAKE TRADE","REDSTONE TRADE","GRAND CANYON TRADE","SUNCOAST TRADE","SILVERMIST TRADE","DUSTLAND TRADE","GREENHAVEN TRADE"]
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0 + PI / 8.0
		var trade_center_map := Vector2(cos(angle),sin(angle)) * 850.0
		var top_left := _world_to_map(trade_center_map - Vector2(144,132),area,scale)
		var bottom_right := _world_to_map(trade_center_map + Vector2(144,132),area,scale)
		var district_rect := Rect2(top_left,bottom_right - top_left)
		draw_rect(district_rect,Color(0.16,0.48,0.55,0.24),true)
		draw_rect(district_rect,Color(0.35,0.83,0.9,0.95),false,1.4)
		for grid_x in range(13):
			var x_offset := -144.0 + float(grid_x) * 24.0
			var a := _world_to_map(trade_center_map + Vector2(x_offset,-132),area,scale)
			var b := _world_to_map(trade_center_map + Vector2(x_offset,132),area,scale)
			draw_line(a,b,Color(0.55,0.68,0.7,0.72),0.7)
		for grid_z in range(12):
			var z_offset := -132.0 + float(grid_z) * 24.0
			var a := _world_to_map(trade_center_map + Vector2(-144,z_offset),area,scale)
			var b := _world_to_map(trade_center_map + Vector2(144,z_offset),area,scale)
			draw_line(a,b,Color(0.55,0.68,0.7,0.72),0.7)
		var access_start: Vector2
		var access_end: Vector2
		if absf(trade_center_map.x) > absf(trade_center_map.y):
			var side_x := signf(trade_center_map.x)
			access_start = trade_center_map + Vector2(side_x * 144.0,0)
			access_end = Vector2(side_x * 1000.0,trade_center_map.y)
		else:
			var side_z := signf(trade_center_map.y)
			access_start = trade_center_map + Vector2(0,side_z * 132.0)
			access_end = Vector2(trade_center_map.x,side_z * 1000.0)
		draw_line(_world_to_map(access_start,area,scale),_world_to_map(access_end,area,scale),Color(1.0,0.72,0.28,0.95),1.8)
		var title_position := _world_to_map(trade_center_map,area,scale) + Vector2(4,-5)
		draw_string(ThemeDB.fallback_font,title_position,trade_district_names[region_index],HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color(0.78,0.96,1.0))
		# Plot markers correspond to the 125 physical premises in this district.
		for site_index in range(125):
			var column := site_index % 12
			var row := int(site_index / 12)
			var site := trade_center_map + Vector2(-132.0 + float(column) * 24.0,-120.0 + float(row) * 24.0)
			draw_circle(_world_to_map(site,area,scale),0.8,Color(0.94,0.78,0.42))
	# Eight residential estates with 1,000 homes, local streets and highway links.
	var estate_names := ["PINEWOOD HEIGHTS","MIRROR SHORE","REDSTONE VILLAGE","CANYON VIEW","SUNCOAST GARDENS","SILVERMIST MEADOWS","DUSTLAND TERRACES","GREENHAVEN PARK"]
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0 + PI / 8.0
		var estate_center := Vector2(cos(angle),sin(angle)) * 1250.0
		var top_left := _world_to_map(estate_center - Vector2(130,110),area,scale)
		var bottom_right := _world_to_map(estate_center + Vector2(130,110),area,scale)
		var estate_rect := Rect2(top_left,bottom_right - top_left)
		draw_rect(estate_rect,Color(0.24,0.48,0.31,0.28),true)
		draw_rect(estate_rect,Color(0.55,0.86,0.57,0.95),false,1.3)
		for grid_x in range(7):
			var x_offset := -120.0 + float(grid_x) * 40.0
			var a := _world_to_map(estate_center + Vector2(x_offset,-100),area,scale)
			var b := _world_to_map(estate_center + Vector2(x_offset,100),area,scale)
			draw_line(a,b,Color(0.65,0.76,0.65,0.8),0.8)
		for grid_z in range(6):
			var z_offset := -100.0 + float(grid_z) * 40.0
			var a := _world_to_map(estate_center + Vector2(-120,z_offset),area,scale)
			var b := _world_to_map(estate_center + Vector2(120,z_offset),area,scale)
			draw_line(a,b,Color(0.65,0.76,0.65,0.8),0.8)
		var access_end := Vector2(clampf(estate_center.x,-1000.0,1000.0),clampf(estate_center.y,-1000.0,1000.0))
		var access_start: Vector2
		if absf(estate_center.x) > absf(estate_center.y):
			access_start = estate_center + Vector2(-120.0 if estate_center.x > 0.0 else 120.0,-20.0)
		else:
			access_start = estate_center + Vector2(0.0,-100.0 if estate_center.y > 0.0 else 100.0)
		draw_line(_world_to_map(access_start,area,scale),_world_to_map(access_end,area,scale),Color(0.98,0.76,0.36,0.95),1.6)
		draw_string(ThemeDB.fallback_font,_world_to_map(estate_center,area,scale) + Vector2(3,-5),estate_names[region_index],HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color(0.79,1.0,0.8))
		for site_index in range(125):
			var column := site_index % 13
			var row := int(site_index / 13)
			var home := estate_center + Vector2(-110.0 + float(column) * 20.0,-90.0 + float(row) * 20.0)
			draw_circle(_world_to_map(home,area,scale),0.75,Color(0.66,0.96,0.68))
	# Eight regional arterial towns: all 2,000 GPS junctions and the continuous rail loop.
	var station_names := ["PINEWOOD CENTRAL","MIRROR LAKE EXCHANGE","REDSTONE TERMINAL","CANYON GATE STATION","SUNCOAST CENTRAL","SILVERMIST EXCHANGE","DUSTLAND TERMINAL","GREENHAVEN CENTRAL"]
	var rail_outer_points: Array[Vector2] = []
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0
		var town_center := Vector2(cos(angle),sin(angle)) * 900.0
		var rotation := angle - PI * 0.5
		for grid_x in range(25):
			var local_x := -216.0 + float(grid_x) * 18.0
			var a := _world_to_map(town_center + Vector2(local_x,-72).rotated(rotation),area,scale)
			var b := _world_to_map(town_center + Vector2(local_x,72).rotated(rotation),area,scale)
			draw_line(a,b,Color(0.46,0.54,0.58,0.88),0.75)
		for grid_z in range(10):
			var local_z := -72.0 + float(grid_z) * 16.0
			var a := _world_to_map(town_center + Vector2(-216,local_z).rotated(rotation),area,scale)
			var b := _world_to_map(town_center + Vector2(216,local_z).rotated(rotation),area,scale)
			draw_line(a,b,Color(0.46,0.54,0.58,0.88),0.75)
		# Show the same outward street-to-highway connector used by the world and GPS.
		var best_position := Vector2.ZERO
		var best_boundary_gap := INF
		for grid_x in range(25):
			for grid_z in range(10):
				var local_x := -216.0 + float(grid_x) * 18.0
				var local_z := -72.0 + float(grid_z) * 16.0
				var candidate := town_center + Vector2(local_x,local_z).rotated(rotation)
				var gap_x := 1000.0 - absf(candidate.x)
				var gap_z := 1000.0 - absf(candidate.y)
				var boundary_gap := minf(gap_x,gap_z)
				if gap_x >= 0.0 and gap_z >= 0.0 and boundary_gap < best_boundary_gap:
					best_boundary_gap = boundary_gap
					best_position = candidate
		var town_boundary := best_position
		if 1000.0 - absf(best_position.x) <= 1000.0 - absf(best_position.y):
			town_boundary.x = signf(best_position.x) * 1000.0
		else:
			town_boundary.y = signf(best_position.y) * 1000.0
		draw_line(_world_to_map(best_position,area,scale),_world_to_map(town_boundary,area,scale),Color(1.0,0.68,0.26,0.98),1.5)
		var station_position := town_center + Vector2(27,16).rotated(rotation)
		var station_map := _world_to_map(station_position,area,scale)
		draw_circle(station_map,3.2,Color(1.0,0.76,0.3))
		draw_string(ThemeDB.fallback_font,station_map + Vector2(4,-3),station_names[region_index],HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color(1.0,0.91,0.65))
		rail_outer_points.append(Vector2(cos(angle),sin(angle)) * 1580.0)
		draw_line(_world_to_map(town_center,area,scale),_world_to_map(rail_outer_points[region_index],area,scale),Color(0.78,0.82,0.88,0.95),1.7)
	for region_index in range(8):
		draw_line(_world_to_map(rail_outer_points[region_index],area,scale),_world_to_map(rail_outer_points[(region_index + 1) % 8],area,scale),Color(0.78,0.82,0.88,0.95),1.7)
		draw_circle(_world_to_map(rail_outer_points[region_index],area,scale),2.0,Color(0.84,0.88,0.94))
	# Existing major city landmarks.
	var landmarks := [
		Vector2(180, -220), Vector2(-220, -220), Vector2(180, 180), Vector2(-220, 180),
		Vector2(220, 220), Vector2(220, 20), Vector2(-220, 220), Vector2(-220, 20),
		Vector2(0, -420), Vector2(0, 420), Vector2(420, 0), Vector2(-420, 0),
		Vector2(420, -440), Vector2(420, 440), Vector2(-420, 440), Vector2(-420, -440)
	]
	for landmark in landmarks:
		draw_circle(_world_to_map(landmark, area, scale), 3.2, Color(1.0, 0.86, 0.3))
	# Draw the authoritative road graph last so illustrative district
	# boundaries and POI connectors cannot obscure the navigable streets.
	var final_road_lines := _get_cached_road_lines(area, scale)
	if not final_road_lines.is_empty():
		draw_multiline(final_road_lines, Color(0.72, 0.88, 0.78, 0.92), 1.65)
	if world and world.gps and world.gps.has_target():
		var target: Vector3 = world.gps.target_position
		var target_pos := _world_to_map(Vector2(target.x, target.z), area, scale)
		var route: PackedVector2Array = world.gps.route_points
		if route.size() > 0:
			# Dashed legs are off-road approaches; cyan lines are actual roads.
			if is_instance_valid(world.player):
				var player_world := Vector2(world.player.global_position.x, world.player.global_position.z)
				if player_world.distance_to(route[0]) > 2.0:
					draw_dashed_line(_world_to_map(player_world, area, scale), _world_to_map(route[0], area, scale), Color(1.0, 0.9, 0.35, 0.9), 1.8, 6.0)
			for route_index in range(1, route.size()):
				var previous := _world_to_map(route[route_index - 1], area, scale)
				var current := _world_to_map(route[route_index], area, scale)
				draw_line(previous, current, Color(0.12, 0.92, 1.0, 0.98), 3.0)
			var road_end := route[route.size() - 1]
			var target_world := Vector2(target.x, target.z)
			if road_end.distance_to(target_world) > 2.0:
				draw_dashed_line(_world_to_map(road_end, area, scale), target_pos, Color(1.0, 0.9, 0.35, 0.95), 1.8, 6.0)
		draw_circle(target_pos, 7.0, Color(1.0, 0.2, 0.18))
	# Keep the player marker above road and route layers.
	if world and is_instance_valid(world.player):
		var player_pos: Vector2 = _world_to_map(Vector2(world.player.global_position.x, world.player.global_position.z), area, scale)
		draw_circle(player_pos, 7.0, Color(0.18, 1.0, 0.43))
		draw_arc(player_pos, 11.0, 0.0, TAU, 32, Color.WHITE, 1.5)
		var player_forward: Vector3 = -world.player.global_transform.basis.z
		var heading_end := player_pos + Vector2(player_forward.x, player_forward.z).normalized() * 22.0 * zoom_level
		draw_line(player_pos, heading_end, Color.WHITE, 2.2)
		draw_circle(heading_end, 2.6, Color.WHITE)
	_draw_map_compass()
	_draw_map_scale_bar(area, scale)
	draw_string(ThemeDB.fallback_font, Vector2(22, size.y - 14), "TAP MAP TO SET GPS  •  SEARCH TOP RIGHT  •  +/- ZOOM  •  CENTER TO FOLLOW PLAYER  •  GREEN: YOU  •  RED: TARGET  •  CYAN: ROUTE", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.83, 0.9, 0.92))


func _draw_map_compass() -> void:
	# World-map north is negative Z, which is the top of the map canvas.
	var center := Vector2(48.0, 132.0)
	draw_circle(center, 20.0, Color(0.015, 0.035, 0.05, 0.9))
	draw_arc(center, 20.0, 0.0, TAU, 32, Color(0.72, 0.88, 0.92, 0.9), 1.2)
	draw_line(center + Vector2(0, 10), center + Vector2(0, -12), Color.WHITE, 2.2)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -18),
		center + Vector2(-5, -7),
		center + Vector2(5, -7)
	]), Color(0.25, 0.92, 1.0))
	draw_string(ThemeDB.fallback_font, center + Vector2(-4, -24), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)


func _get_scale_bar_distance(scale: float) -> int:
	if scale <= 0.0:
		return 0
	# Pick a readable 50 m increment whose on-screen width stays near 150 px.
	var available_metres := 150.0 / scale
	return maxi(50, int(floor(available_metres / 50.0)) * 50)


func _draw_map_scale_bar(area: Rect2, scale: float) -> void:
	var distance_metres := _get_scale_bar_distance(scale)
	if distance_metres <= 0:
		return
	var bar_width := float(distance_metres) * scale
	var start := Vector2(area.end.x - bar_width - 18.0, area.end.y - 22.0)
	var finish := start + Vector2(bar_width, 0.0)
	var tint := Color(0.96, 0.98, 1.0)
	draw_line(start, finish, tint, 3.0)
	draw_line(start + Vector2(0, -5), start + Vector2(0, 5), tint, 2.0)
	draw_line(finish + Vector2(0, -5), finish + Vector2(0, 5), tint, 2.0)
	draw_string(ThemeDB.fallback_font, start + Vector2(0, -8), "%d m" % distance_metres, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tint)
