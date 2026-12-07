extends SceneTree

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle.gd")
const MISSION_SCRIPT = preload("res://scripts/missions.gd")

class AuditWorld:
	extends Node
	var wanted_level := 0
	var cash_total := 0

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var player = PLAYER_SCRIPT.new()
	root.add_child(player)
	var vehicle = VEHICLE_SCRIPT.new()
	root.add_child(vehicle)
	var world = AuditWorld.new()
	root.add_child(world)

	var missions = MISSION_SCRIPT.new()
	missions.player = player
	missions.car = vehicle
	missions.world = world
	root.add_child(missions)

	# Damage and consume every tracked resource after the initial checkpoint.
	player.health = 23
	player.stamina = 7.0
	player.ammo = 2
	player.weapon_index = 1
	player.weapon_ammo[1] = 3
	player.weapon_reserve[1] = 0
	vehicle.health = 17
	vehicle.fuel = 4.0
	vehicle.nitro = 1.0
	vehicle.tyre_condition = 9.0
	vehicle.engine_temperature = 118.0
	vehicle.overheating = true
	world.wanted_level = 4

	missions.failed = true
	missions.retry_current_mission()

	_expect(int(player.health) == 100, "Player health was not restored")
	_expect(is_equal_approx(float(player.stamina), 100.0), "Player stamina was not restored")
	_expect(int(player.ammo) == 12, "Active weapon ammo was not restored")
	_expect(int(player.weapon_index) == 0, "Active weapon selection was not restored")
	_expect(int(player.weapon_ammo[1]) == 60, "Weapon magazine inventory was not restored")
	_expect(int(player.weapon_reserve[1]) == 180, "Weapon reserve inventory was not restored")
	_expect(int(vehicle.health) == 100, "Vehicle health was not restored")
	_expect(is_equal_approx(float(vehicle.fuel), 100.0), "Vehicle fuel was not restored")
	_expect(is_equal_approx(float(vehicle.nitro), 100.0), "Vehicle nitro was not restored")
	_expect(is_equal_approx(float(vehicle.tyre_condition), 100.0), "Tyre condition was not restored")
	_expect(is_equal_approx(float(vehicle.engine_temperature), 35.0), "Engine temperature was not restored")
	_expect(not bool(vehicle.overheating), "Vehicle overheating state was not cleared")
	_expect(int(world.wanted_level) == 0, "Wanted level was not restored")

	print("MISSION CHECKPOINT AUDIT PASSED")
	print("Verified: player resources, weapon inventory, vehicle condition, and wanted level.")
	quit(0)

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("MISSION CHECKPOINT AUDIT FAILED: " + message)
	quit(1)
