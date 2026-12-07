extends Node3D
class_name CityPoliceHelicopter

var target: Node3D
var search_position := Vector3.ZERO
var searching := false
var wanted_level := 3
var orbit_angle := 0.0
var rotor: MeshInstance3D
var tail_rotor: MeshInstance3D
var searchlight: SpotLight3D
var beacon_red: OmniLight3D
var beacon_blue: OmniLight3D

func _ready() -> void:
	name = "PoliceAirSupport"
	add_to_group("police_helicopters")
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.1, 0.85, 4.0)
	body.mesh = body_mesh
	body.position.y = 0.0
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.08, 0.12, 0.17)
	body_material.metallic = 0.55
	body.material_override = body_material
	add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.75, 1.0, 1.65)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0.0, 0.15, -0.35)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.3, 0.38)
	glass.metallic = 0.35
	cabin.material_override = glass
	add_child(cabin)

	rotor = _make_rotor(Vector3(0.0, 0.65, 0.0), Vector3(7.0, 0.07, 0.18))
	tail_rotor = _make_rotor(Vector3(0.0, 0.0, 2.05), Vector3(0.12, 0.08, 0.9))
	var tail_boom := MeshInstance3D.new()
	var boom_mesh := BoxMesh.new()
	boom_mesh.size = Vector3(0.18, 0.18, 2.1)
	tail_boom.mesh = boom_mesh
	tail_boom.position = Vector3(0.0, 0.18, 1.85)
	tail_boom.material_override = body_material
	add_child(tail_boom)

	searchlight = SpotLight3D.new()
	searchlight.light_color = Color(0.78, 0.88, 1.0)
	searchlight.light_energy = 3.0
	searchlight.spot_range = 55.0
	searchlight.spot_angle = 28.0
	searchlight.position = Vector3(0.0, -0.35, -0.5)
	add_child(searchlight)
	beacon_red = _make_beacon(Color(1.0, 0.03, 0.02), Vector3(-0.75, 0.55, 0.0))
	beacon_blue = _make_beacon(Color(0.03, 0.2, 1.0), Vector3(0.75, 0.55, 0.0))

func _make_rotor(at: Vector3, dimensions: Vector3) -> MeshInstance3D:
	var blade := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	blade.mesh = mesh
	blade.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.14, 0.16)
	blade.material_override = material
	add_child(blade)
	return blade

func _make_beacon(color: Color, at: Vector3) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = 1.5
	light.omni_range = 8.0
	add_child(light)
	return light

func _process(delta: float) -> void:
	orbit_angle += delta * 0.42
	if rotor:
		rotor.rotation.y += delta * 32.0
	if tail_rotor:
		tail_rotor.rotation.z += delta * 38.0
	if beacon_red:
		beacon_red.visible = sin(Time.get_ticks_msec() * 0.012) > 0.0
	if beacon_blue:
		beacon_blue.visible = not beacon_red.visible
	var focus := search_position
	if target != null and is_instance_valid(target):
		focus = target.global_position
	elif not searching:
		searchlight.visible = false
		return
	searchlight.visible = true
	var radius := 13.0 + float(wanted_level) * 1.2
	var desired := focus + Vector3(cos(orbit_angle) * radius, 24.0, sin(orbit_angle) * radius)
	global_position = global_position.lerp(desired, clampf(delta * 1.8, 0.0, 1.0))
	var look_point := focus + Vector3.UP * 0.8
	var flat_direction := Vector3(look_point.x - global_position.x, 0.0, look_point.z - global_position.z)
	if flat_direction.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(-flat_direction.x, -flat_direction.z), delta * 2.0)
	searchlight.look_at(look_point, Vector3.UP)
