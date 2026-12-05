extends Node
class_name CityMissionManager

signal mission_updated(title: String, progress: String)
var mission_index := 0
var completed := false
var player: Node3D
var car: Node3D
var mission_titles := ["FIRST DRIVE: Get into your car", "CITY TOUR: Drive 250 metres", "DELIVERY: Reach the central plaza"]
var drive_distance := 0.0
var last_position := Vector3.ZERO

func _ready() -> void:
	last_position = Vector3.ZERO

func _process(_delta: float) -> void:
	if completed or player == null or car == null:
		return
	if mission_index == 0:
		if car.get("driver") == player:
			_advance()
	elif mission_index == 1:
		if car.get("driver") == player:
			drive_distance += car.global_position.distance_to(last_position)
			last_position = car.global_position
			if drive_distance >= 250.0:
				_advance()
	elif mission_index == 2:
		if car.global_position.distance_to(Vector3(0, car.global_position.y, -40)) < 8.0:
			completed = true
			mission_updated.emit("MISSION COMPLETE", "You finished the starter missions!")

func _advance() -> void:
	mission_index += 1
	if mission_index == 1:
		last_position = car.global_position
	mission_updated.emit(mission_titles[mission_index], "Follow the objective marker")
