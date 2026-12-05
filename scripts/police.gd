extends CharacterBody3D
class_name CityPolice

var target: Node3D
var speed := 10.5
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var patrol_angle := 0.0
var attack_cooldown := 0.0
var health := 100
var search_position := Vector3.ZERO
var search_timer := 0.0

func _ready() -> void:
	add_to_group("city_police")
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.48
	mesh.height = 1.8
	body.mesh = mesh
	body.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.12, 0.55)
	body.material_override = mat
	add_child(body)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if target != null and not is_instance_valid(target):
		target = null
	if target == null:
		if search_timer > 0.0:
			search_timer = maxf(0.0, search_timer - delta)
			var search_offset := search_position - global_position
			if search_offset.length() > 2.5:
				var search_direction := search_offset.normalized()
				velocity.x = search_direction.x * 3.2
				velocity.z = search_direction.z * 3.2
				rotation.y = lerp_angle(rotation.y, atan2(-search_direction.x, -search_direction.z), delta * 3.0)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 6.0 * delta)
				velocity.z = move_toward(velocity.z, 0.0, 6.0 * delta)
		else:
			patrol_angle += delta * 0.45
			velocity.x = sin(patrol_angle) * 2.0
			velocity.z = cos(patrol_angle) * 2.0
	else:
		var offset := target.global_position - global_position
		if offset.length() > 3.0:
			var direction := offset.normalized()
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 4.0)
		else:
			if attack_cooldown == 0.0 and target.has_method("take_damage"):
				target.take_damage(8)
				attack_cooldown = 1.2
			velocity.x = move_toward(velocity.x, 0.0, speed * delta)
			velocity.z = move_toward(velocity.z, 0.0, speed * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()

func begin_search(position_to_search: Vector3) -> void:
	target = null
	search_position = position_to_search
	search_timer = 7.0

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()
