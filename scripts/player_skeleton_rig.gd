extends Node3D
class_name CityPlayerSkeletonRig
## Runtime humanoid skeleton used as the animation source for the procedural player mesh.
## Imported skinned meshes can bind to this Skeleton3D later without changing player input.

const BONE_NAMES := [
	"Root", "Pelvis", "Spine", "Chest", "Neck", "Head",
	"LeftUpperArm", "LeftForearm", "RightUpperArm", "RightForearm",
	"LeftThigh", "LeftCalf", "RightThigh", "RightCalf"
]

var skeleton: Skeleton3D
var animation_state := "idle"
var animation_time := 0.0

func _ready() -> void:
	name = "PlayerSkeletonRig"
	skeleton = Skeleton3D.new()
	skeleton.name = "HumanoidSkeleton"
	add_child(skeleton)
	_build_humanoid_skeleton()
	reset_pose()

func _build_humanoid_skeleton() -> void:
	for bone_name in BONE_NAMES:
		skeleton.add_bone(bone_name)
	var parents := {
		"Pelvis": "Root", "Spine": "Pelvis", "Chest": "Spine",
		"Neck": "Chest", "Head": "Neck",
		"LeftUpperArm": "Chest", "LeftForearm": "LeftUpperArm",
		"RightUpperArm": "Chest", "RightForearm": "RightUpperArm",
		"LeftThigh": "Pelvis", "LeftCalf": "LeftThigh",
		"RightThigh": "Pelvis", "RightCalf": "RightThigh"
	}
	for bone_name in parents:
		skeleton.set_bone_parent(skeleton.find_bone(bone_name), skeleton.find_bone(parents[bone_name]))
	var rests := {
		"Pelvis": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.18, 0.0)),
		"Spine": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.22, 0.0)),
		"Chest": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.23, 0.0)),
		"Neck": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.25, 0.0)),
		"Head": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.12, 0.0)),
		"LeftUpperArm": Transform3D(Basis.IDENTITY, Vector3(-0.34, 0.12, 0.0)),
		"LeftForearm": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.29, 0.0)),
		"RightUpperArm": Transform3D(Basis.IDENTITY, Vector3(0.34, 0.12, 0.0)),
		"RightForearm": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.29, 0.0)),
		"LeftThigh": Transform3D(Basis.IDENTITY, Vector3(-0.145, -0.05, 0.0)),
		"LeftCalf": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.34, 0.0)),
		"RightThigh": Transform3D(Basis.IDENTITY, Vector3(0.145, -0.05, 0.0)),
		"RightCalf": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.34, 0.0))
	}
	for bone_name in rests:
		skeleton.set_bone_rest(skeleton.find_bone(bone_name), rests[bone_name])

func reset_pose() -> void:
	if skeleton == null:
		return
	for index in range(skeleton.get_bone_count()):
		skeleton.set_bone_pose_rotation(index, Quaternion.IDENTITY)
		skeleton.set_bone_pose_position(index, Vector3.ZERO)
		skeleton.set_bone_pose_scale(index, Vector3.ONE)
	animation_state = "idle"

