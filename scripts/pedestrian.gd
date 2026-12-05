extends CharacterBody3D
class_name CityPedestrian

var direction := Vector3.FORWARD
var change_timer := 0.0
var speed := 1.7
var rng := RandomNumberGenerator.new()
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var health := 70

func _ready() -> void:
	rng.randomize()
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
	var player_node := get_tree().get_first_node_in_group("city_player") as Node3D
	if player_node and global_position.distance_to(player_node.global_position) < 7.0:
		direction = (global_position - player_node.global_position).normalized()
		speed = 3.8
	else:
		speed = 1.7
	change_timer -= delta
	if change_timer <= 0.0:
		change_timer = rng.randf_range(2.0, 5.0)
		direction = Vector3(rng.randf_range(-1,1), 0, rng.randf_range(-1,1)).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	rotation.y = atan2(-direction.x, -direction.z)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()
