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
var last_known_position := Vector3.ZERO
var radio_sequence := 0

signal radio_message(message: String)

func configure(world_node: Node3D, patrol_officer: CityPolice) -> void:
	world = world_node
	officer = patrol_officer
	if officer and not officer.suspect_lost.is_connected(_on_suspect_lost):
		officer.suspect_lost.connect(_on_suspect_lost)

func raise_wanted(level: int, chase_target: Node3D) -> void:
	if world == null or chase_target == null:
		return
	wanted_level = clampi(level, 1, 5)
	target = chase_target
	dispatch_cooldown = 0.0
	last_dispatch_position = target.global_position
	last_known_position = target.global_position
	_emit_radio("DISPATCH: %d-STAR RESPONSE AUTHORIZED" % wanted_level)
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
		last_known_position = target.global_position
		dispatch_cooldown = 8.0
		_emit_radio("UNITS: UPDATE PURSUIT ROUTE")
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
			unit.set("search_mode", false)
			unit.set("wanted_level", wanted_level)
			unit.set("response_slot", index)

func _update_air_response() -> void:
	if wanted_level >= 3:
		if helicopter == null or not is_instance_valid(helicopter):
			helicopter = HELICOPTER_SCRIPT.new() as Node3D
			world.add_child(helicopter)
		helicopter.set("target", target)
		helicopter.set("searching", false)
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
		barrier.position = target.global_position + forward * distance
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


func _on_suspect_lost(position: Vector3) -> void:
	last_known_position = position
	_emit_radio("DISPATCH: VISUAL LOST — SEARCH LAST KNOWN POSITION")
	for unit in response_units:
		if is_instance_valid(unit):
			unit.set("target", null)
			unit.set("search_position", position)
			unit.set("search_mode", true)
	if helicopter and is_instance_valid(helicopter):
		helicopter.set("target", null)
		helicopter.set("search_position", position)
		helicopter.set("searching", true)

func reacquire_target(new_target: Node3D) -> void:
	if new_target == null or not is_instance_valid(new_target):
		return
	target = new_target
	last_known_position = new_target.global_position
	if officer and is_instance_valid(officer):
		officer.target = new_target
	_update_response_units()
	_update_air_response()
	_emit_radio("DISPATCH: SUSPECT VISUAL REACQUIRED")

func escalate(level: int) -> void:
	if target == null or not is_instance_valid(target):
		return
	var next_level := clampi(level, wanted_level, 5)
	if next_level == wanted_level:
		return
	wanted_level = next_level
	_dispatch_units()
	_update_response_units()
	_update_air_response()
	if wanted_level >= 4:
		_deploy_roadblocks()
	_emit_radio("DISPATCH: ESCALATING TO %d-STAR RESPONSE" % wanted_level)

func _emit_radio(message: String) -> void:
	radio_sequence += 1
	radio_message.emit(message)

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
