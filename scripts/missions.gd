extends Node
class_name CityMissionManager

signal mission_updated(title: String, progress: String)
signal reward_earned(amount: int)
signal progress_changed(index: int, is_complete: bool)
signal dialogue_changed(speaker: String, line: String, visible: bool, line_number: int, line_total: int)
signal objective_progress_changed(text: String)
signal attempt_count_changed(attempts: int)
signal campaign_stats_changed(stats: Dictionary)

const CAMPAIGN_LENGTH := 120
const CHAPTERS := [
	"THE FIRST SPARK", "DOCKSIDE DEBTS", "NORTHSIDE PRESSURE",
	"THE INDUSTRIAL WAR", "AIRPORT NIGHTFALL", "THE WATERFRONT JOBS",
	"STADIUM SHADOWS", "UNIVERSITY CONNECTION", "THE CITY UNDER FIRE",
	"THE LAST EMPIRE"
]
const MISSION_NAMES := [
	"An Unwelcome Introduction", "A Favour With Interest", "The Long Way Home",
	"Loose Ends", "No Witnesses", "A Dangerous Delivery",
	"Old Friends, New Problems", "The Missing Ledger", "A Quiet Extraction",
	"Pressure Point", "The Last Safe Route", "A New Arrangement"
]
const MISSION_TYPES := ["ENTER_CAR", "DRIVE_DISTANCE", "DRIVE_TO", "ESCAPE_POLICE", "ON_FOOT", "COLLECT_CASH"]
const OPENING_DIALOGUE := [
	[
		{"speaker":"MAYA","line":"Ubaid, that meeting was a setup. The street is about to get crowded."},
		{"speaker":"PLAYER","line":"Then I'm not staying here. My car is nearby."},
		{"speaker":"MAYA","line":"Take it and get to the safehouse. I'll contact you there."}
	],
	[
		{"speaker":"MAYA","line":"You made it. Someone searched the safehouse while you were away."},
		{"speaker":"PLAYER","line":"What were they looking for?"},
		{"speaker":"MAYA","line":"A message was left at the bank. Go on foot and keep your eyes open."}
	],
	[
		{"speaker":"COURIER","line":"I was told to hand this over only in person."},
		{"speaker":"PLAYER","line":"Who sent you?"},
		{"speaker":"COURIER","line":"A name is all I have: Dockside. Don't let the police find that note."}
	],
	[
		{"speaker":"MAYA","line":"The note points to an unpaid debt near the docks."},
		{"speaker":"PLAYER","line":"We need cash before they come looking."},
		{"speaker":"MAYA","line":"Collect what you can around the city. Then we deal with the tail."}
	],
	[
		{"speaker":"DISPATCH","line":"Units are moving in. Suspect is wanted in connection with the Dockside incident."},
		{"speaker":"PLAYER","line":"They've picked the wrong day."},
		{"speaker":"MAYA","line":"Lose them, then meet me when the streets are clear."}
	],
	[
		{"speaker":"MAYA","line":"A driver up north has information about the people behind the setup."},
		{"speaker":"PLAYER","line":"I'll get there. What am I looking for?"},
		{"speaker":"MAYA","line":"A blue warehouse beside the north route. Don't leave until you have answers."}
	],
	[
		{"speaker":"MAYA","line":"The driver gave us a name: Victor Hale. He controls the old freight yard."},
		{"speaker":"PLAYER","line":"Then I'll find the yard and see what he left behind."},
		{"speaker":"MAYA","line":"Go to the freight office. Keep your car close; this could turn ugly."}
	],
	[
		{"speaker":"PLAYER","line":"The office is empty. Someone moved the records."},
		{"speaker":"MAYA","line":"A dockworker saw a courier heading for the waterfront on foot."},
		{"speaker":"PLAYER","line":"I'll search the waterfront. No sirens this time."}
	],
	[
		{"speaker":"COURIER","line":"You are late. Hale's people are watching every road."},
		{"speaker":"PLAYER","line":"Give me the ledger and get out of here."},
		{"speaker":"COURIER","line":"Take it. The ledger lists a drop at the old exchange."}
	],
	[
		{"speaker":"MAYA","line":"They know you have the ledger. Police scanners are lighting up."},
		{"speaker":"PLAYER","line":"I'll draw them away from the exchange."},
		{"speaker":"MAYA","line":"Lose the pursuit, then return to the city."}
	],
	[
		{"speaker":"MAYA","line":"The ledger points to a cash stash near the market."},
		{"speaker":"PLAYER","line":"I'll recover it. That should buy us time."},
		{"speaker":"MAYA","line":"Do it quickly. Hale is moving his crew tonight."}
	],
	[
		{"speaker":"MAYA","line":"We have enough to identify Hale's next move."},
		{"speaker":"PLAYER","line":"Where is he heading?"},
		{"speaker":"MAYA","line":"The northern overlook. Get there before his convoy leaves."}
	],
	[
		{"speaker":"MAYA","line":"Hale's convoy is carrying more than cash. We need proof of who funds him."},
		{"speaker":"PLAYER","line":"Where do I start?"},
		{"speaker":"MAYA","line":"The airport freight terminal. Find the shipment manifest and stay alert."}
	],
	[
		{"speaker":"PLAYER","line":"The manifest names a private security contractor."},
		{"speaker":"MAYA","line":"Their field office is across the industrial district. Get there before they move the files."},
		{"speaker":"PLAYER","line":"I'll take the main road and make it quick."}
	],
	[
		{"speaker":"MAYA","line":"The office records show payments routed through a storage depot."},
		{"speaker":"PLAYER","line":"Then the depot is our next stop."},
		{"speaker":"MAYA","line":"Go on foot for the final approach. Cameras cover the vehicle entrance."}
	],
	[
		{"speaker":"PLAYER","line":"I found the transfer schedule. Hale is moving the money tonight."},
		{"speaker":"MAYA","line":"The schedule points to a safe route through the eastern highway."},
		{"speaker":"PLAYER","line":"I'll get ahead of the convoy."}
	],
	[
		{"speaker":"DISPATCH","line":"All units, be advised: a high-priority suspect is moving through the eastern corridor."},
		{"speaker":"PLAYER","line":"They are trying to box me in."},
		{"speaker":"MAYA","line":"Break away from the pursuit. We still need you for the final lead."}
	],
	[
		{"speaker":"MAYA","line":"The convoy's route is exposed, but Hale has bought protection across the city."},
		{"speaker":"PLAYER","line":"How do we hit back?"},
		{"speaker":"MAYA","line":"Recover the emergency funds from the old market. Then we can expose the whole network."}
	]
]
const AUTHORED_OPENING_MISSIONS := [
	{"chapter":"THE FIRST SPARK","name":"A Ride Out of Trouble","type":"ENTER_CAR","target":Vector3(0,0,40),"brief":"A tense meeting goes wrong. Reach your red car and get moving before the street fills with trouble.","progress":"Reach your red car and enter the driver's seat","reward":450},
	{"chapter":"THE FIRST SPARK","name":"The Safehouse Signal","type":"DRIVE_TO","target":Vector3(-40,0,40),"brief":"Your contact has gone quiet. Drive to the safehouse and find out what happened.","progress":"Drive to the safehouse marker","reward":600},
	{"chapter":"THE FIRST SPARK","name":"A Message on Foot","type":"ON_FOOT","target":Vector3(40,0,40),"brief":"A courier left something at the bank. Leave your vehicle and reach the meeting point on foot.","progress":"Leave your car and reach the bank meeting point on foot","reward":650},
	{"chapter":"DOCKSIDE DEBTS","name":"Cash on the Pavement","type":"COLLECT_CASH","target":Vector3(80,0,-80),"brief":"You need a little cash to settle an urgent debt. Collect cash around the city before returning to business.","progress":"Collect $100 in cash pickups","reward":700},
	{"chapter":"DOCKSIDE DEBTS","name":"Lose the Tail","type":"ESCAPE_POLICE","target":Vector3(180,0,-220),"brief":"The deal attracts police attention. Trigger a pursuit, then break line of sight and escape.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":900},
	{"chapter":"NORTHSIDE PRESSURE","name":"The Long Run North","type":"DRIVE_DISTANCE","target":Vector3(0,0,-560),"brief":"A trusted driver needs you across town. Cover the distance in your car and reach the northside route.","progress":"Drive 250 metres in your car","reward":850},
	{"chapter":"NORTHSIDE PRESSURE","name":"The Freight Office","type":"DRIVE_TO","target":Vector3(-360,0,-520),"brief":"The driver identified Victor Hale. Reach the old freight office and search for his records.","progress":"Drive to the freight office marker","reward":1050},
	{"chapter":"THE INDUSTRIAL WAR","name":"Footsteps at the Waterfront","type":"ON_FOOT","target":Vector3(520,0,360),"brief":"A dockworker spotted a courier near the waterfront. Park nearby and approach on foot.","progress":"Exit your vehicle and reach the waterfront marker on foot","reward":1150},
	{"chapter":"THE INDUSTRIAL WAR","name":"The Missing Ledger","type":"DRIVE_TO","target":Vector3(680,0,240),"brief":"The courier has the ledger that connects Hale to the freight operation. Reach the old exchange.","progress":"Drive to the old exchange marker","reward":1250},
	{"chapter":"THE INDUSTRIAL WAR","name":"Break the Tail","type":"ESCAPE_POLICE","target":Vector3(180,0,-220),"brief":"Hale's crew reported the ledger theft. Trigger the pursuit and escape before returning to Maya.","progress":"Trigger a police pursuit, then clear your wanted level","reward":1450},
	{"chapter":"AIRPORT NIGHTFALL","name":"Market Recovery","type":"COLLECT_CASH","target":Vector3(-120,0,120),"brief":"Recover the cash stash mentioned in the ledger. Collect enough money to fund the next move.","progress":"Collect $100 in cash pickups","reward":1350},
	{"chapter":"AIRPORT NIGHTFALL","name":"The Northern Overlook","type":"DRIVE_DISTANCE","target":Vector3(0,0,-1120),"brief":"Maya has identified Hale's next move. Drive north and reach the overlook before the convoy leaves.","progress":"Drive at least 250 metres and reach the northern overlook","reward":1650},
	{"chapter":"AIRPORT NIGHTFALL","name":"Manifest of Shadows","type":"DRIVE_TO","target":Vector3(980,0,-620),"brief":"A shipment manifest could expose the people funding Hale. Reach the airport freight terminal and secure the lead.","progress":"Drive to the airport freight terminal","reward":1850},
	{"chapter":"THE WATERFRONT JOBS","name":"The Contractor's Office","type":"DRIVE_TO","target":Vector3(760,0,-260),"brief":"The manifest identifies a private security contractor. Reach its industrial office before the records disappear.","progress":"Drive to the contractor office marker","reward":1950},
	{"chapter":"THE WATERFRONT JOBS","name":"Quiet Entry","type":"ON_FOOT","target":Vector3(920,0,180),"brief":"A storage depot holds the transfer schedule. Park outside and approach the depot on foot.","progress":"Exit your vehicle and reach the depot marker on foot","reward":2100},
	{"chapter":"THE WATERFRONT JOBS","name":"The Eastern Route","type":"DRIVE_DISTANCE","target":Vector3(1120,0,520),"brief":"The transfer schedule reveals an eastern highway route. Cover the distance and reach the corridor before the convoy.","progress":"Drive at least 250 metres and reach the eastern corridor","reward":2250},
	{"chapter":"THE WATERFRONT JOBS","name":"Corridor Lockdown","type":"ESCAPE_POLICE","target":Vector3(180,0,-220),"brief":"A high-priority alert brings police units to the corridor. Trigger the pursuit and escape their search.","progress":"Trigger a police pursuit, then clear your wanted level","reward":2450},
	{"chapter":"THE WATERFRONT JOBS","name":"Emergency Capital","type":"COLLECT_CASH","target":Vector3(-120,0,120),"brief":"Hale's protection network is expensive. Recover the emergency funds and prepare to expose the operation.","progress":"Collect $100 in cash pickups","reward":2600}
]

