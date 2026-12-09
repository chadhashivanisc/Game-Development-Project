extends HBoxContainer

var buttons := {}

var count_labels := {}

var trash_button: Button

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
	trash_button = get_node_or_null("RemoveArea/RemoveButton") as Button
	if trash_button:
		trash_button.pressed.connect(func(): GameState.set_removing(not GameState.removing))
	GameState.selection_changed.connect(_refresh)
	GameState.inventory_changed.connect(func(_k, _a): _refresh(GameState.selected_key))
	GameState.remove_mode_changed.connect(func(_on): _refresh(GameState.selected_key))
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
			# still readable, so the player can see what exists to buy
			buttons[k].modulate = Color(0.75, 0.75, 0.8, 1.0)
		elif k == GameState.selected_key and not GameState.removing:
			buttons[k].modulate = Color(1.4, 1.4, 1.4)
		else:
			buttons[k].modulate = Color(0.85, 0.85, 0.9)
		if trash_button:
			trash_button.modulate = Color(1.6, 0.5, 0.5) if GameState.removing else Color(0.85, 0.85, 0.9)
