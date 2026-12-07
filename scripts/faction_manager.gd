extends Node
class_name CityFactionManager

signal standing_changed(region_name: String, faction_name: String, reputation: int, rank: String)
signal status_changed(message: String)
signal territory_changed(region_name: String, faction_name: String, control: int)
signal relations_changed(first_faction: String, second_faction: String, relation: int)
signal conflict_event(message: String)

const AGENT_SCRIPT = preload("res://scripts/faction_agent.gd")
const FACTIONS: Array[Dictionary] = [
	{"id":"pinewood","region":"PINEWOOD","name":"Pinewood Rangers","center":Vector3(0,0,-1250),"color":Color(0.34,0.82,0.48),"focus":"rescue and supply"},
	{"id":"mirror","region":"MIRROR LAKE","name":"Mirror Lake Outfit","center":Vector3(1120,0,-1120),"color":Color(0.30,0.76,0.94),"focus":"transport and logistics"},
	{"id":"redstone","region":"REDSTONE","name":"Redstone Road Union","center":Vector3(1250,0,0),"color":Color(0.95,0.46,0.30),"focus":"vehicle recovery"},
	{"id":"canyon","region":"GRAND CANYON","name":"Canyon Runners","center":Vector3(1120,0,1120),"color":Color(0.91,0.72,0.32),"focus":"racing and courier work"},
	{"id":"suncoast","region":"SUNCOAST","name":"Suncoast Lifesavers","center":Vector3(0,0,1250),"color":Color(0.30,0.84,0.82),"focus":"ferry and rescue"},
	{"id":"silvermist","region":"SILVERMIST","name":"Silvermist Collective","center":Vector3(-1120,0,1120),"color":Color(0.66,0.68,0.96),"focus":"research and services"},
	{"id":"dustland","region":"DUSTLAND","name":"Dustland Haulage","center":Vector3(-1250,0,0),"color":Color(0.85,0.66,0.36),"focus":"freight and repairs"},
	{"id":"greenhaven","region":"GREENHAVEN","name":"Greenhaven Co-op","center":Vector3(-1120,0,-1120),"color":Color(0.52,0.86,0.42),"focus":"farm and community"}
]

const DEFAULT_RIVALRIES := [["pinewood","redstone"],["mirror","dustland"],["canyon","silvermist"],["suncoast","greenhaven"]]
var reputation: Dictionary = {}
var relations: Dictionary = {}
var territory_control: Dictionary = {}
var active_wars: Array[String] = []
var last_region_id := -1
var spawn_agents := true
var conflict_clock := 24.0
var agents_per_faction := 2
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	for faction in FACTIONS:
		var id := str(faction.id)
		reputation[id] = 0
		relations[id] = {}
		territory_control[id] = 50
	for rivalry in DEFAULT_RIVALRIES:
		var first_id := str(rivalry[0])
		var second_id := str(rivalry[1])
		_set_relation_raw(first_id, second_id, -65)
		active_wars.append(_war_key(first_id, second_id))
	if spawn_agents:
		_spawn_faction_agents()

func _process(delta: float) -> void:
	conflict_clock -= delta
	if conflict_clock > 0.0:
		return
	conflict_clock = 35.0
	_simulate_regional_conflicts()

func _spawn_faction_agents() -> void:
	for faction in FACTIONS:
		var center: Vector3 = faction.center
		for index in range(agents_per_faction):
			var agent: CityFactionAgent = AGENT_SCRIPT.new()
			var offset := Vector3(-9.0 + float(index) * 18.0, 0.2, 8.0 if index == 0 else -8.0)
			agent.configure(str(faction.id), str(faction.name), faction.color, self, center + offset)
			agent.position = center + offset
			add_child(agent)

func region_for_position(position: Vector3) -> int:
	var nearest := -1
	var nearest_distance := INF
	for index in range(FACTIONS.size()):
		var center: Vector3 = FACTIONS[index].center
		var distance := Vector2(position.x - center.x, position.z - center.z).length_squared()
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = index
	if nearest_distance > 470.0 * 470.0:
		return -1
	return nearest

func get_faction_for_region(region_name: String) -> Dictionary:
	for faction in FACTIONS:
		if str(faction.region) == region_name or str(faction.name) == region_name or str(faction.id) == region_name:
			return faction.duplicate(true)
	return {}

func get_faction_at(position: Vector3) -> Dictionary:
	var index := region_for_position(position)
	if index < 0:
		return {}
	return FACTIONS[index].duplicate(true)

