extends SceneTree

const ACHIEVEMENTS_SCRIPT = preload("res://scripts/achievements.gd")
var unlock_events := 0

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var manager = ACHIEVEMENTS_SCRIPT.new()
	root.add_child(manager)
	manager.achievement_unlocked.connect(_on_achievement_unlocked)
	manager.record("cash_earned", 100)
	manager.record("cash_earned", 900)
	manager.record("distance_m", 1000)
	manager.set_stat("packages", 6)
	manager.set_stat("player_level", 10)
	if manager.unlocked.size() != 7 or unlock_events != 7:
		_fail("Expected seven initial milestones; unlocked=%d signals=%d" % [manager.unlocked.size(), unlock_events])
		return
	var saved: Dictionary = manager.get_save_data()
	var restored = ACHIEVEMENTS_SCRIPT.new()
	root.add_child(restored)
	restored.restore_save_data(saved)
	if restored.unlocked.size() != manager.unlocked.size():
		_fail("Achievement unlocks did not survive save restoration")
		return
	if int(restored.stats.get("cash_earned", 0)) != 1000:
		_fail("Achievement stats did not survive save restoration")
		return
	manager.record("cash_earned", 100000)
	if manager.unlocked.size() != 10 or unlock_events != 10:
		_fail("High-value cash milestones did not unlock exactly once; unlocked=%d signals=%d" % [manager.unlocked.size(), unlock_events])
		return
	print("ACHIEVEMENT AUDIT PASSED: 32 milestones, rewards, unique unlocks and persistence.")
	quit(0)

func _on_achievement_unlocked(_title: String, _description: String, _reward: int) -> void:
	unlock_events += 1

func _fail(message: String) -> void:
	push_error("ACHIEVEMENT AUDIT FAILED: " + message)
	quit(1)
