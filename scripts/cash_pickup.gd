extends Area3D
class_name CityCashPickup

signal collected(amount: int)
@export var amount := 25
var spin_speed := 1.8

func _ready() -> void:
	var visual := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.48
	mesh.bottom_radius = 0.48
	mesh.height = 0.12
	visual.mesh = mesh
	visual.rotation_degrees.x = 90
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.72, 0.08)
	gold.metallic = 0.7
	gold.roughness = 0.25
	visual.material_override = gold
	add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.2
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	rotate_y(spin_speed * delta)

func _on_body_entered(body: Node3D) -> void:
	if body is CityPlayer or (body is CityVehicle and body.driver != null):
		collected.emit(amount)
		queue_free()