func get_faction_control_at(position: Vector3) -> Dictionary:
	var faction := get_faction_at(position)
	if faction.is_empty():
		return {}
	var id := str(faction.id)
	var control := int(territory_control.get(id, 50))
	return {"id":id,"region":str(faction.region),"name":str(faction.name),"control":control,"contested":control >= 40 and control <= 60}

func get_reputation(region_name: String) -> int:
	var faction := get_faction_for_region(region_name)
	if faction.is_empty():
		return 0
	return int(reputation.get(str(faction.id), 0))

func get_rank(value: int) -> String:
	if value >= 700:
		return "ALLY"
	if value >= 400:
		return "TRUSTED"
	if value >= 150:
		return "KNOWN"
	if value > 0:
		return "RECOGNIZED"
	if value <= -300:
		return "NEMESIS"
	if value < 0:
		return "HOSTILE"
	return "NEUTRAL"

func record_activity(region_name: String, base_cash: int = 0) -> int:
	var faction := get_faction_for_region(region_name)
	if faction.is_empty():
		return 0
	var id := str(faction.id)
	var previous := int(reputation.get(id, 0))
	var gain := clampi(25 + int(base_cash / 250), 25, 60)
	var current := mini(1000, previous + gain)
	reputation[id] = current
	var rank := get_rank(current)
	standing_changed.emit(str(faction.region), str(faction.name), current, rank)
	status_changed.emit("%s STANDING +%d — %s (%d/1000)" % [faction.name,current - previous,rank,current])
	return int(base_cash * 0.05) if current >= 400 else 0

func record_crime(position: Vector3, severity: int = 20) -> void:
	var index := region_for_position(position)
	if index < 0:
		return
	var faction: Dictionary = FACTIONS[index]
	var id := str(faction.id)
	var previous := int(reputation.get(id, 0))
	var current := maxi(-500, previous - clampi(severity, 1, 100))
	reputation[id] = current
	standing_changed.emit(str(faction.region), str(faction.name), current, get_rank(current))
	status_changed.emit("%s standing damaged — %s (%d)" % [faction.name,get_rank(current),current])

func get_current_summary(position: Vector3) -> String:
	var faction := get_faction_at(position)
	if faction.is_empty():
		return "FACTION: CITY CENTRE | INDEPENDENT"
	var value := get_reputation(str(faction.region))
	var control := int(territory_control.get(str(faction.id), 50))
	return "%s | %s | REP %d/1000 | TURF %d%%" % [faction.name,get_rank(value),value,control]

func get_map_data() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for faction in FACTIONS:
		var item: Dictionary = faction.duplicate(true)
		item["reputation"] = get_reputation(str(faction.region))
		item["rank"] = get_rank(int(item.reputation))
		item["territory_control"] = int(territory_control.get(str(faction.id), 50))
		item["rivals"] = get_rivals(str(faction.id))
		result.append(item)
	return result

func get_rivals(faction_id: String) -> Array[String]:
	var result: Array[String] = []
	for other in FACTIONS:
		var other_id := str(other.id)
		if other_id != faction_id and are_hostile(faction_id, other_id):
			result.append(other_id)
	return result

func get_relation(first_id: String, second_id: String) -> int:
	if first_id == second_id and get_faction_for_region(first_id).size() > 0:
		return 100
	return int((relations.get(first_id, {}) as Dictionary).get(second_id, 0))

func are_hostile(first_id: String, second_id: String) -> bool:
	return first_id != second_id and get_relation(first_id, second_id) <= -40

func are_allied(first_id: String, second_id: String) -> bool:
	return first_id == second_id or get_relation(first_id, second_id) >= 60

func _set_relation_raw(first_id: String, second_id: String, value: int) -> void:
	if not relations.has(first_id):
		relations[first_id] = {}
	if not relations.has(second_id):
		relations[second_id] = {}
	(relations[first_id] as Dictionary)[second_id] = clampi(value, -100, 100)
	(relations[second_id] as Dictionary)[first_id] = clampi(value, -100, 100)

func set_relation(first_id: String, second_id: String, value: int) -> bool:
	if first_id == second_id or get_faction_for_region(first_id).is_empty() or get_faction_for_region(second_id).is_empty():
		return false
	_set_relation_raw(first_id, second_id, value)
	if value <= -40:
		if not active_wars.has(_war_key(first_id, second_id)):
			active_wars.append(_war_key(first_id, second_id))
	else:
		active_wars.erase(_war_key(first_id, second_id))
	relations_changed.emit(first_id, second_id, clampi(value, -100, 100))
	return true

