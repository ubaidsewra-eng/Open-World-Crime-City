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
var mission_index := 0
var completed := false
var player: Node3D
var car: Node3D
var mission_titles: Array[String] = []
var targets: Array[Vector3] = []
var drive_distance := 0.0
var last_position := Vector3.ZERO
var marker: MeshInstance3D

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
		mission_updated.emit("CAMPAIGN COMPLETE", "All 120 story missions finished. The city is yours.")
	else:
		mission_index = clampi(mission_index, 0, CAMPAIGN_LENGTH - 1)
		marker.position = targets[mission_index] + Vector3.UP * 0.25
		mission_updated.emit(mission_titles[mission_index], _progress_text())

func _build_campaign() -> void:
	var route := [
		Vector3(0, 0, -40), Vector3(-80, 0, -80), Vector3(180, 0, -220),
		Vector3(-220, 0, -220), Vector3(-220, 0, 180), Vector3(180, 0, 180),
		Vector3(220, 0, 220), Vector3(220, 0, 20), Vector3(-220, 0, 20),
		Vector3(0, 0, 40), Vector3(400, 0, -400), Vector3(-400, 0, -400),
		Vector3(-400, 0, 400), Vector3(400, 0, 400), Vector3(560, 0, 0),
		Vector3(0, 0, -560), Vector3(-560, 0, 0), Vector3(0, 0, 560)
	]
	for i in range(CAMPAIGN_LENGTH):
		var chapter := mini(i / 12, CHAPTERS.size() - 1)
		var chapter_mission := (i % 12) + 1
		var point: Vector3 = route[(i * 7 + chapter * 3) % route.size()]
		if i >= 18:
			var ring := 120.0 + float((i * 83) % 430)
			var angle := float(i) * 2.399963
			point = Vector3(cos(angle) * ring, 0, sin(angle) * ring)
		targets.append(point)
		var mission_kind: String = ["RECON", "GETAWAY", "DELIVERY", "CHASE", "CREW JOB", "HEIST SETUP"][i % 6]
		mission_titles.append("%02d. %s %02d — %s" % [i + 1, CHAPTERS[chapter], chapter_mission, mission_kind])

func _process(delta: float) -> void:
	if completed or player == null or car == null:
		return
	if marker:
		marker.rotate_y(delta * 1.8)
	if mission_index == 0:
		if car.get("driver") == player:
			_advance()
	elif mission_index == 1:
		if car.get("driver") == player:
			drive_distance += car.global_position.distance_to(last_position)
			last_position = car.global_position
			if drive_distance >= 250.0:
				_advance()
		else:
			last_position = car.global_position
	else:
		if car.get("driver") != player:
			return
		if car.global_position.distance_to(targets[mission_index]) < 12.0:
			_advance()

func _advance() -> void:
	mission_index += 1
	reward_earned.emit(150 + mission_index * 35)
	if mission_index == 1:
		last_position = car.global_position
	progress_changed.emit(mission_index, false)
	if mission_index >= CAMPAIGN_LENGTH:
		completed = true
		if marker:
			marker.visible = false
		reward_earned.emit(25000)
		mission_updated.emit("CAMPAIGN COMPLETE", "All 120 story missions finished. Final empire bonus: $25,000!")
		progress_changed.emit(CAMPAIGN_LENGTH - 1, true)
		return
	marker.position = targets[mission_index] + Vector3.UP * 0.25
	var progress := "Enter the red car" if mission_index == 0 else ("Drive 250 metres" if mission_index == 1 else "Drive to the green mission marker")
	mission_updated.emit(mission_titles[mission_index], progress)

func _progress_text() -> String:
	if mission_index == 0:
		return "Enter the red car"
	if mission_index == 1:
		return "Drive 250 metres"
	return "Drive to the green mission marker"
