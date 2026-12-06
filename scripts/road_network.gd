extends RefCounted
class_name CityRoadNetwork

const GRID_MIN := -15
const GRID_MAX := 15
const GRID_STEP := 40.0
const GRID_WIDTH := GRID_MAX - GRID_MIN + 1
const REGIONAL_DISCOVERIES_SCRIPT = preload("res://scripts/regional_discoveries.gd")

const REGION_CENTRES := [
	Vector2(0, -1250), Vector2(1120, -1120),
	Vector2(1250, 0), Vector2(1120, 1120),
	Vector2(0, 1250), Vector2(-1120, 1120),
	Vector2(-1250, 0), Vector2(-1120, -1120)
]
const LOOP_CORNERS := [
	Vector2(-1000, -1000), Vector2(1000, -1000),
	Vector2(1000, 1000), Vector2(-1000, 1000)
]
const SETTLEMENTS := [
	Vector2(-82, -1230), Vector2(82, -1270),
	Vector2(1060, -1150), Vector2(1175, -1050),
	Vector2(1190, -70), Vector2(1310, 70),
	Vector2(1050, 1110), Vector2(1180, 1180),
	Vector2(-75, 1200), Vector2(80, 1300),
	Vector2(-1150, 1050), Vector2(-1050, 1180),
	Vector2(-1300, -70), Vector2(-1190, 75),
	Vector2(-1190, -1180), Vector2(-1040, -1080)
]

var graph := AStar2D.new()
var intersection_count := 0
var road_link_count := 0
var regional_waypoint_count := 0
var regional_site_count := 0
var highway_waypoint_count := 0
var settlement_count := 0

func _init() -> void:
	_build_city_grid()
	_build_outer_highway_loop()
	_connect_city_to_outer_loop()
	_build_regional_discovery_roads()
	_build_settlement_access_nodes()
	_build_facility_access_nodes()
	_build_regional_service_nodes()
	_build_regional_distributor_loops()
	_build_regional_district_nodes()
	_build_city_business_destinations()
	_build_regional_trade_district_nodes()
	_build_regional_residential_estate_nodes()
	_build_regional_arterial_town_nodes()

func _point_id(x_index: int, z_index: int) -> int:
	return x_index * GRID_WIDTH + z_index

func _connect(a: int, b: int) -> void:
	if a != b and graph.has_point(a) and graph.has_point(b) and not graph.are_points_connected(a, b):
		graph.connect_points(a, b, true)
		road_link_count += 1

func _build_city_grid() -> void:
	# The physical central city is a 31 x 31 grid at 40 metre spacing.
	for x_index in range(GRID_WIDTH):
		for z_index in range(GRID_WIDTH):
			var world_x := float(x_index + GRID_MIN) * GRID_STEP
			var world_z := float(z_index + GRID_MIN) * GRID_STEP
			graph.add_point(_point_id(x_index, z_index), Vector2(world_x, world_z))
			intersection_count += 1
	for x_index in range(GRID_WIDTH):
		for z_index in range(GRID_WIDTH):
			var here := _point_id(x_index, z_index)
			if x_index + 1 < GRID_WIDTH:
				_connect(here, _point_id(x_index + 1, z_index))
			if z_index + 1 < GRID_WIDTH:
				_connect(here, _point_id(x_index, z_index + 1))

func _build_outer_highway_loop() -> void:
	# Four sides, each divided into 20 navigable segments. Corners are shared
	# by linking the end of each side to the beginning of the next.
	var side_ids: Array[Array] = []
	for side in range(4):
		var ids: Array[int] = []
		var start: Vector2 = LOOP_CORNERS[side]
		var finish: Vector2 = LOOP_CORNERS[(side + 1) % 4]
		for step in range(21):
			var point_id := 6000 + side * 21 + step
			var position := start.lerp(finish, float(step) / 20.0)
			graph.add_point(point_id, position)
			ids.append(point_id)
			if step > 0:
				_connect(ids[step - 1], point_id)
			highway_waypoint_count += 1
		side_ids.append(ids)
	for side in range(4):
		_connect(side_ids[side][20], side_ids[(side + 1) % 4][0])

