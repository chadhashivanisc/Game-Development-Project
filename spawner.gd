extends Node2D

signal wave_started(wave_number)
signal wave_cleared(wave_number)
signal all_waves_done

@export var lane_ys: Array[int] = [465, 587, 731]
@export var spawn_x: float = 1500.0

var enemy_scenes := {
	"thrall": preload("res://enemy.tscn"),
	"hound": preload("res://enemy_hound.tscn"),
	"crawler": preload("res://enemy_crawler.tscn"),
	"penitent": preload("res://enemy_penitent.tscn"),
	"wraith": preload("res://enemy_wraith.tscn"),
	"boss": preload("res://enemy_boss.tscn"),
}

# One new enemy type joins every wave.
# wave 1 thrall, 2 hound, 3 crawler, 4 penitent, 5 wraith and the boss.
var waves: Array = [
	[ {"type": "thrall", "count": 2, "gap": 2.2} ],

	[ {"type": "thrall", "count": 3, "gap": 1.8},
	  {"type": "hound",  "count": 3, "gap": 1.5} ],

	[ {"type": "thrall",  "count": 3, "gap": 1.6},
	  {"type": "hound",   "count": 4, "gap": 1.3},
	  {"type": "crawler", "count": 4, "gap": 1.4} ],

	[ {"type": "hound",    "count": 5, "gap": 1.2},
	  {"type": "crawler",  "count": 5, "gap": 1.2},
	  {"type": "penitent", "count": 4, "gap": 1.9} ],

	[ {"type": "thrall",   "count": 5, "gap": 1.1},
	  {"type": "crawler",  "count": 6, "gap": 1.0},
	  {"type": "hound",    "count": 6, "gap": 1.0},
	  {"type": "wraith",   "count": 4, "gap": 1.4},
	  {"type": "penitent", "count": 5, "gap": 1.5},
	  {"type": "boss",     "count": 1, "gap": 2.0} ],
]

# How much tougher the same enemy is in each wave.
# wave 1 is the plain stats, wave 5 is more than twice as hard to kill.
var health_scale: Array[float] = [1.0, 1.25, 1.6, 2.1, 2.9]
var damage_scale: Array[float] = [1.0, 1.1, 1.3, 1.6, 2.0]

var current_wave: int = -1
var queue: Array = []          # flattened list of scenes still to spawn
var gaps: Array = []           # matching delay before each one
var spawning: bool = false
var wave_active: bool = false
var spawn_timer: float = 0.0
var last_lane: int = -1


func start_wave() -> void:
	if wave_active:
		print("Wave already running")
		return

	current_wave += 1
	if current_wave >= waves.size():
		all_waves_done.emit()
		print("ALL WAVES DONE")
		return

	queue.clear()
	gaps.clear()

	for group in waves[current_wave]:
		var scene: PackedScene = enemy_scenes[group["type"]]
		for i in range(group["count"]):
			queue.append(scene)
			gaps.append(group["gap"])

	spawn_timer = 0.0
	spawning = true
	wave_active = true

	wave_started.emit(current_wave + 1)
	print("--- WAVE ", current_wave + 1, " START (", queue.size(), " enemies, health x",
		health_scale[current_wave], ") ---")


func _process(delta: float) -> void:
	if spawning:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			spawn_next()

	if wave_active and not spawning:
		if get_tree().get_nodes_in_group("enemies").is_empty():
			wave_active = false
			wave_cleared.emit(current_wave + 1)
			print("--- WAVE ", current_wave + 1, " CLEARED ---")


func spawn_next() -> void:
	if queue.is_empty():
		spawning = false
		return

	var scene: PackedScene = queue.pop_front()
	spawn_timer = gaps.pop_front()

	# don't use the same lane twice in a row
	var lane := randi() % lane_ys.size()
	if lane == last_lane and lane_ys.size() > 1:
		lane = (lane + 1 + (randi() % (lane_ys.size() - 1))) % lane_ys.size()
	last_lane = lane

	var e := scene.instantiate()

	# Scale regular enemies before _ready. The boss is already tuned for the final wave.
	if scene != enemy_scenes["boss"]:
		var hs: float = health_scale[min(current_wave, health_scale.size() - 1)]
		var ds: float = damage_scale[min(current_wave, damage_scale.size() - 1)]
		e.max_health = int(round(float(e.max_health) * hs))
		e.attack_damage = int(round(float(e.attack_damage) * ds))
		e.gold_reward = int(round(float(e.gold_reward) * (1.0 + 0.15 * current_wave)))

	get_parent().add_child(e)
	e.global_position = Vector2(
		 spawn_x + randf_range(0.0, 140.0),
		lane_ys[lane]
	)
