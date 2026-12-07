extends RefCounted
## Writes immutable save snapshots away from the main game thread.
## Only FileAccess work runs on the worker; gameplay state is serialized on the main thread.

var _thread: Thread
var _pending_path := ""
var _pending_text := ""
var last_error := OK

func request_save(path: String, snapshot_text: String) -> void:
	if _thread != null and _thread.is_started():
		if _thread.is_alive():
			# Keep only the newest complete snapshot while disk I/O is in progress.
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
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(snapshot_text)
	file.flush()
	return OK
