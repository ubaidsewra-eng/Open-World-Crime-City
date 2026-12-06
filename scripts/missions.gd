extends Node
class_name CityMissionManager

signal mission_updated(title: String, progress: String)
signal reward_earned(amount: int)
signal progress_changed(index: int, is_complete: bool)

const CAMPAIGN_LENGTH := 120
const CHAPTERS := [
	"THE FIRST SPARK", "DOCKSIDE DEBTS", "NORTHSIDE PRESSURE",
	"THE INDUSTRIAL WAR", "AIRPORT NIGHTFALL", "THE WATERFRONT JOBS",
	"STADIUM SHADOWS", "UNIVERSITY CONNECTION", "THE CITY UNDER FIRE",
	"THE LAST EMPIRE"
]
const MISSION_NAMES := [
	"An Unwelcome Introduction", "A Favour With Interest", "The Long Way Home",
	"Loose Ends", "No Witnesses", "A Dangerous Delivery",
	"Old Friends, New Problems", "The Missing Ledger", "A Quiet Extraction",
	"Pressure Point", "The Last Safe Route", "A New Arrangement"
]
const MISSION_TYPES := ["ENTER_CAR", "DRIVE_DISTANCE", "DRIVE_TO", "ESCAPE_POLICE", "ON_FOOT", "COLLECT_CASH"]

var mission_index := 0
var completed := false
var player: Node3D
var car: Node3D
var world: Node
var mission_titles: Array[String] = []
var targets: Array[Vector3] = []
var drive_distance := 0.0
var last_position := Vector3.ZERO
var marker: MeshInstance3D
var police_was_active := false
var cash_at_start := 0

func _ready() -> void:
	_build_campaign()
	marker = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.5
	mesh.bottom_radius = 1.5
	mesh.height = 0.2
	marker.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.95, 0.35)
	material.emission_enabled = true
	material.emission = Color(0.05, 0.8, 0.18)
	marker.material_override = material
	add_child(marker)
	if completed:
		marker.visible = false
		mission_updated.emit("CAMPAIGN COMPLETE", "All 120 original story missions finished. The city is yours.")
	else:
		mission_index = clampi(mission_index, 0, CAMPAIGN_LENGTH - 1)
		marker.position = targets[mission_index] + Vector3.UP * 0.25
		_reset_objective_tracking()
		mission_updated.emit(mission_titles[mission_index], _progress_text())

func _build_campaign() -> void:
	var outer_targets := [
		Vector3(-82,0,-1230), Vector3(82,0,-1270), Vector3(1060,0,-1150), Vector3(1175,0,-1050),
		Vector3(1190,0,-70), Vector3(1310,0,70), Vector3(1050,0,1110), Vector3(1180,0,1180),
		Vector3(-75,0,1200), Vector3(80,0,1300), Vector3(-1150,0,1050), Vector3(-1050,0,1180),
		Vector3(-1300,0,-70), Vector3(-1190,0,75), Vector3(-1190,0,-1180), Vector3(-1040,0,-1080)
	]
	var city_route := [
		Vector3(0,0,-40), Vector3(-80,0,-80), Vector3(180,0,-220), Vector3(-220,0,-220),
		Vector3(-220,0,180), Vector3(180,0,180), Vector3(220,0,220), Vector3(220,0,20),
		Vector3(-220,0,20), Vector3(0,0,40), Vector3(400,0,-400), Vector3(-400,0,-400),
		Vector3(-400,0,400), Vector3(400,0,400), Vector3(560,0,0), Vector3(0,0,-560)
	]
	for i in range(CAMPAIGN_LENGTH):
		var chapter := mini(i / 12, CHAPTERS.size() - 1)
		var chapter_mission := i % 12
		var point: Vector3
		if i < 18:
			point = city_route[(i * 7 + chapter * 3) % city_route.size()]
		elif i % 3 == 0:
			point = outer_targets[(i / 3) % outer_targets.size()]
		else:
			var ring := 120.0 + float((i * 83) % 430)
			var angle := float(i) * 2.399963
			point = Vector3(cos(angle) * ring, 0, sin(angle) * ring)
		targets.append(point)
		mission_titles.append("%02d. %s — %s" % [i + 1, CHAPTERS[chapter], MISSION_NAMES[chapter_mission]])

func _objective_type() -> String:
	return MISSION_TYPES[mission_index % MISSION_TYPES.size()]

func _process(delta: float) -> void:
	if completed or player == null or car == null:
		return
	if marker:
		marker.rotate_y(delta * 1.8)
	match _objective_type():
		"ENTER_CAR":
			if car.get("driver") == player:
				_advance()
		"DRIVE_DISTANCE":
			if car.get("driver") == player:
				drive_distance += car.global_position.distance_to(last_position)
				last_position = car.global_position
				if drive_distance >= 250.0:
					_advance()
			else:
				last_position = car.global_position
		"DRIVE_TO":
			if car.get("driver") == player and car.global_position.distance_to(targets[mission_index]) < 12.0:
				_advance()
		"ESCAPE_POLICE":
			var current_wanted := int(world.get("wanted_level")) if world else 0
			if current_wanted > 0:
				police_was_active = true
			elif police_was_active:
				_advance()
		"ON_FOOT":
			if car.get("driver") != player and player.global_position.distance_to(targets[mission_index]) < 10.0:
				_advance()
		"COLLECT_CASH":
			var current_cash := int(world.get("cash_total")) if world else cash_at_start
			if current_cash >= cash_at_start + 100:
				_advance()

func _reset_objective_tracking() -> void:
	drive_distance = 0.0
	last_position = car.global_position if car else Vector3.ZERO
	police_was_active = false
	cash_at_start = int(world.get("cash_total")) if world else 0

func _advance() -> void:
	mission_index += 1
	reward_earned.emit(150 + mission_index * 35)
	if mission_index >= CAMPAIGN_LENGTH:
		completed = true
		if marker:
			marker.visible = false
		reward_earned.emit(25000)
		mission_updated.emit("CAMPAIGN COMPLETE", "All 120 original story missions finished. Final empire bonus: $25,000!")
		progress_changed.emit(CAMPAIGN_LENGTH - 1, true)
		return
	_reset_objective_tracking()
	marker.position = targets[mission_index] + Vector3.UP * 0.25
	progress_changed.emit(mission_index, false)
	mission_updated.emit(mission_titles[mission_index], _progress_text())

func _progress_text() -> String:
	match _objective_type():
		"ENTER_CAR":
			return "Enter your red car"
		"DRIVE_DISTANCE":
			return "Drive 250 metres in your car"
		"DRIVE_TO":
			return "Drive to the green mission marker"
		"ESCAPE_POLICE":
			return "Press F to trigger a police chase, then escape"
		"ON_FOOT":
			return "Leave the car and reach the green marker on foot"
		"COLLECT_CASH":
			return "Collect $100 in cash"
	return "Follow the mission marker"
