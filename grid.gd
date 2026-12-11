extends Node2D

const ROW_Y := [410, 520, 654, 808]
const ROW_W := [150, 158, 170]
const CENTRE_X := 726
const COLS := 6

var occupied: Dictionary = {}
var hover: Polygon2D
var ghost: Sprite2D


func _ready() -> void:
	position = Vector2.ZERO
	hover = Polygon2D.new()
	hover.color = Color(1, 0.85, 0.4, 0.25)
	hover.visible = false
	hover.z_index = 150
	add_child(hover)

	ghost = Sprite2D.new()
	ghost.modulate = Color(1, 1, 1, 0.6)
	ghost.scale = Vector2(0.6, 0.6)
	ghost.z_index = 10
	ghost.visible = false
	add_child(ghost)

	GameState.selection_changed.connect(_on_selection_changed)
	_on_selection_changed(GameState.selected_key)


func _on_selection_changed(key: String) -> void:
	var d: Dictionary = GameState.info(key)
	if not d.is_empty():
		ghost.texture = load(d["icon"])

func row_left(row: int) -> float:
	return CENTRE_X - 3.0 * ROW_W[row]


func cell_from_position(pos: Vector2) -> Vector2i:
	var row := -1
	for r in range(3):
		if pos.y >= ROW_Y[r] and pos.y < ROW_Y[r + 1]:
			row = r
			break
	if row < 0:
		return Vector2i(-1, -1)
	var col := int(floor((pos.x - row_left(row)) / ROW_W[row]))
	return Vector2i(col, row)


func is_valid_cell(cell: Vector2i) -> bool:
	return cell.y >= 0 and cell.y < 3 and cell.x >= 0 and cell.x < COLS


func cell_rect(cell: Vector2i) -> Rect2:
	var w: float = ROW_W[cell.y]
	var x := row_left(cell.y) + cell.x * w
	var y: float = ROW_Y[cell.y]
	var h: float = ROW_Y[cell.y + 1] - y
	return Rect2(x, y, w, h)


func cell_center(cell: Vector2i) -> Vector2:
	var r := cell_rect(cell)
	return r.position + r.size / 2.0


func _process(_delta: float) -> void:
	for key in occupied.keys():
		if not is_instance_valid(occupied[key]):
			occupied.erase(key)

	var cell := cell_from_position(get_viewport().get_mouse_position())

	ghost.visible = GameState.dragging
	if GameState.dragging:
		ghost.global_position = get_viewport().get_mouse_position()

	var show_hover: bool
	if GameState.removing:
		show_hover = is_valid_cell(cell) and occupied.has(cell)
		hover.color = Color(1, 0.2, 0.2, 0.35)
	else:
		show_hover = is_valid_cell(cell) and not occupied.has(cell) \
				and GameState.count(GameState.selected_key) > 0
		hover.color = Color(1, 0.85, 0.4, 0.25)

	if not show_hover:
		hover.visible = false
		return

	var r := cell_rect(cell)
	hover.polygon = PackedVector2Array([
		r.position,
		r.position + Vector2(r.size.x, 0),
		r.position + r.size,
		r.position + Vector2(0, r.size.y)
	])
	hover.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if GameState.removing:
		if event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton \
				and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT):
			GameState.set_removing(false)
			return

	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := cell_from_position(event.position)
		if not is_valid_cell(cell):
			return

		if GameState.removing:
			if occupied.has(cell):
				remove_defense(cell)
			return

		if occupied.has(cell):
			return
		place_defense(cell)

func _input(event: InputEvent) -> void:
	if not GameState.dragging:
		return

	if event is InputEventMouseButton and not event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		GameState.dragging = false
		var cell := cell_from_position(event.position)
		if is_valid_cell(cell) and not occupied.has(cell):
			place_defense(cell)

func place_defense(cell: Vector2i) -> void:
	var key: String = GameState.selected_key
	var d: Dictionary = GameState.info(key)
	if d.is_empty():
		return

	if GameState.count(key) <= 0:
		print("No ", d["name"], " left")
		return

	var scene := load(d["scene"]) as PackedScene
	if scene == null:
		return

	GameState.use_tower(key)

	var node := scene.instantiate()
	add_child(node)
	var r := cell_rect(cell)
	node.global_position = r.position + Vector2(r.size.x / 2.0, r.size.y * 0.55)
	node.z_index = 100
	occupied[cell] = node
	
func remove_defense(cell: Vector2i) -> void:
	var node: Node = occupied[cell]
	occupied.erase(cell)
	if is_instance_valid(node):
		node.queue_free()
	GameState.set_removing(false)
