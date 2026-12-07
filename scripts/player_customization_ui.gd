extends CanvasLayer
class_name CityPlayerCustomizationUI

signal preset_requested(preset_name: String)
signal colors_requested(colors: Dictionary)

var root_control: Control
var panel: PanelContainer
var color_buttons: Dictionary = {}
var syncing_colors := false
var part_names := {
	"jacket": "JACKET",
	"shirt": "SHIRT",
	"pants": "PANTS",
	"skin": "SKIN",
	"hair": "HAIR",
	"eyes": "EYES",
	"footwear": "FOOTWEAR",
	"belt": "BELT"
}

func _ready() -> void:
	layer = 30
	_build_panel()
	visible = false

func _build_panel() -> void:
	root_control = Control.new()
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_control.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root_control)

	panel = PanelContainer.new()
	panel.name = "CustomizationPanel"
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -310.0
	panel.offset_top = -225.0
	panel.offset_right = 310.0
	panel.offset_bottom = 225.0
	root_control.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	var heading := Label.new()
	heading.text = "CHARACTER CUSTOMIZATION"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)

	var subtitle := Label.new()
	subtitle.text = "Choose a preset or customize clothing, skin and details"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)

	var preset_row := HBoxContainer.new()
	preset_row.alignment = BoxContainer.ALIGNMENT_CENTER
	preset_row.add_theme_constant_override("separation", 6)
	layout.add_child(preset_row)
	for preset in ["street", "urban", "stealth", "coastal", "royal"]:
		var preset_button := Button.new()
		preset_button.text = preset.capitalize()
		preset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preset_button.pressed.connect(_select_preset.bind(preset))
		preset_row.add_child(preset_button)

	var separator := HSeparator.new()
	layout.add_child(separator)

	var colour_grid := GridContainer.new()
	colour_grid.columns = 4
	colour_grid.add_theme_constant_override("h_separation", 12)
	colour_grid.add_theme_constant_override("v_separation", 8)
	layout.add_child(colour_grid)
	for part in part_names:
		var column := VBoxContainer.new()
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		colour_grid.add_child(column)
		var part_label := Label.new()
		part_label.text = part_names[part]
		part_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(part_label)
		var picker := ColorPickerButton.new()
		picker.custom_minimum_size = Vector2(56, 56)
		picker.color_changed.connect(_on_colour_changed.bind(part))
		column.add_child(picker)
		color_buttons[part] = picker

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(footer)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.custom_minimum_size = Vector2(150, 42)
	close_button.pressed.connect(hide_panel)
	footer.add_child(close_button)

func show_panel(appearance: Dictionary) -> void:
	_sync_colours(appearance)
	visible = true

func hide_panel() -> void:
	visible = false

func _sync_colours(appearance: Dictionary) -> void:
	syncing_colors = true
	for part in color_buttons:
		if appearance.has(part) and appearance[part] is Color:
			(color_buttons[part] as ColorPickerButton).color = appearance[part]
	syncing_colors = false

func _select_preset(preset_name: String) -> void:
	preset_requested.emit(preset_name)
	hide_panel()

func _on_colour_changed(value: Color, part: String) -> void:
	if syncing_colors:
		return
	colors_requested.emit({part: value})
