extends HBoxContainer

var buttons := {}

var count_labels := {}


func _ready() -> void:
	for d in GameState.DEFENSES:
		var slot := get_node_or_null(_slot_name(d["key"]))
		if slot == null:
			continue
		for child in slot.get_children():
			if child is Button:
				buttons[d["key"]] = child
				var k: String = d["key"]
				child.pressed.connect(func(): GameState.select(k))
				child.button_down.connect(func():
					GameState.select(k)
					GameState.dragging = true
				)
				break
		var label := slot.get_node_or_null("CostMargin/CostRow/CostLabel") as Label
		if label:
			count_labels[d["key"]] = label

		var coin := slot.get_node_or_null("CostMargin/CostRow/CoinIcon")
		if coin:
			coin.visible = false

	GameState.selection_changed.connect(_refresh)
	GameState.inventory_changed.connect(func(_k, _a): _refresh(GameState.selected_key))
	_refresh(GameState.selected_key)


func _slot_name(key: String) -> String:
	match key:
		"tower": return "BrazierSlot"
		"ballista": return "BallistaSlot"
		"frost": return "FrostSlot"
		"shrine": return "ShrineSlot"
		"cannon": return "MortarSlot"
	return ""


func _refresh(_key: String) -> void:
	for k in buttons:
		var amount: int = GameState.count(k)

		if count_labels.has(k):
			count_labels[k].text = "x%d" % amount

		buttons[k].disabled = amount <= 0

		if amount <= 0:
			buttons[k].modulate = Color(0.5, 0.5, 0.5, 0.7)
		elif k == GameState.selected_key:
			buttons[k].modulate = Color(1.4, 1.4, 1.4)
		else:
			buttons[k].modulate = Color(0.85, 0.85, 0.9)
