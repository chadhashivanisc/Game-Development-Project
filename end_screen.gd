extends CanvasLayer

signal restart_pressed
signal menu_pressed

const WIN_COLOR := Color(1, 0.78039217, 0.34901962)
const LOSE_COLOR := Color(0.93, 0.42, 0.32)
const HEART := preload("res://assets/icon_heart.png")

@onready var dim: ColorRect = $Dim
@onready var panel: Control = $Dim/Panel
@onready var title: Label = $Dim/Panel/Margin/VBox/Title
@onready var subtitle: Label = $Dim/Panel/Margin/VBox/Subtitle
@onready var hearts: HBoxContainer = $Dim/Panel/Margin/VBox/Hearts
@onready var restart_button: Button = $Dim/Panel/Margin/VBox/Buttons/RestartButton
@onready var menu_button: Button = $Dim/Panel/Margin/VBox/Buttons/MenuButton


func _ready() -> void:
	layer = 50
	# keeps working while the game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	restart_button.pressed.connect(func(): restart_pressed.emit())
	menu_button.pressed.connect(func(): menu_pressed.emit())


func open(won: bool, wave: int, total_waves: int, lives: int, max_lives: int) -> void:
	if won:
		title.text = "THE CASTLE STANDS"
		title.add_theme_color_override("font_color", WIN_COLOR)
		subtitle.text = "Dawn breaks over the battlefield.\nAll %d waves defeated." % total_waves
	else:
		title.text = "THE CASTLE HAS FALLEN"
		title.add_theme_color_override("font_color", LOSE_COLOR)
		subtitle.text = "The night was too long.\nYou reached wave %d of %d." % [wave, total_waves]

	_show_hearts(lives, max_lives)

	visible = true
	dim.modulate.a = 0.0
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2(0.85, 0.85)

	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(dim, "modulate:a", 1.0, 0.35)
	t.tween_property(panel, "scale", Vector2(1.0, 1.0), 0.45) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _show_hearts(lives: int, max_lives: int) -> void:
	for child in hearts.get_children():
		child.queue_free()

	for i in range(max_lives):
		var h := TextureRect.new()
		h.texture = HEART
		h.custom_minimum_size = Vector2(44, 44)
		h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		# lost lives are shown as dark hearts
		if i >= lives:
			h.modulate = Color(0.25, 0.25, 0.32, 0.7)
		hearts.add_child(h)
