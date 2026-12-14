extends SceneTree

const REQUIRED_CORE_FILES := [
	"res://scenes/main.tscn",
	"res://scripts/world.gd",
	"res://scripts/save_data_guard.gd",
	"res://scripts/async_save_writer.gd",
	"res://scripts/player.gd",
	"res://scripts/vehicle.gd",
	"res://scripts/world_map.gd",
	"res://scripts/gps_navigation.gd",
	"res://scripts/missions.gd",
	"res://scripts/police.gd",
	"res://scripts/police_dispatch.gd",
	"res://scripts/police_helicopter.gd",
	"res://scripts/police_vehicle.gd",
	"res://scripts/police_roadblock.gd",
	"res://scripts/faction_manager.gd",
	"res://scripts/faction_agent.gd",
	"res://scripts/business_manager.gd",
	"res://scripts/mobile_controls.gd",
	"res://scripts/mobile_performance.gd",
	"res://scripts/fleet_manager.gd",
	"res://scripts/motorcycle.gd",
	"res://scripts/truck.gd",
	"res://scripts/traffic_director.gd",
	"res://scripts/side_jobs.gd",
	"res://scripts/world_activities.gd",
	"res://scripts/achievements.gd"
]

const REQUIRED_INPUT_ACTIONS := [
	"move_forward", "move_back", "move_left", "move_right",
	"jump", "sprint", "interact", "attack", "shoot", "guard", "garage"
]

const REQUIRED_AUDIT_FILES := [
	"res://tests/save_data_guard_audit.gd",
	"res://tests/async_save_audit.gd",
	"res://tests/map_audit.gd",
	"res://tests/gameplay_audit.gd",
	"res://tests/achievement_audit.gd",
	"res://tests/side_job_career_audit.gd",
	"res://tests/world_activity_career_audit.gd",
	"res://tests/faction_system_audit.gd",
	"res://tests/mission_checkpoint_audit.gd",
	"res://tests/mission_campaign_records_audit.gd",
	"res://tests/mission_heist_branch_audit.gd",
	"res://tests/mobile_performance_audit.gd",
	"res://tests/fleet_audit.gd",
	"res://tests/graphics_asset_audit.gd",
	"res://tests/player_character_audit.gd"
]

