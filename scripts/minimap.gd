extends Control
var player_position := Vector3.ZERO
var garage_position := Vector3(0, 0, 20)
var safehouse_position := Vector3(-40, 0, 40)
var bank_position := Vector3(40, 0, 40)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.04, 0.055, 0.9), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0.75, 0.85), false, 2.0)
	var center := size * 0.5
	for i in range(-15, 16):
		var road_x := center.x + (float(i * 40) - player_position.x) * 0.38
		var road_y := center.y + (float(i * 40) - player_position.z) * 0.38
		if road_x >= 0.0 and road_x <= size.x:
			draw_line(Vector2(road_x, 0), Vector2(road_x, size.y), Color(0.35, 0.4, 0.45, 0.7), 3.0)
		if road_y >= 0.0 and road_y <= size.y:
			draw_line(Vector2(0, road_y), Vector2(size.x, road_y), Color(0.35, 0.4, 0.45, 0.7), 3.0)
	var garage_point := center + Vector2(garage_position.x - player_position.x, garage_position.z - player_position.z) * 0.38
	if Rect2(Vector2.ZERO, size).has_point(garage_point):
		draw_circle(garage_point, 4.0, Color(0.1, 0.85, 0.95))
	var safe_point := center + Vector2(safehouse_position.x - player_position.x, safehouse_position.z - player_position.z) * 0.38
	var bank_point := center + Vector2(bank_position.x - player_position.x, bank_position.z - player_position.z) * 0.38
	var landmarks := [Vector3(0, 0, -1250), Vector3(1120, 0, -1120), Vector3(1250, 0, 0), Vector3(1120, 0, 1120), Vector3(0, 0, 1250), Vector3(-1120, 0, 1120), Vector3(-1250, 0, 0), Vector3(-1120, 0, -1120), Vector3(180, 0, -220), Vector3(-220, 0, -220), Vector3(180, 0, 180), Vector3(-220, 0, 180), Vector3(220, 0, 220), Vector3(220, 0, 20), Vector3(-220, 0, 220), Vector3(-220, 0, 20), Vector3(0, 0, -420), Vector3(0, 0, 420), Vector3(420, 0, 0), Vector3(-420, 0, 0), Vector3(420, 0, -440), Vector3(420, 0, 440), Vector3(-420, 0, 440), Vector3(-420, 0, -440)]
	if Rect2(Vector2.ZERO, size).has_point(safe_point):
		draw_circle(safe_point, 4.0, Color(0.15, 0.95, 0.35))
	if Rect2(Vector2.ZERO, size).has_point(bank_point):
		draw_circle(bank_point, 4.0, Color(0.2, 0.65, 1.0))
	var location_grid := [-14, -12, -9, -7, -4, -2, 1, 3, 8, 13]
	for block_x in location_grid:
		for block_z in location_grid:
			var location_position := Vector3(block_x * 40.0 + 20.0, 0, block_z * 40.0 + 20.0)
			var location_point := center + Vector2(location_position.x - player_position.x, location_position.z - player_position.z) * 0.38
			if Rect2(Vector2.ZERO, size).has_point(location_point):
				draw_circle(location_point, 2.0, Color(0.35, 0.85, 1.0))
	for landmark in landmarks:
		var landmark_point := center + Vector2(landmark.x - player_position.x, landmark.z - player_position.z) * 0.38
		if Rect2(Vector2.ZERO, size).has_point(landmark_point):
			draw_circle(landmark_point, 3.2, Color(1.0, 0.72, 0.22))
	draw_circle(center, 5.0, Color(0.2, 1.0, 0.35))
	draw_line(center, center + Vector2(0, -10), Color.WHITE, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(7, 15), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)
