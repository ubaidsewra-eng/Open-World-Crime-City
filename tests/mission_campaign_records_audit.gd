extends SceneTree

const MISSION_SCRIPT = preload("res://scripts/missions.gd")
var audit_failed := false

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var manager = MISSION_SCRIPT.new()
	manager._build_campaign()
	manager.marker = MeshInstance3D.new()
	manager.marker.mesh = CylinderMesh.new()
	manager.mission_elapsed = 42.5
	manager.mission_attempts = 2
	manager._advance()

	var first_record: Dictionary = manager.get_mission_record(1)
	_expect(int(first_record.get("completions", 0)) == 1, "First completion was not recorded")
	_expect(int(first_record.get("attempts", 0)) == 2, "Attempts were not accumulated")
	_expect(int(first_record.get("best_stars", 0)) == 2, "Best star result was not recorded")
	_expect(is_equal_approx(float(first_record.get("best_time", 0.0)), 42.5), "Best completion time was not recorded")

	manager.mission_index = 0
	manager.mission_elapsed = 35.0
	manager.mission_attempts = 3
	manager._advance()
	var replay_record: Dictionary = manager.get_mission_record(1)
	_expect(int(replay_record.get("completions", 0)) == 2, "Replay completion was not accumulated")
	_expect(int(replay_record.get("attempts", 0)) == 5, "Replay attempts were not accumulated")
	_expect(int(replay_record.get("best_stars", 0)) == 2, "Replay overwrote the best star result")
	_expect(is_equal_approx(float(replay_record.get("best_time", 0.0)), 35.0), "Faster replay did not replace best time")

	var restored = MISSION_SCRIPT.new()
	restored.restore_campaign_stats(manager.campaign_stats)
	var restored_record: Dictionary = restored.get_mission_record(1)
	_expect(restored_record == replay_record, "Mission records did not survive campaign-stat restoration")
	_expect(restored._campaign_record_summary().contains("1 / 120"), "Career summary did not count recorded missions")

	if audit_failed:
		print("MISSION CAMPAIGN RECORDS AUDIT FAILED")
		quit(1)
		return
	print("MISSION CAMPAIGN RECORDS AUDIT PASSED")
	print("Verified: completion history, total attempts, best stars, fastest clear, and save-data restoration.")
	manager.marker.free()
	manager.free()
	restored.free()
	quit(0)

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	audit_failed = true
	push_error("MISSION CAMPAIGN RECORDS AUDIT FAILED: " + message)
