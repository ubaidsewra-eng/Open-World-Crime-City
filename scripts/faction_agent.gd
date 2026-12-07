extends CharacterBody3D
class_name CityFactionAgent

var faction_id := ""
var faction_name := ""
var faction_color := Color(0.65, 0.25, 0.22)
var faction_manager: Node
var home_position := Vector3.ZERO
var patrol_direction := Vector3.FORWARD
var patrol_timer := 0.0
var perception_timer := 0.0
var attack_cooldown := 0.0
var health := 110
var target: Node3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var body_visual: MeshInstance3D
var rng := RandomNumberGenerator.new()
var is_dead := false

func configure(id: String, display_name: String, tint: Color, manager: Node, home: Vector3) -> void:
	faction_id = id
	faction_name = display_name
	faction_color = tint
	faction_manager = manager
	home_position = home

func _ready() -> void:
	rng.randomize()
	add_to_group("city_faction_agents")
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.8
	body.mesh = mesh
	body.position.y = 0.9
	body_visual = body
	var material := StandardMaterial3D.new()
	material.albedo_color = faction_color
	material.roughness = 0.82
	body.material_override = material
	add_child(body)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)
	patrol_direction = Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(0.0, TAU))

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	perception_timer -= delta
	if perception_timer <= 0.0:
		perception_timer = 0.35
		_refresh_target()
	if target != null and is_instance_valid(target):
		var offset := target.global_position - global_position
		offset.y = 0.0
		if offset.length() > 2.2:
			var direction := offset.normalized()
			velocity.x = direction.x * 3.7
			velocity.z = direction.z * 3.7
			rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 5.0)
		elif attack_cooldown <= 0.0:
			if target is CityFactionAgent:
				target.take_damage(7, self)
			elif target.has_method("take_damage"):
				target.take_damage(7)
			attack_cooldown = 1.15
			velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 6.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 6.0 * delta)
	else:
		_patrol(delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()
	if body_visual:
		body_visual.rotation.z = sin(Time.get_ticks_msec() * 0.004) * 0.025 if Vector2(velocity.x, velocity.z).length() > 0.3 else 0.0

func _refresh_target() -> void:
	target = null
	var best_distance := 14.0
	for other in get_tree().get_nodes_in_group("city_faction_agents"):
		if other == self or not is_instance_valid(other):
			continue
		if str(other.get("faction_id")) == faction_id:
			continue
		if faction_manager == null or not faction_manager.has_method("are_hostile"):
			continue
		if not faction_manager.are_hostile(faction_id, str(other.get("faction_id"))):
			continue
		var distance := global_position.distance_to(other.global_position)
		if distance < best_distance:
			best_distance = distance
			target = other as Node3D
	if target != null:
		return
	var player := get_tree().get_first_node_in_group("city_player") as Node3D
	if player == null or faction_manager == null:
		return
	if faction_manager.has_method("get_reputation") and faction_manager.get_reputation(faction_name) <= -150:
		var player_distance := global_position.distance_to(player.global_position)
		if player_distance < 11.0:
			target = player

func _patrol(delta: float) -> void:
	patrol_timer -= delta
	var home_offset := global_position - home_position
	home_offset.y = 0.0
	if patrol_timer <= 0.0 or home_offset.length() > 22.0:
		patrol_timer = rng.randf_range(2.5, 5.5)
		if home_offset.length() > 22.0:
			patrol_direction = -home_offset.normalized()
		else:
			patrol_direction = Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(0.0, TAU))
	velocity.x = patrol_direction.x * 1.25
	velocity.z = patrol_direction.z * 1.25
	if patrol_direction.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(-patrol_direction.x, -patrol_direction.z), delta * 2.8)

func take_damage(amount: int, attacker: Node3D = null) -> void:
	if is_dead:
		return
	health = maxi(0, health - maxi(0, amount))
	if is_instance_valid(attacker) and attacker != self:
		target = attacker
		if attacker.is_in_group("city_faction_agents") and faction_manager and faction_manager.has_method("are_hostile"):
			if faction_manager.are_hostile(faction_id, str(attacker.get("faction_id"))):
				pass
	if health <= 0:
		is_dead = true
		if faction_manager and faction_manager.has_method("report_agent_defeated"):
			var winner_id := str(attacker.get("faction_id")) if is_instance_valid(attacker) else ""
			faction_manager.report_agent_defeated(winner_id, faction_id)
		queue_free()
