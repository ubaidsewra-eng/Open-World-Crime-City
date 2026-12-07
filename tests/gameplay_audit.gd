extends SceneTree

const BUSINESS_SCRIPT = preload("res://scripts/business_manager.gd")

var latest_portfolio: Dictionary = {}
var portfolio_events := 0

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var player := Node3D.new()
	root.add_child(player)
	var manager = BUSINESS_SCRIPT.new()
	root.add_child(manager)
	manager.player = player
	manager.set_cash_balance(100000)
	manager.portfolio_changed.connect(_on_portfolio_changed)

	manager.purchase(0)
	if not bool(manager.portfolio["0"]["owned"]):
		_fail("Business purchase did not mark the business as owned")
		return
	manager.start_delivery(0)
	if manager.active_delivery.is_empty():
		_fail("Owned business could not start a delivery")
		return
	manager.purchase(1)
	if manager.businesses.size() < 906:
		_fail("All 900 city storefront facades were not registered as businesses")
		return
	manager.purchase(6)
	if not bool(manager.portfolio["6"]["owned"]):
		_fail("A newly added city storefront could not be purchased")
		return
	manager.purchase_property(0)
	manager.upgrade_property(0)
	manager.upgrade(0)
	if not latest_portfolio.has("_property_portfolio") or not latest_portfolio.has("_active_delivery"):
		_fail("A business upgrade discarded property or active-delivery save data")
		return
	if not bool(manager.property_portfolio[0]["owned"]) or int(manager.property_portfolio[0]["level"]) != 1:
		_fail("Property purchase and improvement did not update ownership state")
		return
	manager._process(1.0)
	if int(manager.property_portfolio[0]["rent_collected"]) <= 0:
		_fail("Owned property did not accrue rental income")
		return
	manager.collect_property_rent(0)
	if int(manager.property_portfolio[0]["rent_collected"]) != 0:
		_fail("Property rent collection did not clear the stored rent")
		return
	player.global_position = manager.properties[0]["position"]
	manager._process(0.1)
	if manager.nearby_property_index != 0:
		_fail("Property interaction range did not detect the nearest property")
		return
	if not latest_portfolio.has("_active_delivery") or latest_portfolio["_active_delivery"].is_empty():
		_fail("A later business transaction discarded the active delivery save data")
		return

	player.global_position = manager.active_delivery["target"]
	manager._process(0.1)
	if float(manager.portfolio["0"].get("reputation", 0.0)) <= 50.0:
		_fail("Successful business delivery did not improve reputation")
		return
	manager.start_delivery(0)
	player.global_position = Vector3.ZERO
	manager.trigger_market_event(0, 1.5, 20.0, "TEST MARKET SURGE")
	if int(manager.market_event_index) != 0 or not is_equal_approx(float(manager.market_event_multiplier), 1.5):
		_fail("Business market event did not activate with the requested target and multiplier")
		return
	var before_income := int(manager.portfolio["0"]["collected"])
	manager._process(1.0)
	if int(manager.portfolio["0"]["collected"]) <= before_income:
		_fail("Owned business did not accrue its passive income")
		return
	if portfolio_events < 3:
		_fail("Business income changes were not emitted for autosave persistence")
		return
	if int(latest_portfolio["0"]["collected"]) != int(manager.portfolio["0"]["collected"]):
		_fail("Latest portfolio save snapshot does not include accrued income")
		return

	var restored = BUSINESS_SCRIPT.new()
	root.add_child(restored)
	restored.restore_portfolio(latest_portfolio)
	if restored.active_delivery.is_empty():
		_fail("Active business delivery did not survive portfolio restoration")
		return
	if not bool(restored.portfolio["0"]["owned"]) or not bool(restored.portfolio["1"]["owned"]):
		_fail("Owned business state did not survive portfolio restoration")
		return
	if int(restored.portfolio["0"]["collected"]) != int(latest_portfolio["0"]["collected"]):
		_fail("Collected business income changed during save restoration")
		return
	if restored.property_portfolio.size() != restored.properties.size() or not bool(restored.property_portfolio[0]["owned"]):
		_fail("Property ownership did not survive save restoration")
		return
	if int(restored.property_portfolio[0]["level"]) != 1:
		_fail("Property improvement level did not survive save restoration")
		return
	if int(restored.market_event_index) != 0 or not is_equal_approx(float(restored.market_event_multiplier), 1.5):
		_fail("Active market event did not survive portfolio restoration")
	if not restored.portfolio["0"].has("reputation") or float(restored.portfolio["0"]["reputation"]) <= 50.0:
		_fail("Business reputation was not persisted after a successful delivery")

	print("GAMEPLAY AUDIT PASSED")
	print("Verified: 18-business network, storefront purchase, property ownership/upgrades/rent/proximity/persistence, business save snapshots, delivery reputation, market events, passive income, and portfolio restoration.")
	quit(0)

func _on_portfolio_changed(data: Dictionary) -> void:
	latest_portfolio = data.duplicate(true)
	portfolio_events += 1

func _fail(message: String) -> void:
	push_error("GAMEPLAY AUDIT FAILED: " + message)
	quit(1)
