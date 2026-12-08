extends CharacterBody3D
class_name CityVehicle

const VISUAL_ASSET_LOADER = preload("res://scripts/visual_asset_loader.gd")

var vehicle_kind := "car"

@export var acceleration := 18.0
@export var max_speed := 28.0
@export var steering_speed := 1.8
@export var paint_color := Color(0.8, 0.08, 0.035)
@export var vehicle_label := "SPORTS CAR"
@export var is_supercar := false
@export_enum("Compact", "Sedan", "Sports", "SUV", "Off-road") var handling_profile := 2
var profile_damage_factor := 1.0
var current_speed := 0.0
var stock_max_speed := 28.0
@export var brake_strength := 34.0
@export var rolling_resistance := 2.8
@export var lateral_grip := 8.5
@export var handbrake_grip := 1.35
@export var steering_response := 7.0
@export var steering_low_speed_factor := 1.0
@export var steering_high_speed_factor := 0.42
var lateral_velocity := Vector3.ZERO
var steering_input := 0.0
var driver: CityPlayer
var camera: Camera3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var interact_lock := 0.0
var health := 100
var collision_lock := 0.0
var nitro := 100.0
var fuel := 100.0
var speed_upgrade_level := 0
var handling_upgrade_level := 0
var boost_lock := 0.0
var horn_flash_timer := 0.0
var reverse_lamp_left: MeshInstance3D
var reverse_lamp_right: MeshInstance3D
var brake_lamp_left: MeshInstance3D
var brake_lamp_right: MeshInstance3D
var previous_speed := 0.0
var fuel_warning_sent := false
var engine_temperature := 35.0
var weather_mode := 0
var overheating := false
var wheel_nodes: Array[MeshInstance3D] = []
var wheel_ground_rays: Array[RayCast3D] = []
var front_wheel_nodes: Array[MeshInstance3D] = []
var body_visual: MeshInstance3D
var cabin_visual: MeshInstance3D
var paint_surface_material: StandardMaterial3D
var front_crumple_panel: MeshInstance3D
var rear_crumple_panel: MeshInstance3D
var front_damage_ratio := 0.0
var rear_damage_ratio := 0.0
var imported_vehicle_model: Node3D
var imported_vehicle_base_position := Vector3.ZERO
var imported_vehicle_base_rotation := Vector3.ZERO
var imported_vehicle_wheels: Array[Node3D] = []
var imported_front_wheel_nodes: Array[Node3D] = []
var imported_vehicle_wheel_base_rotations: Dictionary = {}
var imported_vehicle_wheel_spin: Dictionary = {}
var cockpit_steering_wheel: MeshInstance3D
var cockpit_readout: Label3D
var door_pivots: Array[Node3D] = []
var doors_open := false
var camera_pivot: Node3D
var previous_horizontal_velocity := Vector3.ZERO
var suspension_phase := 0.0
var nitro_particles: CPUParticles3D
var supercar_exhaust_particles: Array[CPUParticles3D] = []
var engine_audio_player: AudioStreamPlayer3D
var engine_audio_playback: AudioStreamGeneratorPlayback
var engine_audio_phase := 0.0
var nitro_engagement := 0.0
var engine_audio_sample_rate := 22050.0
var damage_smoke: CPUParticles3D
var drift_particles: CPUParticles3D
var damage_sparks: CPUParticles3D
var left_indicators: Array[MeshInstance3D] = []
var right_indicators: Array[MeshInstance3D] = []
var left_signal := false
var right_signal := false
var hazard_signal := false
var indicator_clock := 0.0
var signal_timeout := 0.0
var front_lamp_material: StandardMaterial3D
var headlight_left: SpotLight3D
var headlight_right: SpotLight3D
var gear_index := 1
var transmission_manual := false
var wheel_slip := 0.0
var drift_angle := 0.0
var abs_pulse_timer := 0.0
var handbrake_active := false
var parking_brake_active := false
var speed_limiter_enabled := false
var speed_limiter_available := true
var speed_limiter_kmh := 80.0
var gear_display := "D1"
var engine_rpm := 850.0
var shift_timer := 0.0
var signal_steer_timer := 0.0
var abs_enabled := true
var traction_control_enabled := true
var stability_control_enabled := true
var service_braking := false
var drive_mode_index := 0
var drive_mode_name := "NORMAL"
var mode_speed_factor := 1.0
var mode_acceleration_factor := 1.0
var mode_fuel_factor := 1.0
var cruise_enabled := false
var cruise_speed := 0.0
var first_person_view := false
var engine_on := true
var headlights_on := false
var headlights_manual_override := false
var tyre_condition := 100.0
signal vehicle_health_changed(value: int)
signal vehicle_destroyed

