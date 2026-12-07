extends Node3D
## Graphics, lighting and ambient-audio director.
## Reuses the existing world clock, weather, sky, sun, player and window material.
## Keeps the existing gameplay, vehicle audio and weather controller intact.

const RAIN_MODE := 2
const FOG_MODE := 1
const AUDIO_RATE := 22050.0

var world: Node
var rng := RandomNumberGenerator.new()
var strike_timer := 5.0
var flash_time := 0.0
var thunder_time := 0.0
var lightning_light: OmniLight3D
var bolt_visual: MeshInstance3D
var bolt_material: StandardMaterial3D
var ambient_player: AudioStreamPlayer
var ambient_playback: AudioStreamGeneratorPlayback
var ambient_phase := 0.0
var ambient_filter := 0.0
var ambient_sample_clock := 0.0
var enabled := true
var _night_stars: MultiMeshInstance3D
var _moon_visual: MeshInstance3D


func _ready() -> void:
	rng.randomize()
	_build_lightning_effect()
	_build_ambient_audio()
	_build_night_sky()


func configure(world_node: Node) -> void:
	world = world_node
	_update_atmosphere(0.0)


func _process(delta: float) -> void:
	if not enabled or world == null or not is_instance_valid(world):
		return
	_update_atmosphere(delta)
	_update_night_sky()
	_update_ambient_audio()
	var current_weather := int(world.get("weather_mode"))
	if current_weather != RAIN_MODE:
		_hide_lightning()
	else:
		strike_timer -= delta
		if strike_timer <= 0.0:
			_start_lightning_strike()
			strike_timer = rng.randf_range(9.0, 22.0)
	if flash_time > 0.0:
		flash_time = maxf(0.0, flash_time - delta)
		lightning_light.light_energy = 5.5 * (flash_time / 0.22)
		if flash_time <= 0.0:
			_hide_lightning()
	thunder_time = maxf(0.0, thunder_time - delta)


func _update_atmosphere(_delta: float) -> void:
	var clock := float(world.get("world_clock"))
	var daylight := clampf((sin(clock * TAU) + 0.08) / 1.08, 0.0, 1.0)
	var weather := int(world.get("weather_mode"))
	var sky := world.get("sky_material") as ProceduralSkyMaterial
	var environment := world.get("world_environment") as Environment
	var sun := world.get("sun") as DirectionalLight3D
	var window_material := world.get("city_window_material") as StandardMaterial3D

	if sky:
		var night_top := Color(0.012, 0.022, 0.065)
		var day_top := Color(0.12, 0.32, 0.58)
		var dusk_top := Color(0.24, 0.12, 0.20)
		var night_horizon := Color(0.045, 0.065, 0.13)
		var day_horizon := Color(0.72, 0.82, 0.9)
		var dusk_horizon := Color(0.95, 0.39, 0.2)
		var top := night_top.lerp(day_top, daylight)
		var horizon := night_horizon.lerp(day_horizon, daylight)
		var dusk_factor := 1.0 - clampf(absf(daylight - 0.12) / 0.22, 0.0, 1.0)
		top = top.lerp(dusk_top, dusk_factor * 0.5)
		horizon = horizon.lerp(dusk_horizon, dusk_factor * 0.65)
		if weather == FOG_MODE:
			top = top.lerp(Color(0.25, 0.28, 0.32), 0.48)
			horizon = horizon.lerp(Color(0.48, 0.5, 0.52), 0.55)
		elif weather == RAIN_MODE:
			top = top.lerp(Color(0.045, 0.075, 0.12), 0.58)
			horizon = horizon.lerp(Color(0.20, 0.27, 0.35), 0.52)
		sky.sky_top_color = top
		sky.sky_horizon_color = horizon

	if environment:
		environment.ambient_light_energy = 0.16 + daylight * 0.72
		environment.ambient_light_color = Color(0.30, 0.38, 0.62).lerp(Color(1.0, 0.94, 0.84), daylight)
		environment.fog_enabled = weather == FOG_MODE or weather == RAIN_MODE
		environment.fog_density = 0.018 if weather == FOG_MODE else (0.0045 if weather == RAIN_MODE else 0.0)
		environment.fog_light_color = Color(0.22, 0.27, 0.36) if weather == RAIN_MODE else Color(0.55, 0.62, 0.68)

	if sun:
		var sun_color := Color(0.42, 0.52, 0.82).lerp(Color(1.0, 0.91, 0.76), daylight)
		if weather == RAIN_MODE:
			sun_color = sun_color.lerp(Color(0.55, 0.63, 0.76), 0.5)
		elif weather == FOG_MODE:
			sun_color = sun_color.lerp(Color(0.72, 0.74, 0.76), 0.3)
		sun.light_color = sun_color
		sun.shadow_enabled = true
		sun.directional_shadow_max_distance = 110.0
		sun.light_angular_distance = 0.35

	if window_material:
		window_material.emission_energy_multiplier = 0.08 + (1.7 * (1.0 - daylight))


