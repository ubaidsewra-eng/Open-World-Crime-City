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
var hit_reaction_timer := 0.0
var body_visual: MeshInstance3D
var base_material: StandardMaterial3D

func _ready() -> void:
	add_to_group("city_police")
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.48
	mesh.height = 1.8
	body.mesh = mesh
	body.position.y = 0.9
	body_visual = body
	base_material = StandardMaterial3D.new()
	base_material.albedo_color = Color(0.05, 0.12, 0.55)
	body.material_override = base_material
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
	hit_reaction_timer = maxf(0.0, hit_reaction_timer - delta)
	if body_visual:
		body_visual.scale = Vector3.ONE * (1.0 + sin(Time.get_ticks_msec() * 0.025) * 0.035) if hit_reaction_timer > 0.0 else Vector3.ONE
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

func set_combat_target(attacker: Node3D) -> void:
	if is_instance_valid(attacker):
		target = attacker
		search_timer = 0.0
		speed = 12.5
		hit_reaction_timer = 0.22

func take_damage(amount: int) -> void:
	health = maxi(0, health - maxi(0, amount))
	hit_reaction_timer = 0.22
	if body_visual:
		body_visual.scale = Vector3(1.12, 0.88, 1.12)
	if health <= 0:
		queue_free()