func _ready() -> void:
	_apply_handling_profile()
	stock_max_speed = max_speed
	if is_supercar:
		speed_limiter_available = false
		speed_limiter_enabled = false
		vehicle_label = "NEON V12 SUPERCAR"
		max_speed = 240.0 / 3.6
		stock_max_speed = max_speed
		acceleration = 34.0
		steering_speed = 2.05
		lateral_grip = 12.0
		brake_strength = 48.0
		profile_damage_factor = 0.55
	floor_snap_length = 0.42
	floor_max_angle = deg_to_rad(48.0)
	floor_stop_on_slope = false
	name = vehicle_label.replace(" ", "")
	add_to_group("drivable_vehicles")
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.0, 4.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.65
	add_child(collision)
	var car_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(2.0, 0.8, 4.0)
	car_mesh.mesh = box
	car_mesh.position.y = 0.65
	body_visual = car_mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = paint_color
	paint_surface_material = paint
	paint.metallic = 0.55
	paint.roughness = 0.28
	car_mesh.material_override = paint
	add_child(car_mesh)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.65, 1.8)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.25, -0.15)
	cabin_visual = cabin
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.16, 0.2, 0.8)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cabin.material_override = glass
	add_child(cabin)
	front_crumple_panel = _create_crumple_panel("FrontCrumplePanel", Vector3(1.86, 0.22, 0.22), Vector3(0, 0.42, -1.96), paint)
	rear_crumple_panel = _create_crumple_panel("RearCrumplePanel", Vector3(1.86, 0.22, 0.22), Vector3(0, 0.42, 1.96), paint)
	if is_supercar:
		cabin_mesh.size = Vector3(1.42, 0.48, 1.35)
		cabin.position = Vector3(0, 1.18, -0.12)
		_build_supercar_visuals()
	# Driver cockpit: low-cost dashboard, steering wheel and live instrument display.
	var dashboard := MeshInstance3D.new()
	var dashboard_mesh := BoxMesh.new()
	dashboard_mesh.size = Vector3(1.82, 0.24, 0.58)
	dashboard.mesh = dashboard_mesh
	dashboard.position = Vector3(0.0, 1.03, 0.30)
	var dashboard_material := StandardMaterial3D.new()
	dashboard_material.albedo_color = Color(0.035, 0.045, 0.055)
	dashboard_material.roughness = 0.72
	dashboard.material_override = dashboard_material
	add_child(dashboard)
	cockpit_steering_wheel = MeshInstance3D.new()
	var steering_ring := TorusMesh.new()
	steering_ring.inner_radius = 0.29
	steering_ring.outer_radius = 0.36
	cockpit_steering_wheel.mesh = steering_ring
	cockpit_steering_wheel.position = Vector3(0.43, 1.17, -0.04)
	cockpit_steering_wheel.rotation.z = deg_to_rad(-12.0)
	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.018, 0.02, 0.025)
	cockpit_steering_wheel.material_override = wheel_material
	add_child(cockpit_steering_wheel)
	cockpit_readout = Label3D.new()
	cockpit_readout.name = "CockpitInstrumentDisplay"
	cockpit_readout.text = "0 KM/H  |  N\nRPM  850  |  FUEL 100%"
	cockpit_readout.font_size =  32
	cockpit_readout.pixel_size = 0.0035
	cockpit_readout.modulate = Color(0.35, 1.0, 0.72)
	cockpit_readout.position = Vector3(-0.38, 1.34, 0.02)
	cockpit_readout.rotation.y = PI
	add_child(cockpit_readout)
	# Four hinged door visuals; they add no extra collision bodies.
	for side in [-1.0, 1.0]:
		for row in [-1.0, 1.0]:
			var hinge := Node3D.new()
			hinge.name = "DoorHinge_%s_%s" % [str(int(side)), str(int(row))]
			hinge.position = Vector3(side * 0.79, 1.02, row * 0.58)
			add_child(hinge)
			var door := MeshInstance3D.new()
			var door_mesh := BoxMesh.new()
			door_mesh.size = Vector3(0.09, 0.55, 1.05)
			door.mesh = door_mesh
			door.position = Vector3(side * 0.34, -0.02, row * 0.02)
			var door_material := StandardMaterial3D.new()
			door_material.albedo_color = paint_color.darkened(0.08)
			door_material.metallic = 0.48
			door.material_override = door_material
			hinge.add_child(door)
			door_pivots.append(hinge)
	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color(0.035, 0.04, 0.045)
	for side in [-1, 1]:
		for axle in [-1, 1]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.43
			wheel_mesh.bottom_radius = 0.43
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side * 1.02, 0.43, axle * 1.25)
			wheel.material_override = wheel_mat
			add_child(wheel)
			wheel_nodes.append(wheel)
			var ground_ray := RayCast3D.new()
			ground_ray.position = Vector3(side * 1.02, 0.55, axle * 1.25)
			ground_ray.target_position = Vector3(0.0, -0.9, 0.0)
			ground_ray.enabled = true
			ground_ray.exclude_parent = true
			add_child(ground_ray)
			wheel_ground_rays.append(ground_ray)
			if axle == -1:
				front_wheel_nodes.append(wheel)
	var lamp_mat := StandardMaterial3D.new()
	front_lamp_material = lamp_mat
	lamp_mat.albedo_color = Color(1.0, 0.92, 0.68)
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color(1.0, 0.8, 0.42)
	for side in [-1, 1]:
		var lamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.42, 0.18, 0.08)
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(side * 0.62, 0.82, -2.02)
		lamp.material_override = lamp_mat
		add_child(lamp)
	headlight_left = SpotLight3D.new()
	headlight_left.position = Vector3(-0.62, 0.8, -2.05)
	headlight_left.rotation_degrees.x = -5
	headlight_left.spot_range = 28.0
	headlight_left.spot_angle = 32.0
	headlight_left.light_energy = 2.2
	headlight_left.visible = false
	add_child(headlight_left)
	headlight_right = SpotLight3D.new()
	headlight_right.position = Vector3(0.62, 0.8, -2.05)
	headlight_right.rotation_degrees.x = -5
	headlight_right.spot_range = 28.0
	headlight_right.spot_angle = 32.0
	headlight_right.light_energy = 2.2
	headlight_right.visible = false
	add_child(headlight_right)
	var reverse_mat := StandardMaterial3D.new()
	reverse_mat.albedo_color = Color(1.0, 0.95, 0.8)
	reverse_mat.emission_enabled = true
	reverse_mat.emission = Color(0.8, 0.8, 0.65)
	reverse_lamp_left = MeshInstance3D.new()
	var reverse_mesh := BoxMesh.new()
	reverse_mesh.size = Vector3(0.3, 0.12, 0.06)
	reverse_lamp_left.mesh = reverse_mesh
	reverse_lamp_left.position = Vector3(-0.62, 0.62, 2.02)
	reverse_lamp_left.material_override = reverse_mat
	reverse_lamp_left.visible = false
	add_child(reverse_lamp_left)
	reverse_lamp_right = MeshInstance3D.new()
	reverse_lamp_right.mesh = reverse_mesh
	reverse_lamp_right.position = Vector3(0.62, 0.62, 2.02)
	reverse_lamp_right.material_override = reverse_mat
	reverse_lamp_right.visible = false
	add_child(reverse_lamp_right)
	var brake_mat := StandardMaterial3D.new()
	brake_mat.albedo_color = Color(0.95, 0.025, 0.015)
	brake_mat.emission_enabled = true
	brake_mat.emission = Color(0.45, 0.005, 0.0)
	brake_lamp_left = MeshInstance3D.new()
	brake_lamp_left.mesh = reverse_mesh
	brake_lamp_left.position = Vector3(-0.62, 0.62, 2.02)
	brake_lamp_left.material_override = brake_mat
	brake_lamp_left.visible = false
	add_child(brake_lamp_left)
	brake_lamp_right = MeshInstance3D.new()
	brake_lamp_right.mesh = reverse_mesh
	brake_lamp_right.position = Vector3(0.62, 0.62, 2.02)
	brake_lamp_right.material_override = brake_mat
	brake_lamp_right.visible = false
	add_child(brake_lamp_right)
	for at in [Vector3(-0.82, 0.72, -2.04), Vector3(-0.82, 0.72, 2.04)]:
		left_indicators.append(_make_indicator(at))
	for at in [Vector3(0.82, 0.72, -2.04), Vector3(0.82, 0.72, 2.04)]:
		right_indicators.append(_make_indicator(at))
	nitro_particles = CPUParticles3D.new()
	nitro_particles.amount = 18 if not is_supercar else 42
	nitro_particles.lifetime = 0.28
	nitro_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	nitro_particles.emission_sphere_radius = 0.12
	nitro_particles.direction = Vector3(0, 0, 1)
	nitro_particles.spread = 12.0
	nitro_particles.initial_velocity_min = 3.0
	nitro_particles.initial_velocity_max = 6.0 if not is_supercar else 12.0
	nitro_particles.gravity = Vector3.ZERO
	nitro_particles.color = Color(0.15, 0.65, 1.0, 0.85) if not is_supercar else Color(0.05, 0.95, 1.0, 1.0)
	var flame := SphereMesh.new()
	flame.radius = 0.07 if not is_supercar else 0.13
	flame.height = 0.14 if not is_supercar else 0.32
	nitro_particles.mesh = flame
	nitro_particles.position = Vector3(0, 0.35, 2.08)
	nitro_particles.emitting = false
	add_child(nitro_particles)
	damage_smoke = CPUParticles3D.new()
	damage_smoke.amount = 12
	damage_smoke.lifetime = 1.4
	damage_smoke.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	damage_smoke.emission_sphere_radius = 0.22
	damage_smoke.direction = Vector3(0, 1, 0)
	damage_smoke.spread = 28.0
	damage_smoke.initial_velocity_min = 0.4
	damage_smoke.initial_velocity_max = 1.2
	damage_smoke.gravity = Vector3(0, 0.8, 0)
	damage_smoke.color = Color(0.22, 0.22, 0.22, 0.45)
	var smoke_mesh := SphereMesh.new()
	smoke_mesh.radius = 0.12
	smoke_mesh.height = 0.24
	damage_smoke.mesh = smoke_mesh
	damage_smoke.position = Vector3(0, 1.0, 1.65)
	damage_smoke.emitting = false
	add_child(damage_smoke)
	drift_particles = CPUParticles3D.new()
	drift_particles.amount = 14
	drift_particles.lifetime = 0.55
	drift_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	drift_particles.emission_box_extents = Vector3(1.1, 0.08, 0.55)
	drift_particles.direction = Vector3(0, 1, 0)
	drift_particles.spread = 25.0
	drift_particles.initial_velocity_min = 0.3
	drift_particles.initial_velocity_max = 1.0
	drift_particles.gravity = Vector3(0, 0.5, 0)
	drift_particles.color = Color(0.28, 0.28, 0.28, 0.4)
	var tire_smoke := SphereMesh.new()
	tire_smoke.radius = 0.1
	tire_smoke.height = 0.2
	drift_particles.mesh = tire_smoke
	drift_particles.position = Vector3(0, 0.28, 1.15)
	drift_particles.emitting = false
	add_child(drift_particles)
	damage_sparks = CPUParticles3D.new()
	damage_sparks.amount = 8
	damage_sparks.lifetime = 0.22
	damage_sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	damage_sparks.emission_sphere_radius = 0.18
	damage_sparks.direction = Vector3(0, 0.2, 0)
	damage_sparks.spread = 180.0
	damage_sparks.initial_velocity_min = 1.5
	damage_sparks.initial_velocity_max = 4.0
	damage_sparks.gravity = Vector3(0, -8, 0)
	damage_sparks.color = Color(1.0, 0.42, 0.06, 0.9)
	var spark_mesh := SphereMesh.new()
	spark_mesh.radius = 0.035
	spark_mesh.height = 0.07
	damage_sparks.mesh = spark_mesh
	damage_sparks.position = Vector3(0, 0.8, 1.7)
	damage_sparks.emitting = false
	add_child(damage_sparks)
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.6, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 3.4, 7.5)
	camera.rotation_degrees.x = -17
	camera_pivot.add_child(camera)
	_load_optional_vehicle_model()


