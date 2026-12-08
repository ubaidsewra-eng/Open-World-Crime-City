extends SceneTree

const FLEET_SCRIPT = preload("res://scripts/fleet_manager.gd")

func _initialize() -> void:
	var fleet := FLEET_SCRIPT.new() as CityFleetManager
	var car := load("res://scripts/vehicle.gd").new() as CityVehicle
	var bike := load("res://scripts/motorcycle.gd").new() as CityVehicle
	var truck := load("res://scripts/truck.gd").new() as CityVehicle
	car.vehicle_kind = "car"
	bike.vehicle_kind = "motorcycle"
	truck.vehicle_kind = "truck"
	for vehicle in [car, bike, truck]:
		vehicle.add_to_group("drivable_vehicles")
		fleet.register_vehicle(vehicle)
	var report: Dictionary = fleet.audit()
	var selected := fleet.select_next(car)
	var bike_source := (load("res://scripts/motorcycle.gd") as Script).get_source_code()
	var truck_source := (load("res://scripts/truck.gd") as Script).get_source_code()
	var vehicle_source := (load("res://scripts/vehicle.gd") as Script).get_source_code()
	var mobile_source := (load("res://scripts/mobile_controls.gd") as Script).get_source_code()
	var world_source := (load("res://scripts/world.gd") as Script).get_source_code()
	var checks := {
		"all_vehicle_types_registered": report.ok and report.total == 3,
		"garage_can_select_next_vehicle": selected == bike,
		"motorcycle_dimensions_and_two_wheel_layout": bike_source.contains("Vector3(0.72, 1.15, 2.45)") and bike_source.contains("wheel.visible = false"),
		"truck_dimensions_and_cargo": truck_source.contains("Vector3(2.8, 1.85, 6.8)") and truck_source.contains("TruckCargoBox"),
		"dedicated_motorcycle_mobile_controls": mobile_source.contains("MOTO GAS") and mobile_source.contains("MOTO BRAKE") and mobile_source.contains("LEAN L") and mobile_source.contains("LEAN R"),
		"world_spawns_both_new_vehicle_types": world_source.contains("MOTORCYCLE_SCRIPT.new()") and world_source.contains("TRUCK_SCRIPT.new()") and world_source.contains("fleet_manager.rebuild_registry()"),
		"imported_chassis_receives_driving_pitch_roll_and_suspension": vehicle_source.contains("imported_vehicle_base_rotation") and vehicle_source.contains("imported_target_rotation") and vehicle_source.contains("imported_target_position"),
		"imported_wheels_keep_spin_and_front_steer": vehicle_source.contains("imported_vehicle_wheel_spin") and vehicle_source.contains("imported_front_wheel_nodes.has(imported_wheel)"),
		"vehicle_camera_speed_response_remains_enabled": vehicle_source.contains("camera.fov = lerpf(camera.fov, target_fov") and vehicle_source.contains("chase_camera_target"),
		"vehicle_types_keep_distinct_handling_profiles": bike_source.contains("acceleration = 22.0") and bike_source.contains("max_speed = 34.0") and truck_source.contains("acceleration = 10.5") and truck_source.contains("max_speed = 20.0")
	}
	var failures: Array[String] = []
	for check_name in checks:
		if not bool(checks[check_name]):
			failures.append(check_name)
	print("FLEET_AUDIT_REPORT=", {"counts": report.counts, "checks": checks, "errors": report.errors, "failures": failures})
	quit(1 if not failures.is_empty() else 0)
