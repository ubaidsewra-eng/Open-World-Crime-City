extends CanvasLayer
class_name CityMobileControls

const LOOK_AREA_SCRIPT = preload("res://scripts/touch_look_area.gd")

class VirtualStick extends Control:
	signal vector_changed(value: Vector2)
	var touch_index := -1
	var stick_vector := Vector2.ZERO
	var knob_position := Vector2.ZERO
	var radius := 76.0

	func _ready() -> void:
		custom_minimum_size = Vector2(176, 176)
		mouse_filter = Control.MOUSE_FILTER_STOP
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and touch_index == -1:
				touch_index = event.index
				_update_stick(event.position)
				accept_event()
			elif not event.pressed and event.index == touch_index:
				touch_index = -1
				stick_vector = Vector2.ZERO
				knob_position = size * 0.5
				vector_changed.emit(stick_vector)
				queue_redraw()
				accept_event()
		elif event is InputEventScreenDrag and event.index == touch_index:
			_update_stick(event.position)
			accept_event()

	func _update_stick(point: Vector2) -> void:
		var center := size * 0.5
		var offset := point - center
		if offset.length() > radius:
			offset = offset.normalized() * radius
		knob_position = center + offset
		stick_vector = Vector2(offset.x / radius, offset.y / radius)
		if stick_vector.length() < 0.16:
			stick_vector = Vector2.ZERO
		vector_changed.emit(stick_vector)
		queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		if knob_position == Vector2.ZERO:
			knob_position = center
		draw_circle(center, radius + 8.0, Color(0.04, 0.06, 0.09, 0.42))
		draw_arc(center, radius, 0.0, TAU, 48, Color(0.85, 0.9, 1.0, 0.5), 3.0)
		draw_circle(knob_position, 34.0, Color(0.78, 0.86, 0.98, 0.82))
		draw_arc(knob_position, 34.0, 0.0, TAU, 32, Color(1, 1, 1, 0.9), 2.0)


signal look_delta(value: Vector2)

var player: Node
var overlay: Control
var joystick: VirtualStick
var held_actions: Array[String] = []
var look_area: Control

func _ready() -> void:
	layer = 20
	_build_overlay()

func _build_overlay() -> void:
	overlay = Control.new()
	overlay.name = "TouchOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(overlay)

	joystick = VirtualStick.new()
	joystick.name = "MovementJoystick"
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.position = Vector2(34, -206)
	overlay.add_child(joystick)
	joystick.vector_changed.connect(_on_joystick_changed)

	look_area = Control.new()
	look_area.name = "CameraLookArea"
	look_area.anchor_left = 0.48
	look_area.anchor_top = 0.0
	look_area.anchor_right = 1.0
	look_area.anchor_bottom = 0.72
	look_area.offset_left = 0.0
	look_area.offset_top = 0.0
	look_area.offset_right = -12.0
	look_area.offset_bottom = 0.0
	look_area.mouse_filter = Control.MOUSE_FILTER_STOP
	look_area.set_script(LOOK_AREA_SCRIPT)
	overlay.add_child(look_area)
	look_area.look_delta.connect(_on_look_delta)

	_add_action_button("JUMP", "jump", Vector2(-104, -224), Vector2(88, 72))
	_add_action_button("SPRINT", "sprint", Vector2(-204, -148), Vector2(92, 62))
	_add_action_button("ATTACK", "attack", Vector2(-104, -138), Vector2(88, 68))
	_add_action_button("FIRE", "shoot", Vector2(-204, -72), Vector2(92, 62))
	_add_action_button("USE", "interact", Vector2(-104, -58), Vector2(88, 62))
	_add_action_button("DODGE", "dodge", Vector2(-304, -72), Vector2(88, 62))
	_add_action_button("CROUCH", "crouch", Vector2(-304, -148), Vector2(88, 62))

func _add_action_button(caption: String, action: String, offset: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = button_size
	button.size = button_size
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.modulate = Color(0.82, 0.9, 1.0, 0.88)
	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	overlay.add_child(button)

func _on_look_delta(value: Vector2) -> void:
	look_delta.emit(value)

func _on_joystick_changed(value: Vector2) -> void:
	_set_action("move_left", value.x < -0.22)
	_set_action("move_right", value.x > 0.22)
	_set_action("move_forward", value.y < -0.22)
	_set_action("move_back", value.y > 0.22)

func _press_action(action: String) -> void:
	if not held_actions.has(action):
		held_actions.append(action)
	Input.action_press(action)

func _release_action(action: String) -> void:
	if held_actions.has(action):
		held_actions.erase(action)
	Input.action_release(action)

func _set_action(action: String, pressed: bool) -> void:
	if pressed:
		if not held_actions.has(action):
			held_actions.append(action)
			Input.action_press(action)
	elif held_actions.has(action):
		held_actions.erase(action)
		Input.action_release(action)

func _exit_tree() -> void:
	for action in held_actions:
		Input.action_release(action)
	held_actions.clear()
