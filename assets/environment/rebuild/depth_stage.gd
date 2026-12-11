extends Node2D

## Cap the full extent between opposite pointer positions at three pixels.
const MAX_CENTER_TRAVEL := 1.5

@export_range(0.1, 30.0, 0.1) var follow_rate := 5.2

class Layer:
	var rest_position: Vector2
	var travel: Vector2

var _layers: Dictionary[Node2D, Layer] = {}
var _pointer_offset := Vector2.ZERO
var _pointer_velocity := Vector2.ZERO
var _display_scale := Vector2.ONE


func _process(delta: float) -> void:
	var viewport := get_viewport()
	var bounds := viewport.get_visible_rect()
	var mouse := viewport.get_mouse_position()
	var target := Vector2.ZERO
	if bounds.has_point(mouse):
		target = (mouse - bounds.get_center()) / (bounds.size * 0.5)
	# Integrate a critically damped response without resetting velocity when the cursor changes direction.
	var distance := _pointer_offset - target
	var rate := _pointer_velocity + distance * follow_rate
	var damping := exp(-follow_rate * delta)
	_pointer_velocity = (_pointer_velocity - rate * follow_rate * delta) * damping
	_set_offset(target + (distance + rate * delta) * damping)


## Only register layers intended to move. Travel is measured from the center.
func register_layer(layer: Node2D, travel: Vector2) -> void:
	if not is_instance_valid(layer) or layer.get_parent() != self:
		push_error("Parallax layers must be direct Node2D children of the depth stage.")
		return
	var binding: Layer = _layers.get(layer)
	if binding == null:
		binding = Layer.new()
		binding.rest_position = layer.position
		_layers[layer] = binding
	binding.travel = travel.limit_length(MAX_CENTER_TRAVEL)
	_apply_layer(layer, binding)


func _set_offset(pointer: Vector2) -> void:
	var bounded := pointer.clamp(-Vector2.ONE, Vector2.ONE)
	# A larger window must respect the same visible travel limit.
	var display_scale := get_screen_transform().get_scale().abs().max(Vector2.ONE)
	if _pointer_offset == bounded and _display_scale == display_scale:
		return
	_pointer_offset = bounded
	_display_scale = display_scale
	for layer in _layers.keys():
		if is_instance_valid(layer) and layer.get_parent() == self:
			_apply_layer(layer, _layers[layer])
		else:
			_layers.erase(layer)


func _apply_layer(layer: Node2D, binding: Layer) -> void:
	layer.position = binding.rest_position - _pointer_offset * binding.travel / _display_scale
