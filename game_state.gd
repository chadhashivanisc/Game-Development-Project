extends Node

const DEFENSES := [
	{"key": "tower",    "name": "Brazier",  "cost": 50,
	 "scene": "res://tower.tscn",
	 "icon": "res://assets/structures/ember_brazier/ember_brazier.png"},
	{"key": "ballista", "name": "Ballista", "cost": 150,
	 "scene": "res://ballista.tscn",
	 "icon": "res://assets/structures/thorn_ballista/thorn_ballista.png"},
	{"key": "frost",    "name": "Frost",    "cost": 200,
	 "scene": "res://frost_tower.tscn",
	 "icon": "res://assets/structures/frost_reliquary/frost_reliquary.png"},
	{"key": "shrine",   "name": "Shrine",   "cost": 250,
	 "scene": "res://shrine.tscn",
	 "icon": "res://assets/structures/soul_lantern_shrine/soul_lantern_shrine.png"},
	{"key": "cannon",   "name": "Mortar",   "cost": 120,
	 "scene": "res://cannon.tscn",
	 "icon": "res://assets/structures/rune_mortar/rune_mortar.png"},
]

const STARTING_TOWERS := {"tower": 3}

var gold: int = 300
var selected_key: String = "tower"
var dragging: bool = false
var removing: bool = false
var inventory: Dictionary = {}
signal inventory_changed(key, amount)

signal gold_changed(new_gold)
signal selection_changed(key)
signal remove_mode_changed(on)


func info(key: String) -> Dictionary:
	for d in DEFENSES:
		if d["key"] == key:
			return d
	return {}


# used when the game restarts, this node is not reloaded with the scene
@onready var start_gold: int = gold
var skip_menu: bool = false


func reset() -> void:
	set_removing(false)
	gold = start_gold
	selected_key = "tower"
	gold_changed.emit(gold)
	selection_changed.emit(selected_key)
	inventory = STARTING_TOWERS.duplicate()
	dragging = false


func can_afford(cost: int) -> bool:
	return gold >= cost


func spend(cost: int) -> bool:
	if not can_afford(cost):
		return false
	gold -= cost
	gold_changed.emit(gold)
	return true


func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)


func select(key: String) -> void:
	set_removing(false)
	selected_key = key
	selection_changed.emit(key)
	
func set_removing(on: bool) -> void:
	if removing == on:
		return
	removing = on
	remove_mode_changed.emit(on)
	

func _ready() -> void:
	inventory = STARTING_TOWERS.duplicate()
	

func count(key: String) -> int:
	return inventory.get(key, 0)


func add_tower(key: String, amount: int = 1) -> void:
	inventory[key] = count(key) + amount
	inventory_changed.emit(key, inventory[key])


func use_tower(key: String) -> bool:
	if count(key) <= 0:
		return false
	inventory[key] -= 1
	inventory_changed.emit(key, inventory[key])
	return true
