extends Node
class_name CityFleetManager

signal fleet_changed
signal vehicle_selected(vehicle: CityVehicle)

var vehicles: Array[CityVehicle] = []
var selected_vehicle: CityVehicle

func register_vehicle(vehicle: CityVehicle) -> void:
	if vehicle == null or not is_instance_valid(vehicle):
		return
	if not vehicles.has(vehicle):
		vehicles.append(vehicle)
		fleet_changed.emit()

func rebuild_registry() -> void:
	vehicles.clear()
	for node in get_tree().get_nodes_in_group("drivable_vehicles"):
		if node is CityVehicle:
			vehicles.append(node)
	fleet_changed.emit()

func get_available_vehicles() -> Array[CityVehicle]:
	var result: Array[CityVehicle] = []
	for vehicle in vehicles:
		if is_instance_valid(vehicle) and vehicle.is_inside_tree() and vehicle.driver == null:
			result.append(vehicle)
	return result

func select_next(current: CityVehicle = null) -> CityVehicle:
	var available := get_available_vehicles()
	if available.is_empty():
		return null
	var index := available.find(current)
	selected_vehicle = available[(index + 1) % available.size()]
	vehicle_selected.emit(selected_vehicle)
	return selected_vehicle

func audit() -> Dictionary:
	var counts := {"car": 0, "motorcycle": 0, "truck": 0}
	var errors: Array[String] = []
	var seen: Dictionary = {}
	for vehicle in vehicles:
		if not is_instance_valid(vehicle):
			continue
		var kind := str(vehicle.get("vehicle_kind"))
		if not counts.has(kind):
			errors.append("Unknown vehicle kind: " + kind)
			continue
		counts[kind] += 1
		if seen.has(vehicle.get_instance_id()):
			errors.append("Duplicate vehicle registration: " + vehicle.name)
		seen[vehicle.get_instance_id()] = true
		if not vehicle.is_in_group("drivable_vehicles"):
			errors.append("Missing drivable_vehicles group: " + vehicle.name)
		if vehicle.driver != null and not is_instance_valid(vehicle.driver):
			errors.append("Invalid driver reference: " + vehicle.name)
	for kind in counts:
		if counts[kind] == 0:
			errors.append("No " + kind + " registered")
	return {"ok": errors.is_empty(), "counts": counts, "total": seen.size(), "errors": errors}
