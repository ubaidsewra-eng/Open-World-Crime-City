extends Control
var player_position := Vector3.ZERO

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	draw_rect(bounds, Color(0.025, 0.04, 0.055, 0.88), true)
	draw_rect(bounds, Color(0.2, 0.75, 0.85), false, 2.0)
	for i in range(-4, 5):
		var x := size.x * 0.5 + float(i * 40) * 0.38
		var y := size.y * 0.5 + float(i * 40) * 0.38
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.35, 0.4, 0.45, 0.65), 3.0)
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.35, 0.4, 0.45, 0.65), 3.0)
	var px := size.x * 0.5 + player_position.x * 0.38
	var py := size.y * 0.5 + player_position.z * 0.38
	draw_circle(Vector2(clampf(px, 5.0, size.x - 5.0), clampf(py, 5.0, size.y - 5.0)), 5.0, Color(0.2, 1.0, 0.35))
	draw_string(ThemeDB.fallback_font, Vector2(7, 15), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)
