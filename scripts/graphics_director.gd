extends Node3D
## Lightweight atmosphere and weather VFX director.
## Uses the existing world's clock, weather state, environment and player.
## No gameplay, vehicle handling, or save data is modified.

const RAIN_MODE := 2

var world: Node
var rng := RandomNumberGenerator.new()
var strike_timer := 5.0
var flash_time := 0.0
var lightning_light: OmniLight3D
var bolt_visual: MeshInstance3D
var bolt_material: StandardMaterial3D
var enabled := true


func _ready() -> void:
	rng.randomize()
	_build_lightning_effect()


func configure(world_node: Node) -> void:
	world = world_node


func _process(delta: float) -> void:
	if not enabled or world == null or not is_instance_valid(world):
		return
	var current_weather := int(world.get("weather_mode"))
	if current_weather != RAIN_MODE:
		_hide_lightning()
		return
	strike_timer -= delta
	if strike_timer <= 0.0:
		_start_lightning_strike()
		strike_timer = rng.randf_range(9.0, 22.0)
	if flash_time > 0.0:
		flash_time = maxf(0.0, flash_time - delta)
		lightning_light.light_energy = 5.5 * (flash_time / 0.22)
		if flash_time <= 0.0:
			_hide_lightning()


func _build_lightning_effect() -> void:
	lightning_light = OmniLight3D.new()
	lightning_light.name = "RainLightningFlash"
	lightning_light.light_color = Color(0.72, 0.82, 1.0)
	lightning_light.light_energy = 0.0
	lightning_light.omni_range = 115.0
	lightning_light.shadow_enabled = false
	add_child(lightning_light)

	bolt_material = StandardMaterial3D.new()
	bolt_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bolt_material.albedo_color = Color(0.72, 0.86, 1.0)
	bolt_material.emission_enabled = true
	bolt_material.emission = Color(0.55, 0.72, 1.0)
	bolt_material.emission_energy_multiplier = 4.0
	bolt_visual = MeshInstance3D.new()
	bolt_visual.name = "RainLightningBolt"
	bolt_visual.visible = false
	add_child(bolt_visual)


func _start_lightning_strike() -> void:
	var actor := world.get("player") as Node3D
	var center := actor.global_position if actor != null and is_instance_valid(actor) else Vector3.ZERO
	var strike_position := center + Vector3(rng.randf_range(-75.0, 75.0), 0.0, rng.randf_range(-75.0, 75.0))
	var cloud_height := rng.randf_range(38.0, 58.0)
	lightning_light.global_position = strike_position + Vector3(0.0, 12.0, 0.0)
	_build_bolt(strike_position + Vector3(0.0, cloud_height, 0.0), strike_position)
	flash_time = 0.22
	lightning_light.light_energy = 5.5


func _build_bolt(start: Vector3, finish: Vector3) -> void:
	var immediate := ImmediateMesh.new()
	immediate.surface_begin(Mesh.PRIMITIVE_LINES, bolt_material)
	var previous := start
	var segment_count := 9
	for index in range(1, segment_count):
		var t := float(index) / float(segment_count)
		var next_point := start.lerp(finish, t)
		next_point.x += rng.randf_range(-5.0, 5.0)
		next_point.z += rng.randf_range(-5.0, 5.0)
		immediate.surface_add_vertex(previous)
		immediate.surface_add_vertex(next_point)
		previous = next_point
	immediate.surface_add_vertex(previous)
	immediate.surface_add_vertex(finish)
	immediate.surface_end()
	bolt_visual.mesh = immediate
	bolt_visual.visible = true


func _hide_lightning() -> void:
	flash_time = 0.0
	if lightning_light:
		lightning_light.light_energy = 0.0
	if bolt_visual:
		bolt_visual.visible = false
