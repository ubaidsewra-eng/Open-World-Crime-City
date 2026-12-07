extends Node3D
## Low-cost environment detail compatible with Godot 4.3 GL Compatibility.

const FOG_MODE := 1
const RAIN_MODE := 2
var world: Node
var puddle_batch: MultiMeshInstance3D
var water_surface: MeshInstance3D
var puddle_refresh := 0.0
var puddle_rng := RandomNumberGenerator.new()
var last_puddle_center := Vector3(INF, 0.0, INF)


func configure(world_node: Node) -> void:
	world = world_node
	puddle_rng.seed = 20261207
	_build_water_surface()
	_build_rain_puddles()
	_apply_ground_detail()


func _process(delta: float) -> void:
	if world == null or not is_instance_valid(world):
		return
	var player := world.get("player") as Node3D
	var weather := int(world.get("weather_mode"))
	if puddle_batch:
		puddle_batch.visible = weather == RAIN_MODE
		puddle_refresh -= delta
		if player and (puddle_refresh <= 0.0 or player.global_position.distance_to(last_puddle_center) > 18.0):
			_refresh_puddle_positions(player.global_position)
			puddle_refresh = 4.0
	if water_surface:
		var clock := float(world.get("world_clock"))
		var daylight := clampf((sin(clock * TAU) + 0.08) / 1.08, 0.0, 1.0)
		var water_material := water_surface.material_override as ShaderMaterial
		if water_material:
			water_material.set_shader_parameter("sunlight", daylight)


func _build_water_surface() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(240.0, 900.0)
	var water := MeshInstance3D.new()
	water.name = "CoastalWaterSurface"
	water.mesh = plane
	water.position = Vector3(665.0, -0.055, 0.0)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform float sunlight = 0.65;
varying vec3 world_position;
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(VERTEX.x * 0.045 + TIME * 0.72) * 0.035;
	VERTEX.y += sin(VERTEX.z * 0.031 - TIME * 0.53) * 0.025;
}
void fragment() {
	float ripple_a = sin(world_position.x * 0.11 + TIME * 0.8);
	float ripple_b = sin(world_position.z * 0.075 - TIME * 0.6);
	float ripple = (ripple_a + ripple_b) * 0.025;
	float fresnel = pow(1.0 - max(dot(normalize(NORMAL), normalize(VIEW)), 0.0), 3.0);
	vec3 deep = vec3(0.012, 0.095, 0.15);
	vec3 shallow = vec3(0.045, 0.25, 0.31);
	vec3 sky_tint = vec3(0.18, 0.31, 0.42) * sunlight;
	ALBEDO = mix(deep, shallow, clamp(fresnel * 0.8 + 0.18 + ripple, 0.0, 1.0)) + sky_tint * fresnel * 0.18;
	METALLIC = 0.18;
	ROUGHNESS = mix(0.22, 0.38, fresnel);
	SPECULAR = 0.7;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	water.material_override = material
	add_child(water)
	water_surface = water


func _build_rain_puddles() -> void:
	var puddle_mesh := PlaneMesh.new()
	puddle_mesh.size = Vector2(2.8, 1.35)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never;
varying vec3 world_position;
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float edge = 1.0 - smoothstep(0.12, 1.0, length(UV - vec2(0.5)) * 1.7);
	float ripple = 0.5 + 0.5 * sin(world_position.x * 3.0 + world_position.y * 4.0 + TIME * 1.8);
	ALBEDO = vec3(0.035, 0.085, 0.11) + vec3(0.035, 0.055, 0.065) * ripple;
	ROUGHNESS = 0.16;
	METALLIC = 0.24;
	ALPHA = edge * 0.62;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	puddle_mesh.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = puddle_mesh
	multi.instance_count = 36
	var instance := MultiMeshInstance3D.new()
	instance.name = "RainPuddleBatch"
	instance.add_to_group("adaptive_visual_batches")
	instance.multimesh = multi
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.visible = false
	add_child(instance)
	puddle_batch = instance


func _refresh_puddle_positions(center: Vector3) -> void:
	if puddle_batch == null:
		return
	last_puddle_center = center
	puddle_batch.global_position = Vector3(center.x, 0.045, center.z)
	var multi := puddle_batch.multimesh
	for index in range(multi.instance_count):
		var offset := Vector3(puddle_rng.randf_range(-34.0, 34.0), 0.0, puddle_rng.randf_range(-34.0, 34.0))
		var rotation := Basis(Vector3.UP, puddle_rng.randf_range(0.0, TAU))
		var scale_factor := puddle_rng.randf_range(0.55, 1.5)
		multi.set_instance_transform(index, Transform3D(rotation.scaled(Vector3(scale_factor, 1.0, scale_factor)), offset))


func _apply_ground_detail() -> void:
	var ground := world.get_node_or_null("WorldGround") as MeshInstance3D
	if ground == null:
		return
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
varying vec3 world_position;
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
void fragment() {
	float grain = hash21(floor(world_position.xz * 2.8));
	float broad = hash21(floor(world_position.xz * 0.12));
	vec3 base = vec3(0.105, 0.205, 0.12);
	ALBEDO = base * (0.84 + grain * 0.16 + broad * 0.08);
	ROUGHNESS = 0.96;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	ground.material_override = material


static func make_asphalt_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
uniform float wetness = 0.0;
varying vec3 world_position;
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y);
}
void fragment() {
	float aggregate = hash21(floor(world_position.xz * 5.5));
	float wear = hash21(floor(world_position.xz * 0.22));
	vec3 asphalt = vec3(0.052, 0.061, 0.071);
	ALBEDO = asphalt * (0.78 + aggregate * 0.27 + wear * 0.12) * mix(1.0, 0.76, wetness);
	ROUGHNESS = mix(0.91, 0.43, wetness);
	METALLIC = mix(0.015, 0.10, wetness);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material
