extends SceneTree

const MAIN_SCENE = preload("res://scenes/main.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MAIN_SCENE.instantiate()
	root.call_deferred("add_child", world)
	await process_frame
	await process_frame
	await process_frame
	var fleet = world.get("vehicle_fleet")
	if fleet == null:
		_fail("World did not initialize the player vehicle fleet")
		return
	var cash := 100000
	if not fleet.owned_vehicle_ids.has("street_bike"):
		cash = fleet.purchase_vehicle("street_bike", cash)
	if not fleet.owned_vehicle_ids.has("heavy_truck"):
		cash = fleet.purchase_vehicle("heavy_truck", cash)
	if not is_instance_valid(fleet.active_vehicles.get("street_bike")):
		fleet.spawn_vehicle("street_bike", world, Vector3(12.0, 1.0, 12.0))
	if not is_instance_valid(fleet.active_vehicles.get("heavy_truck")):
		fleet.spawn_vehicle("heavy_truck", world, Vector3(24.0, 1.0, 12.0))
	await process_frame
	var bike = fleet.active_vehicles.get("street_bike")
	var truck = fleet.active_vehicles.get("heavy_truck")
	if not is_instance_valid(bike) or not bike is CityMotorcycle:
		_fail("World fleet failed to spawn the owned motorcycle")
		return
	if not is_instance_valid(truck) or not truck is CityVehicle:
		_fail("World fleet failed to spawn the owned truck")
		return
	if not truck.is_heavy_truck:
		_fail("Truck did not receive its dedicated heavy chassis profile")
		return
	var collision := truck.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision == null or not collision.shape is BoxShape3D:
		_fail("Heavy truck collision body is missing")
		return
	var dimensions: Vector3 = (collision.shape as BoxShape3D).size
	if dimensions.x < 2.5 or dimensions.y < 1.4 or dimensions.z < 5.5:
		_fail("Heavy truck collision dimensions are not larger than standard car dimensions")
		return
	if not bike.is_in_group("drivable_vehicles") or not truck.is_in_group("drivable_vehicles"):
		_fail("Motorcycle or truck is missing from the player interaction group")
		return
	bike.take_damage(27)
	if bike.health != 73:
		_fail("Motorcycle damage did not update health")
		return
	var save_data: Dictionary = fleet.get_save_data()
	if int(save_data.stored.street_bike.health) != 73:
		_fail("Live motorcycle condition was not included in fleet save data")
		return
	world.set("cash_total", cash)
	world.call("_save_game")
	print("VEHICLE WORLD INTEGRATION AUDIT PASSED")
	print("Verified: world fleet initialization, motorcycle spawn, heavy-truck spawn and dimensions, player interaction group, motorcycle damage and live fleet save snapshot.")
	world.queue_free()
	quit(0)

func _fail(message: String) -> void:
	push_error("VEHICLE WORLD INTEGRATION AUDIT FAILED: " + message)
	quit(1)
