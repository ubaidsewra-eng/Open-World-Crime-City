extends Node
class_name CityVehicleFleet

const CATALOG = preload("res://scripts/vehicle_catalog.gd")
const CAR_SCRIPT = preload("res://scripts/vehicle.gd")
const MOTORCYCLE_SCRIPT = preload("res://scripts/motorcycle.gd")

signal fleet_changed(snapshot: Dictionary)
signal vehicle_spawned(vehicle: Node3D, vehicle_id: String)
signal vehicle_rejected(vehicle_id: String, reason: String)

@export var maximum_owned_vehicles := 12
@export var garage_capacity := 8
var owned_vehicle_ids: Array[String] = []
var stored_vehicle_data: Dictionary = {}
var active_vehicles: Dictionary = {}

func purchase_vehicle(vehicle_id: String, cash: int) -> int:
	var definition := CATALOG.get_vehicle(vehicle_id)
	if definition.is_empty():
		vehicle_rejected.emit(vehicle_id, "UNKNOWN VEHICLE")
		return cash
	if owned_vehicle_ids.has(vehicle_id):
		vehicle_rejected.emit(vehicle_id, "ALREADY OWNED")
		return cash
	if owned_vehicle_ids.size() >= maximum_owned_vehicles:
		vehicle_rejected.emit(vehicle_id, "FLEET LIMIT REACHED")
		return cash
	var price := int(definition.price)
	if cash < price:
		vehicle_rejected.emit(vehicle_id, "INSUFFICIENT CASH")
		return cash
	owned_vehicle_ids.append(vehicle_id)
	stored_vehicle_data[vehicle_id] = _default_vehicle_state(definition)
	_emit_changed()
	return cash - price

func spawn_vehicle(vehicle_id: String, parent: Node, at: Vector3) -> Node3D:
	if not owned_vehicle_ids.has(vehicle_id):
		vehicle_rejected.emit(vehicle_id, "VEHICLE NOT OWNED")
		return null
	if is_instance_valid(active_vehicles.get(vehicle_id)):
		vehicle_rejected.emit(vehicle_id, "VEHICLE ALREADY ACTIVE")
		return null
	var definition := CATALOG.get_vehicle(vehicle_id)
	if definition.is_empty():
		return null
	var vehicle: Node3D
	if str(definition.kind) == "motorcycle":
		var motorcycle: CityMotorcycle = MOTORCYCLE_SCRIPT.new()
		motorcycle.vehicle_id = vehicle_id
		motorcycle.vehicle_label = str(definition.label)
		motorcycle.paint_color = definition.color
		motorcycle.acceleration = float(definition.acceleration)
		motorcycle.max_speed = float(definition.speed)
		motorcycle.fuel = float(stored_vehicle_data[vehicle_id].fuel)
		vehicle = motorcycle
	else:
		var car: CityVehicle = CAR_SCRIPT.new()
		car.vehicle_label = str(definition.label)
		car.is_heavy_truck = str(definition.kind) == "truck"
		car.handling_profile = int(definition.profile)
		car.paint_color = definition.color
		car.acceleration = float(definition.acceleration)
		car.max_speed = float(definition.speed)
		car.fuel = float(stored_vehicle_data[vehicle_id].fuel)
		if str(definition.kind) == "truck":
			_add_truck_cargo_visual(car, definition.color)
		vehicle = car
	vehicle.position = at
	parent.add_child(vehicle)
	active_vehicles[vehicle_id] = vehicle
	vehicle.tree_exited.connect(_on_vehicle_exited.bind(vehicle_id), CONNECT_ONE_SHOT)
	vehicle_spawned.emit(vehicle, vehicle_id)
	return vehicle

func store_vehicle(vehicle_id: String) -> bool:
	var vehicle = active_vehicles.get(vehicle_id)
	if not is_instance_valid(vehicle):
		return false
	if vehicle.get("driver") != null:
		return false
	var state := _default_vehicle_state(CATALOG.get_vehicle(vehicle_id))
	state.health = int(vehicle.get("health"))
	state.fuel = float(vehicle.get("fuel"))
	if vehicle is CityVehicle:
		state.speed_upgrade = int(vehicle.speed_upgrade_level)
		state.handling_upgrade = int(vehicle.handling_upgrade_level)
		state.paint = vehicle.paint_color
	stored_vehicle_data[vehicle_id] = state
	active_vehicles.erase(vehicle_id)
	vehicle.queue_free()
	_emit_changed()
	return true

