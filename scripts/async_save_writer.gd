extends RefCounted
## Writes immutable ConfigFile text snapshots off the main thread.
## Gameplay state must be serialized before request_save() is called.

var _thread: Thread
var _pending_path := ""
var _pending_text := ""
var last_error := OK

func request_save(path: String, snapshot_text: String) -> void:
	if _thread != null and _thread.is_started():
		if _thread.is_alive():
			_pending_path = path
			_pending_text = snapshot_text
			return
		_finish_active()
		_pending_path = ""
		_pending_text = ""
	_start_write(path, snapshot_text)

func poll() -> void:
	if _thread == null or not _thread.is_started() or _thread.is_alive():
		return
	_finish_active()
	if not _pending_text.is_empty():
		var path := _pending_path
		var snapshot := _pending_text
		_pending_path = ""
		_pending_text = ""
		_start_write(path, snapshot)

func is_busy() -> bool:
	return (_thread != null and _thread.is_started()) or not _pending_text.is_empty()

func flush() -> void:
	if _thread != null and _thread.is_started():
		_finish_active()
	if not _pending_text.is_empty():
		var path := _pending_path
		var snapshot := _pending_text
		_pending_path = ""
		_pending_text = ""
		var result := _write_snapshot(path, snapshot)
		if result != OK:
			last_error = result

func _start_write(path: String, snapshot_text: String) -> void:
	_thread = Thread.new()
	var result := _thread.start(Callable(self, "_write_snapshot").bind(path, snapshot_text))
	if result != OK:
		_thread = null
		last_error = result
		var fallback_result := _write_snapshot(path, snapshot_text)
		if fallback_result != OK:
			last_error = fallback_result

func _finish_active() -> void:
	if _thread == null:
		return
	var result: int = int(_thread.wait_to_finish())
	_thread = null
	if result != OK:
		last_error = result

func _write_snapshot(path: String, snapshot_text: String) -> int:
	# Never truncate the last good save directly. Write a complete sibling file,
	# rotate the current file to a backup, then promote the finished snapshot.
	var temporary_path := path + ".tmp"
	var backup_path := path + ".bak"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(snapshot_text)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(temporary_path)
		return write_error

	var had_previous_save := FileAccess.file_exists(path)
	if had_previous_save:
		if FileAccess.file_exists(backup_path):
			var remove_backup_error := DirAccess.remove_absolute(backup_path)
			if remove_backup_error != OK:
				DirAccess.remove_absolute(temporary_path)
				return remove_backup_error
		var backup_error := DirAccess.rename_absolute(path, backup_path)
		if backup_error != OK:
			DirAccess.remove_absolute(temporary_path)
			return backup_error

	var promote_error := DirAccess.rename_absolute(temporary_path, path)
	if promote_error != OK:
		if had_previous_save and FileAccess.file_exists(backup_path):
			DirAccess.rename_absolute(backup_path, path)
		DirAccess.remove_absolute(temporary_path)
		return promote_error

	if FileAccess.file_exists(backup_path):
		var cleanup_error := DirAccess.remove_absolute(backup_path)
		if cleanup_error != OK:
			last_error = cleanup_error
	return OK
