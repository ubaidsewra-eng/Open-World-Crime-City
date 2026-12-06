extends Node
## Reduces only decorative MultiMesh density when sustained mobile frame rate is low.
## Gameplay actors, collision, mission logic and navigation are never modified.

const SAMPLE_INTERVAL := 3.0
const QUALITY_FRACTIONS := [0.25, 0.50, 0.75, 1.0]

var sample_timer := 0.0
var fps_total := 0.0
var fps_samples := 0
var quality_tier := 3
var managed_batches: Array[MultiMeshInstance3D] = []

func _ready() -> void:
	if not OS.has_feature("mobile"):
		set_process(false)
		return
	call_deferred("_collect_batches")

func _collect_batches() -> void:
	managed_batches.clear()
	for node in get_tree().get_nodes_in_group("adaptive_visual_batches"):
		if node is MultiMeshInstance3D and node.multimesh:
			managed_batches.append(node)
	_apply_quality()

func _process(delta: float) -> void:
	sample_timer += delta
	fps_total += float(Engine.get_frames_per_second())
	fps_samples += 1
	if sample_timer < SAMPLE_INTERVAL:
		return
	var average_fps := fps_total / maxf(1.0, float(fps_samples))
	sample_timer = 0.0
	fps_total = 0.0
	fps_samples = 0
	var target_tier := quality_tier
	if average_fps < 22.0:
		target_tier = 0
	elif average_fps < 28.0:
		target_tier = 1
	elif average_fps < 36.0:
		target_tier = 2
	elif average_fps > 48.0:
		target_tier = 3
	if target_tier != quality_tier:
		quality_tier = target_tier
		_apply_quality()

func _apply_quality() -> void:
	var fraction: float = QUALITY_FRACTIONS[quality_tier]
	for batch in managed_batches:
		if not is_instance_valid(batch) or not batch.multimesh:
			continue
		var total := batch.multimesh.instance_count
		batch.multimesh.visible_instance_count = maxi(1, int(round(float(total) * fraction)))