func _add_supercar_piece(piece_name: String, piece_size: Vector3, piece_position: Vector3, material: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.name = piece_name
	var piece_mesh := BoxMesh.new()
	piece_mesh.size = piece_size
	piece.mesh = piece_mesh
	piece.position = piece_position
	piece.material_override = material
	add_child(piece)
	return piece

func _build_supercar_visuals() -> void:
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = paint_color.lightened(0.08)
	body_material.metallic = 0.82
	body_material.roughness = 0.19
	var trim_material := StandardMaterial3D.new()
	trim_material.albedo_color = Color(0.012, 0.018, 0.028)
	trim_material.metallic = 0.72
	trim_material.roughness = 0.24
	var neon_material := StandardMaterial3D.new()
	neon_material.albedo_color = Color(0.02, 0.82, 1.0)
	neon_material.emission_enabled = true
	neon_material.emission = Color(0.0, 0.72, 1.0) * 2.4
	neon_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_supercar_piece("FrontSculptedNose", Vector3(1.82, 0.2, 1.5), Vector3(0, 0.39, -1.34), body_material)
	_add_supercar_piece("RearAerodynamicDeck", Vector3(1.82, 0.2, 1.12), Vector3(0, 0.42, 1.38), body_material)
	_add_supercar_piece("FrontSplitter", Vector3(2.02, 0.09, 0.42), Vector3(0, 0.25, -2.0), trim_material)
	_add_supercar_piece("RearDiffuser", Vector3(1.72, 0.16, 0.38), Vector3(0, 0.25, 1.98), trim_material)
	for side in [-1.0, 1.0]:
		_add_supercar_piece("SideSkirt_%s" % str(int(side)), Vector3(0.12, 0.2, 2.72), Vector3(side * 0.96, 0.34, 0.0), trim_material)
		_add_supercar_piece("NeonSideStrip_%s" % str(int(side)), Vector3(0.035, 0.055, 2.42), Vector3(side * 1.015, 0.28, 0.0), neon_material)
		_add_supercar_piece("FrontCanard_%s" % str(int(side)), Vector3(0.34, 0.07, 0.48), Vector3(side * 0.78, 0.34, -1.86), trim_material)
		_add_supercar_piece("RearVent_%s" % str(int(side)), Vector3(0.36, 0.08, 0.58), Vector3(side * 0.62, 0.55, 1.38), trim_material)
	_add_supercar_piece("FrontNeonBar", Vector3(1.1, 0.035, 0.035), Vector3(0, 0.43, -2.04), neon_material)
	_add_supercar_piece("RearNeonBar", Vector3(1.1, 0.035, 0.035), Vector3(0, 0.48, 2.04), neon_material)
	var exhaust_material := StandardMaterial3D.new()
	exhaust_material.albedo_color = Color(0.12, 0.16, 0.2)
	exhaust_material.metallic = 0.95
	exhaust_material.roughness = 0.16
	for side in [-1.0, 1.0]:
		var exhaust := MeshInstance3D.new()
		exhaust.name = "TwinTitaniumExhaust_%s" % str(int(side))
		var exhaust_mesh := CylinderMesh.new()
		exhaust_mesh.top_radius = 0.105
		exhaust_mesh.bottom_radius = 0.105
		exhaust_mesh.height = 0.24
		exhaust.mesh = exhaust_mesh
		exhaust.rotation.x = PI * 0.5
		exhaust.position = Vector3(side * 0.38, 0.39, 2.12)
		exhaust.material_override = exhaust_material
		add_child(exhaust)
		var exhaust_glow := OmniLight3D.new()
		exhaust_glow.name = "ExhaustGlow_%s" % str(int(side))
		exhaust_glow.position = Vector3(side * 0.38, 0.39, 2.24)
		exhaust_glow.light_color = Color(0.02, 0.72, 1.0)
		exhaust_glow.light_energy = 0.65
		exhaust_glow.omni_range = 2.2
		add_child(exhaust_glow)
	var underglow := OmniLight3D.new()
	underglow.name = "NeonUnderglow"
	underglow.position = Vector3(0, 0.12, 0)
	underglow.light_color = Color(0.0, 0.55, 1.0)
	underglow.light_energy = 1.1
	underglow.omni_range = 5.0
	add_child(underglow)

	for side in [-1.0, 1.0]:
		var exhaust_flame := CPUParticles3D.new()
		exhaust_flame.name = "TwinNitroFlame_%s" % str(int(side))
		exhaust_flame.amount = 26
		exhaust_flame.lifetime = 0.2
		exhaust_flame.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		exhaust_flame.emission_sphere_radius = 0.045
		exhaust_flame.direction = Vector3(0, 0, 1)
		exhaust_flame.spread = 7.0
		exhaust_flame.initial_velocity_min = 8.0
		exhaust_flame.initial_velocity_max = 17.0
		exhaust_flame.gravity = Vector3.ZERO
		exhaust_flame.color = Color(0.08, 0.82, 1.0, 1.0)
		var exhaust_flame_mesh := SphereMesh.new()
		exhaust_flame_mesh.radius = 0.085
		exhaust_flame_mesh.height = 0.28
		exhaust_flame.mesh = exhaust_flame_mesh
		exhaust_flame.position = Vector3(side * 0.38, 0.39, 2.28)
		exhaust_flame.emitting = false
		add_child(exhaust_flame)
		supercar_exhaust_particles.append(exhaust_flame)
	engine_audio_player = AudioStreamPlayer3D.new()
	engine_audio_player.name = "ProceduralEngineAudio"
	engine_audio_player.max_distance = 95.0
	engine_audio_player.unit_size = 8.0
	var engine_stream := AudioStreamGenerator.new()
	engine_stream.mix_rate = int(engine_audio_sample_rate)
	engine_stream.buffer_length = 0.18
	engine_audio_player.stream = engine_stream
	engine_audio_player.volume_db = -13.0 if is_supercar else -19.0
	add_child(engine_audio_player)
	engine_audio_player.play()
	engine_audio_playback = engine_audio_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _update_engine_audio() -> void:
	if engine_audio_playback == null:
		return
	var rpm_ratio := clampf(engine_rpm / 7000.0, 0.0, 1.0)
	var base_frequency := (34.0 + rpm_ratio * 92.0) if engine_on and fuel > 0.0 else 16.0
	if is_supercar:
		base_frequency *= 1.12
	var amplitude := (0.12 + rpm_ratio * 0.13) if engine_on and fuel > 0.0 else 0.025
	if is_supercar:
		amplitude *= 1.2
	var frames_to_fill := engine_audio_playback.get_frames_available()
	for frame_index in range(frames_to_fill):
		var fundamental := sin(engine_audio_phase)
		var second_harmonic := sin(engine_audio_phase * 2.01) * 0.38
		var third_harmonic := sin(engine_audio_phase * 3.02) * 0.16
		var sample := (fundamental + second_harmonic + third_harmonic) * amplitude
		engine_audio_playback.push_frame(Vector2(sample, sample))
		engine_audio_phase = fposmod(engine_audio_phase + TAU * base_frequency / engine_audio_sample_rate, TAU)

func _apply_handling_profile() -> void:
	# Profiles tune the same vehicle controller without creating extra physics nodes.
	match handling_profile:
		0: # Compact: light, agile, modest top speed.
			max_speed *= 0.86
			acceleration *= 1.12
			steering_speed *= 1.16
			lateral_grip *= 1.12
			brake_strength *= 0.92
			profile_damage_factor = 0.92
		1: # Sedan: balanced everyday handling.
			max_speed *= 0.94
			acceleration *= 0.96
			steering_speed *= 0.96
			lateral_grip *= 1.0
			profile_damage_factor = 1.0
		2: # Sports: fast acceleration and sharper steering, lower grip margin.
			max_speed *= 1.12
			acceleration *= 1.18
			steering_speed *= 1.08
			lateral_grip *= 0.94
			brake_strength *= 1.12
			profile_damage_factor = 1.12
		3: # SUV: heavier feel and more stable steering.
			max_speed *= 0.90
			acceleration *= 0.88
			steering_speed *= 0.82
			lateral_grip *= 1.08
			brake_strength *= 0.96
			profile_damage_factor = 0.88
		4: # Off-road: slower, high grip and better rough-surface traction.
			max_speed *= 0.82
			acceleration *= 0.92
			steering_speed *= 0.90
			lateral_grip *= 1.28
			brake_strength *= 1.04
			profile_damage_factor = 0.78

func _make_indicator(at: Vector3) -> MeshInstance3D:
	var lamp := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.18, 0.12, 0.08)
	lamp.mesh = mesh
	lamp.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.48, 0.02)
	mat.emission_enabled = true
	mat.emission = Color(0.8, 0.2, 0.0)
	lamp.material_override = mat
	lamp.visible = false
	add_child(lamp)
	return lamp

