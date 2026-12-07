extends "res://scripts/vehicle.gd"
class_name CityTruck

func _ready() -> void:
	vehicle_kind = "truck"
	vehicle_label = "HEAVY DELIVERY TRUCK"
	super._ready()
	acceleration = 10.5
	max_speed = 20.0
	steering_speed = 1.15
	steering_response = 4.8
	lateral_grip = 7.2
	brake_strength = 42.0
	stock_max_speed = max_speed
	if imported_vehicle_model:
		# The imported model already supplies body, wheels and collision bounds.
		return
	var collider := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collider and collider.shape is BoxShape3D:
		(collider.shape as BoxShape3D).size = Vector3(2.8, 1.85, 6.8)
	if body_visual and body_visual.mesh is BoxMesh:
		(body_visual.mesh as BoxMesh).size = Vector3(2.65, 1.25, 6.45)
	if cabin_visual and cabin_visual.mesh is BoxMesh:
		(cabin_visual.mesh as BoxMesh).size = Vector3(2.25, 1.0, 2.0)
		cabin_visual.position = Vector3(0, 1.45, -1.75)
	for i in range(wheel_nodes.size()):
		var wheel := wheel_nodes[i]
		wheel.position.x = -1.32 if i < 2 else 1.32
		wheel.position.z = -2.25 if i % 2 == 0 else 2.25
		wheel.position.y = 0.52
		wheel.scale = Vector3(1.22, 1.15, 1.22)
		if i < wheel_ground_rays.size():
			wheel_ground_rays[i].position = wheel.position
	var cargo := MeshInstance3D.new()
	cargo.name = "TruckCargoBox"
	var cargo_mesh := BoxMesh.new()
	cargo_mesh.size = Vector3(2.45, 1.45, 2.75)
	cargo.mesh = cargo_mesh
	cargo.position = Vector3(0, 1.65, 1.55)
	var cargo_material := StandardMaterial3D.new()
	cargo_material.albedo_color = paint_color.darkened(0.12)
	cargo_material.metallic = 0.18
	cargo.material_override = cargo_material
	add_child(cargo)
