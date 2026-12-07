extends SceneTree

const CATALOG = preload("res://scripts/vehicle_catalog.gd")
const FLEET = preload("res://scripts/vehicle_fleet.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if CATALOG.get_vehicle_ids().size() != 7:
		_fail("Vehicle catalog should expose seven distinct vehicle presets")
		return
	var fleet = FLEET.new()
	root.add_child(fleet)
	var cash := 100000
	cash = fleet.purchase_vehicle("street_bike", cash)
	cash = fleet.purchase_vehicle("heavy_truck", cash)
	if fleet.owned_vehicle_ids.size() != 2:
		_fail("Vehicle purchases were not recorded")
		return
	var bike = fleet.spawn_vehicle("street_bike", root, Vector3.ZERO)
	var truck = fleet.spawn_vehicle("heavy_truck", root, Vector3(12, 0, 0))
	if bike == null or truck == null:
		_fail("Owned motorcycle and truck could not be spawned")
		return
	if not truck.is_heavy_truck or truck.max_speed > 18.0 or truck.acceleration > 11.0:
		_fail("Heavy truck handling profile was not applied")
		return
	var truck_collision := truck.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if truck_collision == null or not truck_collision.shape is BoxShape3D:
		_fail("Heavy truck collision shape was not created")
		return
	var truck_dimensions: Vector3 = (truck_collision.shape as BoxShape3D).size
	if truck_dimensions.x < 2.5 or truck_dimensions.y < 1.4 or truck_dimensions.z < 5.5:
		_fail("Heavy truck chassis dimensions are too small")
		return
	var test_player: CityPlayer = preload("res://scripts/player.gd").new()
	bike.enter_vehicle(test_player)
	if bike.driver != test_player or test_player.active:
		_fail("Motorcycle mount interaction failed")
		return
	bike.exit_vehicle()
	truck.enter_vehicle(test_player)
	if truck.driver != test_player or test_player.active:
		_fail("Truck mount interaction failed")
		return
	truck.exit_vehicle()
	if not bike.is_in_group("drivable_vehicles") or not truck.is_in_group("drivable_vehicles"):
		_fail("Spawned vehicles did not join the existing player interaction group")
		return
	bike.take_damage(35)
	if int(bike.get("health")) != 65:
		_fail("Motorcycle damage did not reduce health")
		return
	if not fleet.store_vehicle("street_bike"):
		_fail("Unoccupied motorcycle could not be stored")
		return
	var save_data: Dictionary = fleet.get_save_data()
	var restored = FLEET.new()
	root.add_child(restored)
	restored.restore_save_data(save_data)
	if restored.owned_vehicle_ids.size() != 2:
		_fail("Owned fleet did not survive save restoration")
		return
	if int(restored.stored_vehicle_data["street_bike"].health) != 65:
		_fail("Stored motorcycle damage state was not persisted")
		return
	var after_repair := restored.repair_vehicle("street_bike", 1000)
	if after_repair != 850 or int(restored.stored_vehicle_data["street_bike"].health) != 100:
		_fail("Garage repair did not restore vehicle condition or charge correctly")
		return
	print("VEHICLE FLEET AUDIT PASSED")
	print("Verified: catalog, purchase, motorcycle/truck spawn, player interaction group, damage, storage, save restore and repair.")
	quit(0)

func _fail(message: String) -> void:
	push_error("VEHICLE FLEET AUDIT FAILED: " + message)
	quit(1)