var mission_index := 0
var completed := false
var failed := false
var player: Node3D
var car: Node3D
var world: Node
var mission_titles: Array[String] = []
var targets: Array[Vector3] = []
var drive_distance := 0.0
var last_position := Vector3.ZERO
var marker: MeshInstance3D
var police_was_active := false
var cash_at_start := 0
var status_refresh_timer := 0.0
var mission_attempts := 1
var dialogue_lines: Array = []
var dialogue_cursor := 0
var dialogue_active := false
var checkpoint_player_transform := Transform3D.IDENTITY
var checkpoint_car_transform := Transform3D.IDENTITY
var checkpoint_valid := false
var checkpoint_player_was_driving := false
var mission_elapsed := 0.0
var mission_peak_wanted := 0
var mission_start_car_health := 100
var campaign_stats := {
	"completed": 0,
	"failed": 0,
	"perfect": 0,
	"streak": 0,
	"best_streak": 0,
	"stars": 0,
	"bonus_cash": 0,
	"attempts": 0
}
var last_result_summary := ""

func _ready() -> void:
	_build_campaign()
	marker = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.5
	mesh.bottom_radius = 1.5
	mesh.height = 0.2
	marker.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.95, 0.35)
	material.emission_enabled = true
	material.emission = Color(0.05, 0.8, 0.18)
	marker.material_override = material
	add_child(marker)
	if completed:
		marker.visible = false
		mission_updated.emit("CAMPAIGN COMPLETE", "All 120 original story missions finished. The city is yours.")
	else:
		mission_index = clampi(mission_index, 0, CAMPAIGN_LENGTH - 1)
		marker.position = targets[mission_index] + Vector3.UP * 0.25
		_reset_objective_tracking()
		_capture_mission_checkpoint()
		mission_updated.emit(mission_titles[mission_index], _progress_text() + "\n" + last_result_summary)
		_begin_opening_dialogue()

