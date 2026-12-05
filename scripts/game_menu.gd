extends CanvasLayer
class_name CityGameMenu

var world: Node
var shade: ColorRect
var main_panel: PanelContainer
var settings_panel: PanelContainer
var volume_slider: HSlider
var fps_option: OptionButton
var ui_scale_slider: HSlider
var is_open := false
var pause_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	_load_settings()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause_menu"):
		toggle_pause()

func toggle_pause() -> void:
	is_open = not is_open
	shade.visible = is_open
	settings_panel.visible = false
	main_panel.visible = true
	if pause_button:
		pause_button.visible = not is_open
	get_tree().paused = is_open

func _build_interface() -> void:
	shade = ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.04, 0.82)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.visible = false
	add_child(shade)
	main_panel = _make_panel(Vector2(460, 390))
	var main_box := VBoxContainer.new()
	main_box.add_theme_constant_override("separation", 14)
	main_panel.add_child(main_box)
	var heading := Label.new()
	heading.text = "CITY PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	main_box.add_child(heading)
	_add_button(main_box, "RESUME GAME", func(): toggle_pause())
	_add_button(main_box, "SETTINGS", func():
		main_panel.visible = false
		settings_panel.visible = true
	)
	_add_button(main_box, "SAVE GAME", func():
		if world and world.has_method("_save_game"):
			world.call("_save_game")
	)
	var hint := Label.new()
	hint.text = "Press ESC to resume"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_box.add_child(hint)
	settings_panel = _make_panel(Vector2(520, 470))
	settings_panel.visible = false
	pause_button = Button.new()
	pause_button.text = "Ⅱ"
	pause_button.tooltip_text = "Pause game"
	pause_button.custom_minimum_size = Vector2(64, 58)
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -82
	pause_button.offset_top = 18
	pause_button.offset_right = -18
	pause_button.offset_bottom = 76
	pause_button.pressed.connect(toggle_pause)
	add_child(pause_button)
	var settings_box := VBoxContainer.new()
	settings_box.add_theme_constant_override("separation", 12)
	settings_panel.add_child(settings_box)
	var settings_title := Label.new()
	settings_title.text = "GAME SETTINGS"
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_title.add_theme_font_size_override("font_size", 25)
	settings_box.add_child(settings_title)
	_add_setting_label(settings_box, "MASTER VOLUME")
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.value = 0.8
	volume_slider.value_changed.connect(_on_volume_changed)
	settings_box.add_child(volume_slider)
	_add_setting_label(settings_box, "FRAME RATE LIMIT")
	fps_option = OptionButton.new()
	for rate in [30, 45, 60, 90, 120]:
		fps_option.add_item(str(rate) + " FPS", rate)
	fps_option.item_selected.connect(_on_fps_selected)
	settings_box.add_child(fps_option)
	_add_setting_label(settings_box, "INTERFACE SIZE")
	ui_scale_slider = HSlider.new()
	ui_scale_slider.min_value = 0.85
	ui_scale_slider.max_value = 1.25
	ui_scale_slider.step = 0.05
	ui_scale_slider.value = 1.0
	ui_scale_slider.value_changed.connect(_on_ui_scale_changed)
	settings_box.add_child(ui_scale_slider)
	_add_button(settings_box, "BACK", func():
		settings_panel.visible = false
		main_panel.visible = true
	)

func _make_panel(panel_size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = panel_size
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.position = -panel_size * 0.5
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)
	return panel

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.105, 0.98)
	style.border_color = Color(0.12, 0.72, 0.88, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	return style

func _add_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 48
	button.pressed.connect(action)
	parent.add_child(button)

func _add_setting_label(parent: VBoxContainer, caption: String) -> void:
	var label := Label.new()
	label.text = caption
	parent.add_child(label)

func _on_volume_changed(value: float) -> void:
	var master := AudioServer.get_bus_index("Master")
	if master >= 0:
		AudioServer.set_bus_volume_db(master, linear_to_db(maxf(value, 0.0001)))
	_save_settings()

func _on_fps_selected(index: int) -> void:
	Engine.max_fps = int(fps_option.get_item_id(index))
	_save_settings()

func _on_ui_scale_changed(value: float) -> void:
	main_panel.scale = Vector2.ONE * value
	settings_panel.scale = Vector2.ONE * value
	_save_settings()

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", volume_slider.value if volume_slider else 0.8)
	config.set_value("video", "fps_limit", int(fps_option.get_item_id(fps_option.selected)) if fps_option else 60)
	config.set_value("interface", "scale", ui_scale_slider.value if ui_scale_slider else 1.0)
	config.save("user://game_settings.cfg")

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load("user://game_settings.cfg") != OK:
		return
	var volume := clampf(float(config.get_value("audio", "master_volume", 0.8)), 0.0, 1.0)
	var fps := int(config.get_value("video", "fps_limit", 60))
	var scale := clampf(float(config.get_value("interface", "scale", 1.0)), 0.85, 1.25)
	if volume_slider:
		volume_slider.value = volume
		_on_volume_changed(volume)
	if fps_option:
		var selected := fps_option.get_item_index(fps)
		if selected >= 0:
			fps_option.select(selected)
			Engine.max_fps = fps
	if ui_scale_slider:
		ui_scale_slider.value = scale
		main_panel.scale = Vector2.ONE * scale
		settings_panel.scale = Vector2.ONE * scale