func _add_highway_spur(start: Vector2, finish: Vector2, first_id: int) -> void:
	var previous_id := graph.get_closest_point(start)
	for step in range(1, 11):
		var point_id := first_id + step
		var position := start.lerp(finish, float(step) / 10.0)
		graph.add_point(point_id, position)
		_connect(previous_id, point_id)
		previous_id = point_id
		highway_waypoint_count += 1
	var finish_id := graph.get_closest_point(finish)
	_connect(previous_id, finish_id)

func _connect_city_to_outer_loop() -> void:
	# Four existing cross-country highways continue from the central grid
	# to the perimeter loop at the same cardinal access points.
	_add_highway_spur(Vector2(0, -600), Vector2(0, -1000), 7000)
	_add_highway_spur(Vector2(1000, 0), Vector2(600, 0), 7020)
	_add_highway_spur(Vector2(0, 600), Vector2(0, 1000), 7040)
	_add_highway_spur(Vector2(-1000, 0), Vector2(-600, 0), 7060)

func _nearest_region_index(position: Vector2) -> int:
	var best_index := 0
	var best_distance := INF
	for index in range(REGION_CENTRES.size()):
		var distance := position.distance_squared_to(REGION_CENTRES[index])
		if distance < best_distance:
			best_distance = distance
			best_index = index
	return best_index

func _build_regional_discovery_roads() -> void:
	var hub_ids: Array[int] = []
	for region_index in range(REGION_CENTRES.size()):
		var hub_id := 2000 + region_index
		var hub_position: Vector2 = REGION_CENTRES[region_index]
		var loop_id := graph.get_closest_point(hub_position)
		graph.add_point(hub_id, hub_position)
		_connect(hub_id, loop_id)
		hub_ids.append(hub_id)
		road_link_count += 0
	var discoveries := REGIONAL_DISCOVERIES_SCRIPT.get_points()
	for site_index in range(discoveries.size()):
		var site: Dictionary = discoveries[site_index]
		var site_3d: Vector3 = site.position
		var site_position := Vector2(site_3d.x, site_3d.z)
		var region_index := int(site.region)
		var hub_id := hub_ids[region_index]
		var site_id := 10000 + site_index
		graph.add_point(site_id, site_position)
		var previous_id := site_id
		for step in range(1, 11):
			var waypoint_id := 11000 + site_index * 10 + step
			var waypoint_position := site_position.lerp(REGION_CENTRES[region_index], float(step) / 11.0)
			graph.add_point(waypoint_id, waypoint_position)
			_connect(previous_id, waypoint_id)
			previous_id = waypoint_id
			regional_waypoint_count += 1
		_connect(previous_id, hub_id)
		regional_site_count += 1

func _build_settlement_access_nodes() -> void:
	for index in range(SETTLEMENTS.size()):
		var settlement_id := 13000 + index
		var position: Vector2 = SETTLEMENTS[index]
		graph.add_point(settlement_id, position)
		_connect(settlement_id, 2000 + _nearest_region_index(position))
		# Match the existing physical two-street cross inside every settlement.
		var street_center_id := 14000 + index * 5
		graph.add_point(street_center_id, position)
		_connect(settlement_id, street_center_id)
		var street_ends := [
			position + Vector2(0, -70),
			position + Vector2(0, 70),
			position + Vector2(-43, 0),
			position + Vector2(43, 0)
		]
		for arm_index in range(street_ends.size()):
			var arm_id := street_center_id + arm_index + 1
			graph.add_point(arm_id, street_ends[arm_index])
			_connect(street_center_id, arm_id)

		# Eight perimeter junctions form a closed local loop around each village.
		var ring_positions := [
			position + Vector2(0, -95), position + Vector2(70, -95),
			position + Vector2(70, 0), position + Vector2(70, 95),
			position + Vector2(0, 95), position + Vector2(-70, 95),
			position + Vector2(-70, 0), position + Vector2(-70, -95)
		]
		var ring_base_id := 15000 + index * 8
		# Add every ring point first so each bidirectional edge can be created.
		for ring_index in range(ring_positions.size()):
			graph.add_point(ring_base_id + ring_index, ring_positions[ring_index])
		for ring_index in range(ring_positions.size()):
			var ring_id := ring_base_id + ring_index
			var next_ring_id := ring_base_id + ((ring_index + 1) % ring_positions.size())
			_connect(ring_id,next_ring_id)
		# Match the four physical links between existing street arms and loop.
		_connect(street_center_id + 1, ring_base_id)
		_connect(street_center_id + 2, ring_base_id + 4)
		_connect(street_center_id + 3, ring_base_id + 6)
		_connect(street_center_id + 4, ring_base_id + 2)
		settlement_count += 1

