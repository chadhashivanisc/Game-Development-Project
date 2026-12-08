extends CanvasLayer

signal closed

@onready var skip_button: Button = %SkipButton
@onready var gold_label: Label = %GoldText
@onready var options: Array = [%Option1, %Option2, %Option3]

# Where the offer options are saved, used when making a comparisson bewteen
# item that is not on the shop anymore.
var offers: Array = []

# Hides the shop as soon as the game starts
func _ready() -> void:
	layer = 30
	visible = false
	skip_button.pressed.connect(close)
	for i in options.size():
		var button := options[i].get_node("Button") as Button
		var index: int = i
		button.pressed.connect(func(): _on_buy(index))
	GameState.gold_changed.connect(func(_g): _refresh())


# Function called when a shop is ready to be oppened
func open() -> void:
	_roll_offers()
	_refresh()
	visible = true
	GameState.set_removing(false)


# Function called when the shop is closed
func close() -> void:
	visible = false
	closed.emit()
	

# Creates a random list of towers to buy
func _roll_offers() -> void:
	var pool: Array = GameState.DEFENSES.duplicate()
	pool.shuffle()
	offers.clear()
	for i in options.size():
		offers.append(pool[i]["key"])
		
func _refresh() -> void:
	if offers.size() != options.size():
		return

	gold_label.text = "Gold: %d" % GameState.gold

	for i in options.size():
		var button := options[i].get_node("Button") as Button
		var name_label := options[i].get_node("Name") as Label
		var price_label := options[i].get_node("Price") as Label
		var key: String = offers[i]

		if key == "":
			name_label.text = "SOLD"
			price_label.text = ""
			button.disabled = true
			button.modulate = Color(0.4, 0.4, 0.4)
			continue

		var d: Dictionary = GameState.info(key)
		button.icon = load(d["icon"])
		name_label.text = d["name"]
		price_label.text = str(d["cost"])

		var affordable: bool = GameState.can_afford(d["cost"])
		button.disabled = not affordable
		button.modulate = Color(1, 1, 1) if affordable else Color(0.6, 0.6, 0.6)


func _on_buy(i: int) -> void:
	var key: String = offers[i]
	if key == "":
		return

	var d: Dictionary = GameState.info(key)
	if not GameState.spend(d["cost"]):
		return

	GameState.add_tower(key)
	offers[i] = ""
	_refresh()
