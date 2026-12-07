extends SceneTree

const MISSION_SCRIPT = preload("res://scripts/missions.gd")
var audit_failed := false

class AuditPlayer extends Node3D:
	var health := 100
	var max_health := 100
	var stamina := 100.0
	var ammo := 12
	var weapon_index := 0
	var weapon_ammo: Array[int] = [12, 60, 8]
	var weapon_reserve: Array[int] = [48, 180, 24]

class AuditCar extends Node3D:
	var health := 100
	var fuel := 100.0
	var nitro := 100.0
	var tyre_condition := 100.0
	var engine_temperature := 35.0
	var driver: Node3D

class AuditWorld extends Node:
	var wanted_level := 0
	var cash_total := 0
	func _start_police_chase() -> void:
		wanted_level = 2

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var player := AuditPlayer.new()
	var car := AuditCar.new()
	var world := AuditWorld.new()
	root.add_child(player)
	root.add_child(car)
	root.add_child(world)
	var manager = MISSION_SCRIPT.new()
	manager._build_campaign()
	manager.player = player
	manager.car = car
	manager.world = world
	var payouts: Array[int] = []
	manager.reward_earned.connect(func(amount: int) -> void: payouts.append(amount))

	manager.mission_index = 54
	_expect(manager._objective_type() == "HEIST" and manager.mission_titles[54].contains("The False Exit"), "Second heist was not paced into the airport chapter")
	manager.mission_index = 102
	_expect(manager._objective_type() == "HEIST" and manager.mission_titles[102].contains("Hale's Emergency Vault"), "Final heist was not paced into the late campaign")
	manager.mission_index = 18
	manager.heist_phase = 0
	manager._begin_opening_dialogue()
	_expect(manager.heist_choice_pending, "Heist briefing did not request a route choice")
	manager._choose_heist_route("LOUD")
	_expect(manager.heist_route == "LOUD", "Loud route selection was not stored")
	_expect(not manager.heist_choice_pending, "Route choice did not close the selection prompt")
	_expect(manager.dialogue_active, "Route-specific briefing dialogue was not displayed")
	manager.advance_dialogue()
	manager.advance_dialogue()
	_expect(not manager.dialogue_active, "Route briefing did not finish")

	player.global_position = manager.targets[18]
	manager._process(0.1)
	_expect(manager.heist_phase == 1, "Reaching the site on foot did not unlock the evidence interaction")
	manager._interact_with_heist()
	_expect(manager.heist_loot_secured, "Evidence interaction did not secure the objective")
	_expect(manager.heist_phase == 2, "Securing evidence did not activate the escape phase")
	_expect(world.wanted_level == 2, "Force entry did not call the existing police response")

	car.driver = player
	car.global_position = manager._heist_escape_target()
	manager._process(0.1)
	_expect(int(manager.campaign_stats["completed"]) == 0, "Loud-route heist completed before the police pursuit was cleared")
	world.wanted_level = 0
	manager._process(0.1)
	_expect(int(manager.campaign_stats["completed"]) == 1, "Reaching extraction after clearing the pursuit did not complete the heist")
	_expect(int(manager.campaign_stats["heist_routes"]["LOUD"]) == 1, "Chosen route was not counted")
	_expect(manager.get_mission_record(19).get("last_route", "") == "LOUD", "Completed heist record did not retain the chosen route")
	_expect(not payouts.is_empty() and payouts[0] >= 6750, "Loud-route payout was not applied (received %s)" % str(payouts))

	if audit_failed:
		print("MISSION HEIST BRANCH AUDIT FAILED")
		quit(1)
		return
	print("MISSION HEIST BRANCH AUDIT PASSED")
	print("Verified: route choice, route dialogue, on-foot entry, evidence interaction, extraction, route persistence and payout.")
	manager.free()
	player.free()
	car.free()
	world.free()
	quit(0)

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	audit_failed = true
	push_error("MISSION HEIST BRANCH AUDIT FAILED: " + message)