var checked_scenes := 0
var checked_resource_references := 0
var audit_failed := false

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	for path in REQUIRED_CORE_FILES:
		if not FileAccess.file_exists(path):
			_fail("Required core project file is missing: " + path)
			return

	var unique_audits: Dictionary = {}
	for path in REQUIRED_AUDIT_FILES:
		if unique_audits.has(path):
			_fail("A regression audit is listed more than once: " + path)
			return
		unique_audits[path] = true
		if not FileAccess.file_exists(path):
			_fail("A regression audit referenced by the release suite is missing: " + path)
			return

	for action in REQUIRED_INPUT_ACTIONS:
		if not InputMap.has_action(action):
			_fail("Required gameplay input action is missing: " + action)
			return

	var player_source := FileAccess.get_file_as_string("res://scripts/player.gd")
	for combat_marker in ["if not is_finite(delta) or delta <= 0.0:", "func _has_clear_combat_line(", "func _find_damage_receiver(", "\"bullet\", self", "elif not guarding:", "cancel_reload()", "func can_interact_with(target: Node)", "func set_driving(value: bool)"]:
		if not player_source.contains(combat_marker):
			_fail("Player Core combat safety integration is missing: " + combat_marker)
			return
	var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
	var vehicle_source := FileAccess.get_file_as_string("res://scripts/vehicle.gd")
	if world_source.contains("player.vehicle = car") or not vehicle_source.contains("player.vehicle = self") or not vehicle_source.contains("old_driver.vehicle = null"):
		_fail("Player occupied-vehicle ownership is not correctly wired")
		return
	var player_audit_source := FileAccess.get_file_as_string("res://tests/player_character_audit.gd")
	for regression_marker in ["Invalid physics delta changed player state", "Child Area3D collider did not resolve", "intervening obstacle", "Guarding incorrectly regenerated stamina", "Combat readiness snapshot did not reflect the active guard state", "Public interaction API accepted a target outside vertical tolerance", "Vehicle entry did not clear reload and guard states", "New player did not initialize in the on-foot state", "Entering a vehicle did not establish the occupied-vehicle state", "Exiting a vehicle did not restore the on-foot player state"]:
		if not player_audit_source.contains(regression_marker):
			_fail("Player Core regression coverage is missing: " + regression_marker)
			return
	for lifecycle_hook in ["NOTIFICATION_APPLICATION_FOCUS_OUT", "NOTIFICATION_APPLICATION_PAUSED", "NOTIFICATION_WM_CLOSE_REQUEST", "NOTIFICATION_WM_GO_BACK_REQUEST", "save_writer.flush()"]:
		if not world_source.contains(lifecycle_hook):
			_fail("Mobile lifecycle save protection is missing: " + lifecycle_hook)
			return

	var player_persistence_fields := ["health", "stamina", "shield", "armor"]
	for field in player_persistence_fields:
		var save_key: String = "save.set_value(\"player\", \"" + field + "\""
		var load_key: String = "save.get_value(\"player\", \"" + field + "\""
		if not world_source.contains(save_key) or not world_source.contains(load_key):
			_fail("Player defensive state is not saved and restored: " + field)
			return
	for restore_marker in ["player.health = clampi(saved_player_health", "player.consume_stamina(", "player.set_shield(saved_player_shield)", "player.set_armor(saved_player_armor)"]:
		if not world_source.contains(restore_marker):
			_fail("Player saved state is not restored during spawn: " + restore_marker)
			return
	if not world_source.contains("SHIELD 100/100") or not world_source.contains("player.get_reload_ratio()"):
		_fail("Live shield, armor and reload HUD feedback is missing")
		return
	var mobile_source := FileAccess.get_file_as_string("res://scripts/mobile_controls.gd")
	if not mobile_source.contains("\"GUARD\", \"guard\""):
		_fail("Dedicated mobile guard control is missing")
		return
	var main_scene_path := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	if main_scene_path.is_empty() or not ResourceLoader.exists(main_scene_path):
		_fail("The configured main scene is missing or cannot be resolved: " + main_scene_path)
		return
	var main_scene = ResourceLoader.load(main_scene_path)
	if main_scene == null or not (main_scene is PackedScene):
		_fail("The configured main scene did not load as a PackedScene: " + main_scene_path)
		return

	_scan_project_directory("res://")
	if audit_failed:
		return
	print("INTEGRATION RELEASE AUDIT PASSED")
	print("Core files checked: " + str(REQUIRED_CORE_FILES.size()))
	print("Required input actions checked: " + str(REQUIRED_INPUT_ACTIONS.size()))
	print("Mobile lifecycle save hooks checked: 5")
	print("Regression audit files checked: " + str(unique_audits.size()))
	print("Scenes loaded: " + str(checked_scenes))
	print("Scene/resource path references checked: " + str(checked_resource_references))
	quit(0)

func _scan_project_directory(directory_path: String) -> void:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		_fail("Could not open project directory: " + directory_path)
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if entry.begins_with(".") or entry == ".godot":
			entry = directory.get_next()
			continue
		var full_path := directory_path.path_join(entry)
		if directory.current_is_dir():
			_scan_project_directory(full_path)
			if audit_failed:
				return
		elif entry.ends_with(".tscn") or entry.ends_with(".tres"):
			_check_scene_resource(full_path)
			if audit_failed:
				return
		entry = directory.get_next()
	directory.list_dir_end()

func _check_scene_resource(path: String) -> void:
	var source := FileAccess.get_file_as_string(path)
	if not FileAccess.file_exists(path):
		_fail("Could not read scene/resource file: " + path)
		return
	var reference_pattern := RegEx.new()
	if reference_pattern.compile("path\\s*=\\s*\"(res://[^\"]+)\"") != OK:
		_fail("Could not compile resource reference validator")
		return
	for match in reference_pattern.search_all(source):
		var referenced_path := match.get_string(1)
		if not FileAccess.file_exists(referenced_path):
			_fail("Broken resource reference in " + path + ": " + referenced_path)
			return
		checked_resource_references += 1
	if path.ends_with(".tscn"):
		var packed_scene = ResourceLoader.load(path)
		if packed_scene == null or not (packed_scene is PackedScene):
			_fail("Scene failed to load: " + path)
			return
		checked_scenes += 1

func _fail(message: String) -> void:
	audit_failed = true
	push_error("INTEGRATION RELEASE AUDIT FAILED: " + message)
	quit(1)
