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
	if FileAccess.file_exists(save_path + ".tmp"):
		_fail("Successful save left a temporary file behind")
		return
	var previous_snapshot := ConfigFile.new()
	if previous_snapshot.load(save_path + ".bak") != OK:
		_fail("Successful save did not retain its previous complete snapshot")
		return
	if int(previous_snapshot.get_value("audit", "generation", 0)) != 1:
		_fail("Rolling backup does not contain the previous generation")
		return

	# A failed write to a missing directory must not damage the last good save.
	var invalid_path := ProjectSettings.globalize_path("user://missing-save-directory/nested/save.cfg")
	writer.request_save(invalid_path, "this write must fail")
	while writer.is_busy():
		writer.poll()
		await process_frame
	if writer.last_error == OK:
		_fail("Invalid destination unexpectedly reported a successful write")
		return
	var preserved := ConfigFile.new()
	if preserved.load(save_path) != OK or int(preserved.get_value("audit", "generation", 0)) != 2:
		_fail("Failed write damaged the previous valid save")
		return

	# A later successful write must clear the previous I/O error state.
	writer.request_save(save_path, latest.encode_to_text())
	while writer.is_busy():
		writer.poll()
		await process_frame
	if writer.last_error != OK:
		_fail("Successful retry did not clear the previous I/O error")
		return
	var retried := ConfigFile.new()
	if retried.load(save_path) != OK or int(retried.get_value("audit", "generation", 0)) != 2:
		_fail("Successful retry did not produce a readable save")

	# flush() must synchronously drain both the active write and the newest
	# coalesced snapshot, leaving no worker or queued data behind.
	var flush_path := ProjectSettings.globalize_path("user://async_save_writer_flush_audit.cfg")
	var flush_writer = WRITER_SCRIPT.new()
	var flush_first := ConfigFile.new()
	flush_first.set_value("audit", "generation", 10)
	flush_writer.request_save(flush_path, flush_first.encode_to_text())
	var flush_latest := ConfigFile.new()
	flush_latest.set_value("audit", "generation", 11)
	flush_latest.set_value("audit", "payload", "flush drained latest snapshot")
	flush_writer.request_save(flush_path, flush_latest.encode_to_text())
	flush_writer.flush()
	if flush_writer.is_busy() or flush_writer.last_error != OK:
		_fail("flush() did not finish all queued save work cleanly")
		return
	var flushed := ConfigFile.new()
	if flushed.load(flush_path) != OK or int(flushed.get_value("audit", "generation", 0)) != 11:
		_fail("flush() did not persist the newest queued snapshot")
		return
	DirAccess.remove_absolute(flush_path)
	if FileAccess.file_exists(flush_path + ".bak"):
		DirAccess.remove_absolute(flush_path + ".bak")
	if FileAccess.file_exists(flush_path + ".tmp"):
		DirAccess.remove_absolute(flush_path + ".tmp")

	DirAccess.remove_absolute(save_path)
	if FileAccess.file_exists(save_path + ".bak"):
		DirAccess.remove_absolute(save_path + ".bak")
	if FileAccess.file_exists(save_path + ".tmp"):
		DirAccess.remove_absolute(save_path + ".tmp")
	print("ASYNC SAVE AUDIT PASSED")
	print("Verified: background write, newest-snapshot coalescing, atomic temp/backup promotion, failure preservation and ConfigFile round-trip.")
	quit(0)

func _fail(message: String) -> void:
	push_error("ASYNC SAVE AUDIT FAILED: " + message)
	quit(1)