func _build_campaign() -> void:
	var outer_targets := [
		Vector3(-82,0,-1230), Vector3(82,0,-1270), Vector3(1060,0,-1150), Vector3(1175,0,-1050),
		Vector3(1190,0,-70), Vector3(1310,0,70), Vector3(1050,0,1110), Vector3(1180,0,1180),
		Vector3(-75,0,1200), Vector3(80,0,1300), Vector3(-1150,0,1050), Vector3(-1050,0,1180),
		Vector3(-1300,0,-70), Vector3(-1190,0,75), Vector3(-1190,0,-1180), Vector3(-1040,0,-1080)
	]
	var city_route := [
		Vector3(0,0,-40), Vector3(-80,0,-80), Vector3(180,0,-220), Vector3(-220,0,-220),
		Vector3(-220,0,180), Vector3(180,0,180), Vector3(220,0,220), Vector3(220,0,20),
		Vector3(-220,0,20), Vector3(0,0,40), Vector3(400,0,-400), Vector3(-400,0,-400),
		Vector3(-400,0,400), Vector3(400,0,400), Vector3(560,0,0), Vector3(0,0,-560)
	]
	for i in range(CAMPAIGN_LENGTH):
		var chapter := mini(i / 12, CHAPTERS.size() - 1)
		var chapter_mission := i % 12
		var point: Vector3
		if i < 18:
			point = city_route[(i * 7 + chapter * 3) % city_route.size()]
		elif i % 3 == 0:
			point = outer_targets[(i / 3) % outer_targets.size()]
		else:
			var ring := 120.0 + float((i * 83) % 430)
			var angle := float(i) * 2.399963
			point = Vector3(cos(angle) * ring, 0, sin(angle) * ring)
		if i < AUTHORED_OPENING_MISSIONS.size():
			var authored: Dictionary = AUTHORED_OPENING_MISSIONS[i]
			point = authored["target"]
			mission_titles.append("%02d. %s — %s" % [i + 1, authored["chapter"], authored["name"]])
		else:
			mission_titles.append("%02d. %s — %s" % [i + 1, CHAPTERS[chapter], MISSION_NAMES[chapter_mission]])
		targets.append(point)