func repair_vehicle(vehicle_id: String, cash: int, repair_cost := 150) -> int:
	if not stored_vehicle_data.has(vehicle_id) or not owned_vehicle_ids.has(vehicle_id):
		return cash
	var state: Dictionary = stored_vehicle_data[vehicle_id]
	if int(state.health) >= 100 and float(state.fuel) >= 99.0:
		return cash
	if cash < repair_cost:
		return cash
	state.health = 100
	state.fuel = 100.0
	stored_vehicle_data[vehicle_id] = state
	_emit_changed()
	return cash - repair_cost

func get_save_data() -> Dictionary:
	var snapshot := stored_vehicle_data.duplicate(true)
	for vehicle_id in active_vehicles:
		var vehicle = active_vehicles[vehicle_id]
		if not is_instance_valid(vehicle):
			continue
		var definition := CATALOG.get_vehicle(vehicle_id)
		var state: Dictionary = snapshot.get(vehicle_id, _default_vehicle_state(definition))
		state.health = int(vehicle.get("health"))
		state.fuel = clampf(float(vehicle.get("fuel")), 0.0, 100.0)
		if vehicle is CityVehicle:
			state.speed_upgrade = vehicle.speed_upgrade_level
			state.handling_upgrade = vehicle.handling_upgrade_level
			state.paint = vehicle.paint_color
		snapshot[vehicle_id] = state
	return {"owned": owned_vehicle_ids.duplicate(), "stored": snapshot}

func restore_save_data(data: Dictionary) -> void:
	owned_vehicle_ids.clear()
	stored_vehicle_data.clear()
	for raw_id in data.get("owned", []):
		var vehicle_id := str(raw_id)
		if CATALOG.is_valid_vehicle(vehicle_id) and owned_vehicle_ids.size() < maximum_owned_vehicles and not owned_vehicle_ids.has(vehicle_id):
			owned_vehicle_ids.append(vehicle_id)
	var stored: Dictionary = data.get("stored", {})
	for vehicle_id in owned_vehicle_ids:
		var definition := CATALOG.get_vehicle(vehicle_id)
		var state: Dictionary = stored.get(vehicle_id, _default_vehicle_state(definition)).duplicate(true)
		state.health = clampi(int(state.get("health", 100)), 0, 100)
		state.fuel = clampf(float(state.get("fuel", definition.fuel)), 0.0, 100.0)
		state.speed_upgrade = clampi(int(state.get("speed_upgrade", 0)), 0, 3)
		state.handling_upgrade = clampi(int(state.get("handling_upgrade", 0)), 0, 3)
		stored_vehicle_data[vehicle_id] = state
	_emit_changed()

func get_garage_inventory() -> Array[Dictionary]:
	var inventory: Array[Dictionary] = []
	for vehicle_id in owned_vehicle_ids:
		var definition := CATALOG.get_vehicle(vehicle_id)
		var state: Dictionary = stored_vehicle_data.get(vehicle_id, {})
		inventory.append({"id": vehicle_id, "label": definition.get("label", vehicle_id), "kind": definition.get("kind", "car"), "health": state.get("health", 100), "fuel": state.get("fuel", 100.0), "active": is_instance_valid(active_vehicles.get(vehicle_id))})
	return inventory

func _default_vehicle_state(definition: Dictionary) -> Dictionary:
	return {"health":100, "fuel":float(definition.get("fuel", 100.0)), "speed_upgrade":0, "handling_upgrade":0, "paint":definition.get("color", Color.WHITE)}

func _add_truck_cargo_visual(vehicle: Node3D, color: Color) -> void:
	var cargo := MeshInstance3D.new()
	cargo.name = "TruckCargoBox"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.9, 1.45, 2.0)
	cargo.mesh = mesh
	cargo.position = Vector3(0.0, 1.55, 0.72)
	var material := StandardMaterial3D.new()
	material.albedo_color = color.darkened(0.18)
	material.metallic = 0.22
	cargo.material_override = material
	vehicle.add_child(cargo)

func _on_vehicle_exited(vehicle_id: String) -> void:
	active_vehicles.erase(vehicle_id)

func _emit_changed() -> void:
	fleet_changed.emit(get_save_data())
