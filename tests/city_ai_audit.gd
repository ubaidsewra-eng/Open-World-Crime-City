extends SceneTree

const DIRECTOR_SCRIPT = preload("res://scripts/traffic_director.gd")
const PEDESTRIAN_SCRIPT = preload("res://scripts/pedestrian.gd")

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var director = DIRECTOR_SCRIPT.new()
	root.add_child(director)
	var car := Node3D.new()
	car.position = Vector3(4.0, 0.0, 0.0)
	car.add_to_group("city_traffic")
	root.add_child(car)
	var police_car := Node3D.new()
	police_car.position = Vector3(0.0, 0.0, 5.0)
	police_car.add_to_group("police_vehicles")
	root.add_child(police_car)
	var pedestrian := PEDESTRIAN_SCRIPT.new()
	pedestrian.position = Vector3(2.0, 0.0, 2.0)
	root.add_child(pedestrian)
	await process_frame
	director._rebuild_index()
	if director.nearby_cars(Vector3.ZERO, 6.0).size() != 1:
		_fail("Traffic director did not return nearby traffic")
		return
	if director.nearby_police(Vector3.ZERO, 6.0).size() != 1:
		_fail("Traffic director did not return nearby police vehicles")
		return
	if director.nearby_pedestrians(Vector3.ZERO, 4.0).size() != 1:
		_fail("Traffic director did not index nearby pedestrians")
		return
	if pedestrian.traffic_director != director:
		_fail("Pedestrian did not reuse the existing traffic director")
		return
	if director.nearby_pedestrians(Vector3(100.0, 0.0, 100.0), 4.0).size() != 0:
		_fail("Spatial query returned a pedestrian outside its radius")
		return
	print("CITY AI AUDIT PASSED")
	print("Verified: spatial traffic/police/pedestrian queries, radius filtering and shared director wiring.")
	quit(0)

func _fail(message: String) -> void:
	push_error("CITY AI AUDIT FAILED: " + message)
	quit(1)
