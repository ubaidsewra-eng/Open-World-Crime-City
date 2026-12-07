extends Node
class_name CityFactionManager

signal standing_changed(region_name: String, faction_name: String, reputation: int, rank: String)
signal status_changed(message: String)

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

var reputation: Dictionary = {}
var last_region_id := -1

func _ready() -> void:
	for faction in FACTIONS:
		reputation[str(faction.id)] = 0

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
		if str(faction.region) == region_name or str(faction.name) == region_name:
			return faction.duplicate(true)
	return {}

func get_faction_at(position: Vector3) -> Dictionary:
	var index := region_for_position(position)
	if index < 0:
		return {}
	return FACTIONS[index].duplicate(true)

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
	return "%s | %s | REP %d/1000" % [faction.name,get_rank(value),value]

func get_map_data() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for faction in FACTIONS:
		var item: Dictionary = faction.duplicate(true)
		item["reputation"] = get_reputation(str(faction.region))
		item["rank"] = get_rank(int(item.reputation))
		result.append(item)
	return result

func get_save_data() -> Dictionary:
	return {"reputation":reputation.duplicate(true)}

func restore_save_data(data: Dictionary) -> void:
	var loaded: Variant = data.get("reputation", {})
	if not loaded is Dictionary:
		return
	for faction in FACTIONS:
		var id := str(faction.id)
		reputation[id] = clampi(int(loaded.get(id, 0)), -500, 1000)

func get_population_palette(region_name: String) -> Color:
	var faction := get_faction_for_region(region_name)
	return faction.color if not faction.is_empty() else Color(0.55,0.7,0.75)
