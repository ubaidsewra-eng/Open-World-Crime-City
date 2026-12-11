extends SceneTree

const GUARD = preload("res://scripts/save_data_guard.gd")

func _initialize() -> void:
	_run_audit()

func _run_audit() -> void:
	_expect(GUARD.safe_int(42, 0, 0, 100) == 42, "Valid integer was changed")
	_expect(GUARD.safe_int(-50, 0, 0, 100) == 0, "Negative balance was not clamped")
	_expect(GUARD.safe_int(500, 0, 0, 100) == 100, "Oversized integer was not clamped")
	_expect(GUARD.safe_int("broken", 7, 0, 100) == 7, "Invalid integer type did not use fallback")
	_expect(GUARD.safe_float(2.5, 0.0, 0.0, 1.0) == 1.0, "Float upper bound was not enforced")
	_expect(GUARD.safe_float(-2.5, 0.25, 0.0, 1.0) == 0.0, "Float lower bound was not enforced")
	_expect(is_equal_approx(GUARD.safe_float("nan", 0.25, 0.0, 1.0), 0.25), "Invalid float did not use fallback")
	_expect(GUARD.safe_dictionary({"cash": 10}).get("cash", 0) == 10, "Valid dictionary was not preserved")
	_expect(GUARD.safe_dictionary(["not", "a", "dictionary"]).is_empty(), "Wrong dictionary type was not rejected")
	_expect(GUARD.safe_array([1, 2, 3]).size() == 3, "Valid array was not preserved")
	_expect(GUARD.safe_array({"not": "an array"}).is_empty(), "Wrong array type was not rejected")
	_expect(GUARD.safe_vector3(Vector3(1, 2, 3), Vector3.ZERO) == Vector3(1, 2, 3), "Valid checkpoint was changed")
	_expect(GUARD.safe_vector3("bad", Vector3(4, 0, 4)) == Vector3(4, 0, 4), "Invalid checkpoint did not use fallback")
	_expect(GUARD.safe_vector3(Vector3(50000, 0, -50000), Vector3.ZERO) == Vector3(10000, 0, -10000), "Out-of-world checkpoint was not bounded")
	var copied: Dictionary = GUARD.safe_dictionary({"nested": {"value": 1}})
	copied["nested"]["value"] = 9
	_expect(int(GUARD.safe_dictionary({"nested": {"value": 1}})["nested"]["value"]) == 1, "Dictionary copy leaked mutations")
	if failures.is_empty():
		print("SAVE DATA GUARD AUDIT PASSED: 14 defensive input checks.")
		quit(0)
	else:
		for failure in failures:
			push_error("SAVE DATA GUARD AUDIT FAILED: " + failure)
		quit(1)

var failures: Array[String] = []

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
