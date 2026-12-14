extends SceneTree

const PERFORMANCE_SCRIPT = preload("res://scripts/mobile_performance.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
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
	if manager.select_quality_tier(2, NAN) != 2 or manager.select_quality_tier(2, -1.0) != 2:
		_fail("Invalid FPS input changed the selected quality tier")
		return
	# Require sustained FPS pressure so a single noisy sample cannot change quality.
	manager.set_quality_tier(3)
	if manager.record_fps_sample(30.0) != 3:
		_fail("One low-FPS sample changed quality too early")
		return
	if manager.record_fps_sample(34.0) != 2:
		_fail("Two sustained low-FPS samples did not reduce quality")
		return
	manager.set_quality_tier(0)
	manager.record_fps_sample(52.0)
	manager.record_fps_sample(49.0)
	if manager.quality_tier != 0:
		_fail("Quality recovered before enough high-FPS windows")
		return
	manager.record_fps_sample(42.0)
	manager.record_fps_sample(50.0)
	manager.record_fps_sample(51.0)
	if manager.quality_tier != 0:
		_fail("A stable FPS window did not reset recovery confirmation")
		return
	if manager.record_fps_sample(52.0) != 1:
		_fail("Three consecutive high-FPS windows did not recover one tier")
		return
	var tier_before_invalid_sample: int = manager.quality_tier
	manager.record_fps_sample(NAN)
	if manager.quality_tier != tier_before_invalid_sample:
		_fail("Invalid FPS sample changed the quality tier")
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
	print("Verified: FPS tier selection, sustained-sample hysteresis, invalid-sample rejection, quality bounds, late batch discovery and freed-node cleanup.")
	quit(0)

func _fail(message: String) -> void:
	push_error("MOBILE PERFORMANCE AUDIT FAILED: " + message)
	quit(1)
