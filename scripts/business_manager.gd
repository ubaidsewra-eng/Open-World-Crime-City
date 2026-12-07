extends Node3D
class_name CityBusinessManager

signal cash_changed(delta: int)
signal status_changed(message: String)
signal portfolio_changed(data: Dictionary)

var player: Node3D
var cash_balance := 0
var properties: Array[Dictionary] = [
	{"name":"MAPLEWOOD APARTMENT","position":Vector3(134,0,80),"price":28000,"rent":18,"upgrade":9000},
	{"name":"HARBORVIEW LOFTS","position":Vector3(274,0,-80),"price":36000,"rent":24,"upgrade":12000},
	{"name":"RIVERSIDE FLATS","position":Vector3(-106,0,180),"price":24000,"rent":16,"upgrade":8000},
	{"name":"EASTGATE STORAGE UNITS","position":Vector3(314,0,220),"price":32000,"rent":22,"upgrade":10500},
	{"name":"SUNSET HOTEL RESIDENCES","position":Vector3(-266,0,-180),"price":52000,"rent":36,"upgrade":17000},
	{"name":"NORTHLINE WORKER HOUSING","position":Vector3(14,0,-300),"price":26000,"rent":17,"upgrade":8500}
]
var property_portfolio: Array[Dictionary] = []
var property_markers: Array[MeshInstance3D] = []
var nearby_property_index := -1
var businesses: Array[Dictionary] = [
	{"name":"OLD TOWN MARKET","kind":"RETAIL","position":Vector3(120,0,80),"price":12000,"income":85,"upgrade":6500},
	{"name":"HARBORVIEW GARAGE","kind":"AUTO SERVICE","position":Vector3(260,0,-80),"price":22000,"income":150,"upgrade":11000},
	{"name":"RIVERSIDE CAFE","kind":"FOOD","position":Vector3(-120,0,180),"price":9000,"income":65,"upgrade":4500},
	{"name":"EASTGATE STORAGE","kind":"WAREHOUSE","position":Vector3(300,0,220),"price":18000,"income":125,"upgrade":9000},
	{"name":"SUNSET HOTEL","kind":"HOSPITALITY","position":Vector3(-280,0,-180),"price":42000,"income":290,"upgrade":21000},
	{"name":"NORTHLINE DEPOT","kind":"LOGISTICS","position":Vector3(0,0,-300),"price":30000,"income":210,"upgrade":15000},
	{"name":"NORTHGATE PHARMACY","kind":"PHARMACY","position":Vector3(-580,0,-580),"price":14500,"income":92,"upgrade":7200},
	{"name":"CROSSROADS BAKERY","kind":"BAKERY","position":Vector3(-180,0,-580),"price":11000,"income":74,"upgrade":5600},
	{"name":"METRO ELECTRONICS","kind":"ELECTRONICS","position":Vector3(220,0,-580),"price":19500,"income":132,"upgrade":9800},
	{"name":"HARBOR CLOTHING","kind":"RETAIL","position":Vector3(580,0,-580),"price":16500,"income":108,"upgrade":8200},
	{"name":"WEST END BARBER","kind":"SERVICE","position":Vector3(-580,0,-180),"price":8500,"income":58,"upgrade":4200},
	{"name":"EASTSIDE BOOKSHOP","kind":"RETAIL","position":Vector3(580,0,-180),"price":12500,"income":81,"upgrade":6100},
	{"name":"WESTWARD HARDWARE","kind":"HARDWARE","position":Vector3(-580,0,220),"price":18000,"income":120,"upgrade":9000},
	{"name":"EASTGATE LAUNDROMAT","kind":"SERVICE","position":Vector3(580,0,220),"price":13500,"income":88,"upgrade":6700},
	{"name":"SOUTHPORT SEAFOOD","kind":"RESTAURANT","position":Vector3(-580,0,580),"price":22000,"income":148,"upgrade":11000},
	{"name":"SOUTHERN GROCERS","kind":"GROCERY","position":Vector3(-180,0,580),"price":16000,"income":106,"upgrade":7900},
	{"name":"SUNRISE COFFEE HOUSE","kind":"CAFE","position":Vector3(220,0,580),"price":10500,"income":70,"upgrade":5200},
	{"name":"SOUTHLINE AUTO PARTS","kind":"AUTO SERVICE","position":Vector3(580,0,580),"price":20500,"income":138,"upgrade":10200}
]
var portfolio: Dictionary = {}
var pending_income := 0.0
var income_timer := 0.0
var nearby_index := -1
var last_prompt := ""
var owned_markers: Array[MeshInstance3D] = []
var active_delivery: Dictionary = {}
var delivery_marker: MeshInstance3D
var market_event_timer := 105.0
var market_event_remaining := 0.0
var market_event_index := -1
var market_event_multiplier := 1.0
var market_event_title := ""
var market_event_serial := 0

