extends SceneTree

const BIKE_SCRIPT = preload("res://scripts/motorcycle.gd")
const TRUCK_SCRIPT = preload("res://scripts/truck.gd")
const FLEET_SCRIPT = preload("res://scripts/fleet_manager.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var fleet := FLEET_SCRIPT.new()
	root.add_child(fleet)
	var car := load("res://scripts/vehicle.gd").new() as CityVehicle
	var bike := BIKE_SCRIPT.new() as CityVehicle
	var truck := TRUCK_SCRIPT.new() as CityVehicle
	root.add_child(car)
	root.add_child(bike)
	root.add_child(truck)
	await process_frame
	fleet.register_vehicle(car)
	fleet.register_vehicle(bike)
	fleet.register_vehicle(truck)
	var report: Dictionary = fleet.audit()
	var bike_shape := bike.get_node("CollisionShape3D").shape as BoxShape3D
	var truck_shape := truck.get_node("CollisionShape3D").shape as BoxShape3D
	var checks := {
		"all_vehicle_types_registered": report.ok,
		"motorcycle_is_narrower_than_car": bike_shape.size.x < 2.0,
		"truck_is_wider_than_car": truck_shape.size.x > 2.0,
		"truck_is_longer_than_car": truck_shape.size.z > 4.0,
		"motorcycle_has_two_visible_wheels": bike.wheel_nodes.filter(func(w): return w.visible).size() == 2,
		"all_are_drivable": car.is_in_group("drivable_vehicles") and bike.is_in_group("drivable_vehicles") and truck.is_in_group("drivable_vehicles")
	}
	var failures: Array[String] = []
	for check_name in checks:
		if not bool(checks[check_name]):
			failures.append(check_name)
	print("FLEET_AUDIT_REPORT=", {"counts": report.counts, "checks": checks, "errors": report.errors, "failures": failures})
	quit(1 if not failures.is_empty() else 0)
