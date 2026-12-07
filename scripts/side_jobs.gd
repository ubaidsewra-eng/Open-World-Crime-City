extends Node3D
class_name CitySideJobs

signal reward_earned(amount: int)
signal status_changed(message: String)
signal stats_changed(stats: Dictionary)
var career_stats := {"completed": 0, "failed": 0, "streak": 0, "best_streak": 0, "total_earned": 0, "fastest_time": 0.0}

var player: Node3D
var active := false
var remaining := 0.0
var job_index := -1
var target_position := Vector3.ZERO
var marker: MeshInstance3D
var job_label := "NO ACTIVE JOB"
var last_prompt := ""
var route_points: Array[Vector3] = []
var route_index := 0
var jobs := [
	{"name":"EXPRESS DELIVERY","start":Vector3(0,0,20),"target":Vector3(120,0,-80),"time":95.0,"reward":300},
	{"name":"DOCKS COURIER","start":Vector3(-20,0,0),"target":Vector3(-120,0,-120),"time":105.0,"reward":350},
	{"name":"CROSS-CITY TAXI","start":Vector3(80,0,0),"target":Vector3(-120,0,80),"time":110.0,"reward":400},
	{"name":"NIGHT RUNNER","start":Vector3(-80,0,0),"target":Vector3(80,0,120),"time":100.0,"reward":375},
	{"name":"HILL DISTRICT RUN","start":Vector3(0,0,120),"target":Vector3(120,0,120),"time":90.0,"reward":325},
	{"name":"NIGHT SHIFT MEDICAL RUN","start":Vector3(160,0,40),"route":[Vector3(260,0,180),Vector3(440,0,260),Vector3(560,0,80)],"time":165.0,"reward":650},
	{"name":"AIRPORT CREW SHUTTLE","start":Vector3(1180,0,-1050),"route":[Vector3(1060,0,-1120),Vector3(850,0,-760),Vector3(520,0,-420)],"time":180.0,"reward":700},
	{"name":"HARBOR MANIFEST RUN","start":Vector3(-1000,0,1300),"route":[Vector3(-820,0,1180),Vector3(-560,0,920),Vector3(-280,0,620)],"time":190.0,"reward":750},
	{"name":"MOUNTAIN RESCUE SUPPLY","start":Vector3(1180,0,-1180),"route":[Vector3(1050,0,-900),Vector3(920,0,-650),Vector3(680,0,-520)],"time":210.0,"reward":850},
	{"name":"FOREST RANGER DISPATCH","start":Vector3(-1180,0,-1180),"route":[Vector3(-1050,0,-920),Vector3(-820,0,-760),Vector3(-620,0,-520)],"time":200.0,"reward":800},
	{"name":"UNIVERSITY EQUIPMENT TRANSFER","start":Vector3(560,0,0),"route":[Vector3(420,0,-180),Vector3(220,0,-340),Vector3(40,0,-420)],"time":145.0,"reward":600},
	{"name":"STADIUM TEAM SHUTTLE","start":Vector3(0,0,560),"route":[Vector3(180,0,500),Vector3(340,0,360),Vector3(500,0,220)],"time":150.0,"reward":625},
	{"name":"WETLANDS SURVEY COURIER","start":Vector3(-1180,0,1180),"route":[Vector3(-1040,0,980),Vector3(-900,0,760),Vector3(-700,0,560)],"time":195.0,"reward":775},
	{"name":"QUARRY SAFETY RUN","start":Vector3(1180,0,1180),"route":[Vector3(1040,0,1000),Vector3(900,0,820),Vector3(720,0,620)],"time":190.0,"reward":775},
	{"name":"FARM PRODUCE RUSH","start":Vector3(0,0,1300),"route":[Vector3(180,0,1160),Vector3(360,0,980),Vector3(520,0,760)],"time":185.0,"reward":725},
	{"name":"EVIDENCE TRANSFER","start":Vector3(-560,0,0),"route":[Vector3(-420,0,-180),Vector3(-220,0,-340),Vector3(0,0,-520)],"time":155.0,"reward":675},
	{"name":"VIP SECURITY CONVOY","start":Vector3(0,0,-560),"route":[Vector3(220,0,-440),Vector3(420,0,-260),Vector3(620,0,-80),Vector3(780,0,120)],"time":210.0,"reward":900},
	{"name":"GENERATOR PARTS EMERGENCY","start":Vector3(560,0,560),"route":[Vector3(420,0,420),Vector3(220,0,260),Vector3(40,0,80)],"time":150.0,"reward":700},
	{"name":"COASTLINE TOUR CIRCUIT","start":Vector3(-1180,0,0),"route":[Vector3(-1120,0,260),Vector3(-980,0,520),Vector3(-760,0,760),Vector3(-520,0,920)],"time":220.0,"reward":950},
	{"name":"INDUSTRIAL PARTS CIRCUIT","start":Vector3(1180,0,0),"route":[Vector3(1000,0,120),Vector3(820,0,300),Vector3(620,0,460),Vector3(420,0,620)],"time":205.0,"reward":875},
	{"name":"OLD TOWN PARCEL CIRCUIT","start":Vector3(-420,0,420),"route":[Vector3(-260,0,300),Vector3(-80,0,180),Vector3(120,0,40),Vector3(300,0,-120)],"time":175.0 ,"reward":820},
	{"name":"RIVERSIDE FLOOD RELIEF","start":Vector3(900,0,900),"route":[Vector3(760,0,760),Vector3(580,0,620),Vector3(380,0,460),Vector3(180,0,300)],"time":205.0 ,"reward":920},
	{"name":"NORTH GATE FOOD SUPPLY","start":Vector3(-900,0,-700),"route":[Vector3(-760,0,-560),Vector3(-560,0,-380),Vector3(-360,0,-220)],"time":165.0 ,"reward":760},
	{"name":"EASTERN POWER GRID PATROL","start":Vector3(1000,0,500),"route":[Vector3(820,0,420),Vector3(640,0,300),Vector3(460,0,160),Vector3(280,0,20)],"time":190.0 ,"reward":880},
	{"name":"SOUTH COAST FERRY TRANSFER","start":Vector3(-1100,0,600),"route":[Vector3(-920,0,720),Vector3(-720,0,840),Vector3(-500,0,960)],"time":180.0 ,"reward":840},
	{"name":"CENTRAL BANK DOCUMENT RUN","start":Vector3(180,0,-180),"route":[Vector3(340,0,-320),Vector3(520,0,-460),Vector3(700,0,-620)],"time":155.0 ,"reward":790},
	{"name":"QUARRY NIGHT MECHANIC","start":Vector3(1260,0,1040),"route":[Vector3(1100,0,900),Vector3(920,0,760),Vector3(740,0,600)],"time":175.0 ,"reward":860},
	{"name":"WESTERN RAIL CREW RELAY","start":Vector3(-1260,0,200),"route":[Vector3(-1080,0,80),Vector3(-900,0,-80),Vector3(-700,0,-240),Vector3(-500,0,-400)],"time":200.0 ,"reward":900},
	{"name":"STADIUM EVENT LOGISTICS","start":Vector3(300,0,1120),"route":[Vector3(420,0,960),Vector3(560,0,800),Vector3(700,0,640)],"time":170.0 ,"reward":830},
	{"name":"FOREST FIRE WATCH","start":Vector3(-1320,0,-980),"route":[Vector3(-1020,0,-1040),Vector3(-860,0,-880),Vector3(-680,0,-700),Vector3(-500,0,-520)],"time":215.0 ,"reward":980},
	{"name":"AIRPORT BAGGAGE RECOVERY","start":Vector3(1180,0,-980),"route":[Vector3(1020,0,-820),Vector3(860,0,-660),Vector3(700,0,-500)],"time":185.0 ,"reward":890},
	{"name":"HARBOR TUG CREW SUPPORT","start":Vector3(-1180,0,1180),"route":[Vector3(-1000,0,1020),Vector3(-820,0,860),Vector3(-640,0,700),Vector3(-460,0,540)],"time":220.0,"reward":1025}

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
			career_stats["failed"] = int(career_stats["failed"]) + 1
			career_stats["streak"] = 0
			stats_changed.emit(career_stats.duplicate(true))
			status_changed.emit("SIDE JOB FAILED — TIME EXPIRED")
			return
		if player.vehicle is CityVehicle and player.vehicle.driver == player:
			if player.vehicle.global_position.distance_to(target_position) < 12.0:
				route_index += 1
				if route_index < route_points.size():
					target_position = route_points[route_index]
					marker.position = target_position + Vector3.UP * 0.25
					status_changed.emit("%s — CHECKPOINT %d / %d" % [jobs[job_index]["name"], route_index + 1, route_points.size()])
				else:
					var time_bonus := int(remaining * 1.5)
					var streak_bonus := mini(int(career_stats["streak"]), 10) * 25
					var payout := int(jobs[job_index]["reward"]) + time_bonus + streak_bonus
					active = false
					marker.visible = false
					career_stats["completed"] = int(career_stats["completed"]) + 1
					career_stats["streak"] = int(career_stats["streak"]) + 1
					career_stats["best_streak"] = maxi(int(career_stats["best_streak"]), int(career_stats["streak"]))
					career_stats["total_earned"] = int(career_stats["total_earned"]) + payout
					var finish_time := float(jobs[job_index]["time"]) - remaining
					if float(career_stats["fastest_time"]) <= 0.0 or finish_time < float(career_stats["fastest_time"]):
						career_stats["fastest_time"] = finish_time
					stats_changed.emit(career_stats.duplicate(true))
					reward_earned.emit(payout)
					last_prompt = ""
					status_changed.emit("JOB COMPLETE — $%d | TIME BONUS $%d | STREAK BONUS $%d" % [payout, time_bonus, streak_bonus])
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

func restore_career_stats(saved: Dictionary) -> void:
	for key in career_stats.keys():
		if saved.has(key):
			if key == "fastest_time":
				career_stats[key] = maxf(0.0, float(saved[key]))
			else:
				career_stats[key] = maxi(0, int(saved[key]))
	stats_changed.emit(career_stats.duplicate(true))

func _start_job(index: int) -> void:
	if active:
		status_changed.emit("FINISH OR FAIL YOUR CURRENT JOB FIRST")
		return
	if not (player.vehicle is CityVehicle and player.vehicle.driver == player):
		status_changed.emit("GET INTO A CAR TO ACCEPT THIS JOB")
		return
	job_index = index
	route_points.clear()
	if jobs[index].has("route"):
		for point in jobs[index]["route"]:
			route_points.append(point)
	else:
		route_points.append(jobs[index]["target"])
	route_index = 0
	target_position = route_points[0]
	remaining = jobs[index]["time"]
	active = true
	marker.position = target_position + Vector3.UP * 0.25
	marker.visible = true
	status_changed.emit("%s — CHECKPOINT 1 / %d" % [jobs[index]["name"], route_points.size()])