func _ready() -> void:
	for i in range(businesses.size()):
		if not portfolio.has(str(i)):
			portfolio[str(i)] = {"owned": false, "level": 0, "collected": 0, "staff": 0, "stock": 100.0, "reputation": 50.0, "demand": 1.0}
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
	for i in range(properties.size()):
		property_portfolio.append({"owned": false, "level": 0, "rent_collected": 0})
		var marker := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 1.35
		mesh.bottom_radius = 1.35
		mesh.height = 0.28
		marker.mesh = mesh
		marker.position = properties[i]["position"] + Vector3.UP * 0.2
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.85, 0.62) if bool(property_portfolio[i]["owned"]) else Color(0.35, 0.72, 1.0)
		material.emission_enabled = true
		material.emission = material.albedo_color
		marker.material_override = material
		add_child(marker)
		property_markers.append(marker)
	var delivery_mesh := SphereMesh.new()
	delivery_mesh.radius = 2.2
	delivery_mesh.height = 4.4
	delivery_marker = MeshInstance3D.new()
	delivery_marker.name = "BusinessDeliveryDestination"
	delivery_marker.mesh = delivery_mesh
	var delivery_material := StandardMaterial3D.new()
	delivery_material.albedo_color = Color(0.2, 0.75, 1.0)
	delivery_material.emission_enabled = true
	delivery_material.emission = Color(0.12, 0.55, 1.0)
	delivery_marker.material_override = delivery_material
	delivery_marker.visible = false
	add_child(delivery_marker)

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
			portfolio[str(key)] = {"owned": bool(item.get("owned", false)), "level": clampi(int(item.get("level", 0)), 0, 3), "collected": maxi(0, int(item.get("collected", 0))), "staff": clampi(int(item.get("staff", 0)), 0, 3), "stock": clampf(float(item.get("stock", 100.0)), 0.0, 100.0), "reputation": clampf(float(item.get("reputation", 50.0)), 0.0, 100.0), "demand": clampf(float(item.get("demand", 1.0)), 0.5, 1.5)}
	market_event_index = clampi(int(saved.get("_market_event_index", -1)), -1, businesses.size() - 1)
	market_event_multiplier = clampf(float(saved.get("_market_event_multiplier", 1.0)), 0.5, 2.0)
	market_event_remaining = maxf(0.0, float(saved.get("_market_event_remaining", 0.0)))
	market_event_title = str(saved.get("_market_event_title", ""))
	var saved_delivery = saved.get("_active_delivery", {})
	if saved_delivery is Dictionary and not saved_delivery.is_empty():
		var delivery_index := int(saved_delivery.get("index", -1))
		var delivery_target = saved_delivery.get("target", Vector3.ZERO)
		if delivery_index >= 0 and delivery_index < businesses.size() and delivery_target is Vector3 and bool(portfolio[str(delivery_index)]["owned"]):
			active_delivery = {"index": delivery_index, "target": delivery_target, "reward": maxi(0, int(saved_delivery.get("reward", 0)))}
			delivery_marker.global_position = delivery_target + Vector3.UP * 2.5
			delivery_marker.visible = true
	var saved_properties = saved.get("_property_portfolio", [])
	if saved_properties is Array:
		for i in range(mini(saved_properties.size(), properties.size())):
			if saved_properties[i] is Dictionary:
				var property_item: Dictionary = saved_properties[i]
				property_portfolio[i] = {"owned": bool(property_item.get("owned", false)), "level": clampi(int(property_item.get("level", 0)), 0, 3), "rent_collected": maxi(0, int(property_item.get("rent_collected", 0)))}
	_refresh_markers()
	_refresh_property_markers()
	portfolio_changed.emit(get_portfolio_save())