func _physics_process(delta: float) -> void:
	collision_lock = maxf(0.0, collision_lock - delta)
	boost_lock = maxf(0.0, boost_lock - delta)
	horn_flash_timer = maxf(0.0, horn_flash_timer - delta)
	if front_lamp_material:
		front_lamp_material.emission = Color(1.0, 0.85, 0.25) if horn_flash_timer > 0.0 else Color(1.0, 0.8, 0.42)
	indicator_clock += delta
	signal_timeout = maxf(0.0, signal_timeout - delta)
	if signal_timeout <= 0.0 and not hazard_signal:
		left_signal = false
		right_signal = false
	var indicators_on := fposmod(indicator_clock, 0.75) < 0.38
	for lamp in left_indicators:
		lamp.visible = indicators_on and (left_signal or hazard_signal)
	for lamp in right_indicators:
		lamp.visible = indicators_on and (right_signal or hazard_signal)
	if damage_smoke:
		damage_smoke.emitting = health < 55
	if damage_sparks:
		damage_sparks.emitting = health < 25
	var door_angle := 0.92 if doors_open else 0.0
	for index in range(door_pivots.size()):
		var hinge := door_pivots[index]
		var side := -1.0 if index % 2 == 0 else 1.0
		var row := -1.0 if index < 2 else 1.0
		hinge.rotation.y = lerpf(hinge.rotation.y, door_angle * side * row, minf(1.0, delta * 5.5))
	if driver == null:
		if drift_particles:
			drift_particles.emitting = false
		if nitro_particles:
			nitro_particles.emitting = false
		return
	if Input.is_action_just_pressed("transmission_toggle"):
		transmission_manual = not transmission_manual
		shift_timer = 0.0
	if Input.is_action_just_pressed("gear_up") and transmission_manual and current_speed >= -0.5:
		gear_index = mini(5, gear_index + 1)
		shift_timer = 0.28
	if Input.is_action_just_pressed("gear_down") and transmission_manual and current_speed >= -0.5:
		gear_index = maxi(1, gear_index - 1)
		shift_timer = 0.28
	if Input.is_action_just_pressed("parking_brake"):
		parking_brake_active = not parking_brake_active
		if parking_brake_active:
			cruise_enabled = false
	# Pressing the accelerator deliberately releases the parking brake.
	if parking_brake_active and (Input.is_action_pressed("move_forward") or Input.is_action_pressed("move_back")):
		parking_brake_active = false
	if Input.is_action_just_pressed("speed_limiter"):
		speed_limiter_enabled = not speed_limiter_enabled
	if Input.is_action_just_pressed("door_toggle"):
		doors_open = not doors_open
	if Input.is_action_just_pressed("cruise_control"):
		if cruise_enabled:
			cruise_enabled = false
		elif current_speed > 5.0 and fuel > 0.0:
			cruise_enabled = true
			cruise_speed = current_speed
	if Input.is_action_just_pressed("camera_view"):
		first_person_view = not first_person_view
	if Input.is_action_just_pressed("engine_toggle"):
		if engine_on:
			engine_on = false
			cruise_enabled = false
		else:
			engine_on = fuel > 0.0 and health > 0
	if Input.is_action_just_pressed("headlights_toggle"):
		headlights_manual_override = true
		headlights_on = not headlights_on
		set_headlights(headlights_on)
	if Input.is_action_just_pressed("drive_mode"):
		drive_mode_index = (drive_mode_index + 1) % 3
		match drive_mode_index:
			0:
				drive_mode_name = "NORMAL"
				mode_speed_factor = 1.0
				mode_acceleration_factor = 1.0
				mode_fuel_factor = 1.0
			1:
				drive_mode_name = "SPORT"
				mode_speed_factor = 1.12
				mode_acceleration_factor = 1.25
				mode_fuel_factor = 1.18
			2:
				drive_mode_name = "ECO"
				mode_speed_factor = 0.84
				mode_acceleration_factor = 0.78
				mode_fuel_factor = 0.72
	var exhaust_boost_active := is_supercar and engine_on and Input.is_action_pressed("nitro") and Input.is_action_pressed("move_forward") and nitro > 0.0 and fuel > 0.0 and not overheating
	if nitro_particles:
		nitro_particles.emitting = engine_on and Input.is_action_pressed("nitro") and Input.is_action_pressed("move_forward") and nitro > 0.0 and fuel > 0.0
	for exhaust_flame in supercar_exhaust_particles:
		exhaust_flame.emitting = exhaust_boost_active
	if drift_particles:
		drift_particles.emitting = Input.is_action_pressed("handbrake") and absf(current_speed) > 8.0
	if Input.is_action_just_pressed("indicator_left"):
		left_signal = not left_signal
		right_signal = false
		hazard_signal = false
		signal_steer_timer = 0.0
		signal_timeout = 8.0 if left_signal else 0.0
	if Input.is_action_just_pressed("indicator_right"):
		right_signal = not right_signal
		left_signal = false
		hazard_signal = false
		signal_steer_timer = 0.0
		signal_timeout = 8.0 if right_signal else 0.0
	if Input.is_action_just_pressed("hazard_lights"):
		hazard_signal = not hazard_signal
		left_signal = false
		right_signal = false
		signal_timeout = 0.0
	interact_lock = maxf(0.0, interact_lock - delta)
	if interact_lock == 0.0 and Input.is_action_just_pressed("interact"):
		exit_vehicle()
		return
	if engine_on and not overheating and Input.is_action_pressed("nitro") and Input.is_action_pressed("move_forward") and nitro > 0.0 and fuel > 0.0:
		nitro = maxf(0.0, nitro - 28.0 * delta)
	else:
		nitro = minf(100.0, nitro + 10.0 * delta)
	if Input.is_action_just_pressed("horn"):
		boost_lock = 0.35
		horn_flash_timer = 0.35
	var forward_pedal := Input.get_action_strength("move_forward")
	var reverse_pedal := Input.get_action_strength("move_back")
	var steer := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var throttle := 0.0
	service_braking = false
	# The opposite pedal brakes first; reverse engages only after the car nearly stops.
	if forward_pedal > reverse_pedal:
		if current_speed < -1.0:
			service_braking = true
		else:
			throttle = forward_pedal
	elif reverse_pedal > forward_pedal:
		if current_speed > 1.0:
			service_braking = true
		else:
			throttle = -reverse_pedal
	if fuel <= 0.0:
		engine_on = false
	if not engine_on or parking_brake_active:
		throttle = 0.0
		cruise_enabled = false
	var engine_load := (absf(throttle) + (0.18 if cruise_enabled else 0.0) + (0.8 if Input.is_action_pressed("nitro") and throttle > 0.05 and nitro > 0.0 and fuel > 0.0 else 0.0)) if engine_on else 0.0
	var cooling_rate := 1.1 if not engine_on or (absf(throttle) < 0.05 and not cruise_enabled) else 0.25
	engine_temperature = clampf(engine_temperature + engine_load * 1.6 * delta - cooling_rate * delta, 25.0, 125.0)
	overheating = engine_temperature >= 100.0
	if overheating:
		throttle *= 0.55
		current_speed = minf(current_speed, max_speed * 0.68)
	if fuel <= 0.0:
		throttle = 0.0
	elif engine_on and (absf(throttle) > 0.05 or cruise_enabled):
		fuel = maxf(0.0, fuel - 0.32 * mode_fuel_factor * delta * (1.0 + absf(current_speed) / maxf(1.0, max_speed)))
	var braking := Input.is_action_pressed("handbrake")
	handbrake_active = braking
	if service_braking or braking or reverse_pedal > 0.05 or forward_pedal > 0.05 or fuel <= 0.0:
		cruise_enabled = false
	var damage_factor := lerpf(0.82, 1.0, float(health) / 100.0) if is_supercar else lerpf(0.68, 1.0, float(health) / 100.0)
	var nitro_active := engine_on and Input.is_action_pressed("nitro") and throttle > 0.05 and nitro > 0.0 and fuel > 0.0 and not overheating
	var speed_cap := 0.35 if throttle < -0.05 else (1.0 if is_supercar and nitro_active else (1.45 if nitro_active else 1.0))
	if transmission_manual and throttle > 0.05:
		var manual_gear_caps := [0.20, 0.38, 0.58, 0.80, 1.0]
		speed_cap = minf(speed_cap, float(manual_gear_caps[clampi(gear_index - 1, 0, 4)]))
	var target_speed := throttle * max_speed * damage_factor * mode_speed_factor * speed_cap
	if is_supercar:
		target_speed = clampf(target_speed, -max_speed * 0.35, max_speed)
	if speed_limiter_available and speed_limiter_enabled and target_speed > 0.0:
		target_speed = minf(target_speed, speed_limiter_kmh / 3.6)
	if cruise_enabled and speed_limiter_available and speed_limiter_enabled:
		cruise_speed = minf(cruise_speed, speed_limiter_kmh / 3.6)
	# Smoothly bring an already-fast vehicle down to the selected limiter speed.
	if speed_limiter_available and speed_limiter_enabled and current_speed > speed_limiter_kmh / 3.6:
		current_speed = move_toward(current_speed, speed_limiter_kmh / 3.6, brake_strength * 0.55 * delta)
	nitro_engagement = move_toward(nitro_engagement, 1.0 if nitro_active else 0.0, delta * (5.0 if nitro_active else 8.0))
	var acceleration_factor := mode_acceleration_factor * lerpf(1.0, 1.8, nitro_engagement)
	if absf(throttle) < 0.05:
		if cruise_enabled:
			current_speed = move_toward(current_speed, cruise_speed, acceleration * 0.45 * delta)
		else:
			current_speed = move_toward(current_speed, 0.0, rolling_resistance * delta)
	else:
		current_speed = move_toward(current_speed, target_speed, acceleration * acceleration_factor * delta)
	if service_braking:
		# ABS pulses the braking force under hard deceleration to preserve steering control.
		abs_pulse_timer = fposmod(abs_pulse_timer + delta, 0.12)
		var abs_release := abs_enabled and abs_pulse_timer > 0.085 and absf(current_speed) > 8.0
		if not abs_release:
			current_speed = move_toward(current_speed, 0.0, brake_strength * delta * (1.0 if abs_enabled else 1.25))
	if braking:
		# Handbrake locks rear traction for rotation; it should not behave like the foot brake.
		current_speed = move_toward(current_speed, 0.0, brake_strength * 0.42 * delta)
	if parking_brake_active:
		current_speed = move_toward(current_speed, 0.0, brake_strength * 1.6 * delta)
		lateral_velocity = lateral_velocity.move_toward(Vector3.ZERO, lateral_grip * 2.5 * delta)
	_update_transmission(delta, throttle)
	_update_engine_audio()
	if reverse_lamp_left:
		reverse_lamp_left.visible = current_speed < -0.5
	if brake_lamp_left:
		var brake_lights_active := braking or parking_brake_active or service_braking or (absf(previous_speed) > absf(current_speed) + 1.5)
		brake_lamp_left.visible = brake_lights_active
		brake_lamp_right.visible = brake_lights_active
	previous_speed = current_speed
	if reverse_lamp_right:
		reverse_lamp_right.visible = current_speed < -0.5
	for wheel in wheel_nodes:
		wheel.rotate_x(current_speed * delta / 0.43)
	for imported_wheel in imported_vehicle_wheels:
		if not is_instance_valid(imported_wheel):
			continue
		var base_rotation: Vector3 = imported_vehicle_wheel_base_rotations.get(imported_wheel, imported_wheel.rotation)
		var spin_angle: float = float(imported_vehicle_wheel_spin.get(imported_wheel, 0.0)) + current_speed * delta / 0.43
		imported_vehicle_wheel_spin[imported_wheel] = spin_angle
		var steering_angle := -steering_input * 0.42 if imported_front_wheel_nodes.has(imported_wheel) else 0.0
		imported_wheel.rotation = Vector3(base_rotation.x + spin_angle, base_rotation.y + steering_angle, base_rotation.z)
	for wheel in front_wheel_nodes:
		wheel.rotation.y = -steering_input * 0.42
	if cockpit_steering_wheel:
		cockpit_steering_wheel.rotation.z = deg_to_rad(-12.0) - steering_input * 0.72
	if cockpit_readout:
		var cockpit_speed := int(absf(current_speed) * 3.6)
		cockpit_readout.text = "%d KM/H  |  %s\nRPM %d  |  FUEL %d%%\nSLIP %d%%  |  %s" % [cockpit_speed, gear_display, int(engine_rpm), int(fuel), int(wheel_slip * 100.0), "PARK" if parking_brake_active else ("LIMIT" if speed_limiter_enabled else "ABS ON" if abs_enabled else "ABS OFF")]
		cockpit_readout.modulate = Color(1.0, 0.32, 0.22) if health < 25 else (Color(1.0, 0.72, 0.24) if fuel < 20 else Color(0.35, 1.0, 0.72))
	if camera:
		var target_fov := lerpf(74.0, 88.0, clampf(absf(current_speed) / maxf(1.0, max_speed * 1.4), 0.0, 1.0))
		camera.fov = lerpf(camera.fov, target_fov, minf(1.0, delta * 3.5))
		var chase_camera_target := Vector3(0.0, 3.4 + clampf(absf(current_speed) / maxf(1.0, max_speed) * 0.45, 0.0, 0.45), 7.5 + clampf(absf(current_speed) * 0.035, 0.0, 1.0))
		var camera_target := Vector3(0.0, 0.18, 0.38) if first_person_view else chase_camera_target
		camera.position = camera.position.lerp(camera_target, minf(1.0, delta * 3.5))
		var camera_pitch := deg_to_rad(-5.0) if first_person_view else deg_to_rad(-17.0)
		camera.rotation.x = lerpf(camera.rotation.x, camera_pitch, minf(1.0, delta * 3.5))
	steering_input = move_toward(steering_input, steer, steering_response * delta)
	if (left_signal and steering_input < -0.35) or (right_signal and steering_input > 0.35):
		signal_steer_timer += delta
	else:
		signal_steer_timer = 0.0
	if signal_steer_timer >= 0.65:
		left_signal = false
		right_signal = false
		signal_timeout = 0.0
		signal_steer_timer = 0.0
	if absf(current_speed) > 0.5:
		var speed_ratio := clampf(absf(current_speed) / 12.0, 0.0, 1.0)
		var low_speed_factor := lerpf(steering_low_speed_factor, steering_high_speed_factor, speed_ratio)
		var drift_factor := 1.28 if braking and absf(current_speed) > 8.0 else 1.0
		var weather_grip := 0.72 if weather_mode == 2 else 1.0
		var upgrade_factor := 1.0 + handling_upgrade_level * 0.10
		rotate_y(-steering_input * steering_speed * low_speed_factor * upgrade_factor * drift_factor * weather_grip * delta * signf(current_speed))
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var tyre_grip := lerpf(0.42, 1.0, clampf(tyre_condition / 100.0, 0.0, 1.0))
	var weather_factor := 0.58 if weather_mode == 2 else (0.84 if weather_mode == 1 else 1.0)
	var grip := lateral_grip * tyre_grip * weather_factor
	if braking and absf(current_speed) > 6.0:
		grip = handbrake_grip * tyre_grip * 0.72
	if wheel_slip > 0.18 and traction_control_enabled and not braking:
		grip *= 1.0 - minf(0.28, wheel_slip * 0.35)
	var lateral_accel := right * steering_input * current_speed * (0.20 if braking else 0.075)
	lateral_velocity += lateral_accel * delta
	lateral_velocity = lateral_velocity.move_toward(Vector3.ZERO, grip * delta * maxf(1.0, absf(current_speed) / 8.0))
	if stability_control_enabled and not braking and lateral_velocity.length() > maxf(2.0, absf(current_speed) * 0.22):
		lateral_velocity = lateral_velocity.move_toward(Vector3.ZERO, lateral_grip * 1.8 * delta)
	if traction_control_enabled and absf(throttle) > 0.05 and lateral_velocity.length() > maxf(3.0, absf(current_speed) * 0.28):
		lateral_velocity *= 0.94
	wheel_slip = clampf(lateral_velocity.length() / maxf(4.0, absf(current_speed)), 0.0, 1.0)
	var velocity_direction := Vector3(velocity.x, 0.0, velocity.z).normalized()
	var drift_cross := forward.cross(velocity_direction).y if velocity_direction.length() > 0.1 else 0.0
	drift_angle = rad_to_deg(acos(clampf(forward.dot(velocity_direction), -1.0, 1.0))) * signf(drift_cross) if velocity_direction.length() > 0.1 else 0.0
	var desired_horizontal := forward * current_speed + lateral_velocity
	velocity.x = desired_horizontal.x
	velocity.z = desired_horizontal.z
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	var impact_speed := absf(current_speed)
	var horizontal_acceleration := (Vector3(velocity.x, 0.0, velocity.z) - previous_horizontal_velocity) / maxf(delta, 0.0001)
	previous_horizontal_velocity = Vector3(velocity.x, 0.0, velocity.z)
	_update_vehicle_visuals(delta, horizontal_acceleration)
	move_and_slide()
	_update_wheel_grounding(delta)
	if braking and absf(current_speed) > 14.0 and lateral_velocity.length() > 2.0:
		var wear_rate := 0.075 * clampf(absf(current_speed) / 24.0, 0.5, 1.8) * clampf(lateral_velocity.length() / 5.0, 0.4, 1.5)
		tyre_condition = maxf(0.0, tyre_condition - wear_rate * delta)
	if get_slide_collision_count() > 0 and impact_speed > 9.0 and collision_lock <= 0.0:
		take_damage(int(impact_speed * 1.2 * profile_damage_factor))
		if impact_speed > 15.0:
			tyre_condition = maxf(0.0, tyre_condition - impact_speed * 0.32)
		current_speed *= 0.55
		lateral_velocity *= 0.35
		previous_horizontal_velocity *= 0.25
		collision_lock = 0.8
	elif get_slide_collision_count() > 0:
		lateral_velocity *= 0.5

