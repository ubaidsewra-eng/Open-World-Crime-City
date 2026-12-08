extends Node3D

var world: Node
var building_id := ""

func get_interaction_prompt() -> String:
	return "USE GARAGE SERVICES" if building_id == "GARAGE" else "ENTER " + building_id

func interact(_player: Node) -> void:
	if is_instance_valid(world) and world.has_method("_enter_city_building"):
		world.call("_enter_city_building", building_id)