func get_portfolio_save() -> Dictionary:
	var saved := portfolio.duplicate(true)
	saved["_property_portfolio"] = property_portfolio.duplicate(true)
	saved["_active_delivery"] = active_delivery.duplicate(true)
	saved["_market_event_index"] = market_event_index
	saved["_market_event_multiplier"] = market_event_multiplier
	saved["_market_event_remaining"] = market_event_remaining
	saved["_market_event_title"] = market_event_title
	return saved

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	market_event_timer -= delta
	if market_event_remaining > 0.0:
		market_event_remaining = maxf(0.0, market_event_remaining - delta)
		if market_event_remaining <= 0.0:
			market_event_index = -1
			market_event_multiplier = 1.0
			market_event_title = ""
			status_changed.emit("CITY MARKET EVENT ENDED")
	if market_event_timer <= 0.0:
		_begin_random_market_event()
	income_timer += delta
	if income_timer >= 1.0:
		var elapsed := income_timer
		income_timer = 0.0
		for i in range(businesses.size()):
			var item: Dictionary = portfolio[str(i)]
			if bool(item["owned"]):
				var level := int(item["level"])
				var staff := int(item.get("staff", 0))
				var stock := clampf(float(item.get("stock", 100.0)), 0.0, 100.0)
				var supply_factor := lerpf(0.35, 1.0, stock / 100.0)
				var staff_factor := 1.0 + float(staff) * 0.08
				var reputation_factor := lerpf(0.55, 1.15, float(item.get("reputation", 50.0)) / 100.0)
				var demand_factor := clampf(float(item.get("demand", 1.0)), 0.5, 1.5)
				var event_factor := market_event_multiplier if market_event_index == i and market_event_remaining > 0.0 else 1.0
				var income := float(int(businesses[i]["income"]) * (1 + level)) * supply_factor * staff_factor * reputation_factor * demand_factor * event_factor
				item["collected"] = int(item["collected"]) + int(round(income * elapsed))
				item["stock"] = maxf(0.0, stock - 0.12 * elapsed)
				if stock < 15.0:
					item["reputation"] = maxf(0.0, float(item.get("reputation", 50.0)) - 0.025 * elapsed)
				else:
					item["reputation"] = minf(100.0, float(item.get("reputation", 50.0)) + 0.004 * elapsed)
				portfolio[str(i)] = item
		for i in range(properties.size()):
			var property_item: Dictionary = property_portfolio[i]
			if bool(property_item["owned"]):
				var rent_rate := float(properties[i]["rent"]) * (1.0 + float(int(property_item["level"])) * 0.25)
				property_item["rent_collected"] = int(property_item["rent_collected"]) + int(round(rent_rate * elapsed))
				property_portfolio[i] = property_item
		portfolio_changed.emit(get_portfolio_save())
	if not active_delivery.is_empty():
		var destination: Vector3 = active_delivery["target"]
		delivery_marker.global_position = destination + Vector3.UP * 2.5
		if player.global_position.distance_to(destination) <= 14.0:
			var reward := int(active_delivery["reward"])
			var delivered_index := int(active_delivery["index"])
			var delivered_name: String = businesses[delivered_index]["name"]
			var delivered_item: Dictionary = portfolio[str(delivered_index)]
			delivered_item["reputation"] = minf(100.0, float(delivered_item.get("reputation", 50.0)) + 8.0)
			portfolio[str(delivered_index)] = delivered_item
			active_delivery.clear()
			delivery_marker.visible = false
			cash_changed.emit(reward)
			status_changed.emit("DELIVERY COMPLETE — %s PAID $%d" % [delivered_name, reward])
			portfolio_changed.emit(get_portfolio_save())
	var best_distance := 12.0
	nearby_index = -1
	for i in range(businesses.size()):
		var distance: float = player.global_position.distance_to(businesses[i]["position"])
		if distance < best_distance:
			best_distance = distance
			nearby_index = i
	nearby_property_index = -1
	var nearest_property_distance := 12.0
	for i in range(properties.size()):
		var property_distance: float = player.global_position.distance_to(properties[i]["position"])
		if property_distance < nearest_property_distance:
			nearest_property_distance = property_distance
			nearby_property_index = i
	if nearby_index >= 0:
		var item: Dictionary = portfolio[str(nearby_index)]
		var prompt := ""
		if not bool(item["owned"]):
			prompt = "BUSINESS: %s | BUY $%d [B]" % [businesses[nearby_index]["name"], businesses[nearby_index]["price"]]
		else:
			prompt = "%s L%d | $%d READY [C] | STAFF %d [H] | STOCK %d%% [O] | REP %d%% | DELIVERY [K] | UPGRADE [U]" % [businesses[nearby_index]["name"], int(item["level"]) + 1, int(item["collected"]), int(item.get("staff", 0)), int(round(float(item.get("stock", 100.0)))), int(round(float(item.get("reputation", 50.0))))]
		if nearby_property_index >= 0 and nearest_property_distance < best_distance:
			var property_item: Dictionary = property_portfolio[nearby_property_index]
			if bool(property_item["owned"]):
				prompt = "%s L%d | RENT $%d READY [R] | IMPROVE [V]" % [properties[nearby_property_index]["name"], int(property_item["level"]) + 1, int(property_item["rent_collected"])]
			else:
				prompt = "PROPERTY: %s | BUY $%d [P]" % [properties[nearby_property_index]["name"], properties[nearby_property_index]["price"]]
		if prompt != last_prompt:
			last_prompt = prompt
			status_changed.emit(prompt)
	elif nearby_property_index >= 0:
		var property_item: Dictionary = property_portfolio[nearby_property_index]
		var prompt := "%s L%d | RENT $%d READY [R] | IMPROVE [V]" % [properties[nearby_property_index]["name"], int(property_item["level"]) + 1, int(property_item["rent_collected"])] if bool(property_item["owned"]) else "PROPERTY: %s | BUY $%d [P]" % [properties[nearby_property_index]["name"], properties[nearby_property_index]["price"]]
		if prompt != last_prompt:
			last_prompt = prompt
			status_changed.emit(prompt)
	else:
		if last_prompt != "":
			last_prompt = ""
			status_changed.emit("")

