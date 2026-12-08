extends Node3D
## Batched decorative props keep the city visually richer without hundreds of scene nodes.
const BLOCKS := 30
const BLOCK_SIZE := 40.0
const CITY_SEED := 20261206

func _ready() -> void:
	_build_props()

func _build_props() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = CITY_SEED
	_add_batch(_make_box(Vector3(0.35, 0.35, 0.35)), _mat(Color(0.18, 0.2, 0.22)), _positions(rng, 110, 10.0, 15.0), Vector3(1, 1, 1))
	var tree_positions := _positions(rng, 120, 10.5, 15.5, 1.4)
	_add_batch(_make_cylinder(0.22, 2.8), _mat(Color(0.28, 0.16, 0.09)), tree_positions, Vector3(1, 1, 1))
	# Layered tapered crowns read more like street trees than single primitive spheres.
	var lower_crown := CylinderMesh.new()
	lower_crown.top_radius = 0.02
	lower_crown.bottom_radius = 1.35
	lower_crown.height = 2.65
	_add_batch(lower_crown, _mat(Color(0.105, 0.29, 0.13)), _raise_positions(tree_positions, 2.35), Vector3(1, 1, 1))
	var upper_crown := CylinderMesh.new()
	upper_crown.top_radius = 0.02
	upper_crown.bottom_radius = 0.95
	upper_crown.height = 2.2
	_add_batch(upper_crown, _mat(Color(0.15, 0.37, 0.17)), _raise_positions(tree_positions, 3.15), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(0.9, 0.9, 0.9)), _mat(Color(0.12, 0.14, 0.16)), _positions(rng, 90, 12.0, 12.0, 0.45), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(1.8, 0.18, 0.55)), _mat(Color(0.42, 0.28, 0.16)), _positions(rng, 75, 11.0, 14.0, 0.65), Vector3(1, 1, 1))
	_add_batch(_make_cylinder(0.18, 0.85), _mat(Color(0.8, 0.16, 0.08)), _positions(rng, 65, 13.0, 13.0, 0.42), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(0.16, 4.8, 0.16)), _mat(Color(0.12, 0.13, 0.15)), _positions(rng, 90, 10.0, 14.0, 2.4), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(0.9, 0.12, 0.35)), _mat(Color(0.92, 0.78, 0.42)), _positions(rng, 36, 10.0, 14.0, 4.8), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(0.22, 1.25, 0.22)), _mat(Color(0.85, 0.72, 0.18)), _positions(rng, 130, 10.0, 14.0, 0.62), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(1.5, 1.1, 0.12)), _mat(Color(0.12, 0.28, 0.42)), _positions(rng, 24, 10.0, 14.0, 1.7), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(1.4, 0.7, 0.7)), _mat(Color(0.22, 0.24, 0.25)), _positions(rng, 28, 10.0, 14.0, 0.35), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(0.75, 0.85, 0.75)), _mat(Color(0.16, 0.38, 0.2)), _positions(rng, 80, 10.0, 14.0, 0.42), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(0.12, 1.8, 0.12)), _mat(Color(0.7, 0.72, 0.74)), _positions(rng, 44, 10.0, 14.0, 0.9), Vector3(1, 1, 1))
	_add_batch(_make_box(Vector3(1.1, 0.8, 0.12)), _mat(Color(0.65, 0.18, 0.12)), _positions(rng, 60, 10.0, 14.0, 1.2), Vector3(1, 1, 1))

func _positions(rng: RandomNumberGenerator, count: int, min_offset: float, max_offset: float, y: float = 0.0) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for i in range(count):
		var block_x := rng.randi_range(-15, 14)
		var block_z := rng.randi_range(-15, 14)
		while _is_special_plot(block_x, block_z):
			block_x = rng.randi_range(-15, 14)
			block_z = rng.randi_range(-15, 14)
		var angle := rng.randf_range(0.0, TAU)
		var radius_x := rng.randf_range(min_offset, max_offset)
		var radius_z := rng.randf_range(min_offset, max_offset)
		var point := Vector3(block_x * BLOCK_SIZE + 20.0 + cos(angle) * radius_x, y, block_z * BLOCK_SIZE + 20.0 + sin(angle) * radius_z)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU))
		result.append(Transform3D(basis, point))
	return result

func _is_special_plot(block_x: int, block_z: int) -> bool:
	var location_grid := [-14, -12, -9, -7, -4, -2, 1, 3, 8, 13]
	for location_x in location_grid:
		if block_x == location_x:
			for location_z in location_grid:
				if block_z == location_z:
					return true
	return (block_x == 4 and block_z == -6) or (block_x == -6 and block_z == -6) or (block_x == 4 and block_z == 4) or (block_x == -6 and block_z == 4) or (block_x == 5 and block_z == 5) or (block_x == 5 and block_z == 0) or (block_x == -6 and block_z == 5) or (block_x == -6 and block_z == 0) or (block_x == 0 and block_z == -11) or (block_x == 0 and block_z == 11) or (block_x == 11 and block_z == 0) or (block_x == -11 and block_z == 0) or (block_x == 11 and block_z == -11) or (block_x == 11 and block_z == 11) or (block_x == -11 and block_z == 11) or (block_x == -11 and block_z == -11)


func _raise_positions(source: Array[Transform3D], amount: float) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for transform in source:
		var raised := transform
		raised.origin.y += amount
		result.append(raised)
	return result

func _add_batch(mesh: Mesh, material: Material, transforms: Array[Transform3D], scale: Vector3) -> void:
	var batch := MultiMeshInstance3D.new()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in range(transforms.size()):
		var transform := transforms[i]
		transform.basis = transform.basis.scaled(scale)
		multi.set_instance_transform(i, transform)
	batch.multimesh = multi
	batch.material_override = material
	batch.add_to_group("adaptive_visual_batches")
	add_child(batch)

func _make_box(dimensions: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	return mesh

func _make_cylinder(radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return mesh

func _make_sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material