func _build_facility_access_nodes() -> void:
	var facilities := [Vector2(-1250, -245), Vector2(-1000, 1300)]
	for index in range(facilities.size()):
		var facility_id := 13100 + index
		var position: Vector2 = facilities[index]
		graph.add_point(facility_id, position)
		_connect(facility_id, 2000 + _nearest_region_index(position))



func _build_regional_service_nodes() -> void:
	var facilities := [
		Vector2(0,-1535), Vector2(1405,-1120), Vector2(1535,0), Vector2(1405,1120),
		Vector2(0,1535), Vector2(-1405,1120), Vector2(-1535,0), Vector2(-1405,-1120)
	]
	for index in range(facilities.size()):
		var facility_id := 13200 + index
		var position: Vector2 = facilities[index]
		graph.add_point(facility_id, position)
		_connect(facility_id, 2000 + index)


func _build_regional_distributor_loops() -> void:
	# GPS graph mirrors the eight physical 16-section distributor loops.
	var centers := [
		Vector2(0,-1250), Vector2(1120,-1120),
		Vector2(1250,0), Vector2(1120,1120),
		Vector2(0,1250), Vector2(-1120,1120),
		Vector2(-1250,0), Vector2(-1120,-1120)
	]
	for region_index in range(centers.size()):
		var center: Vector2 = centers[region_index]
		var ids: Array[int] = []
		for point_index in range(16):
			var angle := float(point_index) * TAU / 16.0
			var position := center + Vector2(cos(angle),sin(angle)) * 270.0
			var point_id := 16000 + region_index * 16 + point_index
			graph.add_point(point_id, position)
			ids.append(point_id)
		for point_index in range(16):
			_connect(ids[point_index], ids[(point_index + 1) % 16])
		# Connect four cardinal junctions to the existing regional hub node.
		for point_index in [0,4,8,12]:
			_connect(2000 + region_index, ids[point_index])


func get_route(start: Vector2, finish: Vector2) -> PackedVector2Array:
	if graph.get_point_count() == 0:
		return PackedVector2Array()
	var start_id := graph.get_closest_point(start)
	var finish_id := graph.get_closest_point(finish)
	if start_id < 0 or finish_id < 0:
		return PackedVector2Array()
	return graph.get_point_path(start_id, finish_id)

func get_intersection_count() -> int:
	return intersection_count

func get_road_link_count() -> int:
	return road_link_count

func get_regional_waypoint_count() -> int:
	return regional_waypoint_count

func get_regional_site_count() -> int:
	return regional_site_count

func get_highway_waypoint_count() -> int:
	return highway_waypoint_count

func get_settlement_count() -> int:
	return settlement_count

func get_total_navigation_points() -> int:
	return graph.get_point_count()


func _build_regional_district_nodes() -> void:
	# Connect 32 named civic/industrial sites to the matching distributor-loop junction.
	var centers := [
		Vector2(0,-1250), Vector2(1120,-1120), Vector2(1250,0), Vector2(1120,1120),
		Vector2(0,1250), Vector2(-1120,1120), Vector2(-1250,0), Vector2(-1120,-1120)
	]
	for region_index in range(centers.size()):
		for point_index in [1,3,5,7]:
			var angle := float(point_index) * TAU / 16.0
			var direction := Vector2(cos(angle),sin(angle))
			var position: Vector2 = centers[region_index] + direction * 370.0
			var site_id := 18000 + region_index * 4 + int((point_index - 1) / 2)
			graph.add_point(site_id,position)
			_connect(site_id,16000 + region_index * 16 + point_index)


