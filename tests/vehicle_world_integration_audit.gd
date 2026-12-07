extends SceneTree

const FLEET_SCRIPT = preload("res://scripts/vehicle_fleet.gd")
const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await process_frame
	print("VEHICLE AUDIT STAGE 1")
	var test_world := Node3D.new()
	test_world.name = "VehiclePhysicsIntegrationWorld"
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(120.0, 1.0, 120.0)
	floor_shape.shape = floor_box
	floor_body.position.y = -0.5
	floor_body.add_child(floor_shape)
	test_world.add_child(floor_body)
	print("VEHICLE AUDIT STAGE 2")
	var fleet = FLEET_SCRIPT.new()
	test_world.add_child(fleet)
	print("VEHICLE AUDIT STAGE 3")
	var cash := 100000
	cash = fleet.purchase_vehicle("street_bike", cash)
	cash = fleet.purchase_vehicle("heavy_truck", cash)
	var bike = fleet.spawn_vehicle("street_bike", test_world, Vector3(0.0, 0.1, 0.0))
	print("VEHICLE AUDIT STAGE 4")
	var truck = fleet.spawn_vehicle("heavy_truck", test_world, Vector3(12.0, 0.1, 0.0))
	print("VEHICLE AUDIT STAGE 5")
	root.call_deferred("add_child", test_world)
	await process_frame
	await process_frame
	print("VEHICLE AUDIT STAGE 6")
	if not is_instance_valid(bike) or not bike is CityMotorcycle:
		_fail("Motorcycle could not spawn in the physics test world")
		return
	if not is_instance_valid(truck) or not truck is CityVehicle:
		_fail("Truck could not spawn in the physics test world")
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
	print("VEHICLE AUDIT STAGE 7")
	var player: CityPlayer = PLAYER_SCRIPT.new()
	test_world.add_child(player)
	print("VEHICLE AUDIT STAGE 8")
	await process_frame
	player.vehicle = bike
	bike.enter_vehicle(player)
	Input.action_press("move_forward")
	for _frame in range(8):
		await physics_frame
	Input.action_release("move_forward")
	if bike.driver != player or bike.current_speed <= 0.1:
		_fail("Motorcycle player mounting or throttle physics failed")
		return
	bike.take_damage(27)
	if bike.health != 73:
		_fail("Motorcycle damage did not update health")
		return
	bike.exit_vehicle()
	player.vehicle = truck
	truck.enter_vehicle(player)
	Input.action_press("move_forward")
	for _frame in range(8):
		await physics_frame
	Input.action_release("move_forward")
	if truck.driver != player or truck.current_speed <= 0.1:
		_fail("Heavy truck player mounting or throttle physics failed")
		return
	var save_data: Dictionary = fleet.get_save_data()
	if int(save_data.stored.street_bike.health) != 73:
		_fail("Live motorcycle condition was not included in fleet save data")
		return
	print("VEHICLE PHYSICS INTEGRATION AUDIT PASSED")
	print("Verified: motorcycle/truck spawn, heavy chassis dimensions, player mounting, throttle physics, motorcycle damage and live fleet save snapshot.")
	test_world.queue_free()
	quit(0)

func _fail(message: String) -> void:
	push_error("VEHICLE PHYSICS INTEGRATION AUDIT FAILED: " + message)
	quit(1)
