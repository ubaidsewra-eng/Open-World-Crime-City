extends Node3D
class_name CityBusinessManager

signal cash_changed(delta: int)
signal status_changed(message: String)
signal portfolio_changed(data: Dictionary)

var player: Node3D
var cash_balance := 0
var businesses: Array[Dictionary] = [
	{"name":"OLD TOWN MARKET","kind":"RETAIL","position":Vector3(120,0,80),"price":12000,"income":85,"upgrade":6500},
	{"name":"HARBORVIEW GARAGE","kind":"AUTO SERVICE","position":Vector3(260,0,-80),"price":22000,"income":150,"upgrade":11000},
	{"name":"RIVERSIDE CAFE","kind":"FOOD","position":Vector3(-120,0,180),"price":9000,"income":65,"upgrade":4500},
	{"name":"EASTGATE STORAGE","kind":"WAREHOUSE","position":Vector3(300,0,220),"price":18000,"income":125,"upgrade":9000},
	{"name":"SUNSET HOTEL","kind":"HOSPITALITY","position":Vector3(-280,0,-180),"price":42000,"income":290,"upgrade":21000},
	{"name":"NORTHLINE DEPOT","kind":"LOGISTICS","position":Vector3(0,0,-300),"price":30000,"income":210,"upgrade":15000}
]
var portfolio: Dictionary = {}
var pending_income := 0.0
var income_timer := 0.0
var nearby_index := -1
var last_prompt := ""
var owned_markers: Array[MeshInstance3D] = []

func _ready() -> void:
	for i in range(businesses.size()):
		if not portfolio.has(str(i)):
			portfolio[str(i)] = {"owned": false, "level": 0, "collected": 0}
		var marker := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 1.8
		mesh.bottom_radius = 1.8
		mesh.height = 0.35
		marker.mesh = mesh
		marker.position = businesses[i]["position"] + Vector3.UP * 0.25
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.85, 0.62) if bool(portfolio[str(i)]["owned"]) else Color(0.95, 0.68, 0.12)
		material.emission_enabled = true
		material.emission = material.albedo_color
		marker.material_override = material
		add_child(marker)
		owned_markers.append(marker)

func set_cash_balance(value: int) -> void:
	cash_balance = maxi(0, value)

func _spend(amount: int) -> bool:
	if cash_balance < amount:
		status_changed.emit("NOT ENOUGH CASH — NEED $%d MORE" % (amount - cash_balance))
		return false
	cash_balance -= amount
	cash_changed.emit(-amount)
	return true

func restore_portfolio(saved: Dictionary) -> void:
	for key in saved.keys():
		if portfolio.has(str(key)) and saved[key] is Dictionary:
			var item: Dictionary = saved[key]
			portfolio[str(key)] = {"owned": bool(item.get("owned", false)), "level": clampi(int(item.get("level", 0)), 0, 3), "collected": maxi(0, int(item.get("collected", 0)))}
	_refresh_markers()
	portfolio_changed.emit(portfolio.duplicate(true))

func get_portfolio_save() -> Dictionary:
	return portfolio.duplicate(true)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	income_timer += delta
	if income_timer >= 1.0:
		var elapsed := income_timer
		income_timer = 0.0
		for i in range(businesses.size()):
			var item: Dictionary = portfolio[str(i)]
			if bool(item["owned"]):
				var level := int(item["level"])
				var income := int(businesses[i]["income"]) * (1 + level)
				item["collected"] = int(item["collected"]) + int(round(float(income) * elapsed))
				portfolio[str(i)] = item
	var best_distance := 12.0
	nearby_index = -1
	for i in range(businesses.size()):
		var distance: float = player.global_position.distance_to(businesses[i]["position"])
		if distance < best_distance:
			best_distance = distance
			nearby_index = i
	if nearby_index >= 0:
		var item: Dictionary = portfolio[str(nearby_index)]
		var prompt := ""
		if not bool(item["owned"]):
			prompt = "BUSINESS: %s | BUY $%d [B]" % [businesses[nearby_index]["name"], businesses[nearby_index]["price"]]
		else:
			prompt = "%s L%d | COLLECT $%d [C] | UPGRADE [U]" % [businesses[nearby_index]["name"], int(item["level"]) + 1, int(item["collected"])]
		if prompt != last_prompt:
			last_prompt = prompt
			status_changed.emit(prompt)
	else:
		if last_prompt != "":
			last_prompt = ""
			status_changed.emit("")

func _unhandled_input(event: InputEvent) -> void:
	if nearby_index < 0 or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_B:
			purchase(nearby_index)
		KEY_U:
			upgrade(nearby_index)
		KEY_C:
			collect(nearby_index)

func purchase(index: int) -> void:
	if index < 0 or index >= businesses.size():
		return
	var item: Dictionary = portfolio[str(index)]
	if bool(item["owned"]):
		status_changed.emit("YOU ALREADY OWN THIS BUSINESS")
		return
	if not _spend(int(businesses[index]["price"])):
		return
	item["owned"] = true
	portfolio[str(index)] = item
	_refresh_markers()
	portfolio_changed.emit(portfolio.duplicate(true))
	status_changed.emit("%s PURCHASED — INCOME $%d / SEC" % [businesses[index]["name"], businesses[index]["income"]])

func upgrade(index: int) -> void:
	if index < 0 or index >= businesses.size():
		return
	var item: Dictionary = portfolio[str(index)]
	if not bool(item["owned"]):
		status_changed.emit("BUY THIS BUSINESS FIRST")
		return
	var level := int(item["level"])
	if level >= 3:
		status_changed.emit("BUSINESS IS FULLY UPGRADED")
		return
	var cost := int(businesses[index]["upgrade"]) * (level + 1)
	if not _spend(cost):
		return
	item["level"] = level + 1
	portfolio[str(index)] = item
	portfolio_changed.emit(portfolio.duplicate(true))
	status_changed.emit("%s UPGRADED TO LEVEL %d — INCOME INCREASED" % [businesses[index]["name"], level + 2])

func collect(index: int) -> void:
	if index < 0 or index >= businesses.size():
		return
	var item: Dictionary = portfolio[str(index)]
	if not bool(item["owned"]):
		status_changed.emit("YOU DO NOT OWN THIS BUSINESS")
		return
	var amount := int(item["collected"])
	if amount <= 0:
		status_changed.emit("NO BUSINESS PROFITS READY YET")
		return
	item["collected"] = 0
	portfolio[str(index)] = item
	cash_changed.emit(amount)
	portfolio_changed.emit(portfolio.duplicate(true))
	status_changed.emit("BUSINESS PROFITS COLLECTED — $%d" % amount)

func get_summary() -> String:
	var owned := 0
	var income := 0
	var stored := 0
	for i in range(businesses.size()):
		var item: Dictionary = portfolio[str(i)]
		if bool(item["owned"]):
			owned += 1
			income += int(businesses[i]["income"]) * (1 + int(item["level"]))
			stored += int(item["collected"])
	return "BUSINESSES %d/%d | INCOME $%d/SEC | READY $%d" % [owned, businesses.size(), income, stored]

func _refresh_markers() -> void:
	for i in range(owned_markers.size()):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.85, 0.62) if bool(portfolio[str(i)]["owned"]) else Color(0.95, 0.68, 0.12)
		material.emission_enabled = true
		material.emission = material.albedo_color
		owned_markers[i].material_override = material