func _update_wheel_grounding(delta: float) -> void:
	for index in range(mini(wheel_nodes.size(), wheel_ground_rays.size())):
		var wheel := wheel_nodes[index]
		var ground_ray := wheel_ground_rays[index]
		ground_ray.force_raycast_update()
		var target_height := 0.43
		if ground_ray.is_colliding():
			var local_contact := to_local(ground_ray.get_collision_point())
			target_height = clampf(local_contact.y + 0.43, 0.22, 0.68)
		var wheel_bounce := 0.025 * clampf(absf(current_speed) / 12.0, 0.0, 1.0)
		var axle_phase := 0.0 if index % 2 == 0 else PI
		target_height += sin(suspension_phase + axle_phase) * wheel_bounce
		wheel.position.y = lerpf(wheel.position.y, target_height, minf(1.0, delta * 16.0))

func _update_transmission(delta: float, throttle: float) -> void:
	shift_timer = maxf(0.0, shift_timer - delta)
	if not engine_on:
		gear_display = "OFF"
		engine_rpm = 0.0
		return
	if current_speed < -0.5:
		gear_display = "R"
		engine_rpm = clampf(900.0 + absf(current_speed) / maxf(1.0, max_speed * 0.32) * 5200.0, 900.0, 6200.0)
		return
	var ratio := clampf(current_speed / maxf(1.0, max_speed), 0.0, 1.0)
	var thresholds := [0.18, 0.36, 0.55, 0.76]
	var desired_gear := 1
	for threshold in thresholds:
		if ratio > float(threshold):
			desired_gear += 1
	if not transmission_manual and desired_gear != gear_index and shift_timer <= 0.0:
		gear_index = desired_gear
		shift_timer = 0.32
	gear_display = ("M" if transmission_manual else "D") + str(gear_index)
	var lower_ratio := float(gear_index - 1) * 0.19
	var gear_progress := clampf((ratio - lower_ratio) / 0.19, 0.0, 1.0)
	if transmission_manual and absf(throttle) > 0.1:
		gear_progress = clampf(absf(throttle) * 0.35 + ratio / maxf(0.2, float(gear_index) * 0.2), 0.0, 1.0)
	var rpm_target := 900.0 + gear_progress * 5000.0 + absf(throttle) * 350.0
	if shift_timer > 0.0:
		rpm_target *= 0.82
	engine_rpm = lerpf(engine_rpm, clampf(rpm_target, 850.0, 6500.0), minf(1.0, delta * 7.0))