func _objective_type() -> String:
	if mission_index < AUTHORED_OPENING_MISSIONS.size():
		return str(AUTHORED_OPENING_MISSIONS[mission_index]["type"])
	return MISSION_TYPES[mission_index % MISSION_TYPES.size()]

func _process(delta: float) -> void:
	if completed or failed or player == null or car == null or dialogue_active:
		return
	if marker:
		marker.rotate_y(delta * 1.8)
	mission_elapsed += delta
	if world:
		mission_peak_wanted = maxi(mission_peak_wanted, int(world.get("wanted_level")))
	status_refresh_timer += delta
	if status_refresh_timer >= 0.25:
		status_refresh_timer = 0.0
		objective_progress_changed.emit(_objective_status_text())
	match _objective_type():
		"ENTER_CAR":
			if car.get("driver") == player:
				_advance()
		"DRIVE_DISTANCE":
			if car.get("driver") == player:
				drive_distance += car.global_position.distance_to(last_position)
				last_position = car.global_position
				var distance_complete := drive_distance >= 250.0
				var destination_complete := true
				if mission_index < AUTHORED_OPENING_MISSIONS.size():
					destination_complete = car.global_position.distance_to(targets[mission_index]) < 24.0
				if distance_complete and destination_complete:
					_advance()
			else:
				last_position = car.global_position
		"DRIVE_TO":
			if car.get("driver") == player and car.global_position.distance_to(targets[mission_index]) < 12.0:
				_advance()
		"ESCAPE_POLICE":
			var current_wanted := int(world.get("wanted_level")) if world else 0
			if current_wanted > 0:
				police_was_active = true
			elif police_was_active:
				_advance()
		"ON_FOOT":
			if car.get("driver") != player and player.global_position.distance_to(targets[mission_index]) < 10.0:
				_advance()
		"COLLECT_CASH":
			var current_cash := int(world.get("cash_total")) if world else cash_at_start
			if current_cash >= cash_at_start + 100:
				_advance()

