extends Node
class_name CityPoliceDispatch

const POLICE_VEHICLE_SCRIPT = preload("res://scripts/police_vehicle.gd")
const ROADBLOCK_SCRIPT = preload("res://scripts/police_roadblock.gd")
const HELICOPTER_SCRIPT = preload("res://scripts/police_helicopter.gd")

var world: Node3D
var officer: CityPolice
var target: Node3D
var wanted_level := 0
var response_units: Array[Node3D] = []
var roadblocks: Array[Node3D] = []
var helicopter: Node3D
var dispatch_cooldown := 0.0
var last_dispatch_position := Vector3.ZERO

func configure(world_node: Node3D, patrol_officer: CityPolice) -> void:
	world = world_node
	officer = patrol_officer

func raise_wanted(level: int, chase_target: Node3D) -> void:
	if world == null or chase_target == null:
		return
	wanted_level = clampi(level, 1, 5)
	target = chase_target
	dispatch_cooldown = 0.0
	last_dispatch_position = target.global_position
	if officer and is_instance_valid(officer):
		officer.speed = 10.5 + float(wanted_level) * 1.2
		officer.target = target
	_dispatch_units()
	_update_response_units()
	_update_air_response()
	if wanted_level >= 4:
		_deploy_roadblocks()

func _process(delta: float) -> void:
	dispatch_cooldown = maxf(0.0, dispatch_cooldown - delta)
	if target == null or not is_instance_valid(target):
		return
	if target.global_position.distance_to(last_dispatch_position) > 35.0 and dispatch_cooldown <= 0.0:
		last_dispatch_position = target.global_position
		dispatch_cooldown = 8.0
		_update_response_units()
		if helicopter and is_instance_valid(helicopter):
			helicopter.set("target", target)

func _dispatch_units() -> void:
	response_units = response_units.filter(func(unit: Node3D) -> bool: return is_instance_valid(unit))
	var required := clampi(wanted_level, 1, 5)
	while response_units.size() < required:
		var unit := POLICE_VEHICLE_SCRIPT.new() as CityPoliceVehicle
		var slot := response_units.size()
		var side := -1.0 if slot % 2 == 0 else 1.0
		unit.position = target.global_position + Vector3(side * (5.0 + float(slot / 2) * 3.0), 0.8, 16.0 + float(slot) * 5.0)
		world.add_child(unit)
		response_units.append(unit)
	while response_units.size() > required:
		var unit: Node3D = response_units.pop_back()
		if is_instance_valid(unit):
			unit.queue_free()

func _update_response_units() -> void:
	for index in range(response_units.size()):
		var unit: Node3D = response_units[index]
		if is_instance_valid(unit):
			unit.set("target", target)
			unit.set("wanted_level", wanted_level)
			unit.set("response_slot", index)

func _update_air_response() -> void:
	if wanted_level >= 3:
		if helicopter == null or not is_instance_valid(helicopter):
			helicopter = HELICOPTER_SCRIPT.new() as Node3D
			world.add_child(helicopter)
		helicopter.set("target", target)
		helicopter.set("wanted_level", wanted_level)
	elif helicopter and is_instance_valid(helicopter):
		helicopter.queue_free()
		helicopter = null

func _deploy_roadblocks() -> void:
	if not roadblocks.is_empty() or target == null:
		return
	var forward := -target.global_transform.basis.z
	var right := target.global_transform.basis.x
	var count := 1 if wanted_level < 5 else 2
	for index in range(count):
		var barrier := ROADBLOCK_SCRIPT.new() as CityPoliceRoadblock
		var distance := 48.0 + float(index) * 34.0
		barrier.position = target.global_position + forward * distance + right * (7.0 if index == 0 else -7.0)
		barrier.rotation.y = target.rotation.y
		world.add_child(barrier)
		roadblocks.append(barrier)

func update_target(new_target: Node3D) -> void:
	if new_target == null:
		return
	target = new_target
	if officer and is_instance_valid(officer):
		officer.target = target
	_update_response_units()
	_update_air_response()

func clear_response(search_position: Vector3 = Vector3.ZERO) -> void:
	if officer and is_instance_valid(officer):
		officer.begin_search(search_position)
		officer.target = null
	for unit in response_units:
		if is_instance_valid(unit):
			unit.queue_free()
	for barrier in roadblocks:
		if is_instance_valid(barrier):
			barrier.queue_free()
	if helicopter and is_instance_valid(helicopter):
		helicopter.queue_free()
	response_units.clear()
	roadblocks.clear()
	helicopter = null
	target = null
	wanted_level = 0
	dispatch_cooldown = 0.0