func _build_city_business_destinations() -> void:
	# 900 commercial frontages plus 100 municipal sites, each routable from the city grid.
	var added := 0
	for x in range(-15,15):
		for z in range(-15,15):
			if added >= 900:
				break
			var position := Vector2(float(x) * 40.0 + 20.0,float(z) * 40.0 + 20.0)
			var node_id := 20000 + added
			graph.add_point(node_id,position)
			var grid_x := clampi(roundi(position.x / 40.0) + 15,0,30)
			var grid_z := clampi(roundi(position.y / 40.0) + 15,0,30)
			_connect(node_id,_point_id(grid_x,grid_z))
			added += 1
		if added >= 900:
			break
	for index in range(100):
		var row := int(index / 10)
		var column := index % 10
		var side := -1.0 if row % 2 == 0 else 1.0
		var position := Vector2(-560.0 + float(column) * 124.0,side * (690.0 + float(row) * 42.0))
		var node_id := 20900 + index
		graph.add_point(node_id,position)
		# The physical civic access road reaches the north/south city-grid edge.
		# Connect to that exact grid edge, not get_closest_point() after insertion
		# (which would return the civic node itself and leave it isolated).
		var grid_x := clampi(roundi(position.x / 40.0) + 15,0,30)
		var grid_z := 30 if side > 0.0 else 0
		_connect(node_id,_point_id(grid_x,grid_z))


func get_city_business_destination_count() -> int:
	return 1000


func _build_regional_trade_district_nodes() -> void:
	# GPS mirrors all eight physical 13-by-12 street grids and 1,000 premises.
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0 + PI / 8.0
		var center := Vector2(cos(angle),sin(angle)) * 850.0
		for grid_x in range(13):
			for grid_z in range(12):
				var local := Vector2(-144.0 + float(grid_x) * 24.0,-132.0 + float(grid_z) * 24.0)
				var point_id := 22000 + region_index * 200 + grid_x * 12 + grid_z
				graph.add_point(point_id,center + local)
				if grid_x > 0:
					_connect(point_id,point_id - 12)
				if grid_z > 0:
					_connect(point_id,point_id - 1)
		var access_end: Vector2
		var edge_node_id: int
		if absf(center.x) > absf(center.y):
			var side_x := signf(center.x)
			access_end = Vector2(side_x * 1000.0,center.y)
			var edge_x := 12 if side_x > 0.0 else 0
			edge_node_id = 22000 + region_index * 200 + edge_x * 12 + 6
		else:
			var side_z := signf(center.y)
			access_end = Vector2(center.x,side_z * 1000.0)
			var edge_z := 11 if side_z > 0.0 else 0
			edge_node_id = 22000 + region_index * 200 + 6 * 12 + edge_z
		var access_id := 26000 + region_index
		var highway_id := graph.get_closest_point(access_end)
		graph.add_point(access_id,access_end)
		_connect(access_id,highway_id)
		_connect(access_id,edge_node_id)
		# Every named premises has its own GPS destination joined to its nearest street.
		for site_index in range(125):
			var column := site_index % 12
			var row := int(site_index / 12)
			var local_x := -132.0 + float(column) * 24.0
			var local_z := -120.0 + float(row) * 24.0
			var position := center + Vector2(local_x,local_z)
			var grid_x := clampi(roundi((local_x + 144.0) / 24.0),0,12)
			var grid_z := clampi(roundi((local_z + 132.0) / 24.0),0,11)
			var node_id := 24000 + region_index * 125 + site_index
			graph.add_point(node_id,position)
			_connect(node_id,22000 + region_index * 200 + grid_x * 12 + grid_z)


func get_regional_trade_destination_count() -> int:
	return 1000


