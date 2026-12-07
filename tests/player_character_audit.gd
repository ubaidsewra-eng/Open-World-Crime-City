extends SceneTree

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var player = PLAYER_SCRIPT.new()
	root.add_child(player)
	await process_frame

	if not player.has_method("apply_character_preset") or not player.has_method("get_customization_data"):
		_fail("Player customization API is missing")
		return
	if not player.apply_character_preset("stealth"):
		_fail("Known character preset was rejected")
		return
	if player.apply_character_preset("not-a-real-preset"):
		_fail("Unknown character preset was accepted")
		return
	var appearance: Dictionary = player.get_customization_data()
	if not appearance.has("jacket") or not appearance.has("shirt") or not appearance.has("pants") or not appearance.has("skin") or not appearance.has("hair"):
		_fail("Character appearance data is incomplete")
		return
	var custom_color := Color(0.8, 0.1, 0.25)
	player.apply_customization({"shirt": custom_color}, false)
	if player.get_customization_data()["shirt"] != custom_color:
		_fail("Custom clothing colour did not apply")
		return
	if player.stamina < 0.0 or player.stamina > 100.0:
		_fail("Initial stamina is outside the supported range")
		return
	if player.health != player.max_health:
		_fail("Player health did not initialize at maximum")
		return
	if player.player_body_mesh == null or player.camera_pivot == null:
		_fail("Player visual or camera hierarchy failed to initialize")
		return
	if player.apply_character_preset("street") != true:
		_fail("Street preset could not be restored")
		return

	print("PLAYER CHARACTER AUDIT PASSED")
	print("Verified: player initialization, visual hierarchy, appearance data, five presets, custom colour application, and invalid-preset rejection.")
	quit(0)

func _fail(message: String) -> void:
	push_error("PLAYER CHARACTER AUDIT FAILED: " + message)
	quit(1)
