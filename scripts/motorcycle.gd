extends "res://scripts/vehicle.gd"
class_name CityMotorcycle

func _ready() -> void:
	vehicle_kind = "motorcycle"
	vehicle_label = "STREET MOTORCYCLE"
	super._ready()
	acceleration = 22.0
	max_speed = 34.0
	steering_speed = 2.25
	steering_response = 9.0
	lateral_grip = 10.5
	brake_strength = 28.0
	stock_max_speed = max_speed
	if imported_vehicle_model:
		# The imported model already supplies body, wheels and collision bounds.
		return
	var collider := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collider and collider.shape is BoxShape3D:
		(collider.shape as BoxShape3D).size = Vector3(0.72, 1.15, 2.45)
	if body_visual and body_visual.mesh is BoxMesh:
		(body_visual.mesh as BoxMesh).size = Vector3(0.62, 0.52, 2.25)
	if cabin_visual:
		cabin_visual.visible = false
	if cockpit_steering_wheel:
		cockpit_steering_wheel.visible = false
	if cockpit_readout:
		cockpit_readout.position = Vector3(-0.18, 1.0, -0.12)
	for hinge in door_pivots:
		hinge.visible = false
	# Convert the four generic wheel placeholders into two centred motorcycle wheels.
	for i in range(wheel_nodes.size()):
		var wheel := wheel_nodes[i]
		if i >= 2:
			wheel.visible = false
			continue
		wheel.position = Vector3(0.0, 0.48, -0.86 if i == 0 else 0.86)
		wheel.scale = Vector3(0.78, 1.0, 0.78)
		if i < wheel_ground_rays.size():
			wheel_ground_rays[i].position = wheel.position
			wheel_ground_rays[i].enabled = true
		if i + 2 < wheel_ground_rays.size():
			wheel_ground_rays[i + 2].enabled = false
	var tank := MeshInstance3D.new()
	tank.name = "MotorcycleFuelTank"
	var tank_mesh := SphereMesh.new()
	tank_mesh.radius = 0.38
	tank_mesh.height = 0.62
	tank.mesh = tank_mesh
	tank.scale = Vector3(0.85, 0.62, 1.35)
	tank.position = Vector3(0, 1.0, -0.12)
	tank.material_override = body_visual.material_override
	add_child(tank)
	var handlebar := MeshInstance3D.new()
	handlebar.name = "MotorcycleHandlebar"
	var bar_mesh := BoxMesh.new()
	bar_mesh.size = Vector3(1.05, 0.07, 0.08)
	handlebar.mesh = bar_mesh
	handlebar.position = Vector3(0, 1.24, -0.72)
	handlebar.material_override = body_visual.material_override
	add_child(handlebar)
