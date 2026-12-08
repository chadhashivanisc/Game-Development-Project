extends CanvasLayer

signal restart_pressed
signal menu_pressed

var dim: ColorRect
var panel: PanelContainer
var pause_button: Button
var paused: bool = false
var _available := false


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	set_available(false)


func set_available(available: bool) -> void:
	_available = available
	if not _available and paused:
		paused = false
		get_tree().paused = false
	_update_visibility()


func _unhandled_input(event: InputEvent) -> void:
	if not _available:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
			_toggle()
			get_viewport().set_input_as_handled()


func _toggle() -> void:
	if not _available or (not paused and get_tree().paused):
		return
	paused = not paused
	get_tree().paused = paused
	_update_visibility()


# main.gd listens to these and reloads the scene
func _on_restart() -> void:
	set_available(false)
	restart_pressed.emit()


func _on_menu() -> void:
	set_available(false)
	menu_pressed.emit()


func _update_visibility() -> void:
	dim.visible = _available and paused
	pause_button.visible = _available and not paused


func _build() -> void:
	pause_button = Button.new()
	pause_button.text = "II"
	pause_button.tooltip_text = "Pause  (Esc)"
	pause_button.anchor_left = 1.0
	pause_button.anchor_right = 1.0
	pause_button.offset_left = -88
	pause_button.offset_top = 20
	pause_button.offset_right = -20
	pause_button.offset_bottom = 88
	pause_button.add_theme_font_size_override("font_size", 26)
	pause_button.add_theme_color_override("font_color", Color(1, 0.78, 0.35))
	pause_button.add_theme_stylebox_override("normal",
		_box(Color(0.08, 0.09, 0.15, 0.85), Color(0.62, 0.48, 0.22)))
	pause_button.add_theme_stylebox_override("hover",
		_box(Color(0.16, 0.19, 0.29, 0.95), Color(1, 0.78, 0.35)))
	pause_button.add_theme_stylebox_override("pressed",
		_box(Color(0.05, 0.06, 0.10, 0.95), Color(1, 0.78, 0.35)))
	pause_button.pressed.connect(_toggle)
	add_child(pause_button)

	dim = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.anchor_right = 1.0
	dim.anchor_bottom = 1.0
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	panel = PanelContainer.new()
	dim.add_child(panel)

	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220
	panel.offset_top = -200
	panel.offset_right = 220
	panel.offset_bottom = 200
	panel.add_theme_stylebox_override("panel",
		_box(Color(0.055, 0.065, 0.11, 0.98), Color(0.62, 0.48, 0.22), 4, 14))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 26)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(v)

	var title := Label.new()
	title.text = "PAUSED"
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color(1, 0.78, 0.35))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)

	var hint := Label.new()
	hint.text = "Press Esc to carry on"
	hint.add_theme_font_size_override("font_size", 19)
	hint.add_theme_color_override("font_color", Color(0.60, 0.65, 0.78))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(hint)

	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 14)
	v.add_child(buttons)

	var resume := _menu_button("Resume")
	resume.pressed.connect(_toggle)
	buttons.add_child(resume)

	var restart := _menu_button("Restart")
	restart.pressed.connect(_on_restart)
	buttons.add_child(restart)

	var menu := _menu_button("Main Menu")
	menu.pressed.connect(_on_menu)
	buttons.add_child(menu)


func _menu_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(240, 64)
	b.add_theme_font_size_override("font_size", 24)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_color_override("font_color", Color(1, 0.78, 0.35))
	b.add_theme_color_override("font_hover_color", Color(1, 0.90, 0.60))
	b.add_theme_stylebox_override("normal",
		_box(Color(0.10, 0.12, 0.19, 1.0), Color(1, 0.78, 0.35), 3, 8))
	b.add_theme_stylebox_override("hover",
		_box(Color(0.19, 0.16, 0.08, 1.0), Color(1, 0.88, 0.55), 3, 8))
	b.add_theme_stylebox_override("pressed",
		_box(Color(0.08, 0.09, 0.15, 1.0), Color(1, 0.88, 0.55), 3, 8))
	return b


func _box(bg: Color, border: Color, width: int = 2, radius: int = 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	return s