func _unhandled_input(event: InputEvent) -> void:
	if (nearby_index < 0 and nearby_property_index < 0) or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_P:
			purchase_property(nearby_property_index)
		KEY_R:
			collect_property_rent(nearby_property_index)
		KEY_V:
			upgrade_property(nearby_property_index)
		KEY_B:
			purchase(nearby_index)
		KEY_U:
			upgrade(nearby_index)
		KEY_C:
			collect(nearby_index)
		KEY_H:
			hire_staff(nearby_index)
		KEY_O:
			restock(nearby_index)
		KEY_K:
			start_delivery(nearby_index)

func purchase_property(index: int) -> void:
	if index < 0 or index >= properties.size():
		return
	var item: Dictionary = property_portfolio[index]
	if bool(item["owned"]):
		status_changed.emit("YOU ALREADY OWN THIS PROPERTY")
		return
	if not _spend(int(properties[index]["price"])):
		return
	item["owned"] = true
	property_portfolio[index] = item
	_refresh_property_markers()
	portfolio_changed.emit(get_portfolio_save())
	status_changed.emit("%s PURCHASED — RENT $%d / SEC" % [properties[index]["name"], properties[index]["rent"]])

func upgrade_property(index: int) -> void:
	if index < 0 or index >= properties.size():
		return
	var item: Dictionary = property_portfolio[index]
	if not bool(item["owned"]):
		status_changed.emit("BUY THIS PROPERTY FIRST")
		return
	var level := int(item["level"])
	if level >= 3:
		status_changed.emit("PROPERTY IS FULLY IMPROVED")
		return
	var cost := int(properties[index]["upgrade"]) * (level + 1)
	if not _spend(cost):
		return
	item["level"] = level + 1
	property_portfolio[index] = item
	portfolio_changed.emit(get_portfolio_save())
	status_changed.emit("%s IMPROVED — RENT INCREASED 25%%" % properties[index]["name"])