func get_driving_status() -> String:
	var limiter_text := "NO LIMIT" if not speed_limiter_available else ("LIMIT %d" % int(speed_limiter_kmh) if speed_limiter_enabled else "LIMIT OFF")
	var parking_text := "PARK BRAKE" if parking_brake_active else "PARK OFF"
	var assists := ("ABS" if abs_enabled else "ABS OFF") + " | " + ("TCS" if traction_control_enabled else "TCS OFF") + " | " + ("MANUAL" if transmission_manual else "AUTO")
	var cruise_text := "CRUISE %d" % int(cruise_speed * 3.6) if cruise_enabled else "CRUISE OFF"
	var engine_text := "ENGINE ON" if engine_on else ("NO FUEL" if fuel <= 0.0 else "ENGINE OFF")
	var damage_text := "BODY %d%%" % health
	var door_text := "DOORS OPEN" if doors_open else "DOORS CLOSED"
	return "%s | %d RPM | %s | %s | %s | %s | FUEL %d%% | TYRE %d%% | SLIP %d%% (%+.0f deg) | %s | %s | %s | %s" % [gear_display, int(engine_rpm), drive_mode_name, cruise_text, limiter_text, parking_text, int(fuel), int(tyre_condition), int(wheel_slip * 100.0), drift_angle, damage_text, door_text, engine_text, assists]