func _build_ambient_audio() -> void:
	ambient_player = AudioStreamPlayer.new()
	ambient_player.name = "ProceduralCityAndWeatherAmbience"
	ambient_player.volume_db = -10.0
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = int(AUDIO_RATE)
	generator.buffer_length = 0.25
	ambient_player.stream = generator
	add_child(ambient_player)
	ambient_player.play()
	ambient_playback = ambient_player.get_stream_playback() as AudioStreamGeneratorPlayback


func _update_ambient_audio() -> void:
	if ambient_playback == null:
		return
	var weather := int(world.get("weather_mode"))
	var clock := float(world.get("world_clock"))
	var daylight := clampf((sin(clock * TAU) + 0.08) / 1.08, 0.0, 1.0)
	var rain_level := 0.30 if weather == RAIN_MODE else 0.0
	var wind_level := 0.12 + (1.0 - daylight) * 0.16
	var thunder_level := clampf(thunder_time / 1.8, 0.0, 1.0) * 0.16
	var frames := ambient_playback.get_frames_available()
	for frame_index in range(frames):
		ambient_filter = lerpf(ambient_filter, rng.randf_range(-1.0, 1.0), 0.055)
		var noise := rng.randf_range(-1.0, 1.0)
		var rumble := sin(ambient_phase) * (0.012 + thunder_level * 0.10)
		var rain_sound := noise * rain_level * 0.045
		var wind_sound := ambient_filter * wind_level * 0.035
		var sample := clampf(rumble + rain_sound + wind_sound, -0.35, 0.35)
		ambient_playback.push_frame(Vector2(sample, sample))
		ambient_phase = fposmod(ambient_phase + TAU * 43.0 / AUDIO_RATE, TAU)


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
	thunder_time = 1.8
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


func _build_night_sky() -> void:
	# One MultiMesh keeps the night-sky detail inexpensive on mobile GPUs.
	var star_mesh := SphereMesh.new()
	star_mesh.radius = 0.11
	star_mesh.height = 0.22
	var star_material := StandardMaterial3D.new()
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_material.albedo_color = Color(0.72, 0.82, 1.0)
	star_material.emission_enabled = true
	star_material.emission = Color(0.42, 0.58, 1.0)
	star_material.emission_energy_multiplier = 1.15
	star_mesh.material = star_material

	var star_batch := MultiMesh.new()
	star_batch.transform_format = MultiMesh.TRANSFORM_3D
	star_batch.mesh = star_mesh
	star_batch.instance_count = 64
	for index in range(star_batch.instance_count):
		var direction := Vector3(
			rng.randf_range(-1.0, 1.0),
			rng.randf_range(0.18, 1.0),
			rng.randf_range(-1.0, 1.0)
		).normalized()
		var distance := rng.randf_range(112.0, 148.0)
		star_batch.set_instance_transform(index, Transform3D(Basis.IDENTITY, direction * distance))
	var star_field := MultiMeshInstance3D.new()
	star_field.name = "NightSkyStars"
	star_field.add_to_group("adaptive_visual_batches")
	star_field.multimesh = star_batch
	star_field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star_field.visible = false
	add_child(star_field)
	_night_stars = star_field

	var moon_mesh := SphereMesh.new()
	moon_mesh.radius = 3.0
	moon_mesh.height = 6.0
	var moon_material := StandardMaterial3D.new()
	moon_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	moon_material.albedo_color = Color(0.72, 0.79, 0.9)
	moon_material.emission_enabled = true
	moon_material.emission = Color(0.28, 0.36, 0.52)
	moon_material.emission_energy_multiplier = 0.8
	moon_mesh.material = moon_material
	_moon_visual = MeshInstance3D.new()
	_moon_visual.name = "NightSkyMoon"
	_moon_visual.mesh = moon_mesh
	_moon_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_moon_visual.visible = false
	add_child(_moon_visual)


func _update_night_sky() -> void:
	if _night_stars == null or _moon_visual == null:
		return
	var clock := float(world.get("world_clock"))
	var daylight := clampf((sin(clock * TAU) + 0.08) / 1.08, 0.0, 1.0)
	var weather := int(world.get("weather_mode"))
	var actor := world.get("player") as Node3D
	var center := actor.global_position if actor != null and is_instance_valid(actor) else Vector3.ZERO
	_night_stars.global_position = center
	_moon_visual.global_position = center + Vector3(cos(clock * TAU) * 125.0, 82.0 + absf(sin(clock * TAU)) * 22.0, -92.0)
	var night_visibility := daylight < 0.30
	_night_stars.visible = night_visibility and weather != FOG_MODE
	_moon_visual.visible = night_visibility and weather != FOG_MODE