func fail_current_mission(reason: String = "PLAYER DOWN") -> void:
	if completed or failed:
		return
	failed = true
	campaign_stats["failed"] = int(campaign_stats["failed"]) + 1
	campaign_stats["streak"] = 0
	campaign_stats_changed.emit(campaign_stats.duplicate(true))
	mission_updated.emit("MISSION FAILED", reason + "\nPress R or use RETRY MISSION to try again.")
	objective_progress_changed.emit("MISSION FAILED — RESTART REQUIRED")

func retry_current_mission() -> void:
	if completed or (dialogue_active and not failed):
		return
	dialogue_active = false
	dialogue_lines.clear()
	dialogue_changed.emit("", "", false, 0, 0)
	failed = false
	mission_attempts += 1
	campaign_stats["attempts"] = int(campaign_stats["attempts"]) + 1
	campaign_stats_changed.emit(campaign_stats.duplicate(true))
	attempt_count_changed.emit(mission_attempts)
	_restore_mission_checkpoint()
	_reset_objective_tracking()
	if marker:
		marker.position = targets[mission_index] + Vector3.UP * 0.25
		marker.visible = true
	mission_updated.emit(mission_titles[mission_index], _progress_text() + "\nCHECKPOINT RESTARTED — ATTEMPT %d" % mission_attempts)
	objective_progress_changed.emit(_objective_status_text())

func _objective_status_text() -> String:
	if completed:
		return "CAMPAIGN COMPLETE"
	var core := _objective_status_core()
	var optional_hint := _optional_objective_hint()
	var career := "CAREER: %d MISSIONS • %d STARS • PERFECT %d • STREAK %d • BEST %d" % [int(campaign_stats["completed"]), int(campaign_stats["stars"]), int(campaign_stats["perfect"]), int(campaign_stats["streak"]), int(campaign_stats["best_streak"])]
	var result_line := ("\n" + last_result_summary) if not last_result_summary.is_empty() else ""
	return core + "\nBONUS OBJECTIVE: " + optional_hint + "\n" + career + result_line

