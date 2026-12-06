extends RefCounted
class_name CityRoadNetwork

const GRID_MIN := -15
const GRID_MAX := 15
const GRID_STEP := 40.0
const GRID_WIDTH := GRID_MAX - GRID_MIN + 1

var graph := AStar2D.new()
var intersection_count := 0
var road_link_count := 0

func _init() -> void:
	_build_city_grid()

func _point_id(x_index: int, z_index: int) -> int:
	return x_index * GRID_WIDTH + z_index

func _build_city_grid() -> void:
	# The physical city already has a 31 x 31 road grid. Mirror every
	# intersection in the navigation graph so GPS can route along streets.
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
				graph.connect_points(here, _point_id(x_index + 1, z_index), true)
				road_link_count += 1
			if z_index + 1 < GRID_WIDTH:
				graph.connect_points(here, _point_id(x_index, z_index + 1), true)
				road_link_count += 1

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
