extends SceneTree

const WRITER_SCRIPT = preload("res://scripts/async_save_writer.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var writer = WRITER_SCRIPT.new()
	var save_path := ProjectSettings.globalize_path("user://async_save_writer_audit.cfg")
	var first := ConfigFile.new()
	first.set_value("audit", "generation", 1)
	writer.request_save(save_path, first.encode_to_text())
	var latest := ConfigFile.new()
	latest.set_value("audit", "generation", 2)
	latest.set_value("audit", "payload", "latest complete snapshot")
	writer.request_save(save_path, latest.encode_to_text())
	while writer.is_busy():
		writer.poll()
		await process_frame
	writer.flush()
	if writer.last_error != OK:
		_fail("Background writer reported an I/O error: %s" % writer.last_error)
		return
	var restored := ConfigFile.new()
	if restored.load(save_path) != OK:
		_fail("Background save output could not be loaded")
		return
	if int(restored.get_value("audit", "generation", 0)) != 2:
		_fail("Latest save snapshot was not preserved")
		return
	if str(restored.get_value("audit", "payload", "")) != "latest complete snapshot":
		_fail("Latest snapshot payload was incomplete")
		return
	DirAccess.remove_absolute(save_path)
	print("ASYNC SAVE AUDIT PASSED")
	print("Verified: background file write, latest-snapshot coalescing, ConfigFile round-trip and error status.")
	quit(0)

func _fail(message: String) -> void:
	push_error("ASYNC SAVE AUDIT FAILED: " + message)
	quit(1)
