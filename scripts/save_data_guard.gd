extends RefCounted
class_name CitySaveDataGuard
## Defensive readers for user:// save data. Old saves remain supported; malformed
## values fall back to safe defaults instead of crashing world startup.

static func safe_int(value: Variant, fallback: int, minimum: int, maximum: int) -> int:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return clampi(fallback, minimum, maximum)
	if typeof(value) == TYPE_FLOAT and not is_finite(float(value)):
		return clampi(fallback, minimum, maximum)
	var number := int(value)
	return clampi(number, minimum, maximum)

static func safe_bool(value: Variant, fallback: bool = false) -> bool:
	if typeof(value) != TYPE_BOOL:
		return fallback
	return value

static func safe_float(value: Variant, fallback: float, minimum: float, maximum: float) -> float:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return clampf(fallback, minimum, maximum)
	var number := float(value)
	if not is_finite(number):
		return clampf(fallback, minimum, maximum)
	return clampf(number, minimum, maximum)

static func safe_dictionary(value: Variant) -> Dictionary:
	if value is Dictionary:
		return (value as Dictionary).duplicate(true)
	return {}

static func safe_array(value: Variant) -> Array:
	if value is Array:
		return (value as Array).duplicate(true)
	return []

static func safe_vector3(value: Variant, fallback: Vector3, world_limit: float = 10000.0) -> Vector3:
	if not (value is Vector3):
		return fallback
	var candidate: Vector3 = value
	if not is_finite(candidate.x) or not is_finite(candidate.y) or not is_finite(candidate.z):
		return fallback
	return Vector3(
		clampf(candidate.x, -world_limit, world_limit),
		clampf(candidate.y, -world_limit, world_limit),
		clampf(candidate.z, -world_limit, world_limit)
	)

static func load_config_with_backup(primary_path: String, backup_path: String) -> Dictionary:
	var primary := ConfigFile.new()
	var primary_error := primary.load(primary_path)
	if primary_error == OK:
		return {"ok": true, "config": primary, "recovered": false, "error": OK}
	var backup := ConfigFile.new()
	var backup_error := backup.load(backup_path)
	if backup_error == OK:
		return {"ok": true, "config": backup, "recovered": true, "error": primary_error}
	return {"ok": false, "config": null, "recovered": false, "error": primary_error, "backup_error": backup_error}

static func restore_backup_to_primary(primary_path: String, backup_path: String) -> bool:
	var backup := ConfigFile.new()
	if backup.load(backup_path) != OK:
		return false
	return backup.save(primary_path) == OK