func _update_vehicle_visuals(delta: float, horizontal_acceleration: Vector3) -> void:
	suspension_phase += delta * (5.0 + absf(current_speed) * 0.18)
	var suspension_bob := sin(suspension_phase) * 0.018 * clampf(absf(current_speed) / 8.0, 0.0, 1.0)
	var local_accel := global_transform.basis.inverse() * horizontal_acceleration
	var target_pitch := clampf(local_accel.z * 0.006, -0.09, 0.09)
	var target_roll := clampf(-local_accel.x * 0.007 - steering_input * clampf(absf(current_speed) / 22.0, 0.0, 1.0) * 0.08, -0.13, 0.13)
	if body_visual:
		body_visual.position.y = lerpf(body_visual.position.y, 0.65 + suspension_bob, minf(1.0, delta * 8.0))
		body_visual.rotation.x = lerpf(body_visual.rotation.x, target_pitch, minf(1.0, delta * 5.0))
		body_visual.rotation.z = lerpf(body_visual.rotation.z, target_roll, minf(1.0, delta * 5.0))
	if cabin_visual:
		cabin_visual.position.y = lerpf(cabin_visual.position.y, 1.25 + suspension_bob * 0.7, minf(1.0, delta * 8.0))
		cabin_visual.rotation.x = lerpf(cabin_visual.rotation.x, target_pitch * 0.65, minf(1.0, delta * 5.0))
		cabin_visual.rotation.z = lerpf(cabin_visual.rotation.z, target_roll * 0.65, minf(1.0, delta * 5.0))
	# Imported GLBs use a single visual root, so apply chassis pitch/roll there
	# rather than leaving the high-quality model visually rigid while driving.
	if imported_vehicle_model and is_instance_valid(imported_vehicle_model):
		var roll_scale := 1.0
		var bob_scale := 1.0
		if vehicle_kind == "motorcycle":
			roll_scale = 1.65
			bob_scale = 0.7
		elif vehicle_kind == "truck":
			roll_scale = 0.58
			bob_scale = 1.25
		var imported_target_rotation := imported_vehicle_base_rotation + Vector3(target_pitch * 0.72, 0.0, target_roll * roll_scale)
		var imported_target_position := imported_vehicle_base_position + Vector3(0.0, suspension_bob * bob_scale, 0.0)
		imported_vehicle_model.rotation.x = lerpf(imported_vehicle_model.rotation.x, imported_target_rotation.x, minf(1.0, delta * 5.0))
		imported_vehicle_model.rotation.z = lerpf(imported_vehicle_model.rotation.z, imported_target_rotation.z, minf(1.0, delta * 5.0))
		imported_vehicle_model.position.y = lerpf(imported_vehicle_model.position.y, imported_target_position.y, minf(1.0, delta * 8.0))

func take_damage(amount: int) -> void:
	health = maxi(0, health - amount)
	if current_speed >= 0.0:
		front_damage_ratio = clampf(front_damage_ratio + float(amount) / 150.0, 0.0, 1.0)
	else:
		rear_damage_ratio = clampf(rear_damage_ratio + float(amount) / 150.0, 0.0, 1.0)
	_update_damage_deformation()
	if damage_smoke:
		damage_smoke.emitting = health < 55
	vehicle_health_changed.emit(health)
	if health == 0:
		vehicle_destroyed.emit()
		current_speed = 0.0
		if driver:
			exit_vehicle()
			global_position += Vector3(0, 0.5, 0)
		health = 100
		front_damage_ratio = 0.0
		rear_damage_ratio = 0.0
		_update_damage_deformation()
		vehicle_health_changed.emit(health)

func _update_damage_deformation() -> void:
	# Progressive visual compression reflects damage without extra physics bodies.
	if body_visual:
		var damage_ratio := 1.0 - float(health) / 100.0
		body_visual.scale = Vector3(1.0 - damage_ratio * 0.055, 1.0 - damage_ratio * 0.14, 1.0 - damage_ratio * 0.045)
	if cabin_visual:
		var cabin_damage := 1.0 - float(health) / 100.0
		cabin_visual.scale = Vector3(1.0 - cabin_damage * 0.025, 1.0 - cabin_damage * 0.045, 1.0 - cabin_damage * 0.025)
	if front_crumple_panel:
		front_crumple_panel.scale.z = 1.0 - front_damage_ratio * 0.62
		front_crumple_panel.position.z = -1.96 + front_damage_ratio * 0.19
		front_crumple_panel.rotation.x = front_damage_ratio * 0.16
	if rear_crumple_panel:
		rear_crumple_panel.scale.z = 1.0 - rear_damage_ratio * 0.62
		rear_crumple_panel.position.z = 1.96 - rear_damage_ratio * 0.19
		rear_crumple_panel.rotation.x = -rear_damage_ratio * 0.16


