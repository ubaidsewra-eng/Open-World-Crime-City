extends SceneTree

const PERFORMANCE_SCRIPT = preload("res://scripts/mobile_performance.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	if not is_equal_approx(PERFORMANCE_SCRIPT.calculate_average_fps(1.0, 60), 60.0):
		_fail("Frame-time FPS calculation did not return 60 FPS")
		return
	if not is_equal_approx(PERFORMANCE_SCRIPT.calculate_average_fps(2.0, 60), 30.0):
		_fail("Frame-time FPS calculation did not return 30 FPS")
		return
	if PERFORMANCE_SCRIPT.calculate_average_fps(0.0, 60) != 0.0 or PERFORMANCE_SCRIPT.calculate_average_fps(1.0, 0) != 0.0:
		_fail("Invalid frame-time samples did not return a safe zero FPS value")
		return
	var manager = PERFORMANCE_SCRIPT.new()
	root.add_child(manager)
	if manager.select_quality_tier(3, 35.0) != 2:
		_fail("Low sustained FPS did not reduce quality by one tier")
		return
	if manager.select_quality_tier(2, 49.0) != 3:
		_fail("High sustained FPS did not recover quality by one tier")
		return
	if manager.select_quality_tier(0, 15.0) != 0:
		_fail("Quality tier dropped below its minimum")
		return
	if manager.select_quality_tier(3, 42.0) != 3:
		_fail("Stable FPS inside the hysteresis band changed quality")
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = BoxMesh.new()
	multi.instance_count = 100
	var batch := MultiMeshInstance3D.new()
	batch.multimesh = multi
	batch.add_to_group("adaptive_visual_batches")
	root.add_child(batch)
	manager.managed_batches.append(batch)
	manager.set_quality_tier(1)
	if multi.visible_instance_count != 50:
		_fail("50 percent visual tier did not limit decorative instances")
		return
	manager.set_quality_tier(3)
	if multi.visible_instance_count != 100:
		_fail("Full quality tier did not restore all decorative instances")
		return
	var late_multi := MultiMesh.new()
	late_multi.transform_format = MultiMesh.TRANSFORM_3D
	late_multi.mesh = BoxMesh.new()
	late_multi.instance_count = 40
	var late_batch := MultiMeshInstance3D.new()
	late_batch.multimesh = late_multi
	late_batch.add_to_group("adaptive_visual_batches")
	root.add_child(late_batch)
	manager._refresh_batches()
	if not manager.managed_batches.has(late_batch) or late_multi.visible_instance_count != 40:
		_fail("Late decorative batch was not discovered or did not inherit quality")
		return
	batch.queue_free()
	await process_frame
	manager._refresh_batches()
	if manager.managed_batches.has(batch):
		_fail("Freed decorative batch remained in manager cache")
		return
	print("MOBILE PERFORMANCE AUDIT PASSED")
	print("Verified: frame-time FPS measurement, FPS tier selection, hysteresis, quality bounds, late batch discovery and freed-node cleanup.")
	quit(0)

func _fail(message: String) -> void:
	push_error("MOBILE PERFORMANCE AUDIT FAILED: " + message)
	quit(1)
