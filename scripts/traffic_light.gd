extends Node3D
class_name CityTrafficLight

@export var cycle_length := 14.0
@export var green_length := 8.0
@export var phase_offset := 0.0
@export var direction_axis := Vector3.FORWARD
var elapsed := 0.0
var traffic_go := true
var red_lamp: MeshInstance3D
var amber_lamp: MeshInstance3D
var green_lamp: MeshInstance3D
var housing: MeshInstance3D

func _ready() -> void:
	add_to_group("city_traffic_lights")
	elapsed = phase_offset
	var pole := MeshInstance3D.new()
	var pole_mesh := BoxMesh.new()
	pole_mesh.size = Vector3(0.16, 4.8, 0.16)
	pole.mesh = pole_mesh
	pole.position = Vector3(3.7, 2.4, 0)
	pole.material_override = _mat(Color(0.12, 0.14, 0.16))
	add_child(pole)
	housing = MeshInstance3D.new()
	var case_mesh := BoxMesh.new()
	case_mesh.size = Vector3(0.65, 1.65, 0.42)
	housing.mesh = case_mesh
	housing.position = Vector3(3.7, 4.55, 0)
	housing.material_override = _mat(Color(0.035, 0.04, 0.045))
	add_child(housing)
	red_lamp = _lamp(Color(1.0, 0.025, 0.015), Vector3(3.7, 5.05, -0.23))
	amber_lamp = _lamp(Color(1.0, 0.55, 0.015), Vector3(3.7, 4.55, -0.23))
	green_lamp = _lamp(Color(0.02, 1.0, 0.12), Vector3(3.7, 4.05, -0.23))
	_update_lights()

func _process(delta: float) -> void:
	elapsed = fposmod(elapsed + delta, cycle_length)
	_update_lights()

func _update_lights() -> void:
	var phase := fposmod(elapsed, cycle_length)
	traffic_go = phase < green_length
	if red_lamp:
		red_lamp.visible = phase >= green_length + 2.0
		amber_lamp.visible = phase >= green_length and phase < green_length + 2.0
		green_lamp.visible = phase < green_length

func _lamp(color: Color, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.17
	mesh.height = 0.34
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color, true)
	add_child(node)
	return node

func _mat(color: Color, glowing := false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if glowing:
		material.emission_enabled = true
		material.emission = color
	return material
