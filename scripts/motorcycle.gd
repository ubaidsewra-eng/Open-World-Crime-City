extends CharacterBody3D
class_name CityMotorcycle

signal vehicle_health_changed(value: int)
signal vehicle_destroyed

@export var vehicle_id := "street_bike"
@export var vehicle_label := "STREET MOTORCYCLE"
@export var paint_color := Color(0.08, 0.08, 0.1)
@export var acceleration := 25.0
@export var max_speed := 31.0
@export var braking := 30.0
@export var steering_rate := 2.2
@export var fuel := 65.0
var health := 100
var current_speed := 0.0
var driver: CityPlayer
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var weather_mode := 0
var damage_lock := 0.0
var bike_visual: Node3D
var front_wheel: MeshInstance3D
var rear_wheel: MeshInstance3D
var camera: Camera3D

func _ready() -> void:
	name = vehicle_id.to_pascal_case()
	add_to_group("drivable_vehicles")
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.48
	shape.height = 1.65
	collider.shape = shape
	collider.position.y = 0.82
	add_child(collider)
	bike_visual = Node3D.new()
	bike_visual.name = "MotorcycleVisual"
	add_child(bike_visual)
	var frame_material := StandardMaterial3D.new()
	frame_material.albedo_color = paint_color
	frame_material.metallic = 0.72
	frame_material.roughness = 0.24
	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(0.32, 0.34, 1.18)
	frame.mesh = frame_mesh
	frame.position.y = 0.88
	frame.material_override = frame_material
	bike_visual.add_child(frame)
	var tank := MeshInstance3D.new()
	var tank_mesh := SphereMesh.new()
	tank_mesh.radius = 0.34
	tank_mesh.height = 0.48
	tank.mesh = tank_mesh
	tank.scale = Vector3(0.85, 0.72, 1.1)
	tank.position = Vector3(0, 1.16, -0.12)
	tank.material_override = frame_material
	bike_visual.add_child(tank)
	var seat := MeshInstance3D.new()
	var seat_mesh := BoxMesh.new()
	seat_mesh.size = Vector3(0.42, 0.12, 0.52)
	seat.mesh = seat_mesh
	seat.position = Vector3(0, 1.23, 0.34)
	seat.material_override = _make_material(Color(0.025, 0.028, 0.032))
	bike_visual.add_child(seat)
	front_wheel = _make_wheel(Vector3(0, 0.43, -0.78))
	rear_wheel = _make_wheel(Vector3(0, 0.43, 0.78))
	var fork := MeshInstance3D.new()
	var fork_mesh := BoxMesh.new()
	fork_mesh.size = Vector3(0.1, 0.9, 0.12)
	fork.mesh = fork_mesh
	fork.position = Vector3(0, 0.77, -0.66)
	fork.rotation.x = -0.18
	fork.material_override = _make_material(Color(0.48, 0.52, 0.56))
	bike_visual.add_child(fork)
	var handlebar := MeshInstance3D.new()
	var bar_mesh := BoxMesh.new()
	bar_mesh.size = Vector3(0.92, 0.07, 0.08)
	handlebar.mesh = bar_mesh
	handlebar.position = Vector3(0, 1.42, -0.55)
	handlebar.material_override = _make_material(Color(0.09, 0.1, 0.11))
	bike_visual.add_child(handlebar)
	var lamp := MeshInstance3D.new()
	var lamp_mesh := SphereMesh.new()
	lamp_mesh.radius = 0.13
	lamp_mesh.height = 0.2
	lamp.mesh = lamp_mesh
	lamp.position = Vector3(0, 1.2, -0.73)
	lamp.material_override = _make_material(Color(1.0, 0.88, 0.55))
	bike_visual.add_child(lamp)
	var camera_pivot := Node3D.new()
	camera_pivot.position = Vector3(0, 1.45, 0.1)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 2.5, 5.8)
	camera.rotation_degrees.x = -14.0
	camera_pivot.add_child(camera)

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.48
	material.roughness = 0.32
	return material

func _make_wheel(at: Vector3) -> MeshInstance3D:
	var wheel := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.27
	mesh.outer_radius = 0.36
	wheel.mesh = mesh
	wheel.position = at
	wheel.rotation.y = PI * 0.5
	wheel.material_override = _make_material(Color(0.025, 0.028, 0.032))
	bike_visual.add_child(wheel)
	return wheel

func _physics_process(delta: float) -> void:
	damage_lock = maxf(0.0, damage_lock - delta)
	if driver != null:
		var throttle := Input.get_action_strength("move_forward")
		var reverse := Input.get_action_strength("move_back")
		var steering := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		if fuel > 0.0:
			current_speed = move_toward(current_speed, throttle * max_speed - reverse * max_speed * 0.32, acceleration * delta)
			fuel = maxf(0.0, fuel - throttle * delta * 0.018)
		else:
			current_speed = move_toward(current_speed, 0.0, acceleration * 0.65 * delta)
		if Input.is_action_pressed("handbrake"):
			current_speed = move_toward(current_speed, 0.0, braking * 1.7 * delta)
		else:
			current_speed = move_toward(current_speed, 0.0, 1.8 * delta)
		var grip := 0.72 if weather_mode == 2 else 1.0
		var steer_scale := clampf(absf(current_speed) / 7.0, 0.18, 1.0)
		rotation.y += steering * steering_rate * steer_scale * grip * delta * signf(current_speed if absf(current_speed) > 0.1 else 1.0)
		var forward := -global_transform.basis.z
		velocity.x = forward.x * current_speed
		velocity.z = forward.z * current_speed
		bike_visual.rotation.z = lerpf(bike_visual.rotation.z, -steering * 0.28 * steer_scale, minf(1.0, delta * 7.0))
		if Input.is_action_just_pressed("interact") and absf(current_speed) < 1.0:
			exit_vehicle()
	else:
		current_speed = move_toward(current_speed, 0.0, 5.0 * delta)
		bike_visual.rotation.z = lerpf(bike_visual.rotation.z, 0.0, minf(1.0, delta * 5.0))
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()
	if front_wheel:
		front_wheel.rotate_x(-current_speed * delta / 0.36)
	if rear_wheel:
		rear_wheel.rotate_x(-current_speed * delta / 0.36)
	if driver != null and not is_instance_valid(driver):
		driver = null

func enter_vehicle(player: CityPlayer) -> void:
	if driver != null or health <= 0:
		return
	driver = player
	player.set_driving(true)
	camera.current = true

func exit_vehicle() -> void:
	if driver == null:
		return
	var old_driver := driver
	driver = null
	current_speed = 0.0
	velocity = Vector3.ZERO
	old_driver.global_position = global_position + global_transform.basis.x * 1.4 + Vector3.UP * 0.2
	old_driver.set_driving(false)
	var player_camera := old_driver.get_node_or_null("CameraPivot/Camera3D")
	if player_camera is Camera3D:
		player_camera.current = true

func take_damage(amount: int) -> void:
	if amount <= 0:
		return
	health = maxi(0, health - amount)
	vehicle_health_changed.emit(health)
	if health == 0:
		vehicle_destroyed.emit()
		if driver != null:
			exit_vehicle()
		queue_free()

func repair() -> void:
	health = 100
	fuel = maxf(fuel, 1.0)
	vehicle_health_changed.emit(health)

func set_weather(mode: int) -> void:
	weather_mode = clampi(mode, 0, 2)
