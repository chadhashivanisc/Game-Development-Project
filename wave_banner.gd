extends Label

var caption: Label


func _ready() -> void:
	# fill the whole screen so a big number cannot be clipped
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	clip_text = false
	autowrap_mode = TextServer.AUTOWRAP_OFF
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# big, heavy, translucent
	add_theme_font_size_override("font_size", 220)
	add_theme_color_override("font_color", Color(1, 0.82, 0.42))

	# a thick dark outline is what makes it read as bold
	add_theme_constant_override("outline_size", 26)
	add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.06, 0.9))

	add_theme_constant_override("shadow_offset_x", 0)
	add_theme_constant_override("shadow_offset_y", 12)
	add_theme_constant_override("shadow_outline_size", 20)
	add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))

	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	# the small spaced word sitting above the number
	caption = Label.new()
	caption.text = "W A V E"
	caption.add_theme_font_size_override("font_size", 48)
	caption.add_theme_color_override("font_color", Color(0.80, 0.86, 0.98))
	caption.add_theme_constant_override("outline_size", 12)
	caption.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.06, 0.9))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.anchor_right = 1.0
	caption.offset_top = 300
	caption.offset_bottom = 364
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caption)


func flash(wave_number: int) -> void:
	text = str(wave_number)
	visible = true
	modulate = Color(1, 1, 1, 0.0)

	pivot_offset = size / 2.0
	scale = Vector2(1.35, 1.35)

	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "modulate:a", 0.92, 0.30)
	t.tween_property(self, "scale", Vector2(1.0, 1.0), 0.55) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	t.set_parallel(false)
	t.tween_interval(0.85)

	t.set_parallel(true)
	t.tween_property(self, "modulate:a", 0.0, 0.45)
	t.tween_property(self, "scale", Vector2(1.12, 1.12), 0.45) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	t.set_parallel(false)
	t.tween_callback(func(): visible = false)
