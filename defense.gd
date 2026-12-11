class_name Defense
extends Node2D

@export var cost: int = 50
@export var damage: int = 10
@export var fire_rate: float = 1.0
@export var attack_range: float = 300.0
@export var art_scene: PackedScene
@export var art_scale: float = 0.45
@export var projectile_scene: PackedScene
@export var max_health: int = 120
@export var bar_width: float = 50.0
@export var bar_y: float = -92.0

# A tower only shoots things walking on its own row.
@export var lane_tolerance: float = 60.0

# frost: 0.5 means the enemy walks at half speed for slow_time seconds
@export var slow_factor: float = 1.0
@export var slow_time: float = 0.0

# shrine: hit everything on the row, not just the one in front
@export var splash_lane: bool = false

var health: int
var bar: Node2D
var attacker: Node = null
var targets: Array = []
var cooldown: float = 0.0


func _ready() -> void:
	add_to_group("defenses")
	health = max_health

	if art_scene:
		var art: Node = art_scene.instantiate()
		art.scale = Vector2(art_scale, art_scale)
		add_child(art)

		var ap := _find_anim_player(art)
		if ap:
			ap.stop()

	var shape := CircleShape2D.new()
	shape.radius = attack_range
	var col := CollisionShape2D.new()
	col.shape = shape
	$RangeArea.add_child(col)

	$RangeArea.area_entered.connect(_on_area_entered)
	$RangeArea.area_exited.connect(_on_area_exited)

	bar = preload("res://health_bar.gd").new()
	bar.fill_color = Color(0.35, 0.8, 0.4)
	add_child(bar)
	bar.setup(float(max_health), bar_width, bar_y)


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found:
			return found
	return null


func is_free(by: Node) -> bool:
	if attacker == by:
		return true
	return attacker == null or not is_instance_valid(attacker)


func claim(by: Node) -> void:
	attacker = by


func release(by: Node) -> void:
	if attacker == by:
		attacker = null


func take_damage(amount: int) -> void:
	health -= amount
	if bar:
		bar.set_value(float(health))
	if health <= 0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemies"):
		targets.append(area)


func _on_area_exited(area: Area2D) -> void:
	targets.erase(area)


# enemies come from the right, so anything to my left has already
# walked past me and I must not turn round and shoot at it
func _is_shootable(t: Node2D) -> bool:
	if t.global_position.x < global_position.x:
		return false
	return abs(t.global_position.y - global_position.y) <= lane_tolerance


# among the ones still in front of me, take the nearest to the castle
func _pick_target() -> Node2D:
	var best: Node2D = null
	for t in targets:
		if not _is_shootable(t):
			continue
		if best == null or t.global_position.x < best.global_position.x:
			best = t
	return best


func _process(delta: float) -> void:
	targets = targets.filter(func(t): return is_instance_valid(t))

	cooldown -= delta
	if cooldown > 0.0:
		return

	var t := _pick_target()
	if t == null:
		return

	fire(t)
	cooldown = 1.0 / fire_rate


func fire(t: Node2D) -> void:
	if projectile_scene == null:
		_strike(t)
		return

	var p := projectile_scene.instantiate()
	get_parent().add_child(p)
	p.global_position = global_position + Vector2(30, -10)
	p.damage = damage
	p.target = t
	p.slow_factor = slow_factor
	p.slow_time = slow_time
	p.splash_lane = splash_lane
	p.lane_tolerance = lane_tolerance


# used only by towers with no projectile scene
func _strike(t: Node2D) -> void:
	t.take_damage(damage)
	if slow_time > 0.0 and t.has_method("apply_slow"):
		t.apply_slow(slow_factor, slow_time)