func apply_locomotion(state: String, stride: float, airborne: float, crouched: bool, delta: float) -> void:
	if skeleton == null:
		return
	animation_state = state
	animation_time += delta
	var leg_swing := stride * (0.18 if crouched else 0.48)
	var left_leg := leg_swing
	var right_leg := -leg_swing
	var left_arm := -leg_swing * 0.72
	var right_arm := leg_swing * 0.72
	if airborne > 0.01:
		left_leg = -0.38 * airborne
		right_leg = -0.18 * airborne
		left_arm = -0.9 * airborne
		right_arm = -0.75 * airborne
	if state == "dodge":
		left_leg = -0.65
		right_leg = 0.65
		left_arm = 0.3
		right_arm = -0.3

	var crouch_bend := 0.22 if crouched else 0.0
	var sprint_lean := -0.10 if state == "sprint" else 0.0
	var airborne_bend := 0.16 * airborne
	var dodge_roll := sin(animation_time * 18.0) * 0.12 if state == "dodge" else 0.0
	_blend_rotation("LeftThigh", Vector3(left_leg, 0.0, 0.0), delta)
	_blend_rotation("RightThigh", Vector3(right_leg, 0.0, 0.0), delta)
	_blend_rotation("LeftCalf", Vector3(maxf(0.0, -left_leg) * 0.55 + airborne_bend, 0.0, 0.0), delta)
	_blend_rotation("RightCalf", Vector3(maxf(0.0, -right_leg) * 0.55 + airborne_bend, 0.0, 0.0), delta)
	_blend_rotation("LeftUpperArm", Vector3(left_arm, 0.0, dodge_roll), delta)
	_blend_rotation("RightUpperArm", Vector3(right_arm, 0.0, -dodge_roll), delta)
	_blend_rotation("LeftForearm", Vector3(-0.12 * airborne + (0.12 if crouched else 0.0), 0.0, 0.0), delta)
	_blend_rotation("RightForearm", Vector3(-0.12 * airborne + (0.12 if crouched else 0.0), 0.0, 0.0), delta)
	_blend_rotation("Pelvis", Vector3(crouch_bend * 0.25, 0.0, dodge_roll * 0.5), delta)
	_blend_rotation("Spine", Vector3(sprint_lean + crouch_bend + airborne_bend * 0.35, 0.0, 0.0), delta)
	_blend_rotation("Chest", Vector3(sprint_lean * 0.55 + crouch_bend * 0.35, 0.0, 0.0), delta)
	_blend_rotation("Neck", Vector3(-crouch_bend * 0.25, 0.0, 0.0), delta)
	var idle_head_yaw := sin(animation_time * 0.75) * 0.025 if state == "idle" else 0.0
	_blend_rotation("Head", Vector3(-crouch_bend * 0.25, idle_head_yaw, 0.0), delta)

func apply_combat(attack_weight: float, recoil_weight: float, delta: float) -> void:
	if skeleton == null:
		return
	var attack := clampf(attack_weight, 0.0, 1.0)
	var recoil := clampf(recoil_weight, 0.0, 1.0)
	# Combat is layered over the current locomotion pose, not substituted for it.
	_additive_rotation("RightUpperArm", 1.45 * attack - 0.38 * recoil, delta, 18.0)
	_additive_rotation("RightForearm", -0.82 * attack + 0.18 * recoil, delta, 20.0)
	_additive_rotation("LeftUpperArm", 0.24 * attack, delta, 14.0)
	_additive_rotation("LeftForearm", -0.32 * attack, delta, 14.0)

func _additive_rotation(bone_name: String, angle: float, delta: float, speed: float) -> void:
	var index := skeleton.find_bone(bone_name)
	if index < 0:
		return
	var locomotion_pose := skeleton.get_bone_pose_rotation(index)
	var combat_offset := Quaternion(Vector3.RIGHT, angle)
	var target := locomotion_pose * combat_offset
	skeleton.set_bone_pose_rotation(index, locomotion_pose.slerp(target, clampf(delta * speed, 0.0, 1.0)))

func _blend_rotation(bone_name: String, euler: Vector3, delta: float, speed: float = 14.0) -> void:
	var index := skeleton.find_bone(bone_name)
	if index < 0:
		return
	var current := skeleton.get_bone_pose_rotation(index)
	var target := Quaternion.from_euler(euler)
	skeleton.set_bone_pose_rotation(index, current.slerp(target, clampf(delta * speed, 0.0, 1.0)))

func get_bone_rotation(bone_name: String) -> Quaternion:
	var index := skeleton.find_bone(bone_name)
	return skeleton.get_bone_pose_rotation(index) if index >= 0 else Quaternion.IDENTITY

func has_required_humanoid_bones() -> bool:
	if skeleton == null:
		return false
	for bone_name in BONE_NAMES:
		if skeleton.find_bone(bone_name) < 0:
			return false
	return true
