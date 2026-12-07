extends StaticBody3D
class_name CityPoliceRoadblock

var flash_clock := 0.0
var red_beacon: OmniLight3D
var blue_beacon: OmniLight3D

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(9.6, 1.15, 0.65)
	collision.shape = shape
	collision.position.y = 0.65
	add_child(collision)
	for i in range(8):
		var panel := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.18, 1.0, 0.55)
		panel.mesh = mesh
		panel.position = Vector3(-4.13 + float(i) * 1.18, 0.65, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.95, 0.78, 0.08) if i % 2 == 0 else Color(0.08, 0.1, 0.13)
		mat.metallic = 0.2
		panel.material_override = mat
		add_child(panel)
	red_beacon = _make_beacon(Color(1.0, 0.02, 0.01), Vector3(-2.7, 1.45, 0.0))
	blue_beacon = _make_beacon(Color(0.02, 0.2, 1.0), Vector3(2.7, 1.45, 0.0))

func _make_beacon(color: Color, at: Vector3) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = 1.8
	light.omni_range = 7.0
	add_child(light)
	return light

func _process(delta: float) -> void:
	flash_clock += delta
	if red_beacon:
		red_beacon.visible = sin(flash_clock * 10.0) > 0.0
	if blue_beacon:
		blue_beacon.visible = sin(flash_clock * 10.0) <= 0.0
