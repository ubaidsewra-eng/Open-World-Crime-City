extends Node
class_name CityAchievementManager

signal achievement_unlocked(title: String, description: String, reward: int)
signal progress_changed(unlocked_count: int, total_count: int)

const DEFINITIONS: Array[Dictionary] = [
	{"id":"first_cash","title":"FIRST PAYDAY","description":"Earn your first $100","stat":"cash_earned","goal":100,"reward":100},
	{"id":"cash_1k","title":"POCKET MONEY","description":"Earn $1,000 in total","stat":"cash_earned","goal":1000,"reward":150},
	{"id":"cash_10k","title":"CITY HUSTLER","description":"Earn $10,000 in total","stat":"cash_earned","goal":10000,"reward":300},
	{"id":"cash_50k","title":"MONEY MAKER","description":"Earn $50,000 in total","stat":"cash_earned","goal":50000,"reward":750},
	{"id":"cash_100k","title":"BIG EARNER","description":"Earn $100,000 in total","stat":"cash_earned","goal":100000,"reward":1500},
	{"id":"distance_1k","title":"ON THE MOVE","description":"Travel 1 kilometre","stat":"distance_m","goal":1000,"reward":100},
	{"id":"distance_10k","title":"ROAD REGULAR","description":"Travel 10 kilometres","stat":"distance_m","goal":10000,"reward":250},
	{"id":"distance_50k","title":"LONG HAUL","description":"Travel 50 kilometres","stat":"distance_m","goal":50000,"reward":600},
	{"id":"distance_100k","title":"ROAD LEGEND","description":"Travel 100 kilometres","stat":"distance_m","goal":100000,"reward":1200},
	{"id":"packages_1","title":"CURIOUS FINDER","description":"Find one hidden package","stat":"packages","goal":1,"reward":100},
	{"id":"packages_6","title":"COLLECTOR","description":"Find six hidden packages","stat":"packages","goal":6,"reward":350},
	{"id":"packages_12","title":"CITY TREASURE","description":"Find all twelve hidden packages","stat":"packages","goal":12,"reward":1000},
	{"id":"missions_1","title":"FIRST ASSIGNMENT","description":"Complete a campaign mission","stat":"missions","goal":1,"reward":200},
	{"id":"missions_5","title":"RISING OPERATIVE","description":"Complete five campaign missions","stat":"missions","goal":5,"reward":500},
	{"id":"missions_10","title":"VETERAN OPERATIVE","description":"Complete ten campaign missions","stat":"missions","goal":10,"reward":1000},
	{"id":"sidejobs_1","title":"SIDE HUSTLE","description":"Complete a side job","stat":"side_jobs","goal":1,"reward":150},
	{"id":"sidejobs_5","title":"RELIABLE CONTRACTOR","description":"Complete five side jobs","stat":"side_jobs","goal":5,"reward":450},
	{"id":"business_1","title":"LOCAL INVESTOR","description":"Own a business","stat":"businesses_owned","goal":1,"reward":250},
	{"id":"business_3","title":"BUSINESS OWNER","description":"Own three businesses","stat":"businesses_owned","goal":3,"reward":700},
	{"id":"business_6","title":"CITY TYCOON","description":"Own all six businesses","stat":"businesses_owned","goal":6,"reward":1500},
	{"id":"level_5","title":"GETTING STRONGER","description":"Reach player level 5","stat":"player_level","goal":5,"reward":250},
	{"id":"level_10","title":"SEASONED PLAYER","description":"Reach player level 10","stat":"player_level","goal":10,"reward":500},
	{"id":"level_25","title":"ELITE PLAYER","description":"Reach player level 25","stat":"player_level","goal":25,"reward":1200},
	{"id":"level_50","title":"CITY ICON","description":"Reach the maximum player level","stat":"player_level","goal":50,"reward":3000},
	{"id":"arrivals_1","title":"DESTINATION REACHED","description":"Reach a GPS destination","stat":"gps_arrivals","goal":1,"reward":100},
	{"id":"arrivals_10","title":"KNOW THE CITY","description":"Reach ten GPS destinations","stat":"gps_arrivals","goal":10,"reward":400},
	{"id":"wanted_1","title":"SLIPPED AWAY","description":"Escape a police search","stat":"police_escapes","goal":1,"reward":250},
	{"id":"wanted_5","title":"HARD TO CATCH","description":"Escape five police searches","stat":"police_escapes","goal":5,"reward":800},
	{"id":"cash_pickups_10","title":"QUICK GRAB","description":"Collect ten cash pickups","stat":"cash_pickups","goal":10,"reward":200},
	{"id":"cash_pickups_50","title":"PICKUP PRO","description":"Collect fifty cash pickups","stat":"cash_pickups","goal":50,"reward":650},
	{"id":"explore_4","title":"SIGHTSEER","description":"Discover four different districts","stat":"districts_seen","goal":4,"reward":300},
	{"id":"explore_8","title":"MAP MASTER","description":"Discover all eight outer regions","stat":"districts_seen","goal":8,"reward":1000},
	{"id":"activity_1","title":"LOCAL LEGEND","description":"Complete a regional world event","stat":"world_activities","goal":1,"reward":200},
	{"id":"activity_10","title":"REGIONAL SPECIALIST","description":"Complete ten regional world events","stat":"world_activities","goal":10,"reward":650},
	{"id":"activity_24","title":"EIGHT-REGION HERO","description":"Complete all 24 regional event routes","stat":"world_activities","goal":24,"reward":1800},
	{"id":"activity_regions","title":"COUNTY EXPLORER","description":"Complete an event in all eight outer regions","stat":"activity_regions","goal":8,"reward":1500}
]

var stats: Dictionary = {}
var unlocked: Array[String] = []

func _ready() -> void:
	for definition in DEFINITIONS:
		stats[definition.stat] = int(stats.get(definition.stat, 0))

func record(stat_name: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	stats[stat_name] = int(stats.get(stat_name, 0)) + amount
	_evaluate(stat_name)

func set_stat(stat_name: String, value: int) -> void:
	stats[stat_name] = maxi(int(stats.get(stat_name, 0)), value)
	_evaluate(stat_name)

func _evaluate(stat_name: String) -> void:
	for definition in DEFINITIONS:
		var achievement_id: String = definition.id
		if definition.stat != stat_name or unlocked.has(achievement_id):
			continue
		if int(stats.get(stat_name, 0)) >= int(definition.goal):
			unlocked.append(achievement_id)
			achievement_unlocked.emit(definition.title, definition.description, int(definition.reward))
	progress_changed.emit(unlocked.size(), DEFINITIONS.size())

func get_save_data() -> Dictionary:
	return {"stats": stats.duplicate(true), "unlocked": unlocked.duplicate()}

func restore_save_data(data: Dictionary) -> void:
	var loaded_stats: Variant = data.get("stats", {})
	if loaded_stats is Dictionary:
		for key in loaded_stats:
			stats[str(key)] = maxi(0, int(loaded_stats[key]))
	var loaded_unlocked: Variant = data.get("unlocked", [])
	if loaded_unlocked is Array:
		for achievement_id in loaded_unlocked:
			var safe_id := str(achievement_id)
			for definition in DEFINITIONS:
				if definition.id == safe_id and not unlocked.has(safe_id):
					unlocked.append(safe_id)
	progress_changed.emit(unlocked.size(), DEFINITIONS.size())

func get_summary() -> String:
	return "ACHIEVEMENTS: %d / %d" % [unlocked.size(), DEFINITIONS.size()]
