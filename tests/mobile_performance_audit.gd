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

	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = BoxMesh.new()
	multi.instance_count = 100
	var batch := MultiMeshInstance3D.new()
	batch.multimesh = multi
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

	# Verify that the periodic rescan discovers late decorative batches.
	var late_multi := MultiMesh.new()
	late_multi.transform_format = MultiMesh.TRANSFORM_3D
	late_multi.mesh = BoxMesh.new()
	late_multi.instance_count = 40
	var late_batch := MultiMeshInstance3D.new()
	late_batch.multimesh = late_multi
	late_batch.add_to_group("adaptive_visual_batches")
	root.add_child(late_batch)
	manager._refresh_batches()
	if not manager.managed_batches.has(late_batch):
		_fail("Newly spawned decorative batches were not registered")
		return
	if late_multi.visible_instance_count != 40:
		_fail("New decorative batch did not inherit current quality")
		return

	# Freed batches must be removed rather than retained indefinitely.
	batch.queue_free()
	await process_frame
	manager._refresh_batches()
	if manager.managed_batches.has(batch):
		_fail("Freed decorative batch remained in the manager cache")
		return

	print("MOBILE PERFORMANCE AUDIT PASSED")
	print("Verified: FPS tier selection, hysteresis band, quality bounds, density restoration, late batch discovery and freed-node cleanup.")
	quit(0)

func _fail(message: String) -> void:
	push_error("MOBILE PERFORMANCE AUDIT FAILED: " + message)
	quit(1)
