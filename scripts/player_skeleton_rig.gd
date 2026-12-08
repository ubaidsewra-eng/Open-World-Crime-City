extends Node3D
class_name CityPlayerSkeletonRig
## Runtime humanoid skeleton used as the animation source for the procedural player mesh.
## Imported skinned meshes can bind to this Skeleton3D later without changing player input.

const BONE_NAMES := [
	"Root", "Pelvis", "Spine", "Chest", "Neck", "Head",
	"LeftClavicle", "LeftUpperArm", "LeftForearm", "LeftHand",
	"RightClavicle", "RightUpperArm", "RightForearm", "RightHand",
	"LeftThigh", "LeftCalf", "LeftFoot", "LeftToe",
	"RightThigh", "RightCalf", "RightFoot", "RightToe"
]

var skeleton: Skeleton3D
var animation_state := "idle"
var animation_time := 0.0
var bone_attachments: Dictionary = {}
var locomotion_pose_cache: Dictionary = {}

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
		"LeftClavicle": "Chest", "LeftUpperArm": "LeftClavicle", "LeftForearm": "LeftUpperArm", "LeftHand": "LeftForearm",
		"RightClavicle": "Chest", "RightUpperArm": "RightClavicle", "RightForearm": "RightUpperArm", "RightHand": "RightForearm",
		"LeftThigh": "Pelvis", "LeftCalf": "LeftThigh", "LeftFoot": "LeftCalf", "LeftToe": "LeftFoot",
		"RightThigh": "Pelvis", "RightCalf": "RightThigh", "RightFoot": "RightCalf", "RightToe": "RightFoot"
	}
	for bone_name in parents:
		skeleton.set_bone_parent(skeleton.find_bone(bone_name), skeleton.find_bone(parents[bone_name]))
	var rests := {
		"Pelvis": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.18, 0.0)),
		"Spine": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.22, 0.0)),
		"Chest": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.23, 0.0)),
		"Neck": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.25, 0.0)),
		"Head": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.12, 0.0)),
		"LeftClavicle": Transform3D(Basis.IDENTITY, Vector3(-0.18, 0.10, 0.0)),
		"LeftUpperArm": Transform3D(Basis.IDENTITY, Vector3(-0.16, 0.0, 0.0)),
		"LeftForearm": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.29, 0.0)),
		"LeftHand": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.27, 0.0)),
		"RightClavicle": Transform3D(Basis.IDENTITY, Vector3(0.18, 0.10, 0.0)),
		"RightUpperArm": Transform3D(Basis.IDENTITY, Vector3(0.16, 0.0, 0.0)),
		"RightForearm": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.29, 0.0)),
		"RightHand": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.27, 0.0)),
		"LeftThigh": Transform3D(Basis.IDENTITY, Vector3(-0.145, -0.05, 0.0)),
		"LeftCalf": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.34, 0.0)),
		"LeftFoot": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.32, -0.015)),
		"LeftToe": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.015, -0.13)),
		"RightThigh": Transform3D(Basis.IDENTITY, Vector3(0.145, -0.05, 0.0)),
		"RightCalf": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.34, 0.0)),
		"RightFoot": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.32, -0.015)),
		"RightToe": Transform3D(Basis.IDENTITY, Vector3(0.0, -0.015, -0.13))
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
	locomotion_pose_cache.clear()
	for index in range(skeleton.get_bone_count()):
		locomotion_pose_cache[skeleton.get_bone_name(index)] = Quaternion.IDENTITY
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
	_blend_rotation("LeftFoot", Vector3(-left_leg * 0.18, 0.0, 0.0), delta)
	_blend_rotation("RightFoot", Vector3(-right_leg * 0.18, 0.0, 0.0), delta)
	_blend_rotation("LeftToe", Vector3(0.06 if state == "sprint" else 0.0, 0.0, 0.0), delta)
	_blend_rotation("RightToe", Vector3(0.06 if state == "sprint" else 0.0, 0.0, 0.0), delta)
	_blend_rotation("LeftClavicle", Vector3(0.0, 0.0, dodge_roll * 0.35), delta)
	_blend_rotation("RightClavicle", Vector3(0.0, 0.0, -dodge_roll * 0.35), delta)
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
	_cache_locomotion_pose()

