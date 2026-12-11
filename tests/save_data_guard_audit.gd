extends SceneTree

const GUARD = preload("res://scripts/save_data_guard.gd")

func _initialize() -> void:
	_run_audit()

func _run_audit() -> void:
	_expect(GUARD.safe_int(42, 0, 0, 100) == 42, "Valid integer was changed")
	_expect(GUARD.safe_bool(true, false), "Valid true boolean was changed")
	_expect(not GUARD.safe_bool(false, true), "Valid false boolean was changed")
	_expect(not GUARD.safe_bool("true", false), "String was incorrectly accepted as a boolean")
	_expect(GUARD.safe_bool(1, true), "Invalid boolean did not use fallback")
	_expect(GUARD.safe_int(-50, 0, 0, 100) == 0, "Negative balance was not clamped")
	_expect(GUARD.safe_int(500, 0, 0, 100) == 100, "Oversized integer was not clamped")
	_expect(GUARD.safe_int(1.0e30, 0, -100, 100) == 100, "Huge finite float overflowed before clamping")
	_expect(GUARD.safe_int(-1.0e30, 0, -100, 100) == -100, "Huge negative float overflowed before clamping")
	_expect(GUARD.safe_int(50, 0, 100, 0) == 50, "Reversed integer bounds were not normalized")
	_expect(GUARD.safe_int(NAN, 9, 0, 100) == 9, "NaN integer input did not use fallback")
	_expect(GUARD.safe_int(INF, 9, 0, 100) == 9, "Infinite integer input did not use fallback")
	_expect(GUARD.safe_int("broken", 7, 0, 100) == 7, "Invalid integer type did not use fallback")
	_expect(GUARD.safe_float(2.5, 0.0, 0.0, 1.0) == 1.0, "Float upper bound was not enforced")
	_expect(GUARD.safe_float(-2.5, 0.25, 0.0, 1.0) == 0.0, "Float lower bound was not enforced")
	_expect(is_equal_approx(GUARD.safe_float("nan", 0.25, 0.0, 1.0), 0.25), "Invalid float did not use fallback")
	_expect(is_equal_approx(GUARD.safe_float(NAN, 0.25, 0.0, 1.0), 0.25), "NaN float did not use fallback")
	_expect(is_equal_approx(GUARD.safe_float(INF, 0.25, 0.0, 1.0), 0.25), "Infinite float did not use fallback")
	_expect(is_equal_approx(GUARD.safe_float(2.0, 0.0, 5.0, 1.0), 2.0), "Reversed float bounds were not normalized")
	_expect(is_equal_approx(GUARD.safe_float(1.0, NAN, 0.0, 5.0), 1.0), "Valid float was rejected because its fallback was invalid")
	_expect(is_equal_approx(GUARD.safe_float("bad", NAN, 0.0, 5.0), 0.0), "Invalid fallback did not resolve to a safe finite value")
	_expect(is_equal_approx(GUARD.safe_float(4.0, 0.0, NAN, 5.0), 4.0), "NaN lower bound corrupted valid float input")
	_expect(is_equal_approx(GUARD.safe_float(4.0, 0.0, 0.0, INF), 4.0), "Infinite upper bound corrupted valid float input")
	_expect(is_equal_approx(GUARD.safe_float(4.0, 0.0, NAN, INF), 4.0), "Non-finite bounds corrupted valid float input")
	_expect(GUARD.safe_dictionary({"cash": 10}).get("cash", 0) == 10, "Valid dictionary was not preserved")
	_expect(GUARD.safe_dictionary(["not", "a", "dictionary"]).is_empty(), "Wrong dictionary type was not rejected")
	_expect(GUARD.safe_array([1, 2, 3]).size() == 3, "Valid array was not preserved")
	_expect(GUARD.safe_array({"not": "an array"}).is_empty(), "Wrong array type was not rejected")
	_expect(GUARD.safe_vector3(Vector3(1, 2, 3), Vector3.ZERO) == Vector3(1, 2, 3), "Valid checkpoint was changed")
	_expect(GUARD.safe_vector3("bad", Vector3(4, 0, 4)) == Vector3(4, 0, 4), "Invalid checkpoint did not use fallback")
	_expect(GUARD.safe_vector3(Vector3(50000, 0, -50000), Vector3.ZERO) == Vector3(10000, 0, -10000), "Out-of-world checkpoint was not bounded")
	_expect(GUARD.safe_vector3(Vector3(NAN, 0, 1), Vector3(4, 0, 4)) == Vector3(4, 0, 4), "NaN checkpoint was not rejected")
	_expect(GUARD.safe_vector3(Vector3(8, 0, -8), Vector3.ZERO, -5.0) == Vector3(8, 0, -8), "Invalid negative world limit corrupted checkpoint coordinates")
	_expect(GUARD.safe_vector3(Vector3(8, 0, -8), Vector3(NAN, 0, 0)) == Vector3(8, 0, -8), "Finite checkpoint was rejected by invalid fallback")
	_expect(GUARD.safe_vector3("bad", Vector3(NAN, 0, 0)) == Vector3.ZERO, "Invalid checkpoint and fallback did not resolve to world origin")
	var source_dictionary := {"nested": {"value": 1}}
	var copied: Dictionary = GUARD.safe_dictionary(source_dictionary)
	copied["nested"]["value"] = 9
	_expect(int(source_dictionary["nested"]["value"]) == 1, "Dictionary copy leaked nested mutations")
	var source_array := [{"value": 2}]
	var copied_array: Array = GUARD.safe_array(source_array)
	copied_array[0]["value"] = 8
	_expect(int(source_array[0]["value"]) == 2, "Array copy leaked nested mutations")
	# Simulate an interrupted promotion: corrupt primary, retain a valid backup.
	var primary_path := ProjectSettings.globalize_path("user://save_guard_primary.cfg")
	var backup_path := ProjectSettings.globalize_path("user://save_guard_primary.cfg.bak")
	var backup_config := ConfigFile.new()
	backup_config.set_value("audit", "generation", 7)
	var backup_file := FileAccess.open(backup_path, FileAccess.WRITE)
	_expect(backup_file != null, "Could not create recovery backup fixture")
	if backup_file != null:
		backup_file.store_string(backup_config.encode_to_text())
		backup_file.close()
	var broken_file := FileAccess.open(primary_path, FileAccess.WRITE)
	_expect(broken_file != null, "Could not create damaged primary fixture")
	if broken_file != null:
		broken_file.store_string("[broken\nthis is not valid config")
		broken_file.close()
	var recovered: Dictionary = GUARD.load_config_with_backup(primary_path, backup_path)
	_expect(bool(recovered.get("ok", false)), "Valid backup was not recovered")
	_expect(bool(recovered.get("recovered", false)), "Recovery source was not reported")
	if bool(recovered.get("ok", false)):
		var recovered_config: ConfigFile = recovered["config"]
		_expect(int(recovered_config.get_value("audit", "generation", 0)) == 7, "Recovered backup contained the wrong snapshot")
	var valid_primary := ConfigFile.new()
	valid_primary.set_value("audit", "generation", 8)
	var valid_file := FileAccess.open(primary_path, FileAccess.WRITE)
	if valid_file != null:
		valid_file.store_string(valid_primary.encode_to_text())
		valid_file.close()
	var preferred: Dictionary = GUARD.load_config_with_backup(primary_path, backup_path)
	_expect(bool(preferred.get("ok", false)) and not bool(preferred.get("recovered", true)), "Valid primary save did not take precedence over backup")
	if bool(preferred.get("ok", false)):
		var preferred_config: ConfigFile = preferred["config"]
		_expect(int(preferred_config.get_value("audit", "generation", 0)) == 8, "Primary snapshot was not selected")
	# Restore a damaged primary from the backup without deleting the recovery copy.
	var damaged_again := FileAccess.open(primary_path, FileAccess.WRITE)
	if damaged_again != null:
		damaged_again.store_string("[broken\\ninvalid")
		damaged_again.close()
	_expect(GUARD.restore_backup_to_primary(primary_path, backup_path), "Backup could not repair the primary save")
	var repaired_primary := ConfigFile.new()
	_expect(repaired_primary.load(primary_path) == OK, "Repaired primary was not readable")
	_expect(int(repaired_primary.get_value("audit", "generation", 0)) == 7, "Repaired primary did not contain backup data")
	var retained_backup := ConfigFile.new()
	_expect(retained_backup.load(backup_path) == OK, "Recovery helper removed the backup")
	_expect(int(retained_backup.get_value("audit", "generation", 0)) == 7, "Recovery backup changed during repair")
	DirAccess.remove_absolute(primary_path)
	DirAccess.remove_absolute(backup_path)

	if failures.is_empty():
		print("SAVE DATA GUARD AUDIT PASSED: 49 defensive input and backup-recovery checks.")
		quit(0)
	else:
		for failure in failures:
			push_error("SAVE DATA GUARD AUDIT FAILED: " + failure)
		quit(1)

var failures: Array[String] = []

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
