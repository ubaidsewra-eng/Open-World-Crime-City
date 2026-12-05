extends Area3D
class_name CityHiddenPackage

signal collected(package_id: int, reward: int)

@export var package_id := 0
@export var reward := 150
var spin_speed := 1.4
var base_height := 0.0
var elapsed := 0.0
var taken := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.5
	shape.shape = sphere
	add_child(shape)
	var box := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.8, 0.8, 0.8)
	box.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.72, 0.12)
	mat.metallic = 0.65
	mat.emission_enabled = true
	mat.emission = Color(0.5, 0.24, 0.01)
	box.material_override = mat
	add_child(box)
	base_height = position.y
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if taken:
		return
	elapsed += delta
	rotation.y += spin_speed * delta
	position.y = base_height + 0.25 + sin(elapsed * 2.4) * 0.18

func _on_body_entered(body: Node3D) -> void:
	if taken or not body.is_in_group("city_player"):
		return
	taken = true
	collected.emit(package_id, reward)
	queue_free()