func apply_combat(attack_weight: float, recoil_weight: float, delta: float, combo_step: int = 0, hit_weight: float = 0.0) -> void:
	if skeleton == null:
		return
	var attack := clampf(attack_weight, 0.0, 1.0)
	var recoil := clampf(recoil_weight, 0.0, 1.0)
	var hit := clampf(hit_weight, 0.0, 1.0)
	var right_arm := (0.18 if combo_step == 1 else 1.45) * attack - 0.38 * recoil - 0.32 * hit
	var left_arm := (1.45 if combo_step == 1 else 0.24) * attack - 0.32 * hit
	var right_forearm := (-0.82 if combo_step != 1 else 0.0) * attack + 0.18 * recoil
	var left_forearm := -0.82 * attack if combo_step == 1 else -0.32 * attack
	_set_layered_rotation("RightUpperArm", right_arm, delta, 18.0)
	_set_layered_rotation("RightForearm", right_forearm, delta, 20.0)
	_set_layered_rotation("LeftUpperArm", left_arm, delta, 18.0)
	_set_layered_rotation("LeftForearm", left_forearm, delta, 18.0)
	_set_layered_rotation("Spine", -0.16 * attack + 0.12 * hit, delta, 14.0)
	_set_layered_rotation("Chest", 0.10 * hit, delta, 14.0)
	if combo_step == 2:
		_set_layered_rotation("RightThigh", -1.05 * attack, delta, 22.0)
		_set_layered_rotation("RightCalf", 0.72 * attack, delta, 22.0)
		_set_layered_rotation("LeftUpperArm", left_arm - 0.35 * attack, delta, 18.0)

func apply_landing(weight: float, delta: float) -> void:
	if skeleton == null:
		return
	var impact := clampf(weight, 0.0, 1.0)
	_set_layered_rotation("LeftThigh", -0.24 * impact, delta, 18.0)
	_set_layered_rotation("RightThigh", -0.24 * impact, delta, 18.0)
	_set_layered_rotation("LeftCalf", 0.32 * impact, delta, 18.0)
	_set_layered_rotation("RightCalf", 0.32 * impact, delta, 18.0)
	_set_layered_rotation("Spine", 0.12 * impact, delta, 14.0)

func _cache_locomotion_pose() -> void:
	for index in range(skeleton.get_bone_count()):
		var bone_name := skeleton.get_bone_name(index)
		locomotion_pose_cache[bone_name] = skeleton.get_bone_pose_rotation(index)

func _set_layered_rotation(bone_name: String, angle: float, delta: float, speed: float) -> void:
	var index := skeleton.find_bone(bone_name)
	if index < 0:
		return
	var base_rotation: Quaternion = locomotion_pose_cache.get(bone_name, skeleton.get_bone_pose_rotation(index))
	var current_rotation := skeleton.get_bone_pose_rotation(index)
	var target_rotation := base_rotation * Quaternion(Vector3.RIGHT, angle)
	skeleton.set_bone_pose_rotation(index, current_rotation.slerp(target_rotation, clampf(delta * speed, 0.0, 1.0)))

func _blend_rotation(bone_name: String, euler: Vector3, delta: float, speed: float = 14.0) -> void:
	var index := skeleton.find_bone(bone_name)
	if index < 0:
		return
	var current: Quaternion = locomotion_pose_cache.get(bone_name, skeleton.get_bone_pose_rotation(index))
	var target := Quaternion.from_euler(euler)
	var blended := current.slerp(target, clampf(delta * speed, 0.0, 1.0))
	skeleton.set_bone_pose_rotation(index, blended)
	locomotion_pose_cache[bone_name] = blended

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


## Stable attachment sockets for held items, accessories and future imported character equipment.
func get_attachment_socket(bone_name: String) -> BoneAttachment3D:
	if skeleton == null or skeleton.find_bone(bone_name) < 0:
		return null
	if bone_attachments.has(bone_name) and is_instance_valid(bone_attachments[bone_name]):
		return bone_attachments[bone_name]
	var socket := BoneAttachment3D.new()
	socket.name = bone_name + "Socket"
	socket.bone_name = bone_name
	skeleton.add_child(socket)
	bone_attachments[bone_name] = socket
	return socket


func attach_to_bone(item: Node3D, bone_name: String) -> bool:
	if not is_instance_valid(item):
		return false
	var socket := get_attachment_socket(bone_name)
	if socket == null:
		return false
	var old_transform := item.global_transform if item.is_inside_tree() else Transform3D.IDENTITY
	if item.get_parent() != null:
		item.get_parent().remove_child(item)
	socket.add_child(item)
	item.transform = socket.global_transform.affine_inverse() * old_transform if old_transform != Transform3D.IDENTITY else Transform3D.IDENTITY
	return true


func get_humanoid_bone_names() -> PackedStringArray:
	return PackedStringArray(BONE_NAMES)
