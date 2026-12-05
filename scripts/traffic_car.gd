extends Node3D
class_name CityTrafficCar

@export var speed := 7.0
@export var travel_axis := Vector3.FORWARD
@export var travel_limit := 105.0
var start_position := Vector3.ZERO

func _ready() -> void:
	add_to_group("city_traffic")
	start_position = position
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.8, 0.8, 3.5)
	body.mesh = mesh
	body.position.y = 0.65
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.12, 0.55, 0.72)
	paint.metallic = 0.35
	body.material_override = paint
	add_child(body)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(1.4, 0.55, 1.7)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 1.25, -0.1)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.06, 0.12, 0.16)
	roof.material_override = glass
	add_child(roof)

func _process(delta: float) -> void:
	var safe_speed := speed
	var forward := travel_axis.normalized()
	for other in get_tree().get_nodes_in_group("city_traffic"):
		if other == self:
			continue
		var offset: Vector3 = other.global_position - global_position
		var ahead := offset.dot(forward)
		if ahead > 0.0 and ahead < 8.0 and absf(offset.cross(forward).y) < 2.8:
			safe_speed = minf(safe_speed, speed * clampf(ahead / 8.0, 0.25, 1.0))
	position += forward * safe_speed * delta
	if position.distance_to(start_position) > travel_limit:
		position = start_position
