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
var clear_route_button: Button
var route_status_label: Label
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
	clear_route_button = Button.new()
	clear_route_button.text = "CLEAR GPS"
	clear_route_button.size = Vector2(104, 42)
	clear_route_button.visible = false
	clear_route_button.pressed.connect(_clear_gps_route)
	add_child(clear_route_button)
	route_status_label = Label.new()
	route_status_label.name = "GPSRouteStatus"
	route_status_label.position = Vector2(22, 48)
	route_status_label.size = Vector2(360, 44)
	route_status_label.add_theme_color_override("font_color", Color(0.86, 0.96, 1.0))
	route_status_label.add_theme_font_size_override("font_size", 13)
	route_status_label.visible = false
	add_child(route_status_label)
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
	clear_route_button.visible = map_open
	route_status_label.visible = map_open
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
		clear_route_button.position = Vector2(212.0, size.y - 112.0)
		route_status_label.position = Vector2(22.0, 46.0)
		route_status_label.size = Vector2(minf(440.0, size.x - 44.0), 48.0)
		route_status_label.text = _get_route_summary()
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


func _clear_gps_route() -> void:
	if world and world.gps:
		world.gps.clear_target()
		route_status_label.text = _get_route_summary()
		queue_redraw()

func _format_route_distance(distance_metres: float) -> String:
	if distance_metres < 0.0:
		return "NO ROAD ROUTE"
	if distance_metres >= 1000.0:
		return "%.1f km" % (roundf(distance_metres / 100.0) / 10.0)
	return "%d m" % roundi(distance_metres)

func _get_route_summary() -> String:
	if world == null or world.gps == null or not world.gps.has_target():
		return "GPS: NO DESTINATION  |  TAP THE MAP OR SEARCH FOR A PLACE"
	var gps = world.gps
	var distance_text := _format_route_distance(gps.get_distance())
	var instruction: String = str(gps.get_next_instruction())
	var eta: int = int(gps.get_eta_seconds())
	return "GPS: %s  |  %s  |  %s  |  ETA %s" % [gps.target_name, distance_text, instruction, "%dm" % eta if eta > 0 else "--"]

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


func _get_map_area() -> Rect2:
	# Drawing, clicking and dragging must use exactly the same viewport rectangle.
	return Rect2(Vector2(20.0, 60.0), Vector2(maxf(1.0, size.x - 40.0), maxf(1.0, size.y - 84.0)))

func _screen_to_world_map(screen_position: Vector2, area: Rect2, scale: float) -> Vector2:
	if scale <= 0.0:
		return map_center
	return map_center + (screen_position - area.get_center()) / scale

func _gui_input(event: InputEvent) -> void:
	if not map_open:
		return
	var area := _get_map_area()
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
	var map_point := _screen_to_world_map(screen_position, area, scale)
	var waypoint_name := "MAP WAYPOINT %d, %d" % [roundi(map_point.x), roundi(map_point.y)]
	world.gps.set_custom_target(Vector3(map_point.x, 0.0, map_point.y), waypoint_name)
	toggle_map()
	accept_event()