func _objective_status_core() -> String:
	match _objective_type():
		"ENTER_CAR":
			return "STATUS: FIND YOUR VEHICLE"
		"DRIVE_DISTANCE":
			var remaining := maxf(0.0, 250.0 - drive_distance)
			var destination_distance := car.global_position.distance_to(targets[mission_index]) if car else 0.0
			return "DRIVE: %d / 250 m   •   DESTINATION: %d m" % [int(minf(drive_distance, 250.0)), int(destination_distance)]
		"DRIVE_TO":
			var drive_to_distance := car.global_position.distance_to(targets[mission_index]) if car else 0.0
			return "DESTINATION: %d m away" % int(drive_to_distance)
		"ESCAPE_POLICE":
			return "STATUS: %s" % ("LOSE THE POLICE" if int(world.get("wanted_level")) > 0 else ("TRIGGER A PURSUIT" if not police_was_active else "ESCAPED — COMPLETE"))
		"ON_FOOT":
			return "STATUS: %s" % ("ON FOOT — REACH THE MARKER" if car.get("driver") != player else "EXIT YOUR VEHICLE")
		"COLLECT_CASH":
			var current_cash := int(world.get("cash_total")) if world else cash_at_start
			return "CASH COLLECTED: $%d / $100" % maxi(0, current_cash - cash_at_start)
	return "FOLLOW THE GREEN MARKER"

func _optional_objective_hint() -> String:
	if mission_index < AUTHORED_OPENING_MISSIONS.size():
		match str(AUTHORED_OPENING_MISSIONS[mission_index]["type"]):
			"COLLECT_CASH":
				return "Collect $100 within 120 seconds for an extra $350"
			"ESCAPE_POLICE":
				return "Keep wanted level at 2 stars or less; escape within 150s"
			"DRIVE_DISTANCE":
				return "Finish within 150s and protect your vehicle"
			_:
				return "Complete within 120 seconds for an extra $350"
	return "Complete within 150 seconds on your first attempt for an extra $350"

func _optional_objective_complete() -> bool:
	if mission_index < AUTHORED_OPENING_MISSIONS.size():
		var mission_type := str(AUTHORED_OPENING_MISSIONS[mission_index]["type"])
		match mission_type:
			"COLLECT_CASH":
				var current_cash := int(world.get("cash_total")) if world else cash_at_start
				return current_cash >= cash_at_start + 100 and mission_elapsed <= 120.0
			"ESCAPE_POLICE":
				return mission_peak_wanted <= 2 and mission_elapsed <= 150.0
			"DRIVE_DISTANCE":
				return mission_elapsed <= 150.0 and (int(car.get("health")) if car else 0) >= mission_start_car_health - 15
			_:
				return mission_elapsed <= 120.0
	return mission_elapsed <= 150.0 and mission_attempts == 1

func restore_campaign_stats(stats: Dictionary) -> void:
	for key in campaign_stats.keys():
		if stats.has(key):
			campaign_stats[key] = maxi(0, int(stats[key]))
	campaign_stats["streak"] = mini(int(campaign_stats["streak"]), int(campaign_stats["completed"]))

func _capture_mission_checkpoint() -> void:
	if player == null or car == null:
		checkpoint_valid = false
		return
	checkpoint_player_transform = player.global_transform
	checkpoint_car_transform = car.global_transform
	checkpoint_player_was_driving = car.get("driver") == player
	checkpoint_valid = true

func _restore_mission_checkpoint() -> void:
	if not checkpoint_valid or player == null or car == null:
		return
	if car.get("driver") == player and not checkpoint_player_was_driving:
		car.call("exit_vehicle")
	car.global_transform = checkpoint_car_transform
	if checkpoint_player_was_driving and car.get("driver") != player:
		car.call("enter_vehicle", player)
	player.global_transform = checkpoint_player_transform
	car.set("velocity", Vector3.ZERO)
	player.set("velocity", Vector3.ZERO)
	if player.has_method("reset_motion_state"):
		player.call("reset_motion_state")

func _reset_objective_tracking() -> void:
	drive_distance = 0.0
	last_position = car.global_position if car else Vector3.ZERO
	police_was_active = false
	cash_at_start = int(world.get("cash_total")) if world else 0
	mission_elapsed = 0.0
	mission_peak_wanted = 0
	mission_start_car_health = int(car.get("health")) if car else 100