func collect_property_rent(index: int) -> void:
	if index < 0 or index >= properties.size():
		return
	var item: Dictionary = property_portfolio[index]
	if not bool(item["owned"]):
		status_changed.emit("YOU DO NOT OWN THIS PROPERTY")
		return
	var amount := int(item["rent_collected"])
	if amount <= 0:
		status_changed.emit("NO RENT IS READY YET")
		return
	item["rent_collected"] = 0
	property_portfolio[index] = item
	cash_changed.emit(amount)
	portfolio_changed.emit(get_portfolio_save())
	status_changed.emit("RENT COLLECTED — $%d" % amount)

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
	portfolio_changed.emit(get_portfolio_save())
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

func hire_staff(index: int) -> void:
	if index < 0 or index >= businesses.size():
		return
	var item: Dictionary = portfolio[str(index)]
	if not bool(item["owned"]):
		status_changed.emit("BUY THIS BUSINESS BEFORE HIRING")
		return
	var staff := int(item.get("staff", 0))
	if staff >= 3:
		status_changed.emit("THIS BUSINESS HAS ITS FULL STAFF TEAM")
		return
	var cost := 3500 * (staff + 1)
	if not _spend(cost):
		return
	item["staff"] = staff + 1
	portfolio[str(index)] = item
	portfolio_changed.emit(portfolio.duplicate(true))
	status_changed.emit("STAFF HIRED — %s INCOME BONUS +8%%" % businesses[index]["name"])

func restock(index: int) -> void:
	if index < 0 or index >= businesses.size():
		return
	var item: Dictionary = portfolio[str(index)]
	if not bool(item["owned"]):
		status_changed.emit("BUY THIS BUSINESS BEFORE ORDERING STOCK")
		return
	var stock := float(item.get("stock", 100.0))
	if stock >= 99.0:
		status_changed.emit("STOCK IS ALREADY FULL")
		return
	var cost := 1200 + index * 250
	if not _spend(cost):
		return
	item["stock"] = minf(100.0, stock + 50.0)
	portfolio[str(index)] = item
	portfolio_changed.emit(portfolio.duplicate(true))
	status_changed.emit("SUPPLIES DELIVERED — STOCK NOW %d%%" % int(round(float(item["stock"]))))

func start_delivery(index: int) -> void:
	if index < 0 or index >= businesses.size():
		return
	if not bool(portfolio[str(index)]["owned"]):
		status_changed.emit("BUY THIS BUSINESS TO UNLOCK ITS DELIVERIES")
		return
	if not active_delivery.is_empty():
		status_changed.emit("FINISH YOUR CURRENT BUSINESS DELIVERY FIRST")
		return
	var destination: Vector3 = businesses[index]["position"] + Vector3(0, 0, 90)
	var reward := 900 + int(businesses[index]["price"]) / 18
	active_delivery = {"index": index, "target": destination, "reward": reward}
	delivery_marker.global_position = destination + Vector3.UP * 2.5
	delivery_marker.visible = true
	portfolio_changed.emit(get_portfolio_save())
	status_changed.emit("DELIVERY STARTED — REACH THE BLUE MARKER TO EARN $%d" % reward)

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

