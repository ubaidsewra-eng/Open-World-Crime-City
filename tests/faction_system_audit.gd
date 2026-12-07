extends SceneTree

const FACTION_SCRIPT = preload("res://scripts/faction_manager.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var manager: CityFactionManager = FACTION_SCRIPT.new()
	manager.spawn_agents = false
	root.add_child(manager)
	var factions: Array[Dictionary] = manager.get_map_data()
	_expect(factions.size() == 8, "Expected one faction for each outer region")
	for faction in factions:
		_expect(not str(faction.name).is_empty(), "Faction name is missing")
		_expect(not str(faction.region).is_empty(), "Faction region is missing")
		_expect(manager.get_faction_for_region(str(faction.region)).size() > 0, "Faction lookup failed for " + str(faction.region))
		_expect(int(faction.territory_control) == 50, "Fresh faction territory should start neutral")

	var pinewood := manager.get_faction_at(Vector3(0,0,-1250))
	_expect(str(pinewood.get("id","")) == "pinewood", "Position-to-faction lookup selected the wrong territory")
	_expect(manager.get_faction_at(Vector3(0,0,0)).is_empty(), "Central city should not be assigned to an outer-region faction")
	_expect(manager.active_wars.size() == 4, "Default faction wars were not registered")
	_expect(manager.are_hostile("pinewood", "redstone"), "Default rivalry was not initialized")
	_expect(not manager.are_hostile("pinewood", "mirror"), "Unrelated factions should not begin hostile")

	var earned_bonus := 0
	for _i in range(13):
		earned_bonus = manager.record_activity("PINEWOOD", 2000)
	_expect(manager.get_reputation("PINEWOOD") >= 400, "Repeated regional work did not build reputation")
	_expect(manager.get_rank(manager.get_reputation("PINEWOOD")) == "TRUSTED" or manager.get_rank(manager.get_reputation("PINEWOOD")) == "ALLY", "Reputation rank did not progress")
	_expect(earned_bonus > 0, "Trusted faction standing did not unlock the cash bonus")

	var before_crime := manager.get_reputation("PINEWOOD")
	manager.record_crime(Vector3(0,0,-1250), 35)
	_expect(manager.get_reputation("PINEWOOD") == before_crime - 35, "Crime did not reduce local faction standing")
	_expect(manager.get_current_summary(Vector3(0,0,-1250)).contains("TURF"), "Faction summary omitted territory control")

	_expect(manager.declare_war("pinewood", "mirror"), "Valid faction war could not be declared")
	_expect(manager.are_hostile("pinewood", "mirror"), "Declared war did not make factions hostile")
	_expect(manager.active_wars.has("mirror|pinewood"), "Declared war was not added to the active war list")
	manager.report_agent_defeated("pinewood", "mirror")
	_expect(int(manager.get_faction_control_at(Vector3(0,0,-1250)).control) == 51, "Winning faction did not gain territory influence")
	_expect(int(manager.get_faction_control_at(Vector3(1120,0,-1120)).control) == 49, "Defeated faction did not lose territory influence")
	_expect(manager.make_peace("pinewood", "mirror"), "Valid ceasefire could not be negotiated")
	_expect(not manager.are_hostile("pinewood", "mirror"), "Ceasefire did not end hostility")
	_expect(not manager.active_wars.has("mirror|pinewood"), "Ceasefire did not remove the active war")

	for _i in range(5):
		manager.record_activity("MIRROR LAKE", 2000)
	_expect(manager.form_alliance("pinewood", "mirror"), "Factions with sufficient standing could not form an alliance")
	_expect(manager.are_allied("pinewood", "mirror"), "Alliance relation was not saved symmetrically")

	var saved: Dictionary = manager.get_save_data()
	var restored: CityFactionManager = FACTION_SCRIPT.new()
	restored.spawn_agents = false
	root.add_child(restored)
	restored.restore_save_data(saved)
	_expect(restored.get_save_data() == saved, "Faction reputation, relations, wars or territory did not restore")
	restored.record_crime(Vector3(0,0,-1250), 100)
	_expect(restored.get_reputation("PINEWOOD") >= -500, "Faction reputation dropped below its lower bound")
	manager.make_peace("pinewood", "redstone")
	var conflict_messages: Array[String] = []
	manager.conflict_event.connect(func(message: String): conflict_messages.append(message))
	manager.conflict_clock = 0.0
	manager._process(0.016)
	_expect(not conflict_messages.is_empty(), "Regional war simulation did not produce a skirmish event")
	var final_saved: Dictionary = manager.get_save_data()
	restored.restore_save_data(final_saved)
	_expect(restored.get_rivals("pinewood").is_empty(), "Ceasefire and alliance did not clear all player faction rivals")

	print("FACTION SYSTEM AUDIT PASSED")
	print("Verified eight territories, rivalries, faction wars, ceasefires, alliances, territory influence, reputation ranks, activity bonuses, local crime penalties and complete save restoration.")
	quit(0)

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("FACTION SYSTEM AUDIT FAILED: " + message)
	quit(1)
