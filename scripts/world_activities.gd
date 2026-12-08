extends Node3D
class_name CityWorldActivities

signal status_changed(message: String)
signal reward_earned(cash: int, xp: int, title: String, region: String)
signal heat_requested(level: int)
signal career_changed(data: Dictionary)

const REGIONS: Array[Dictionary] = [
	{"name":"PINEWOOD","center":Vector3(0,0,-1250),"axis":Vector3(1,0,0)},
	{"name":"MIRROR LAKE","center":Vector3(1120,0,-1120),"axis":Vector3(0,0,1)},
	{"name":"REDSTONE","center":Vector3(1250,0,0),"axis":Vector3(0,0,1)},
	{"name":"GRAND CANYON","center":Vector3(1120,0,1120),"axis":Vector3(1,0,0)},
	{"name":"SUNCOAST","center":Vector3(0,0,1250),"axis":Vector3(1,0,0)},
	{"name":"SILVERMIST","center":Vector3(-1120,0,1120),"axis":Vector3(0,0,1)},
	{"name":"DUSTLAND","center":Vector3(-1250,0,0),"axis":Vector3(0,0,1)},
	{"name":"GREENHAVEN","center":Vector3(-1120,0,-1120),"axis":Vector3(1,0,0)}
]
const ACTIVITY_TYPES: Array[Dictionary] = [
	{"suffix":"EMERGENCY SUPPLY RUN","kind":"DELIVERY","time":190.0,"reward":1250,"xp":180,"heat":0,"offset":Vector3(-115,0,-65)},
	{"suffix":"HIGHWAY CHECKPOINT SPRINT","kind":"TIME_TRIAL","time":145.0,"reward":1650,"xp":220,"heat":0,"offset":Vector3(95,0,75)},
	{"suffix":"POLICE HOT-ZONE ESCAPE RUN","kind":"ESCAPE","time":210.0,"reward":1900,"xp":260,"heat":1,"offset":Vector3(35,0,-120)}
]

var player: Node3D
var wanted_level := 0
var pursuit_seen := false
var final_checkpoint_reached := false
var active := false
var activity_index := 0
var checkpoint_index := 0
var remaining := 0.0
var cooldown := 12.0
var marker: Node3D
var checkpoint_marker: MeshInstance3D
var career: Dictionary = {"completed":0,"failed":0,"total_earned":0,"best_streak":0,"streak":0,"regions_completed":[],"activity_completions":{}}
var activities: Array[Dictionary] = []

func configure(player_node: Node3D) -> void:
	player = player_node
	_build_activities()
	_build_markers()

func _ready() -> void:
	if activities.is_empty():
		_build_activities()
	_build_markers()

func _build_activities() -> void:
	activities.clear()
	var serial := 0
	for region_index in range(REGIONS.size()):
		var region: Dictionary = REGIONS[region_index]
		for type_index in range(ACTIVITY_TYPES.size()):
			var activity_type: Dictionary = ACTIVITY_TYPES[type_index]
			var start: Vector3 = region.center + activity_type.offset
			var direction: Vector3 = region.axis
			var side := Vector3(-direction.z,0,direction.x)
			var route: Array[Vector3] = [
				start + direction * 85.0 + side * 35.0,
				start + direction * 160.0 - side * 40.0,
				start + direction * 235.0
			]
			var title := str(region.name) + " " + str(activity_type.suffix)
			activities.append({
				"id":"regional_%02d_%02d" % [region_index + 1,type_index + 1],
				"name":title,
				"region":str(region.name),
				"kind":str(activity_type.kind),
				"start":start,
				"route":route,
				"time":float(activity_type.time) + float((region_index % 3) * 12),
				"reward":int(activity_type.reward) + region_index * 90,
				"xp":int(activity_type.xp) + region_index * 15,
				"heat":int(activity_type.heat)
			})
			serial += 1

func _build_markers() -> void:
	if marker != null:
		return
	marker = Node3D.new()
	marker.name = "RegionalActivityMarker"
	var base := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 2.2
	cylinder.bottom_radius = 2.8
	cylinder.height = 0.5
	base.mesh = cylinder
	var base_material := StandardMaterial3D.new()
	base_material.albedo_color = Color(0.08,0.72,1.0)
	base_material.emission_enabled = true
	base_material.emission = Color(0.04,0.35,0.9)
	base.material_override = base_material
	marker.add_child(base)
	var beacon := MeshInstance3D.new()
	var beam := CylinderMesh.new()
	beam.top_radius = 0.25
	beam.bottom_radius = 0.25
	beam.height = 7.0
	beacon.mesh = beam
	beacon.position.y = 3.7
	var beacon_material := StandardMaterial3D.new()
	beacon_material.albedo_color = Color(0.15,0.8,1.0,0.55)
	beacon_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon_material.emission_enabled = true
	beacon_material.emission = Color(0.1,0.5,1.0)
	beacon.material_override = beacon_material
	marker.add_child(beacon)
	checkpoint_marker = MeshInstance3D.new()
	var checkpoint_mesh := SphereMesh.new()
	checkpoint_mesh.radius = 1.6
	checkpoint_mesh.height = 3.2
	checkpoint_marker.mesh = checkpoint_mesh
	checkpoint_marker.visible = false
	var checkpoint_material := StandardMaterial3D.new()
	checkpoint_material.albedo_color = Color(1.0,0.72,0.12)
	checkpoint_material.emission_enabled = true
	checkpoint_material.emission = Color(1.0,0.45,0.04)
	checkpoint_marker.material_override = checkpoint_material
	add_child(marker)
	add_child(checkpoint_marker)
	_set_next_marker()

