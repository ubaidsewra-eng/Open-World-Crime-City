extends CharacterBody3D
class_name CityPedestrian

var direction := Vector3.FORWARD
var change_timer := 0.0
var speed := 1.7
var rng := RandomNumberGenerator.new()
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var health := 70
var panic_timer := 0.0
var panic_direction := Vector3.ZERO
var wander_direction := Vector3.FORWARD
var sidewalk_axis := Vector3.FORWARD
var home_position := Vector3.ZERO
var walk_sign := 1.0
var crossing_target := Vector3.ZERO
var crossing_active := false

signal cash_dropped(drop_position: Vector3, amount: int)

func _ready() -> void:
	rng.randomize()
	home_position = global_position
	var block_center := Vector3(floor((global_position.x - 20.0) / 40.0) * 40.0 + 20.0, 0.0, floor((global_position.z - 20.0) / 40.0) * 40.0 + 20.0)
	sidewalk_axis = Vector3.FORWARD if absf(global_position.x - block_center.x) > absf(global_position.z - block_center.z) else Vector3.RIGHT
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.32
	mesh.height = 1.65
	body.mesh = mesh
	body.position.y = 0.82
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(rng.randf_range(0.2,0.9), rng.randf_range(0.2,0.9), rng.randf_range(0.2,0.9))
	body.material_override = mat
	add_child(body)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.82
	add_child(collision)

func _physics_process(delta: float) -> void:
	var threat: Node3D
	var player_node := get_tree().get_first_node_in_group("city_player") as Node3D
	if player_node and global_position.distance_to(player_node.global_position) < 9.0:
		threat = player_node
	var police_node := get_tree().get_first_node_in_group("city_police") as Node3D
	if police_node and global_position.distance_to(police_node.global_position) < 7.0:
		if threat == null or global_position.distance_to(police_node.global_position) < global_position.distance_to(threat.global_position):
			threat = police_node
	for police_car in get_tree().get_nodes_in_group("police_vehicles"):
		if global_position.distance_to(police_car.global_position) < 8.0:
			if threat == null or global_position.distance_to(police_car.global_position) < global_position.distance_to(threat.global_position):
				threat = police_car
	if threat:
		panic_timer = 1.6
		panic_direction = (global_position - threat.global_position).normalized()
		crossing_active = false
	elif panic_timer > 0.0:
		panic_timer = maxf(0.0, panic_timer - delta)
	if panic_timer > 0.0:
		direction = panic_direction
		speed = 4.8
	elif crossing_active:
		direction = (crossing_target - global_position).normalized()
		speed = 2.3
		if global_position.distance_to(crossing_target) < 0.8:
			crossing_active = false
	elif _try_start_crossing():
		direction = (crossing_target - global_position).normalized()
		speed = 2.3
	else:
		speed = 1.7
		change_timer -= delta
		if change_timer <= 0.0:
			change_timer = rng.randf_range(2.0, 5.0)
			walk_sign = -1.0 if rng.randf() < 0.5 else 1.0
		var along_home := (global_position - home_position).dot(sidewalk_axis)
		if absf(along_home) > 7.0:
			walk_sign = -signf(along_home)
		wander_direction = sidewalk_axis * walk_sign
		direction = wander_direction
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if direction.length_squared() > 0.01:
		rotation.y = atan2(-direction.x, -direction.z)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()

func _try_start_crossing() -> bool:
	if rng.randf() > 0.025:
		return false
	for light in get_tree().get_nodes_in_group("city_traffic_lights"):
		if light.traffic_go:
			continue
		var offset: Vector3 = global_position - light.global_position
		var cross_direction := Vector3.ZERO
		if absf(offset.x) <= 5.0 and absf(offset.z) >= 5.5 and absf(offset.z) <= 11.5:
			cross_direction = Vector3(0, 0, -signf(offset.z))
		elif absf(offset.z) <= 5.0 and absf(offset.x) >= 5.5 and absf(offset.x) <= 11.5:
			cross_direction = Vector3(-signf(offset.x), 0, 0)
		else:
			continue
		var blocked := false
		for vehicle in get_tree().get_nodes_in_group("city_traffic"):
			if vehicle.global_position.distance_to(global_position) < 7.0:
				blocked = true
				break
		if blocked:
			return false
		crossing_target = global_position + cross_direction * 14.0
		crossing_active = true
		return true
	return false

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		cash_dropped.emit(global_position, rng.randi_range(10, 35))
		queue_free()
