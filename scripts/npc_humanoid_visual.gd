extends Node3D
class_name CityNpcHumanoidVisual
## Lightweight articulated NPC appearance. Gameplay collision remains owned by the NPC controller.

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var torso: MeshInstance3D
var animation_clock := 0.0
var hit_squash := 0.0

func configure(primary_color: Color, accent_color: Color, skin_color: Color = Color(0.68, 0.48, 0.36), police_style: bool = false) -> void:
	_build(primary_color, accent_color, skin_color, police_style)

func _build(primary_color: Color, accent_color: Color, skin_color: Color, police_style: bool) -> void:
	var primary := _material(primary_color, 0.72)
	var accent := _material(accent_color, 0.76)
	var skin := _material(skin_color, 0.82)
	var dark := _material(Color(0.055, 0.06, 0.075), 0.7)

	torso = _mesh("Torso", _capsule(0.25, 0.72), primary, Vector3(0.0, 1.08, 0.0))
	add_child(torso)
	var chest := _mesh("ChestDetail", _box(Vector3(0.38, 0.2, 0.28)), accent, Vector3(0.0, 1.2, -0.018))
	add_child(chest)
	var head_pivot := Node3D.new()
	head_pivot.name = "Head"
	head_pivot.position = Vector3(0.0, 1.58, 0.0)
	add_child(head_pivot)
	var head := _mesh("HeadMesh", _sphere(0.145), skin, Vector3.ZERO)
	head_pivot.add_child(head)
	var hair := _mesh("Hair", _sphere(0.15), dark, Vector3(0.0, 0.075, 0.018))
	head_pivot.add_child(hair)
	if police_style:
		var cap := _mesh("PoliceCap", _box(Vector3(0.31, 0.07, 0.29)), dark, Vector3(0.0, 0.15, -0.015))
		head_pivot.add_child(cap)
		var badge := _mesh("Badge", _box(Vector3(0.07, 0.09, 0.025)), _material(Color(0.88, 0.7, 0.24), 0.35), Vector3(0.12, 1.23, -0.16))
		add_child(badge)

	left_arm = _limb("LeftArm", Vector3(-0.29, 1.34, 0.0), 0.085, 0.56, primary)
	right_arm = _limb("RightArm", Vector3(0.29, 1.34, 0.0), 0.085, 0.56, primary)
	left_leg = _limb("LeftLeg", Vector3(-0.12, 0.72, 0.0), 0.105, 0.68, dark)
	right_leg = _limb("RightLeg", Vector3(0.12, 0.72, 0.0), 0.105, 0.68, dark)
	add_child(left_arm)
	add_child(right_arm)
	add_child(left_leg)
	add_child(right_leg)
	for arm in [left_arm, right_arm]:
		var hand := _mesh("Hand", _sphere(0.065), skin, Vector3(0.0, -0.29, -0.015))
		arm.add_child(hand)
	for leg in [left_leg, right_leg]:
		var shoe := _mesh("Shoe", _box(Vector3(0.19, 0.1, 0.28)), dark, Vector3(0.0, -0.34, -0.055))
		leg.add_child(shoe)

func update_animation(horizontal_speed: float, delta: float, running: bool = false) -> void:
	animation_clock += delta
	var ratio := clampf(horizontal_speed / 5.0, 0.0, 1.0)
	var rate := 5.5 + ratio * 5.0
	var stride := sin(animation_clock * rate) * ratio * (0.9 if running else 0.58)
	var blend := clampf(delta * 12.0, 0.0, 1.0)
	if left_leg:
		left_leg.rotation.x = lerpf(left_leg.rotation.x, stride, blend)
	if right_leg:
		right_leg.rotation.x = lerpf(right_leg.rotation.x, -stride, blend)
	if left_arm:
		left_arm.rotation.x = lerpf(left_arm.rotation.x, -stride * 0.72, blend)
	if right_arm:
		right_arm.rotation.x = lerpf(right_arm.rotation.x, stride * 0.72, blend)
	if torso:
		torso.position.y = lerpf(torso.position.y, 1.08 + absf(stride) * 0.018, blend)
		torso.rotation.z = lerpf(torso.rotation.z, -0.045 * ratio, blend)
	hit_squash = maxf(0.0, hit_squash - delta * 3.5)
	if torso:
		var target_scale := Vector3(1.0 + hit_squash * 0.25, 1.0 - hit_squash, 1.0 + hit_squash * 0.25)
		torso.scale = torso.scale.lerp(target_scale, blend)

func play_hit_reaction() -> void:
	hit_squash = 0.14

func _limb(node_name: String, origin: Vector3, radius: float, length: float, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = origin
	var limb := _mesh("Segment", _capsule(radius, length), material, Vector3(0.0, -length * 0.43, 0.0))
	pivot.add_child(limb)
	return pivot

func _mesh(node_name: String, mesh_resource: Mesh, material: Material, offset: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh_resource
	instance.material_override = material
	instance.position = offset
	return instance

func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return mesh

func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh

func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh

func _material(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	return material
