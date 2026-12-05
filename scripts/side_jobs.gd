extends Node3D
class_name CitySideJobs

signal reward_earned(amount: int)
signal status_changed(message: String)

var player: Node3D
var active := false
var remaining := 0.0
var job_index := -1
var target_position := Vector3.ZERO
var marker: MeshInstance3D
var job_label := "NO ACTIVE JOB"
var last_prompt := ""
var jobs := [
	{"name":"EXPRESS DELIVERY","start":Vector3(0,0,20),"target":Vector3(120,0,-80),"time":95.0,"reward":300},
	{"name":"DOCKS COURIER","start":Vector3(-20,0,0),"target":Vector3(-120,0,-120),"time":105.0,"reward":350},
	{"name":"CROSS-CITY TAXI","start":Vector3(80,0,0),"target":Vector3(-120,0,80),"time":110.0,"reward":400},
	{"name":"NIGHT RUNNER","start":Vector3(-80,0,0),"target":Vector3(80,0,120),"time":100.0,"reward":375},
	{"name":"HILL DISTRICT RUN","start":Vector3(0,0,120),"target":Vector3(120,0,120),"time":90.0,"reward":325}
]

func _ready() -> void:
	for i in range(jobs.size()):
		var pad := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 1.6
		mesh.bottom_radius = 1.6
		mesh.height = 0.16
		pad.mesh = mesh
		pad.position = jobs[i]["start"] + Vector3.UP * 0.12
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.95, 0.68, 0.08)
		mat.emission_enabled = true
		mat.emission = Color(0.55, 0.28, 0.01)
		pad.material_override = mat
		add_child(pad)
	marker = MeshInstance3D.new()
	var target_mesh := CylinderMesh.new()
	target_mesh.top_radius = 1.4
	target_mesh.bottom_radius = 1.4
	target_mesh.height = 0.2
	marker.mesh = target_mesh
	var target_mat := StandardMaterial3D.new()
	target_mat.albedo_color = Color(0.1, 0.9, 1.0)
	target_mat.emission_enabled = true
	target_mat.emission = Color(0.0, 0.65, 0.9)
	marker.material_override = target_mat
	marker.visible = false
	add_child(marker)

func _process(delta: float) -> void:
	if player == null:
		return
	if active:
		remaining = maxf(0.0, remaining - delta)
		marker.rotate_y(delta * 2.0)
		if remaining <= 0.0:
			active = false
			marker.visible = false
			last_prompt = ""
			status_changed.emit("SIDE JOB FAILED — TIME EXPIRED")
			return
		if player.vehicle is CityVehicle and player.vehicle.driver == player:
			if player.vehicle.global_position.distance_to(target_position) < 12.0:
				var time_bonus := int(remaining * 1.5)
				var payout := int(jobs[job_index]["reward"]) + time_bonus
				active = false
				marker.visible = false
				reward_earned.emit(payout)
				last_prompt = ""
				status_changed.emit("JOB COMPLETE — $%d EARNED (TIME BONUS $%d)" % [payout, time_bonus])
	else:
		for i in range(jobs.size()):
			var start: Vector3 = jobs[i]["start"]
			if player.global_position.distance_to(start) < 9.0:
				var prompt := "SIDE JOB: %s — PRESS J" % jobs[i]["name"]
				if prompt != last_prompt:
					last_prompt = prompt
					status_changed.emit(prompt)
				if Input.is_action_just_pressed("side_job"):
					_start_job(i)
				return

func _start_job(index: int) -> void:
	if not (player.vehicle is CityVehicle and player.vehicle.driver == player):
		status_changed.emit("GET INTO A CAR TO ACCEPT THIS JOB")
		return
	job_index = index
	target_position = jobs[index]["target"]
	remaining = jobs[index]["time"]
	active = true
	marker.position = target_position + Vector3.UP * 0.25
	marker.visible = true
	status_changed.emit("%s — REACH THE CYAN MARKER" % jobs[index]["name"])
