extends RefCounted
class_name CitySaveDataGuard
## Defensive readers for user:// save data. Old saves remain supported; malformed
## values fall back to safe defaults instead of crashing world startup.

static func safe_int(value: Variant, fallback: int, minimum: int, maximum: int) -> int:
	var lower := mini(minimum, maximum)
	var upper := maxi(minimum, maximum)
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return clampi(fallback, lower, upper)
	if typeof(value) == TYPE_FLOAT:
		var numeric := float(value)
		if not is_finite(numeric):
			return clampi(fallback, lower, upper)
		# Return integer bounds before conversion so huge floats cannot overflow.
		if numeric <= float(lower):
			return lower
		if numeric >= float(upper):
			return upper
		return int(numeric)
	return clampi(int(value), lower, upper)

static func safe_bool(value: Variant, fallback: bool = false) -> bool:
	if typeof(value) != TYPE_BOOL:
		return fallback
	return value

static func safe_float(value: Variant, fallback: float, minimum: float, maximum: float) -> float:
	# Invalid bounds must never leak NaN/INF into saved gameplay state.
	var safe_minimum := minimum if is_finite(minimum) else -1.0e20
	var safe_maximum := maximum if is_finite(maximum) else 1.0e20
	var lower := minf(safe_minimum, safe_maximum)
	var upper := maxf(safe_minimum, safe_maximum)
	var safe_fallback := fallback if is_finite(fallback) else 0.0
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return clampf(safe_fallback, lower, upper)
	var number := float(value)
	if not is_finite(number):
		return clampf(safe_fallback, lower, upper)
	return clampf(number, lower, upper)

static func safe_dictionary(value: Variant) -> Dictionary:
	if value is Dictionary:
		return (value as Dictionary).duplicate(true)
	return {}

static func safe_array(value: Variant) -> Array:
	if value is Array:
		return (value as Array).duplicate(true)
	return []

static func safe_vector3(value: Variant, fallback: Vector3, world_limit: float = 10000.0) -> Vector3:
	var safe_fallback := fallback
	if not is_finite(safe_fallback.x) or not is_finite(safe_fallback.y) or not is_finite(safe_fallback.z):
		safe_fallback = Vector3.ZERO
	var limit := world_limit if is_finite(world_limit) and world_limit >= 0.0 else 10000.0
	if not (value is Vector3):
		return safe_fallback
	var candidate: Vector3 = value
	if not is_finite(candidate.x) or not is_finite(candidate.y) or not is_finite(candidate.z):
		return safe_fallback
	return Vector3(
		clampf(candidate.x, -limit, limit),
		clampf(candidate.y, -limit, limit),
		clampf(candidate.z, -limit, limit)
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
