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
	_set_rotation("LeftThigh", Vector3(left_leg, 0.0, 0.0))
	_set_rotation("RightThigh", Vector3(right_leg, 0.0, 0.0))
	_set_rotation("LeftUpperArm", Vector3(left_arm, 0.0, 0.0))
	_set_rotation("RightUpperArm", Vector3(right_arm, 0.0, 0.0))
	_set_rotation("LeftForearm", Vector3(-0.12 * airborne, 0.0, 0.0))
	_set_rotation("RightForearm", Vector3(-0.12 * airborne, 0.0, 0.0))
	_set_rotation("Spine", Vector3(-0.07 if state == "sprint" else 0.0, 0.0, 0.0))
	_set_rotation("Head", Vector3(0.0, sin(animation_time * 0.75) * 0.025 if state == "idle" else 0.0, 0.0))

func apply_combat(attack_weight: float, recoil_weight: float, delta: float) -> void:
	if skeleton == null:
		return
	var target := 1.45 * clampf(attack_weight, 0.0, 1.0) - 0.38 * clampf(recoil_weight, 0.0, 1.0)
	var current := skeleton.get_bone_pose_rotation(skeleton.find_bone("RightUpperArm"))
	var eased := current.slerp(Quaternion(Vector3.RIGHT, target), clampf(delta * 18.0, 0.0, 1.0))
	skeleton.set_bone_pose_rotation(skeleton.find_bone("RightUpperArm"), eased)

func _set_rotation(bone_name: String, euler: Vector3) -> void:
	var index := skeleton.find_bone(bone_name)
	if index >= 0:
		skeleton.set_bone_pose_rotation(index, Quaternion.from_euler(euler))

func get_bone_rotation(bone_name: String) -> Quaternion:
	var index := skeleton.find_bone(bone_name)
	return skeleton.get_bone_pose_rotation(index) if index >= 0 else Quaternion.IDENTITY

func has_required_humanoid_bones() -> bool:
	for bone_name in BONE_NAMES:
		if skeleton.find_bone(bone_name) < 0:
			return false
	return true