func _create_crumple_panel(panel_name: String, panel_size: Vector3, panel_position: Vector3, material: Material) -> MeshInstance3D:
	var panel := MeshInstance3D.new()
	panel.name = panel_name
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = panel_size
	panel.mesh = panel_mesh
	panel.position = panel_position
	panel.material_override = material
	add_child(panel)
	return panel


func _load_optional_vehicle_model() -> void:
	var label_lower := vehicle_label.to_lower()
	var asset_path := ""
	var target_height := 1.65
	if is_supercar:
		asset_path = "res://assets/vehicles/supercar.glb"
	elif label_lower.contains("motorcycle") or label_lower.contains("bike"):
		asset_path = "res://assets/vehicles/street-motorcycle.glb"
		target_height = 1.35
	elif label_lower.contains("truck") or label_lower.contains("pickup"):
		asset_path = "res://assets/vehicles/extended-cab-pickup.glb"
		target_height = 1.9
	elif label_lower.contains("sports"):
		asset_path = "res://assets/vehicles/white-sports-car-with-rear-wing.glb"
		target_height = 1.5
	else:
		var asset_name: String = ["compact", "sedan", "sports", "suv", "offroad"][clampi(handling_profile, 0, 4)]
		asset_path = "res://assets/vehicles/%s.glb" % asset_name
	if not ResourceLoader.exists(asset_path):
		return
	imported_vehicle_model = VISUAL_ASSET_LOADER.attach_optional_model(self, asset_path, null, target_height)
	if imported_vehicle_model:
		imported_vehicle_base_position = imported_vehicle_model.position
		imported_vehicle_base_rotation = imported_vehicle_model.rotation
		# Imported GLBs supply their own body and wheel meshes. Keep the vehicle's
		# gameplay collision, camera, raycasts, particles and audio; hide duplicate
		# procedural visual accessories.
		for child in get_children():
			if child == imported_vehicle_model or child is CollisionShape3D or child is RayCast3D or child == camera_pivot:
				continue
			if child is VisualInstance3D or door_pivots.has(child):
				(child as Node3D).visible = false
		imported_vehicle_wheels.clear()
		imported_front_wheel_nodes.clear()
		imported_vehicle_wheel_base_rotations.clear()
		imported_vehicle_wheel_spin.clear()
		for node in imported_vehicle_model.find_children("*", "Node3D", true, false):
			var node_name := node.name.to_lower()
			if node_name.contains("wheel") or node_name.contains("tyre"):
				var imported_wheel := node as Node3D
				imported_vehicle_wheels.append(imported_wheel)
				imported_vehicle_wheel_base_rotations[imported_wheel] = imported_wheel.rotation
				imported_vehicle_wheel_spin[imported_wheel] = 0.0
				if node_name.contains("front") or node_name.contains("_fl") or node_name.contains("_fr"):
					imported_front_wheel_nodes.append(imported_wheel)
		if imported_vehicle_wheels.is_empty():
			push_warning("Imported vehicle has no named wheel nodes; keeping procedural wheels visible: " + asset_path)
		else:
			for wheel in wheel_nodes:
				wheel.visible = false
			_fit_imported_vehicle_collision()


func _fit_imported_vehicle_collision() -> void:
	if imported_vehicle_model == null:
		return
	var collision := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision == null or not (collision.shape is BoxShape3D):
		return
	var min_bound := Vector3(INF, INF, INF)
	var max_bound := Vector3(-INF, -INF, -INF)
	var inverse_vehicle := global_transform.affine_inverse()
	for node in imported_vehicle_model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var bounds := mesh_node.mesh.get_aabb()
		var relative := inverse_vehicle * mesh_node.global_transform
		for corner_index in range(8):
			var corner := bounds.position + Vector3(
				bounds.size.x if corner_index & 1 else 0.0,
				bounds.size.y if corner_index & 2 else 0.0,
				bounds.size.z if corner_index & 4 else 0.0
			)
			var point := relative * corner
			min_bound = min_bound.min(point)
			max_bound = max_bound.max(point)
	if min_bound.x == INF:
		return
	var fitted_size := max_bound - min_bound + Vector3(0.16, 0.12, 0.2)
	if fitted_size.x < 0.35 or fitted_size.y < 0.5 or fitted_size.z < 0.7:
		push_warning("Imported vehicle bounds are too small for automatic collision fitting.")
		return
	(collision.shape as BoxShape3D).size = fitted_size
	collision.position = (min_bound + max_bound) * 0.5


func set_weather(mode: int) -> void:
	weather_mode = clampi(mode, 0, 2)
	if paint_surface_material:
		paint_surface_material.roughness = [0.28, 0.38, 0.16][weather_mode]
		paint_surface_material.metallic = 0.55 if weather_mode != 2 else 0.68

func set_headlights(enabled: bool) -> void:
	if headlight_left:
		headlight_left.visible = enabled
	if headlight_right:
		headlight_right.visible = enabled

func repair() -> void:
	health = 100
	front_damage_ratio = 0.0
	rear_damage_ratio = 0.0
	_update_damage_deformation()
	tyre_condition = 100.0
	engine_temperature = 35.0
	overheating = false
	engine_on = fuel > 0.0
	vehicle_health_changed.emit(health)

func upgrade_speed() -> void:
	speed_upgrade_level = mini(3, speed_upgrade_level + 1)
	max_speed = stock_max_speed + float(speed_upgrade_level) * 4.0

func upgrade_handling() -> void:
	handling_upgrade_level = mini(3, handling_upgrade_level + 1)

func repaint(color: Color) -> void:
	paint_color = color
	var body := get_child(1) as MeshInstance3D
	if body:
		var paint := StandardMaterial3D.new()
		paint.albedo_color = color
		paint_surface_material = paint
		paint.metallic = 0.55
		paint.roughness = [0.28, 0.38, 0.16][weather_mode]
		if front_crumple_panel:
			front_crumple_panel.material_override = paint
		if rear_crumple_panel:
			rear_crumple_panel.material_override = paint
		paint.roughness = 0.28
		body.material_override = paint

func refuel() -> void:
	fuel = 100.0
	fuel_warning_sent = false

func enter_vehicle(player: CityPlayer) -> void:
	if driver != null:
		return
	driver = player
	interact_lock = 0.25
	player.set_driving(true)
	camera.current = true

func exit_vehicle() -> void:
	if driver == null:
		return
	var old_driver := driver
	driver = null
	cruise_enabled = false
	engine_on = false
	left_signal = false
	right_signal = false
	current_speed = 0.0
	lateral_velocity = Vector3.ZERO
	steering_input = 0.0
	previous_horizontal_velocity = Vector3.ZERO
	old_driver.global_position = global_position + global_transform.basis.x * 2.0 + Vector3.UP * 0.2
	old_driver.set_driving(false)
	var player_camera := old_driver.get_node_or_null("CameraPivot/Camera3D")
	if player_camera is Camera3D:
		player_camera.current = true
