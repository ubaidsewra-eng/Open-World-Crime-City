extends SceneTree

const FLEET_SCRIPT = preload("res://scripts/vehicle_fleet.gd")
const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var fleet = FLEET_SCRIPT.new()
	root.add_child(fleet)
	var cash := 100000
	cash = fleet.purchase_vehicle("street_bike", cash)
	cash = fleet.purchase_vehicle("heavy_truck", cash)
	var bike = fleet.spawn_vehicle("street_bike", root, Vector3.ZERO)
	var truck = fleet.spawn_vehicle("heavy_truck", root, Vector3(12.0, 0.0, 0.0))
	if not is_instance_valid(bike) or not bike is CityMotorcycle:
		_fail("Motorcycle could not spawn in the running scene tree")
		return
	if not is_instance_valid(truck) or not truck is CityVehicle:
		_fail("Truck could not spawn in the running scene tree")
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
	var player: CityPlayer = PLAYER_SCRIPT.new()
	root.add_child(player)
	player.vehicle = bike
	bike.enter_vehicle(player)
	if bike.driver != player or player.active:
		_fail("Motorcycle player mounting did not activate vehicle mode")
		return
	Input.action_press("move_forward")
	bike._physics_process(1.0 / 60.0)
	Input.action_release("move_forward")
	if bike.current_speed <= 0.1:
		_fail("Motorcycle throttle did not accelerate")
		return
	bike.take_damage(27)
	if bike.health != 73:
		_fail("Motorcycle damage did not update health")
		return
	bike.exit_vehicle()
	if bike.driver != null or not player.active:
		_fail("Motorcycle exit did not restore player control")
		return
	player.vehicle = truck
	truck.enter_vehicle(player)
	if truck.driver != player or player.active:
		_fail("Heavy truck player mounting did not activate vehicle mode")
		return
	Input.action_press("move_forward")
	truck._physics_process(1.0 / 60.0)
	Input.action_release("move_forward")
	if truck.current_speed <= 0.1:
		_fail("Heavy truck throttle did not accelerate")
		return
	var save_data: Dictionary = fleet.get_save_data()
	if int(save_data.stored.street_bike.health) != 73:
		_fail("Live motorcycle condition was not included in fleet save data")
		return
	print("VEHICLE PHYSICS INTEGRATION AUDIT PASSED")
	print("Verified: motorcycle/truck spawn, truck dimensions, player mount/exit, throttle response, motorcycle damage and live fleet save snapshot.")
	quit(0)

func _fail(message: String) -> void:
	push_error("VEHICLE PHYSICS INTEGRATION AUDIT FAILED: " + message)
	quit(1)
