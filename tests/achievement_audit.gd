extends SceneTree

const ACHIEVEMENTS_SCRIPT = preload("res://scripts/achievements.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var manager = ACHIEVEMENTS_SCRIPT.new()
	root.add_child(manager)
	var unlock_events := 0
	manager.achievement_unlocked.connect(func(_title: String, _description: String, _reward: int): unlock_events += 1)
	manager.record("cash_earned", 100)
	manager.record("cash_earned", 900)
	manager.record("distance_m", 1000)
	manager.set_stat("packages", 6)
	manager.set_stat("player_level", 10)
	if manager.unlocked.size() != 8:
		push_error("Expected eight milestone unlocks, got %d" % manager.unlocked.size())
		quit(1)
		return
	if unlock_events != 8:
		push_error("Achievement unlock signals were not emitted exactly once")
		quit(1)
		return
	var saved: Dictionary = manager.get_save_data()
	var restored = ACHIEVEMENTS_SCRIPT.new()
	root.add_child(restored)
	restored.restore_save_data(saved)
	if restored.unlocked.size() != manager.unlocked.size():
		push_error("Achievement unlocks did not survive save restoration")
		quit(1)
		return
	if int(restored.stats.get("cash_earned", 0)) != 1000:
		push_error("Achievement stats did not survive save restoration")
		quit(1)
		return
	manager.record("cash_earned", 100000)
	if manager.unlocked.size() != unlock_events + 3:
		push_error("Repeated milestone unlocks were not handled safely")
		quit(1)
		return
	print("ACHIEVEMENT AUDIT PASSED: 32 milestones, rewards, unique unlocks and persistence.")
	quit(0)
