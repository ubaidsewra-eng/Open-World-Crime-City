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
signal customization_requested

var player: Node
var overlay: Control
var joystick: VirtualStick
var held_actions: Array[String] = []
var look_area: Control
var action_buttons: Dictionary = {}
var driving_buttons: Array[Button] = []
var motorcycle_buttons: Array[Button] = []
var driving_mode := false
var vehicle_kind := "car"
var customization_button: Button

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
	_add_action_button("GUARD", "guard", Vector2(-404, -224), Vector2(88, 68))
	_add_action_button("FIRE", "shoot", Vector2(-204, -72), Vector2(92, 62))
	_add_action_button("USE", "interact", Vector2(-104, -58), Vector2(88, 62))
	_add_action_button("DODGE", "dodge", Vector2(-304, -72), Vector2(88, 62))
	_add_action_button("CROUCH", "crouch", Vector2(-304, -148), Vector2(88, 62))
	_add_action_button("RELOAD", "reload", Vector2(-304, -224), Vector2(88, 62))
	_add_action_button("NEXT WEAPON", "weapon_next", Vector2(-304, -300), Vector2(88, 62))
	_add_customization_button()
	_add_driving_button("GAS", "move_forward", Vector2(-204, -224), Vector2(96, 68))
	_add_driving_button("BRAKE", "move_back", Vector2(-100, -300), Vector2(96, 68))
	_add_driving_button("HANDBRAKE", "handbrake", Vector2(-204, -148), Vector2(96, 62))
	_add_driving_button("NITRO", "nitro", Vector2(-100, -224), Vector2(96, 68))
	_add_driving_button("MODE", "drive_mode", Vector2(-310, -340), Vector2(32, 32))
	_add_driving_button("CRUISE", "cruise_control", Vector2(-276, -340), Vector2(32, 32))
	_add_driving_button("VIEW", "camera_view", Vector2(-242, -340), Vector2(32, 32))
	_add_driving_button("L TURN", "indicator_left", Vector2(-208, -340), Vector2(32, 32))
	_add_driving_button("R TURN", "indicator_right", Vector2(-174, -340), Vector2(32, 32))
	_add_driving_button("HAZARD", "hazard_lights", Vector2(-140, -340), Vector2(32, 32))
	_add_driving_button("HORN", "horn", Vector2(-106, -340), Vector2(32, 32))
	_add_driving_button("ENGINE", "engine_toggle", Vector2(-72, -340), Vector2(32, 32))
	_add_driving_button("LIGHTS", "headlights_toggle", Vector2(-38, -340), Vector2(32, 32))
	_add_driving_button("DOORS", "door_toggle", Vector2(-4, -340), Vector2(32, 32))
	# Dedicated compact controls keep manual shifting usable on touch screens.
	_add_driving_button("GEAR -", "gear_down", Vector2(-208, -374), Vector2(64, 30))
	_add_driving_button("GEAR +", "gear_up", Vector2(-140, -374), Vector2(64, 30))
	_add_driving_button("AUTO/M", "transmission_toggle", Vector2(-72, -374), Vector2(66, 30))
	_add_driving_button("PARK", "parking_brake", Vector2(-208, -408), Vector2(64, 30))
	_add_driving_button("LIMIT", "speed_limiter", Vector2(-140, -408), Vector2(64, 30))
	_add_motorcycle_button("LEAN L", "move_left", Vector2(-310, -224), Vector2(88, 62))
	_add_motorcycle_button("LEAN R", "move_right", Vector2(-310, -148), Vector2(88, 62))
	_add_motorcycle_button("MOTO GAS", "move_forward", Vector2(-310, -300), Vector2(88, 62))
	_add_motorcycle_button("MOTO BRAKE", "move_back", Vector2(-310, -72), Vector2(88, 62))
	_add_motorcycle_button("MOTO BOOST", "nitro", Vector2(-310, -380), Vector2(88, 62))
	set_driving(false)
	set_vehicle_kind("car")

func _add_customization_button() -> void:
	var button := Button.new()
	customization_button = button
	button.name = "CharacterStyleButton"
	button.text = "STYLE"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(88, 62)
	button.size = Vector2(88, 62)
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.position = Vector2(-404, -300)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.modulate = Color(0.72, 0.82, 1.0, 0.92)
	button.pressed.connect(func() -> void: customization_requested.emit())
	overlay.add_child(button)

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
	action_buttons[action] = button

func _add_driving_button(caption: String, action: String, offset: Vector2, button_size: Vector2) -> void:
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
	button.add_theme_font_size_override("font_size", 10 if button_size.x < 70.0 else 14)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.modulate = Color(0.95, 0.72, 0.48, 0.92)
	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	overlay.add_child(button)
	driving_buttons.append(button)


func _add_motorcycle_button(caption: String, action: String, offset: Vector2, button_size: Vector2) -> void:
	_add_driving_button(caption, action, offset, button_size)
	motorcycle_buttons.append(driving_buttons[driving_buttons.size() - 1])

func set_vehicle_kind(kind: String) -> void:
	vehicle_kind = kind.to_lower()
	for button in motorcycle_buttons:
		button.visible = driving_mode and vehicle_kind == "motorcycle"

func set_driving(value: bool) -> void:
	driving_mode = value
	for action in action_buttons:
		var button: Button = action_buttons[action]
		button.visible = not value or action == "interact"
	for button in driving_buttons:
		button.visible = value and (not motorcycle_buttons.has(button) or vehicle_kind == "motorcycle")
	if customization_button:
		customization_button.visible = not value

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