func _draw() -> void:
	if not map_open:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012,0.022,0.035,0.98), true)
	draw_string(ThemeDB.fallback_font, Vector2(22, 42), "CITY MAP  |  3.2 KM WORLD  |  ZOOM %.1fx" % zoom_level, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.88,0.96,1.0))
	var area := _get_map_area()
	var scale := minf(area.size.x, area.size.y) / (WORLD_HALF * 2.0) * zoom_level
	draw_rect(area, Color(0.12,0.20,0.16), true)
	draw_rect(area, Color(0.38,0.68,0.68), false, 2.0)

	# Central city footprint and the real GPS road graph are the map's base layer.
	var city_top_left := _world_to_map(Vector2(-600,-600), area, scale)
	var city_bottom_right := _world_to_map(Vector2(600,600), area, scale)
	var city_rect := Rect2(city_top_left, city_bottom_right - city_top_left)
	draw_rect(city_rect, Color(0.20,0.27,0.29,0.30), true)
	draw_rect(city_rect, Color(0.68,0.76,0.70,0.7), false, 1.4)
	var roads := _get_cached_road_lines(area, scale)
	if not roads.is_empty():
		draw_multiline(roads, Color(0.76,0.84,0.78,0.92), 1.5 if zoom_level < 1.8 else 2.0)

	# Keep the overview clean; territory boundaries and reputation appear when zoomed in.
	if zoom_level >= 1.2 and world and world.get("faction_manager") != null:
		var faction_data: Array = world.faction_manager.get_map_data()
		for faction in faction_data:
			var center_world: Vector3 = faction.center
			var center_map := _world_to_map(Vector2(center_world.x,center_world.z),area,scale)
			var faction_color: Color = faction.color
			var radius := 270.0 * scale
			draw_arc(center_map,radius,0.0,TAU,40,Color(faction_color.r,faction_color.g,faction_color.b,0.32),1.5)
			draw_circle(center_map,3.5,faction_color)
			if zoom_level >= 1.8:
				draw_string(ThemeDB.fallback_font,center_map + Vector2(7,-8),str(faction.region),HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color(0.95,0.97,0.88))
				draw_string(ThemeDB.fallback_font,center_map + Vector2(7,7),"%s %d" % [str(faction.rank),int(faction.reputation)],HORIZONTAL_ALIGNMENT_LEFT,-1,8,faction_color)

	# Major city services remain visible at every zoom level.
	var city_landmarks := [
		{"name":"AIRPORT","pos":Vector2(180,-220),"color":Color(0.96,0.84,0.36)},
		{"name":"INDUSTRIAL","pos":Vector2(-220,-220),"color":Color(0.96,0.58,0.32)},
		{"name":"PARK","pos":Vector2(180,180),"color":Color(0.35,0.92,0.52)},
		{"name":"WATERFRONT","pos":Vector2(-220,180),"color":Color(0.30,0.78,0.98)},
		{"name":"STADIUM","pos":Vector2(220,220),"color":Color(0.98,0.68,0.30)},
		{"name":"HOSPITAL","pos":Vector2(220,20),"color":Color(0.98,0.42,0.48)},
		{"name":"UNIVERSITY","pos":Vector2(-220,220),"color":Color(0.75,0.72,0.98)},
		{"name":"FIRE","pos":Vector2(-220,20),"color":Color(0.98,0.46,0.28)},
		{"name":"GARAGE","pos":Vector2(0,40),"color":Color(0.20,0.88,0.96)},
		{"name":"SAFEHOUSE","pos":Vector2(-40,40),"color":Color(0.28,0.94,0.52)},
		{"name":"BANK","pos":Vector2(40,40),"color":Color(0.32,0.68,1.0)}
	]
	for landmark in city_landmarks:
		var point := _world_to_map(landmark.pos,area,scale)
		draw_circle(point,4.0,landmark.color)
		if zoom_level >= 1.7:
			draw_string(ThemeDB.fallback_font,point + Vector2(5,-5),str(landmark.name),HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color(0.94,0.96,0.94))

	# Eight outer-region hubs are always easy to identify.
	for region in REGION_POINTS:
		var point: Vector2 = _world_to_map(region.pos,area,scale)
		draw_circle(point,5.0,Color(1.0,0.76,0.30))
		draw_arc(point,9.0,0.0,TAU,24,Color(1.0,0.9,0.64,0.9),1.2)
		draw_string(ThemeDB.fallback_font,point + Vector2(8,-7),str(region.name),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color(1.0,0.93,0.74))

	# Town and service markers appear only after zooming in, avoiding overview clutter.
	if zoom_level >= 1.25:
		for settlement in SETTLEMENT_POINTS:
			var town_point := _world_to_map(settlement.pos,area,scale)
			draw_circle(town_point,3.2,Color(0.34,0.98,0.78))
			if zoom_level >= 1.8:
				draw_string(ThemeDB.fallback_font,town_point + Vector2(5,3),str(settlement.name),HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color(0.80,0.94,0.88))
		for service in SERVICE_POINTS:
			var service_point := _world_to_map(service.pos,area,scale)
			draw_rect(Rect2(service_point - Vector2(3,3),Vector2(6,6)),Color(1.0,0.78,0.34),true)
		for facility in FACILITY_POINTS:
			var facility_point := _world_to_map(facility.pos,area,scale)
			draw_circle(facility_point,4.0,facility.color)

	# One upcoming regional event marker, rather than dozens of overlapping icons.
	if world and world.get("world_activities") != null and not world.world_activities.activities.is_empty():
		var event_index := clampi(int(world.world_activities.activity_index),0,world.world_activities.activities.size()-1)
		var event_start: Vector3 = world.world_activities.activities[event_index].start
		var event_point := _world_to_map(Vector2(event_start.x,event_start.z),area,scale)
		draw_circle(event_point,6.0,Color(1.0,0.60,0.14))
		draw_arc(event_point,10.0,0.0,TAU,24,Color(1.0,0.84,0.40),1.5)

	# GPS uses the same road route as the navigation system; dashed lines are only the final off-road approaches.
	if world and world.gps and world.gps.has_target():
		var target: Vector3 = world.gps.target_position
		var target_pos := _world_to_map(Vector2(target.x,target.z),area,scale)
		var route: PackedVector2Array = world.gps.route_points
		if not route.is_empty():
			if is_instance_valid(world.player):
				var player_world := Vector2(world.player.global_position.x,world.player.global_position.z)
				if player_world.distance_to(route[0]) > 2.0:
					draw_dashed_line(_world_to_map(player_world,area,scale),_world_to_map(route[0],area,scale),Color(1.0,0.88,0.32,0.95),2.0,6.0)
			for route_index in range(1,route.size()):
				draw_line(_world_to_map(route[route_index-1],area,scale),_world_to_map(route[route_index],area,scale),Color(0.10,0.94,1.0,1.0),3.0)
			var road_end := route[route.size()-1]
			var target_world := Vector2(target.x,target.z)
			if road_end.distance_to(target_world) > 2.0:
				draw_dashed_line(_world_to_map(road_end,area,scale),target_pos,Color(1.0,0.88,0.32,0.95),2.0,6.0)
		draw_circle(target_pos,7.0,Color(1.0,0.22,0.20))
		draw_arc(target_pos,11.0,0.0,TAU,24,Color.WHITE,1.4)

	# Player marker and heading sit above every map layer.
	if world and is_instance_valid(world.player):
		var player_pos := _world_to_map(Vector2(world.player.global_position.x,world.player.global_position.z),area,scale)
		draw_circle(player_pos,7.0,Color(0.18,1.0,0.44))
		draw_arc(player_pos,11.0,0.0,TAU,32,Color.WHITE,1.5)
		var forward: Vector3 = -world.player.global_transform.basis.z
		var heading_end := player_pos + Vector2(forward.x,forward.z).normalized() * 22.0 * zoom_level
		draw_line(player_pos,heading_end,Color.WHITE,2.2)

	_draw_map_compass()
	_draw_map_scale_bar(area,scale)
	draw_string(ThemeDB.fallback_font,Vector2(22,size.y-12),"GREEN YOU  •  CYAN GPS ROUTE  •  RED DESTINATION  •  ORANGE EVENT  •  TAP TO SET GPS",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color(0.86,0.93,0.92))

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
