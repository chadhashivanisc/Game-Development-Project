extends Node2D

@onready var spawner := $spawner
@onready var castle := $castle
@onready var banner := $UI/WaveBanner
@onready var start_menu := $StartMenu
@onready var shop := $ShopCanvas
@onready var end_screen := $EndScreen

var current_wave: int = 0
var finished: bool = false


func _ready() -> void:
	Pause.set_available(false)
	spawner.wave_cleared.connect(_on_wave_cleared)
	castle.game_over.connect(_on_game_over)
	start_menu.started.connect(_begin)
	end_screen.restart_pressed.connect(_restart.bind(true))
	end_screen.menu_pressed.connect(_restart.bind(false))
	Pause.restart_pressed.connect(_restart.bind(true))
	Pause.menu_pressed.connect(_restart.bind(false))

	# "Play again" reloads the scene and jumps straight into wave 1
	if GameState.skip_menu:
		GameState.skip_menu = false
		start_menu.visible = false
		_begin()
	else:
		Music.play_menu()



func _begin() -> void:
	Pause.set_available(true)
	Music.play_battle(1)
	await get_tree().create_timer(0.6, false).timeout
	_next_wave()


func _next_wave() -> void:
	if finished:
		return
	current_wave += 1
	Music.play_battle(current_wave)
	banner.flash(current_wave)
	Sound.play("wave")
	await get_tree().create_timer(1.6, false).timeout
	if finished:
		return
	spawner.start_wave()


func _on_wave_cleared(wave_number: int) -> void:
	if finished:
		return
	# later waves pay more so you can keep up with them
	GameState.add_gold(60 + 20 * wave_number)
	print("Wave ", wave_number, " cleared")

	if wave_number >= spawner.waves.size():
		_win()
		return

	await get_tree().create_timer(5.0, false).timeout
	_next_wave()

	shop.open()
	await shop.closed
	_next_wave()

func _win() -> void:
	finished = true
	await get_tree().create_timer(1.0, false).timeout
	_end_game(true)


func _on_game_over() -> void:
	if finished:
		return
	finished = true
	_end_game(false)


func _end_game(won: bool) -> void:
	# freezes enemies, towers and the spawner, only the end screen keeps running
	Pause.set_available(false)
	get_tree().paused = true
	Music.fade_out()
	Sound.play("victory" if won else "defeat")
	end_screen.open(won, current_wave, spawner.waves.size(), castle.lives, castle.max_lives)


func _restart(skip_menu: bool) -> void:
	GameState.reset()
	GameState.skip_menu = skip_menu
	get_tree().paused = false
	get_tree().reload_current_scene()
