extends Node
## Adaptive mobile rendering for non-interactive decorative MultiMesh batches.
## Gameplay actors, collision, navigation, missions and save data are never changed.

const SAMPLE_INTERVAL := 3.0
const RESCAN_INTERVAL := 12.0
const QUALITY_FRACTIONS: Array[float] = [0.25, 0.50, 0.75, 1.0]
const LOW_FPS_THRESHOLD := 36.0
const HIGH_FPS_THRESHOLD := 48.0

var sample_timer := 0.0
var rescan_timer := 0.0
var startup_grace_timer := 0.0
var fps_total := 0.0
var fps_samples := 0
# Start mobile devices at 75% decorative density; gameplay is unaffected.
var quality_tier := 2
var managed_batches: Array[MultiMeshInstance3D] = []
var last_average_fps := 0.0
var quality_changes := 0

func _ready() -> void:
	if not OS.has_feature("mobile"):
		set_process(false)
		return
	startup_grace_timer = 2.0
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
	if startup_grace_timer > 0.0:
		startup_grace_timer = maxf(0.0, startup_grace_timer - delta)
		return
	sample_timer += delta
	fps_total += float(Engine.get_frames_per_second())
	fps_samples += 1
	if sample_timer < SAMPLE_INTERVAL:
		return
	last_average_fps = fps_total / maxf(1.0, float(fps_samples))
	sample_timer = 0.0
	fps_total = 0.0
	fps_samples = 0
	var target_tier := select_quality_tier(quality_tier, last_average_fps)
	if target_tier != quality_tier:
		quality_tier = target_tier
		quality_changes += 1
		_apply_quality()

func select_quality_tier(current_tier: int, average_fps: float) -> int:
	var current := clampi(current_tier, 0, QUALITY_FRACTIONS.size() - 1)
	if average_fps < LOW_FPS_THRESHOLD:
		return maxi(0, current - 1)
	if average_fps > HIGH_FPS_THRESHOLD:
		return mini(QUALITY_FRACTIONS.size() - 1, current + 1)
	return current

func set_quality_tier(value: int) -> void:
	var next_tier := clampi(value, 0, QUALITY_FRACTIONS.size() - 1)
	if next_tier == quality_tier:
		return
	quality_tier = next_tier
	quality_changes += 1
	_apply_quality()

func _refresh_batches() -> void:
	var known: Dictionary = {}
	var valid_batches: Array[MultiMeshInstance3D] = []
	for batch in managed_batches:
		if is_instance_valid(batch) and batch.multimesh:
			var instance_id := batch.get_instance_id()
			if not known.has(instance_id):
				known[instance_id] = true
				valid_batches.append(batch)
	managed_batches = valid_batches
	for node in get_tree().get_nodes_in_group("adaptive_visual_batches"):
		if node is MultiMeshInstance3D and node.multimesh:
			var instance_id := node.get_instance_id()
			if not known.has(instance_id):
				known[instance_id] = true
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
	return "VISUAL QUALITY %d/4 | DECOR %d/%d | AVG FPS %.0f" % [quality_tier + 1, visible, total, last_average_fps]
