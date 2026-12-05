extends Node
class_name CityMissionManager

signal mission_updated(title: String, progress: String)
signal reward_earned(amount: int)
signal progress_changed(index: int, is_complete: bool)

var mission_index := 0
var completed := false
var player: Node3D
var car: Node3D
var mission_titles := [
	"FIRST DRIVE: Get into your car",
	"CITY TOUR: Drive 250 metres",
	"PLAZA RUN: Reach the central plaza",
	"DOCK DELIVERY: Reach the waterfront",
	"NORTH CHECKPOINT: Reach the north district",
	"SOUTH ROAD: Reach the southern district",
	"EAST SIDE: Cross to the east district",
	"WEST END: Reach the west district",
	"WORKSHOP VISIT: Drive to the garage",
	"SAFE RETURN: Reach the safehouse"
]
var targets := [
	Vector3.ZERO, Vector3.ZERO, Vector3(0, 0, -40),
	Vector3(-80, 0, -80), Vector3(80, 0, 80),
	Vector3(0, 0, 120), Vector3(120, 0, 0),
	Vector3(-120, 0, 0), Vector3(0, 0, 40),
	Vector3(-40, 0, 40)
]
var drive_distance := 0.0
var last_position := Vector3.ZERO
var marker: MeshInstance3D

func _ready() -> void:
	marker = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.1
	mesh.bottom_radius = 1.1
	mesh.height = 0.18
	marker.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.95, 0.35)
	material.emission_enabled = true
	material.emission = Color(0.05, 0.8, 0.18)
	marker.material_override = material
	marker.position = targets[mini(mission_index, targets.size() - 1)] + Vector3.UP * 0.25
	add_child(marker)
	if completed:
		marker.visible = false
		mission_updated.emit("ALL MISSIONS COMPLETE", "You earned $250. City explorer!")
	else:
		mission_updated.emit(mission_titles[mission_index], _progress_text())
	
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
	elif mission_index >= 2:
		if car.get("driver") != player:
			return
		var target: Vector3 = targets[mission_index]
		if car.global_position.distance_to(target) < 11.0:
			if mission_index == targets.size() - 1:
				completed = true
				reward_earned.emit(300)
				if marker:
					marker.visible = false
				mission_updated.emit("CAMPAIGN COMPLETE", "All 10 city jobs finished. Bonus: $300!")
				progress_changed.emit(mission_index, true)
			else:
				_advance()

func _advance() -> void:
	mission_index += 1
	reward_earned.emit(100 + mission_index * 15)
	progress_changed.emit(mission_index, false)
	if mission_index == 1:
		last_position = car.global_position
	if mission_index < mission_titles.size():
		if marker and mission_index >= 2:
			marker.position = targets[mission_index] + Vector3.UP * 0.25
		var progress := "Drive 250 metres" if mission_index == 1 else "Reach the green route marker in your car"
		mission_updated.emit(mission_titles[mission_index], progress)

func _progress_text() -> String:
	if mission_index == 0:
		return "Enter the red car"
	if mission_index == 1:
		return "Drive 250 metres"
	return "Reach the green route marker in your car"