func _process(delta: float) -> void:
	if player == null or not is_instance_valid(player) or activities.is_empty():
		return
	if not active:
		cooldown = maxf(0.0,cooldown - delta)
		_set_next_marker()
		if cooldown <= 0.0 and player.global_position.distance_to(activities[activity_index].start) <= 18.0:
			_start_activity()
		return
	remaining -= delta
	if remaining <= 0.0:
		_fail_activity("TIME EXPIRED")
		return
	var activity: Dictionary = activities[activity_index]
	if str(activity.kind) == "ESCAPE" and wanted_level > 0:
		pursuit_seen = true
	if final_checkpoint_reached:
		if str(activity.kind) != "ESCAPE" or (pursuit_seen and wanted_level == 0):
			_complete_activity()
		return
	var route: Array = activity.route
	if checkpoint_index < route.size() and player.global_position.distance_to(route[checkpoint_index]) <= 14.0:
		checkpoint_index += 1
		if checkpoint_index >= route.size():
			if str(activity.kind) == "ESCAPE":
				final_checkpoint_reached = true
				checkpoint_marker.visible = false
				status_changed.emit("ROUTE CLEAR — LOSE THE POLICE PURSUIT")
				if pursuit_seen and wanted_level == 0:
					_complete_activity()
			else:
				_complete_activity()
		else:
			checkpoint_marker.global_position = route[checkpoint_index] + Vector3.UP * 2.0
			status_changed.emit("ACTIVITY: %s | CHECKPOINT %d/%d | %ds" % [activity.name,checkpoint_index + 1,route.size(),int(ceil(remaining))])

func _set_next_marker() -> void:
	if marker == null or activities.is_empty() or active:
		return
	marker.global_position = activities[activity_index].start + Vector3.UP * 0.35
	marker.visible = true
	if checkpoint_marker:
		checkpoint_marker.visible = false

func _start_activity() -> void:
	active = true
	checkpoint_index = 0
	pursuit_seen = false
	final_checkpoint_reached = false
	remaining = float(activities[activity_index].time)
	marker.visible = false
	var route: Array = activities[activity_index].route
	checkpoint_marker.global_position = route[0] + Vector3.UP * 2.0
	checkpoint_marker.visible = true
	var objective := "REACH 3 CHECKPOINTS"
	if str(activities[activity_index].kind) == "ESCAPE":
		objective = "TRIGGER PURSUIT, CLEAR ROUTE, THEN LOSE POLICE"
	elif str(activities[activity_index].kind) == "TIME_TRIAL":
		objective = "COMPLETE THE CHECKPOINT ROUTE BEFORE TIME EXPIRES"
	status_changed.emit("REGIONAL EVENT: %s | %s | %ds" % [activities[activity_index].name,objective,int(ceil(remaining))])
	var heat := int(activities[activity_index].heat)
	if heat > 0:
		heat_requested.emit(heat)

func _complete_activity() -> void:
	var activity: Dictionary = activities[activity_index]
	active = false
	checkpoint_marker.visible = false
	career["completed"] = int(career["completed"]) + 1
	career["total_earned"] = int(career["total_earned"]) + int(activity.reward)
	career["streak"] = int(career["streak"]) + 1
	career["best_streak"] = maxi(int(career["best_streak"]),int(career["streak"]))
	var completions: Dictionary = career["activity_completions"]
	completions[str(activity.id)] = int(completions.get(str(activity.id),0)) + 1
	career["activity_completions"] = completions
	var regions: Array = career["regions_completed"]
	if not regions.has(str(activity.region)):
		regions.append(str(activity.region))
	career["regions_completed"] = regions
	reward_earned.emit(int(activity.reward),int(activity.xp),str(activity.name),str(activity.region))
	career_changed.emit(get_save_data())
	status_changed.emit("REGIONAL EVENT COMPLETE: %s | +$%d | +%d XP" % [activity.name,int(activity.reward),int(activity.xp)])
	_advance_activity()

func _fail_activity(reason: String) -> void:
	active = false
	checkpoint_marker.visible = false
	career["failed"] = int(career["failed"]) + 1
	career["streak"] = 0
	career_changed.emit(get_save_data())
	status_changed.emit("REGIONAL EVENT FAILED: %s" % reason)
	_advance_activity()

func _advance_activity() -> void:
	activity_index = (activity_index + 1) % activities.size()
	checkpoint_index = 0
	pursuit_seen = false
	final_checkpoint_reached = false
	cooldown = 18.0
	_set_next_marker()

func restore_career(data: Dictionary) -> void:
	for key in ["completed","failed","total_earned","best_streak","streak"]:
		career[key] = maxi(0,int(data.get(key,career[key])))
	var saved_regions: Variant = data.get("regions_completed",[])
	if saved_regions is Array:
		var valid_regions: Array = []
		for region in saved_regions:
			var name := str(region)
			for item in REGIONS:
				if name == str(item.name) and not valid_regions.has(name):
					valid_regions.append(name)
		career["regions_completed"] = valid_regions
	var saved_completions: Variant = data.get("activity_completions",{})
	if saved_completions is Dictionary:
		var valid_completions: Dictionary = {}
		for activity in activities:
			var activity_id := str(activity.id)
			if saved_completions.has(activity_id):
				valid_completions[activity_id] = maxi(0,int(saved_completions[activity_id]))
		career["activity_completions"] = valid_completions
	career_changed.emit(get_save_data())

func get_save_data() -> Dictionary:
	return career.duplicate(true)

func get_summary() -> String:
	return "REGIONAL EVENTS %d/24 | REGIONS %d/8 | STREAK %d" % [int(career.completed),career.regions_completed.size(),int(career.streak)]
