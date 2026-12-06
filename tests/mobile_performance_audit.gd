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
	manager.quality_tier = 1
	manager._apply_quality()
	if multi.visible_instance_count != 50:
		_fail("50 percent visual tier did not limit decorative instances")
		return
	manager.quality_tier = 3
	manager._apply_quality()
	if multi.visible_instance_count != 100:
		_fail("Full quality tier did not restore all decorative instances")
		return

	print("MOBILE PERFORMANCE AUDIT PASSED")
	print("Verified: gradual quality changes, FPS hysteresis, minimum bounds, and decorative batch density.")
	quit(0)

func _fail(message: String) -> void:
	push_error("MOBILE PERFORMANCE AUDIT FAILED: " + message)
	quit(1)
