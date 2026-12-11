extends Node2D

@export var speed: float = 700.0
@export var art_scene: PackedScene
@export var impact_scene: PackedScene

var damage: int = 10
var target: Node2D = null

# handed over by the tower that fired this
var slow_factor: float = 1.0
var slow_time: float = 0.0
var splash_lane: bool = false
var lane_tolerance: float = 60.0


func _ready() -> void:
	if art_scene:
		add_child(art_scene.instantiate())


func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return

	var to_target: Vector2 = target.global_position - global_position

	if to_target.length() < 24.0:
		hit()
		return

	global_position += to_target.normalized() * speed * delta


func hit() -> void:
	if is_instance_valid(target):
		if splash_lane:
			# everything walking on the same row takes it
			var row: float = target.global_position.y
			for e in get_tree().get_nodes_in_group("enemies"):
				if not is_instance_valid(e):
					continue
				var en: Node2D = e
				if abs(en.global_position.y - row) <= lane_tolerance:
					_land(en)
		else:
			_land(target)

	if impact_scene:
		var fx := impact_scene.instantiate()
		get_parent().add_child(fx)
		fx.global_position = global_position
		get_tree().create_timer(0.6).timeout.connect(fx.queue_free)

	queue_free()


func _land(e: Node) -> void:
	if e.has_method("take_damage"):
		e.take_damage(damage)
	if slow_time > 0.0 and e.has_method("apply_slow"):
		e.apply_slow(slow_factor, slow_time)
