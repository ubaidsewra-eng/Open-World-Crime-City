extends RefCounted
class_name VisualAssetLoader
## Optional GLB importer bridge. The game always keeps its procedural fallback.

static func attach_optional_model(parent: Node3D, resource_path: String, fallback: Node3D, target_height: float) -> Node3D:
	if not ResourceLoader.exists(resource_path):
		return null
	var packed := load(resource_path) as PackedScene
	if packed == null:
		push_warning("Visual asset exists but could not be loaded: " + resource_path)
		return null
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("Visual asset root must be Node3D: " + resource_path)
		return null
	instance.name = "ImportedVisual_" + resource_path.get_file().get_basename()
	parent.add_child(instance)
	var bounds := _combined_local_bounds(instance)
	if bounds.size.y > 0.001 and target_height > 0.0:
		var uniform_scale := target_height / bounds.size.y
		instance.scale = Vector3.ONE * uniform_scale
		instance.position.y = -bounds.position.y * uniform_scale
	if fallback:
		fallback.visible = false
	return instance


static func find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := find_animation_player(child)
		if found:
			return found
	return null


static func play_matching_animation(player: AnimationPlayer, requested: String, fallback: String = "idle") -> void:
	if player == null:
		return
	var selected := ""
	var requested_lower := requested.to_lower()
	for animation_name in player.get_animation_list():
		if animation_name.to_lower().contains(requested_lower):
			selected = animation_name
			break
	if selected.is_empty():
		var fallback_lower := fallback.to_lower()
		for animation_name in player.get_animation_list():
			if animation_name.to_lower().contains(fallback_lower):
				selected = animation_name
				break
	if not selected.is_empty() and player.current_animation != selected:
		player.play(selected)


static func _combined_local_bounds(root: Node3D) -> AABB:
	var combined := AABB()
	var has_bounds := false
	var inverse_root := root.global_transform.affine_inverse()
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var local_bounds := mesh_node.mesh.get_aabb()
		var relative := inverse_root * mesh_node.global_transform
		local_bounds = relative * local_bounds
		if not has_bounds:
			combined = local_bounds
			has_bounds = true
		else:
			combined = combined.merge(local_bounds)
	return combined