func _begin_random_market_event() -> void:
	if businesses.is_empty():
		return
	market_event_serial += 1
	market_event_index = (market_event_serial * 3 + 1) % businesses.size()
	market_event_multiplier = 1.35 if market_event_serial % 2 == 1 else 0.75
	market_event_remaining = 55.0
	market_event_timer = 105.0
	market_event_title = "LOCAL DEMAND SURGE" if market_event_multiplier > 1.0 else "SUPPLIER PRICE SHOCK"
	var modifier := "+35" if market_event_multiplier > 1.0 else "-25"
	status_changed.emit("CITY MARKET: %s — %s %s%% FOR 55 SECONDS" % [market_event_title, businesses[market_event_index]["name"], modifier])
	portfolio_changed.emit(get_portfolio_save())

func trigger_market_event(index: int, multiplier: float, duration: float, title: String) -> void:
	if index < 0 or index >= businesses.size():
		return
	market_event_index = index
	market_event_multiplier = clampf(multiplier, 0.5, 2.0)
	market_event_remaining = maxf(0.0, duration)
	market_event_title = title.strip_edges()
	status_changed.emit("CITY MARKET: %s — %s" % [market_event_title, businesses[index]["name"]])
	portfolio_changed.emit(get_portfolio_save())

func get_summary() -> String:
	var owned := 0
	var income := 0
	var stored := 0
	var owned_properties := 0
	var rental_income := 0
	var rent_ready := 0
	for i in range(properties.size()):
		var property_item: Dictionary = property_portfolio[i]
		if bool(property_item["owned"]):
			owned_properties += 1
			rental_income += int(round(float(properties[i]["rent"]) * (1.0 + float(int(property_item["level"])) * 0.25)))
			rent_ready += int(property_item["rent_collected"])
	for i in range(businesses.size()):
		var item: Dictionary = portfolio[str(i)]
		if bool(item["owned"]):
			owned += 1
			income += int(round(float(int(businesses[i]["income"]) * (1 + int(item["level"]))) * lerpf(0.35, 1.0, float(item.get("stock", 100.0)) / 100.0) * (1.0 + float(int(item.get("staff", 0))) * 0.08) * lerpf(0.55, 1.15, float(item.get("reputation", 50.0)) / 100.0) * clampf(float(item.get("demand", 1.0)), 0.5, 1.5) * (market_event_multiplier if market_event_index == i and market_event_remaining > 0.0 else 1.0)))
			stored += int(item["collected"])
	var event_text := " | MARKET: %s" % market_event_title if market_event_remaining > 0.0 and market_event_index >= 0 else ""
	return "BUSINESSES %d/%d | INCOME $%d/SEC | READY $%d | PROPERTIES %d/%d | RENT $%d/SEC | RENT READY $%d%s" % [owned, businesses.size(), income, stored, owned_properties, properties.size(), rental_income, rent_ready, event_text]

func _refresh_property_markers() -> void:
	for i in range(property_markers.size()):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.85, 0.62) if bool(property_portfolio[i]["owned"]) else Color(0.35, 0.72, 1.0)
		material.emission_enabled = true
		material.emission = material.albedo_color
		property_markers[i].material_override = material

func _refresh_markers() -> void:
	for i in range(owned_markers.size()):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.85, 0.62) if bool(portfolio[str(i)]["owned"]) else Color(0.95, 0.68, 0.12)
		material.emission_enabled = true
		material.emission = material.albedo_color
		owned_markers[i].material_override = material