func declare_war(first_id: String, second_id: String) -> bool:
	if not set_relation(first_id, second_id, -100):
		return false
	var first := get_faction_for_region(first_id)
	var second := get_faction_for_region(second_id)
	var message := "FACTION WAR: %s vs %s" % [first.name, second.name]
	status_changed.emit(message)
	conflict_event.emit(message)
	return true

func make_peace(first_id: String, second_id: String) -> bool:
	if not set_relation(first_id, second_id, 0):
		return false
	var message := "CEASEFIRE: %s and %s" % [first_id.to_upper(), second_id.to_upper()]
	status_changed.emit(message)
	conflict_event.emit(message)
	return true

func form_alliance(first_id: String, second_id: String) -> bool:
	if first_id == second_id or get_faction_for_region(first_id).is_empty() or get_faction_for_region(second_id).is_empty():
		return false
	if get_reputation(first_id) < 150 or get_reputation(second_id) < 150:
		return false
	if not set_relation(first_id, second_id, 80):
		return false
	var message := "ALLIANCE FORMED: %s + %s" % [first_id.to_upper(), second_id.to_upper()]
	status_changed.emit(message)
	conflict_event.emit(message)
	return true

func _war_key(first_id: String, second_id: String) -> String:
	return "%s|%s" % ([first_id,second_id] if first_id < second_id else [second_id,first_id])

func _simulate_regional_conflicts() -> void:
	for war in active_wars.duplicate():
		var pair: PackedStringArray = str(war).split("|")
		if pair.size() != 2:
			continue
		var first_id := str(pair[0])
		var second_id := str(pair[1])
		if not are_hostile(first_id, second_id):
			continue
		var first_control := int(territory_control.get(first_id, 50))
		var second_control := int(territory_control.get(second_id, 50))
		var first_win_chance := 0.65 if first_control >= second_control else 0.35
		var winner := first_id if rng.randf() < first_win_chance else second_id
		var loser := second_id if winner == first_id else first_id
		report_agent_defeated(winner, loser)
		conflict_event.emit("REGIONAL SKIRMISH: %s pushed back %s" % [winner.to_upper(),loser.to_upper()])

func report_agent_defeated(winner_id: String, defeated_id: String) -> void:
	if winner_id.is_empty() or not are_hostile(winner_id, defeated_id):
		return
	var previous := int(territory_control.get(winner_id, 50))
	var next_value := mini(90, previous + 1)
	territory_control[winner_id] = next_value
	territory_control[defeated_id] = maxi(10, int(territory_control.get(defeated_id, 50)) - 1)
	var winner := get_faction_for_region(winner_id)
	territory_changed.emit(str(winner.region), str(winner.name), next_value)
	status_changed.emit("%s gained territory influence (%d%%)" % [winner.name,next_value])

func get_territory_summary() -> String:
	var summaries: Array[String] = []
	for faction in FACTIONS:
		summaries.append("%s %d%%" % [str(faction.id).to_upper(),int(territory_control.get(str(faction.id),50))])
	return " | ".join(summaries)

func get_save_data() -> Dictionary:
	return {
		"reputation":reputation.duplicate(true),
		"relations":relations.duplicate(true),
		"territory_control":territory_control.duplicate(true),
		"active_wars":active_wars.duplicate()
	}

func restore_save_data(data: Dictionary) -> void:
	var loaded_rep: Variant = data.get("reputation", {})
	if loaded_rep is Dictionary:
		for faction in FACTIONS:
			var id := str(faction.id)
			reputation[id] = clampi(int(loaded_rep.get(id, 0)), -500, 1000)
	var loaded_relations: Variant = data.get("relations", {})
	if loaded_relations is Dictionary:
		for first in FACTIONS:
			var first_id := str(first.id)
			for second in FACTIONS:
				var second_id := str(second.id)
				if first_id == second_id:
					continue
				var first_map: Variant = loaded_relations.get(first_id, {})
				var value := 0
				if first_map is Dictionary:
					value = int(first_map.get(second_id, 0))
				_set_relation_raw(first_id, second_id, value)
	var loaded_control: Variant = data.get("territory_control", {})
	if loaded_control is Dictionary:
		for faction in FACTIONS:
			var id := str(faction.id)
			territory_control[id] = clampi(int(loaded_control.get(id, 50)), 0, 100)
	var loaded_wars: Variant = data.get("active_wars", [])
	active_wars.clear()
	if loaded_wars is Array:
		for war in loaded_wars:
			var key := str(war)
			if key.contains("|") and not active_wars.has(key):
				active_wars.append(key)

func get_population_palette(region_name: String) -> Color:
	var faction := get_faction_for_region(region_name)
	return faction.color if not faction.is_empty() else Color(0.55,0.7,0.75)
