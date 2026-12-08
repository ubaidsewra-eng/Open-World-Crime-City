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
float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 local = fract(p);
	local = local * local * (3.0 - 2.0 * local);
	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
}
void fragment() {
	vec2 terrain_uv = world_position.xz * 0.035;
	float fine_grain = value_noise(terrain_uv * 8.0);
	float medium_grain = value_noise(terrain_uv * 1.7);
	float broad_variation = value_noise(terrain_uv * 0.22);
	float flecks = hash21(floor(world_position.xz * 1.4));
	vec3 base = mix(vec3(0.075, 0.145, 0.085), vec3(0.16, 0.235, 0.12), medium_grain);
	base *= 0.82 + broad_variation * 0.24;
	base *= 0.92 + fine_grain * 0.12 + flecks * 0.055;
	ALBEDO = base;
	ROUGHNESS = 0.98;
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
float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 local = fract(p);
	local = local * local * (3.0 - 2.0 * local);
	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
}
void fragment() {
	vec2 uv = world_position.xz;
	float aggregate = value_noise(uv * 2.8);
	float fine_grain = hash21(floor(uv * 18.0));
	float weathering = value_noise(uv * 0.16);
	float seam = smoothstep(0.965, 0.995, hash21(floor(uv * vec2(0.42, 0.28))));
	float crack = seam * (1.0 - smoothstep(0.0, 0.035, abs(fract(uv.x * 0.19 + uv.y * 0.11) - 0.5)));
	vec3 asphalt = vec3(0.047, 0.055, 0.064);
	asphalt *= 0.72 + aggregate * 0.24 + fine_grain * 0.12 + weathering * 0.12;
	asphalt *= 1.0 - crack * 0.22;
	ALBEDO = asphalt * mix(1.0, 0.72, wetness);
	ROUGHNESS = mix(0.94, 0.38, wetness);
	METALLIC = mix(0.01, 0.08, wetness);
	SPECULAR = mix(0.22, 0.62, wetness);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material
