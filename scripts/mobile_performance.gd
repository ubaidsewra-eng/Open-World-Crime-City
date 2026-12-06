extends Node
## Reduces decorative MultiMesh density when sustained mobile frame rate is low.
## Gameplay actors, collision, mission logic and navigation are never modified.

const SAMPLE_INTERVAL := 3.0
const RESCAN_INTERVAL := 12.0
const QUALITY_FRACTIONS := [0.25, 0.50, 0.75, 1.0]

var sample_timer := 0.0
var rescan_timer := 0.0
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
	rescan_timer += delta
	if rescan_timer >= RESCAN_INTERVAL:
		rescan_timer = 0.0
		_refresh_batches()
	sample_timer += delta
	fps_total += float(Engine.get_frames_per_second())
	fps_samples += 1
	if sample_timer < SAMPLE_INTERVAL:
		return
	var average_fps := fps_total / maxf(1.0, float(fps_samples))
	sample_timer = 0.0
	fps_total = 0.0
	fps_samples = 0
	var target_tier := select_quality_tier(quality_tier, average_fps)
	if target_tier != quality_tier:
		quality_tier = target_tier
		_apply_quality()

func select_quality_tier(current_tier: int, average_fps: float) -> int:
	var current := clampi(current_tier, 0, QUALITY_FRACTIONS.size() - 1)
	if average_fps < 36.0:
		return maxi(0, current - 1)
	if average_fps > 48.0:
		return mini(QUALITY_FRACTIONS.size() - 1, current + 1)
	return current

func _refresh_batches() -> void:
	var known: Dictionary = {}
	for batch in managed_batches:
		if is_instance_valid(batch):
			known[batch.get_instance_id()] = true
	for node in get_tree().get_nodes_in_group("adaptive_visual_batches"):
		if node is MultiMeshInstance3D and node.multimesh and not known.has(node.get_instance_id()):
			managed_batches.append(node)
	_apply_quality()

func _apply_quality() -> void:
	var fraction: float = QUALITY_FRACTIONS[clampi(quality_tier, 0, QUALITY_FRACTIONS.size() - 1)]
	for batch in managed_batches:
		if not is_instance_valid(batch) or not batch.multimesh:
			continue
		var total := batch.multimesh.instance_count
		if total <= 0:
			batch.multimesh.visible_instance_count = 0
			continue
		batch.multimesh.visible_instance_count = clampi(int(round(float(total) * fraction)), 1, total)

func get_performance_summary() -> String:
	var visible := 0
	var total := 0
	for batch in managed_batches:
		if not is_instance_valid(batch) or not batch.multimesh:
			continue
		total += batch.multimesh.instance_count
		visible += maxi(0, batch.multimesh.visible_instance_count)
	return "VISUAL QUALITY %d/4 | DECOR %d/%d" % [quality_tier + 1, visible, total]
