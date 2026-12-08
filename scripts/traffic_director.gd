extends Node
class_name CityTrafficDirector

@export var cell_size := 32.0
@export var refresh_interval := 0.35
var refresh_timer := 0.0
var car_cells: Dictionary = {}
var light_cells: Dictionary = {}
var police_cells: Dictionary = {}
var pedestrian_cells: Dictionary = {}

func _ready() -> void:
	add_to_group("city_traffic_directors")
	refresh_timer = 0.0

func _process(delta: float) -> void:
	refresh_timer -= delta
	if refresh_timer <= 0.0:
		refresh_timer = refresh_interval
		_rebuild_index()

func _rebuild_index() -> void:
	car_cells.clear()
	light_cells.clear()
	police_cells.clear()
	pedestrian_cells.clear()
	for car in get_tree().get_nodes_in_group("city_traffic"):
		if is_instance_valid(car):
			_add_to_cell(car_cells, car)
	for light in get_tree().get_nodes_in_group("city_traffic_lights"):
		if is_instance_valid(light):
			_add_to_cell(light_cells, light)
	for police in get_tree().get_nodes_in_group("police_vehicles"):
		if is_instance_valid(police):
			_add_to_cell(police_cells, police)
	for pedestrian in get_tree().get_nodes_in_group("city_pedestrians"):
		if is_instance_valid(pedestrian):
			_add_to_cell(pedestrian_cells, pedestrian)

func _cell_for(position: Vector3) -> Vector2i:
	return Vector2i(floori(position.x / cell_size), floori(position.z / cell_size))

func _add_to_cell(index: Dictionary, node: Node3D) -> void:
	var key := _cell_for(node.global_position)
	if not index.has(key):
		index[key] = []
	(index[key] as Array).append(node)

func _query(index: Dictionary, position: Vector3, radius: float) -> Array:
	var result: Array = []
	var center := _cell_for(position)
	var reach := ceili(radius / cell_size)
	for x in range(center.x - reach, center.x + reach + 1):
		for z in range(center.y - reach, center.y + reach + 1):
			var key := Vector2i(x, z)
			if index.has(key):
				for node in index[key]:
					if is_instance_valid(node) and node.global_position.distance_squared_to(position) <= radius * radius:
						result.append(node)
	return result

func nearby_cars(position: Vector3, radius := 24.0) -> Array:
	return _query(car_cells, position, radius)

func nearby_lights(position: Vector3, radius := 24.0) -> Array:
	return _query(light_cells, position, radius)

func nearby_police(position: Vector3, radius := 30.0) -> Array:
	return _query(police_cells, position, radius)

func nearby_pedestrians(position: Vector3, radius := 8.0) -> Array:
	return _query(pedestrian_cells, position, radius)
