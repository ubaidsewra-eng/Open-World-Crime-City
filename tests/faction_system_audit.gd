extends SceneTree

const FACTION_SCRIPT = preload("res://scripts/faction_manager.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var manager: CityFactionManager = FACTION_SCRIPT.new()
	root.add_child(manager)
	var factions: Array[Dictionary] = manager.get_map_data()
	_expect(factions.size() == 8, "Expected one faction for each outer region")
	for faction in factions:
		_expect(not str(faction.name).is_empty(), "Faction name is missing")
		_expect(not str(faction.region).is_empty(), "Faction region is missing")
		_expect(manager.get_faction_for_region(str(faction.region)).size() > 0, "Faction lookup failed for " + str(faction.region))

	var pinewood := manager.get_faction_at(Vector3(0,0,-1250))
	_expect(str(pinewood.get("id","")) == "pinewood", "Position-to-faction lookup selected the wrong territory")
	_expect(manager.get_faction_at(Vector3(0,0,0)).is_empty(), "Central city should not be assigned to an outer-region faction")

	var earned_bonus := 0
	for _i in range(12):
		earned_bonus = manager.record_activity("PINEWOOD", 2000)
	_expect(manager.get_reputation("PINEWOOD") >= 400, "Repeated regional work did not build reputation")
	_expect(manager.get_rank(manager.get_reputation("PINEWOOD")) == "TRUSTED" or manager.get_rank(manager.get_reputation("PINEWOOD")) == "ALLY", "Reputation rank did not progress")
	_expect(earned_bonus > 0, "Trusted faction standing did not unlock the cash bonus")

	var before_crime := manager.get_reputation("PINEWOOD")
	manager.record_crime(Vector3(0,0,-1250), 35)
	_expect(manager.get_reputation("PINEWOOD") == before_crime - 35, "Crime did not reduce local faction standing")
	_expect(manager.get_current_summary(Vector3(0,0,-1250")).contains("REP"), "Faction summary omitted reputation")

	var saved: Dictionary = manager.get_save_data()
	var restored: CityFactionManager = FACTION_SCRIPT.new()
	root.add_child(restored)
	restored.restore_save_data(saved)
	_expect(restored.get_save_data() == saved, "Faction reputation did not restore from save data")
	restored.record_crime(Vector3(0,0,-1250), 100)
	_expect(restored.get_reputation("PINEWOOD") >= -500, "Faction reputation dropped below its lower bound")

	print("FACTION SYSTEM AUDIT PASSED")
	print("Verified eight regional factions, territory lookup, neutral central city, reputation ranks, activity bonuses, local crime penalties and save restoration.")
	quit(0)

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("FACTION SYSTEM AUDIT FAILED: " + message)
	quit(1)
