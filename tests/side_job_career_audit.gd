extends SceneTree

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle.gd")
const SIDE_JOBS_SCRIPT = preload("res://scripts/side_jobs.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var player = PLAYER_SCRIPT.new()
	root.add_child(player)
	var vehicle = VEHICLE_SCRIPT.new()
	root.add_child(vehicle)
	player.vehicle = vehicle
	vehicle.driver = player

	var manager = SIDE_JOBS_SCRIPT.new()
	manager.player = player
	root.add_child(manager)

	_expect(manager.jobs.size() >= 20, "Expected at least 20 authored side jobs")
	for i in range(manager.jobs.size()):
		var job: Dictionary = manager.jobs[i]
		_expect(job.has("name") and not str(job["name"]).is_empty(), "Job %d has no name" % i)
		_expect(float(job.get("time", 0.0)) > 0.0, "Job %d has no positive time limit" % i)
		_expect(int(job.get("reward", 0)) > 0, "Job %d has no positive reward" % i)
		_expect(job.has("start"), "Job %d has no start position" % i)
		_expect(job.has("route") or job.has("target"), "Job %d has no destination route" % i)
		var points: Array = job["route"] if job.has("route") else [job["target"]]
		_expect(not points.is_empty(), "Job %d has an empty route" % i)
		for point in points:
			_expect(absf(point.x) <= 1600.0 and absf(point.z) <= 1600.0, "Job %d has an out-of-world checkpoint" % i)

	# A player on foot cannot accept a driving contract.
	vehicle.driver = null
	manager._start_job(0)
	_expect(not manager.active, "A driving job started while the player was on foot")
	vehicle.driver = player

	# Single-destination delivery must pay out and update career records.
	manager._start_job(0)
	_expect(manager.active, "Single-destination delivery did not start")
	var first_job_index: int = int(manager.job_index)
	manager._start_job(2)
	_expect(manager.job_index == first_job_index, "Starting another job replaced an active contract")
	vehicle.global_position = manager.target_position
	manager._process(0.016)
	_expect(not manager.active, "Single-destination delivery did not complete")
	_expect(int(manager.career_stats["completed"]) == 1, "Completed job count was not incremented")
	_expect(int(manager.career_stats["total_earned"]) > 0, "Completed job did not award money")
	_expect(int(manager.career_stats["streak"]) == 1, "Successful job streak was not incremented")

	# Multi-checkpoint contracts must advance through every route point.
	manager._start_job(5)
	_expect(manager.active and manager.route_points.size() >= 3, "Multi-checkpoint medical run did not start correctly")
	for point in manager.route_points:
		vehicle.global_position = point
		manager._process(0.016)
		if not manager.active:
			break
	_expect(not manager.active, "Multi-checkpoint contract did not complete")
	_expect(int(manager.career_stats["completed"]) == 2, "Multi-checkpoint completion was not recorded")
	_expect(int(manager.career_stats["best_streak"]) == 2, "Best career streak was not recorded")

	# Expired jobs must fail and reset the active streak.
	manager._start_job(1)
	_expect(manager.active, "Timeout test contract did not start")
	manager._process(float(manager.remaining) + 1.0)
	_expect(not manager.active, "Expired contract remained active")
	_expect(int(manager.career_stats["failed"]) == 1, "Expired contract failure was not recorded")
	_expect(int(manager.career_stats["streak"]) == 0, "Failure did not reset the active streak")

	var saved: Dictionary = manager.career_stats.duplicate(true)
	var restored = SIDE_JOBS_SCRIPT.new()
	root.add_child(restored)
	restored.restore_career_stats(saved)
	for key in saved:
		_expect(restored.career_stats[key] == saved[key], "Career statistic '%s' did not restore" % key)

	print("SIDE JOB CAREER AUDIT PASSED")
	print("Verified: %d job definitions, route bounds, vehicle-only acceptance, duplicate-start protection, single and multi-stage completion, payouts, timeouts, streaks, and career restoration." % manager.jobs.size())
	quit(0)

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("SIDE JOB CAREER AUDIT FAILED: " + message)
	quit(1)
