extends SceneTree

const HUMANOID_VISUAL_SCRIPT = preload("res://scripts/npc_humanoid_visual.gd")
const PLAYER_SCRIPT = preload("res://scripts/player_skeleton_rig.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var visual = HUMANOID_VISUAL_SCRIPT.new()
	visual.configure(Color(0.08, 0.16, 0.42), Color(0.85, 0.72, 0.2), Color(0.68, 0.48, 0.36), true)
	root.add_child(visual)
	await process_frame
	if visual.left_arm == null or visual.right_arm == null or visual.left_leg == null or visual.right_leg == null or visual.torso == null:
		_fail("NPC articulated visual is missing a body part")
		return
	if visual.find_children("*", "MeshInstance3D", true, false).size() < 10:
		_fail("NPC visual did not build a complete mesh presentation")
		return
	visual.update_animation(4.5, 1.0 / 30.0, true)
	if is_zero_approx(visual.left_leg.rotation.x) or is_zero_approx(visual.right_arm.rotation.x):
		_fail("NPC locomotion did not animate opposing limbs")
		return
	visual.play_hit_reaction()
	if visual.hit_squash <= 0.0:
		_fail("NPC hit reaction did not activate")
		return

	var rig = PLAYER_SCRIPT.new()
	root.add_child(rig)
	await process_frame
	rig.apply_locomotion("run", 0.8, 0.0, false, 1.0 / 60.0)
	rig.apply_combat(1.0, 0.0, 1.0 / 60.0, 1, 0.0)
	var left_arm_index := rig.skeleton.find_bone("LeftUpperArm")
	if left_arm_index < 0 or rig.skeleton.get_bone_pose_rotation(left_arm_index) == Quaternion.IDENTITY:
		_fail("Second melee combo did not animate the left arm")
		return
	rig.apply_landing(1.0, 1.0 / 60.0)
	var left_leg_index := rig.skeleton.find_bone("LeftCalf")
	if left_leg_index < 0 or rig.skeleton.get_bone_pose_rotation(left_leg_index) == Quaternion.IDENTITY:
		_fail("Landing pose did not articulate the leg")
		return

	print("NPC HUMANOID VISUAL AUDIT PASSED")
	print("Verified: articulated NPC mesh assembly, opposing-limb locomotion, hit reaction, alternate melee combo pose and landing pose.")
	quit(0)

func _fail(message: String) -> void:
	push_error("NPC HUMANOID VISUAL AUDIT FAILED: " + message)
	quit(1)