func _build_regional_residential_estate_nodes() -> void:
	# GPS graph for eight 7-by-6 residential street grids and all 1,000 home addresses.
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0 + PI / 8.0
		var center := Vector2(cos(angle),sin(angle)) * 1250.0
		for grid_x in range(7):
			for grid_z in range(6):
				var position := center + Vector2(-120.0 + float(grid_x) * 40.0,-100.0 + float(grid_z) * 40.0)
				var point_id := 28000 + region_index * 100 + grid_x * 6 + grid_z
				graph.add_point(point_id,position)
				if grid_x > 0:
					_connect(point_id,point_id - 6)
				if grid_z > 0:
					_connect(point_id,point_id - 1)
		var access_end := Vector2(clampf(center.x,-1000.0,1000.0),clampf(center.y,-1000.0,1000.0))
		var edge_x := 3
		var edge_z := 2
		if absf(center.x) > absf(center.y):
			edge_x = 0 if center.x > 0.0 else 6
			edge_z = 2
		else:
			edge_x = 3
			edge_z = 0 if center.y > 0.0 else 5
		var edge_node_id := 28000 + region_index * 100 + edge_x * 6 + edge_z
		var access_id := 30000 + region_index
		var highway_id := graph.get_closest_point(access_end)
		graph.add_point(access_id,access_end)
		_connect(access_id,highway_id)
		_connect(access_id,edge_node_id)
		for site_index in range(125):
			var column := site_index % 13
			var row := int(site_index / 13)
			var local_x := -110.0 + float(column) * 20.0
			var local_z := -90.0 + float(row) * 20.0
			var position := center + Vector2(local_x,local_z)
			var grid_x := clampi(roundi((local_x + 120.0) / 40.0),0,6)
			var grid_z := clampi(roundi((local_z + 100.0) / 40.0),0,5)
			var home_id := 29000 + region_index * 125 + site_index
			graph.add_point(home_id,position)
			_connect(home_id,28000 + region_index * 100 + grid_x * 6 + grid_z)


func get_regional_residential_home_count() -> int:
	return 1000


func _build_regional_arterial_town_nodes() -> void:
	# 8 regional towns x 250 junctions = 2,000 GPS intersections.
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0
		var center := Vector2(cos(angle),sin(angle)) * 900.0
		var rotation := angle - PI * 0.5
		for grid_x in range(25):
			for grid_z in range(10):
				var local_x := -216.0 + float(grid_x) * 18.0
				var local_z := -72.0 + float(grid_z) * 16.0
				var position := center + Vector2(local_x,local_z).rotated(rotation)
				var point_id := 32000 + region_index * 250 + grid_x * 10 + grid_z
				graph.add_point(point_id,position)
				if grid_x > 0:
					_connect(point_id,point_id - 10)
				if grid_z > 0:
					_connect(point_id,point_id - 1)
		# Join the outward edge of this town to the perimeter highway.
		var best_position := Vector2.ZERO
		var best_grid_x := 0
		var best_grid_z := 0
		var best_boundary_gap := INF
		for grid_x in range(25):
			for grid_z in range(10):
				var local_x := -216.0 + float(grid_x) * 18.0
				var local_z := -72.0 + float(grid_z) * 16.0
				var candidate := center + Vector2(local_x,local_z).rotated(rotation)
				var gap_x := 1000.0 - absf(candidate.x)
				var gap_z := 1000.0 - absf(candidate.y)
				var boundary_gap := minf(gap_x,gap_z)
				if gap_x >= 0.0 and gap_z >= 0.0 and boundary_gap < best_boundary_gap:
					best_boundary_gap = boundary_gap
					best_position = candidate
					best_grid_x = grid_x
					best_grid_z = grid_z
		var boundary := best_position
		if 1000.0 - absf(best_position.x) <= 1000.0 - absf(best_position.y):
			boundary.x = signf(best_position.x) * 1000.0
		else:
			boundary.y = signf(best_position.y) * 1000.0
		var access_id := 35000 + region_index
		var highway_id := graph.get_closest_point(boundary)
		graph.add_point(access_id,boundary)
		_connect(access_id,highway_id)
		var outer_grid_id := 32000 + region_index * 250 + best_grid_x * 10 + best_grid_z
		_connect(access_id,outer_grid_id)
		# Each station address joins the nearest physical street junction.
		var station_position := center + Vector2(27.0,16.0).rotated(rotation)
		var station_id := 34000 + region_index
		graph.add_point(station_id,station_position)
		var nearest_grid_id := 32000 + region_index * 250 + 13 * 10 + 5
		_connect(station_id,nearest_grid_id)


func get_regional_arterial_junction_count() -> int:
	return 2000


func get_regional_arterial_road_link_count() -> int:
	return 3720


func get_regional_rail_station_count() -> int:
	return 8
