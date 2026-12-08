extends CharacterBody3D
class_name CityPolice

const HUMANOID_VISUAL_SCRIPT = preload("res://scripts/npc_humanoid_visual.gd")

signal arrest_requested(suspect: Node3D)
signal suspect_lost(last_known_position: Vector3)

var target: Node3D
var speed := 10.5
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var patrol_angle := 0.0
var attack_cooldown := 0.0
var health := 100
var search_position := Vector3.ZERO
var search_timer := 0.0
var hit_reaction_timer := 0.0
var body_visual: Node3D
var base_material: StandardMaterial3D
var visual_contact := false
var lost_sight_timer := 0.0
var arrest_hold_timer := 0.0
var arrest_emitted := false
var search_phase := 0.0

func _ready() -> void:
	add_to_group("city_police")
	base_material = StandardMaterial3D.new()
	base_material.albedo_color = Color(0.05, 0.12, 0.55)
	body_visual = HUMANOID_VISUAL_SCRIPT.new()
	body_visual.configure(Color(0.045, 0.10, 0.42), Color(0.12, 0.20, 0.58), Color(0.68, 0.48, 0.36), true)
	add_child(body_visual)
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
		var horizontal_speed := Vector2(velocity.x, velocity.z).length()
		body_visual.update_animation(horizontal_speed, delta, target != null)
		if hit_reaction_timer > 0.0 and body_visual.has_method("play_hit_reaction") and is_zero_approx(hit_reaction_timer - delta):
			body_visual.play_hit_reaction()
	if target != null and not is_instance_valid(target):
		target = null
	if target == null:
		_update_search_or_patrol(delta)
	else:
		_pursue_target(delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()

func _pursue_target(delta: float) -> void:
	var offset := target.global_position - global_position
	var flat_offset := Vector3(offset.x, 0.0, offset.z)
	var player_on_foot := false
	if target is CityPlayer:
		var suspect_player := target as CityPlayer
		player_on_foot = not (suspect_player.vehicle is CityVehicle and (suspect_player.vehicle as CityVehicle).driver == suspect_player)
	var can_see := _has_line_of_sight(target)
	visual_contact = can_see
	if can_see:
		search_position = target.global_position
		lost_sight_timer = 0.0
	else:
		lost_sight_timer += delta
		if lost_sight_timer >= 4.0:
			var last_position := search_position
			target = null
			visual_contact = false
			lost_sight_timer = 0.0
			begin_search(last_position, 14.0)
			suspect_lost.emit(last_position)
			return
	var pursuit_point := search_position if not can_see else target.global_position
	var pursuit_offset := pursuit_point - global_position
	var pursuit_flat := Vector3(pursuit_offset.x, 0.0, pursuit_offset.z)
	if flat_offset.length() > 2.0 and (can_see or pursuit_flat.length() > 2.0):
		var direction := pursuit_flat.normalized()
		var desired_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, desired_yaw, delta * 4.0)
		velocity.x = direction.x * (speed if can_see else minf(speed, 5.0))
		velocity.z = direction.z * (speed if can_see else minf(speed, 5.0))
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * delta)
	if player_on_foot and can_see and flat_offset.length() <= 1.75:
		arrest_hold_timer += delta
		if arrest_hold_timer >= 0.85 and not arrest_emitted:
			arrest_emitted = true
			arrest_requested.emit(target)
	elif flat_offset.length() > 2.2 or not can_see:
		arrest_hold_timer = 0.0
		arrest_emitted = false
	if not player_on_foot and flat_offset.length() <= 3.0:
		if attack_cooldown <= 0.0 and target.has_method("take_damage"):
			target.take_damage(8)
			attack_cooldown = 1.2

func _has_line_of_sight(candidate: Node3D) -> bool:
	if candidate == null or not is_instance_valid(candidate):
		return false
	var origin := global_position + Vector3.UP * 1.25
	var destination := candidate.global_position + Vector3.UP * 0.9
	var query := PhysicsRayQueryParameters3D.create(origin, destination)
	query.exclude = [get_rid()]
	query.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	var collider = hit.get("collider")
	return collider == candidate or (collider is Node and candidate.is_ancestor_of(collider))

func _update_search_or_patrol(delta: float) -> void:
	if search_timer > 0.0:
		search_timer = maxf(0.0, search_timer - delta)
		search_phase += delta * 0.8
		var radius := 5.0 + sin(search_phase * 0.7) * 4.0
		var search_point := search_position + Vector3(cos(search_phase) * radius, 0.0, sin(search_phase) * radius)
		var search_offset := search_point - global_position
		search_offset.y = 0.0
		if search_offset.length() > 1.5:
			var direction := search_offset.normalized()
			velocity.x = direction.x * 4.0
			velocity.z = direction.z * 4.0
			rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 3.0)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 6.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 6.0 * delta)
	else:
		patrol_angle += delta * 0.45
		velocity.x = sin(patrol_angle) * 2.0
		velocity.z = cos(patrol_angle) * 2.0

func begin_search(position_to_search: Vector3, duration: float = 14.0) -> void:
	target = null
	search_position = position_to_search
	search_timer = maxf(1.0, duration)
	search_phase = 0.0
	lost_sight_timer = 0.0
	visual_contact = false
	arrest_hold_timer = 0.0
	arrest_emitted = false

func set_combat_target(attacker: Node3D) -> void:
	if is_instance_valid(attacker):
		target = attacker
		search_timer = 0.0
		speed = 12.5
		hit_reaction_timer = 0.22
		arrest_hold_timer = 0.0
		arrest_emitted = false

func take_damage(amount: int) -> void:
	health = maxi(0, health - maxi(0, amount))
	hit_reaction_timer = 0.22
	if body_visual and body_visual.has_method("play_hit_reaction"):
		body_visual.play_hit_reaction()
	if health <= 0:
		queue_free()
