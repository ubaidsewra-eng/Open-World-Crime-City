extends CharacterBody3D
class_name CityPlayer

signal health_changed(value: int)
signal player_died
signal ammo_changed(value: int)

@export var walk_speed := 6.0
@export var sprint_speed := 9.0
@export var jump_velocity := 5.2
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var active := true
var vehicle: Node3D
var camera_pivot: Node3D
var health := 100
var damage_lock := 0.0
var attack_cooldown := 0.0
var shoot_cooldown := 0.0
var ammo := 12

func _ready() -> void:
	name = "Player"
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)
	var body_mesh := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.4
	mesh.height = 1.8
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.28, 0.8)
	body_mesh.material_override = mat
	add_child(body_mesh)
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.0, 5.5)
	camera.rotation_degrees.x = -14
	camera.current = true
	camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
	damage_lock = maxf(0.0, damage_lock - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	shoot_cooldown = maxf(0.0, shoot_cooldown - delta)
	if not active:
		return
	if Input.is_action_just_pressed("attack"):
		attack()
	if Input.is_action_pressed("shoot"):
		shoot()
	if Input.is_action_just_pressed("reload"):
		reload_weapon()
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction.length() > 0.1:
		var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)
	move_and_slide()
	if Input.is_action_just_pressed("interact") and vehicle != null:
		if global_position.distance_to(vehicle.global_position) < 4.0:
			vehicle.call("enter_vehicle", self)

func set_driving(value: bool) -> void:
	active = not value
	visible = not value
	set_physics_process(not value)

func take_damage(amount: int) -> void:
	if damage_lock > 0.0 or health <= 0:
		return
	health = maxi(0, health - amount)
	damage_lock = 0.7
	health_changed.emit(health)
	if health == 0:
		player_died.emit()
		global_position = Vector3(-3, 0.2, 5)
		health = 100
		health_changed.emit(health)

func attack() -> void:
	if attack_cooldown > 0.0 or not active:
		return
	attack_cooldown = 0.55
	var start := global_position + Vector3.UP * 1.0
	var finish := start - global_transform.basis.z * 2.8
	var query := PhysicsRayQueryParameters3D.create(start, finish)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.has_method("take_damage"):
		hit.collider.take_damage(35)

func shoot() -> void:
	if shoot_cooldown > 0.0 or ammo <= 0 or not active:
		return
	shoot_cooldown = 0.28
	ammo -= 1
	ammo_changed.emit(ammo)
	var start := global_position + Vector3.UP * 1.25
	var finish := start - global_transform.basis.z * 45.0
	var query := PhysicsRayQueryParameters3D.create(start, finish)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.has_method("take_damage"):
		hit.collider.take_damage(50)

func reload_weapon() -> void:
	ammo = 12
	ammo_changed.emit(ammo)
