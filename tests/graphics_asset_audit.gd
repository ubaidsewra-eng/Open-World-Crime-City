extends SceneTree

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _initialize() -> void:
	call_deferred("_run_audit")


func _run_audit() -> void:
	var player := PLAYER_SCRIPT.new()
	root.add_child(player)
	await process_frame
	if player.get("procedural_character_root") == null:
		push_error("Graphics audit: procedural player fallback was not created.")
		quit(1)
		return
	var imported_model: Node3D = player.get("imported_character_model")
	if imported_model == null:
		print("Graphics audit: no optional character GLB installed; procedural fallback remains active.")
	else:
		var skeleton: Skeleton3D = player.get("imported_character_skeleton")
		var animation_player: AnimationPlayer = player.get("imported_character_animation")
		if skeleton != null:
			var mapped_bones: Dictionary = player.get("imported_character_bones")
			if mapped_bones.is_empty():
				push_error("Graphics audit: imported character skeleton has no mapped humanoid bones.")
				quit(1)
				return
			player.call("_update_imported_character_animation", 4.0, true, 1.0 / 60.0)
			print("Graphics audit: imported skeleton mapped %d supported bones and procedural animation update ran." % mapped_bones.size())
		elif animation_player != null and not animation_player.get_animation_list().is_empty():
			print("Graphics audit: imported character animation player contains clips.")
		else:
			push_error("Graphics audit: imported character has neither a mapped skeleton nor animation clips.")
			quit(1)
			return
	player.queue_free()
	await process_frame
	quit(0)
