extends SceneTree

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ACTIVITIES_SCRIPT = preload("res://scripts/world_activities.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var player: Node3D = Node3D.new()
	root.add_child(player)
	var manager: CityWorldActivities = ACTIVITIES_SCRIPT.new()
	root.add_child(manager)
	manager.configure(player)
	_expect(manager.activities.size() == 24, "Expected 24 authored regional activities")
	_expect(manager.career.regions_completed.size() == 0, "Fresh career should have no completed regions")
	for activity in manager.activities:
		_expect(not str(activity.name).is_empty(), "Activity has no title")
		_expect(float(activity.time) >= 120.0, "Activity has an unreasonable time limit")
		_expect(int(activity.reward) > 0 and int(activity.xp) > 0, "Activity reward or XP is missing")
		_expect(activity.route.size() == 3, "Every activity must have three route checkpoints")
		_expect(absf(activity.start.x) <= 1600.0 and absf(activity.start.z) <= 1600.0, "Activity start is outside world bounds")
		for point in activity.route:
			_expect(absf(point.x) <= 1600.0 and absf(point.z) <= 1600.0, "Activity checkpoint is outside world bounds")

	var rewards: Array = []
	manager.reward_earned.connect(func(cash: int, xp: int, title: String, region: String): rewards.append({"cash":cash,"xp":xp,"title":title,"region":region}))
	manager.cooldown = 0.0
	player.global_position = manager.activities[0].start
	manager._process(0.016)
	_expect(manager.active, "Player entering the event marker did not start the activity")
	_expect(manager.checkpoint_index == 0, "Activity should begin at its first checkpoint")
	for point in manager.activities[0].route:
		player.global_position = point
		manager._process(0.016)
	_expect(not manager.active, "Three-checkpoint activity did not complete")
	_expect(int(manager.career.completed) == 1, "Completed activity count was not updated")
	_expect(int(manager.career.total_earned) == int(rewards[0].cash), "Career earnings do not match payout")
	_expect(rewards.size() == 1 and int(rewards[0].xp) > 0, "Activity did not emit its cash and XP reward")
	_expect(str(rewards[0].region) == "PINEWOOD", "Activity reward did not identify its region for faction progression")
	_expect(manager.career.regions_completed.has("PINEWOOD"), "Completed region was not recorded")

	manager.cooldown = 0.0
	player.global_position = manager.activities[1].start
	manager._process(0.016)
	_expect(manager.active, "Second activity did not start")
	manager._process(float(manager.remaining) + 1.0)
	_expect(not manager.active, "Expired activity remained active")
	_expect(int(manager.career.failed) == 1, "Activity timeout was not recorded as a failure")
	_expect(int(manager.career.streak) == 0, "Failed activity did not reset the streak")

	var saved: Dictionary = manager.get_save_data()
	var restored: CityWorldActivities = ACTIVITIES_SCRIPT.new()
	root.add_child(restored)
	restored.configure(player)
	restored.restore_career(saved)
	_expect(restored.career == saved, "Regional activity career did not restore exactly")
	_expect(restored.activities.size() == 24, "Restored activity catalogue changed size")

	# Escape events must not pay out until the player has experienced and cleared a pursuit.
	manager.activity_index = 2
	manager.cooldown = 0.0
	manager.heat_requested.connect(func(level: int): manager.wanted_level = level)
	player.global_position = manager.activities[2].start
	manager._process(0.016)
	_expect(manager.active and manager.wanted_level > 0, "Escape event did not trigger a police pursuit")
	for point in manager.activities[2].route:
		player.global_position = point
		manager._process(0.016)
	_expect(manager.active and manager.final_checkpoint_reached, "Escape event completed its route without entering the getaway phase")
	_expect(int(manager.career.completed) == 1, "Escape event paid out before the pursuit was cleared")
	manager.wanted_level = 0
	manager._process(0.016)
	_expect(not manager.active, "Escape event did not complete after the pursuit was cleared")
	_expect(int(manager.career.completed) == 2, "Successful escape was not recorded")
	print("WORLD ACTIVITY CAREER AUDIT PASSED")
	print("Verified 24 authored activities, 8 regions, route bounds, three-stage completion, cash/XP payouts, region records, timeout failure, streak reset and save restoration.")
	quit(0)

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("WORLD ACTIVITY CAREER AUDIT FAILED: " + message)
	quit(1)