func _begin_opening_dialogue() -> void:
	if mission_index >= OPENING_DIALOGUE.size():
		dialogue_active = false
		dialogue_changed.emit("", "", false, 0, 0)
		return
	dialogue_lines = OPENING_DIALOGUE[mission_index]
	dialogue_cursor = 0
	dialogue_active = true
	_emit_current_dialogue()

func _emit_current_dialogue() -> void:
	if dialogue_cursor >= dialogue_lines.size():
		dialogue_active = false
		dialogue_changed.emit("", "", false, 0, 0)
		return
	var entry: Dictionary = dialogue_lines[dialogue_cursor]
	dialogue_changed.emit(
		str(entry["speaker"]),
		str(entry["line"]),
		true,
		dialogue_cursor + 1,
		dialogue_lines.size()
	)

func advance_dialogue() -> void:
	if not dialogue_active:
		return
	dialogue_cursor += 1
	_emit_current_dialogue()

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_R and (not dialogue_active or failed):
		retry_current_mission()
		get_viewport().set_input_as_handled()
		return
	if not dialogue_active:
		return
	if event.keycode in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		advance_dialogue()
		get_viewport().set_input_as_handled()

func _advance() -> void:
	failed = false
	var completed_index := mission_index
	var optional_complete := _optional_objective_complete()
	var stars := 3 if mission_attempts == 1 and optional_complete else (2 if mission_attempts <= 2 else 1)
	var base_payout := 150 + (completed_index + 1) * 35
	if completed_index < AUTHORED_OPENING_MISSIONS.size():
		base_payout = int(AUTHORED_OPENING_MISSIONS[completed_index]["reward"])
	var bonus := 350 if optional_complete else 0
	campaign_stats["completed"] = int(campaign_stats["completed"]) + 1
	campaign_stats["streak"] = int(campaign_stats["streak"]) + 1
	campaign_stats["best_streak"] = maxi(int(campaign_stats["best_streak"]), int(campaign_stats["streak"]))
	campaign_stats["stars"] = int(campaign_stats["stars"]) + stars
	if stars == 3:
		campaign_stats["perfect"] = int(campaign_stats["perfect"]) + 1
	campaign_stats["bonus_cash"] = int(campaign_stats["bonus_cash"]) + bonus
	campaign_stats_changed.emit(campaign_stats.duplicate(true))
	last_result_summary = "LAST RESULT: %d/3 STARS • %s • +$%d BONUS" % [stars, "OPTIONAL OBJECTIVE COMPLETE" if optional_complete else "MAIN OBJECTIVE COMPLETE", bonus]
	mission_index += 1
	reward_earned.emit(base_payout + bonus)
	if mission_index >= CAMPAIGN_LENGTH:
		completed = true
		if marker:
			marker.visible = false
		reward_earned.emit(25000)
		mission_updated.emit("CAMPAIGN COMPLETE", "All 120 original story missions finished. Final empire bonus: $25,000!")
		progress_changed.emit(CAMPAIGN_LENGTH - 1, true)
		return
	mission_attempts = 1
	attempt_count_changed.emit(mission_attempts)
	_reset_objective_tracking()
	_capture_mission_checkpoint()
	marker.position = targets[mission_index] + Vector3.UP * 0.25
	progress_changed.emit(mission_index, false)
	mission_updated.emit(mission_titles[mission_index], _progress_text())
	_begin_opening_dialogue()

func _progress_text() -> String:
	if mission_index < AUTHORED_OPENING_MISSIONS.size():
		var authored: Dictionary = AUTHORED_OPENING_MISSIONS[mission_index]
		var objective := str(authored["progress"])
		if str(authored["type"]) == "DRIVE_DISTANCE":
			objective += " and reach the northside destination"
		return str(authored["brief"]) + "\nOBJECTIVE: " + objective
	match _objective_type():
		"ENTER_CAR":
			return "Enter your red car"
		"DRIVE_DISTANCE":
			return "Drive 250 metres in your car"
		"DRIVE_TO":
			return "Drive to the green mission marker"
		"ESCAPE_POLICE":
			return "Press F to trigger a police chase, then escape"
		"ON_FOOT":
			return "Leave the car and reach the green marker on foot"
		"COLLECT_CASH":
			return "Collect $100 in cash"
	return "Follow the mission marker"
