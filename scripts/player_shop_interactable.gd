extends Node3D
class_name CityShopInteractable

var world: Node
var shop_name := "SHOP"

func get_interaction_prompt() -> String:
	return "BUY AT " + shop_name

func interact(_player: Node) -> void:
	if is_instance_valid(world) and world.has_method("_use_city_shop"):
		world.call("_use_city_shop")
