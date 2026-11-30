extends "res://assets/environment/rebuild/depth_stage.gd"

const CLEAN_PLATE = preload("res://assets/environment/rebuild/art/scenery/clean_plate.png")
const SKY_PLATE = preload("res://assets/environment/rebuild/art/scenery/sky_underpaint.png")
const GARDEN_PATCH = preload("res://assets/environment/rebuild/art/scenery/garden_patch.png")
const STATUE_REDRAW := preload("res://assets/environment/rebuild/art/scenery/statue_redraw.png")
const LIGHT_RECEIVERS = preload("res://assets/environment/rebuild/art/lighting/light_receivers.png")
const MATTE = preload("res://assets/environment/rebuild/painted_layer.gdshader")
const PropsRig = preload("res://assets/environment/rebuild/props_rig.gd")
const ART_SIZE := Vector2(1536.0, 1024.0)
const WALL_LIGHT := 1
const PAVING_LIGHT := 2
const GARDEN_LIGHT := 4

# Trace the occluding stone and riverbank silhouettes in the registered painting.
const MASONRY := [
	Vector2(0, 43), Vector2(91, 47), Vector2(94, 167), Vector2(156, 153),
	Vector2(200, 208), Vector2(258, 190), Vector2(330, 149), Vector2(386, 140),
	Vector2(462, 189), Vector2(487, 140), Vector2(542, 147), Vector2(595, 265),
	Vector2(655, 332), Vector2(770, 309), Vector2(895, 344), Vector2(1055, 363),
	Vector2(1130, 376), Vector2(1207, 294), Vector2(1240, 181), Vector2(1280, 147),
	Vector2(1316, 148), Vector2(1360, 247), Vector2(1445, 221), Vector2(1536, 217),
]
const VISTA := [
	Vector2(0, 182), Vector2(236, 168), Vector2(348, 96), Vector2(428, 61),
	Vector2(488, 110), Vector2(539, 76), Vector2(603, 38), Vector2(648, 66),
	Vector2(712, 46), Vector2(742, 16), Vector2(802, 25), Vector2(835, 0),
	Vector2(913, 0), Vector2(931, 84), Vector2(997, 84), Vector2(1044, 123),
	Vector2(1140, 166), Vector2(1175, 111), Vector2(1230, 44), Vector2(1295, 92),
	Vector2(1400, 64), Vector2(1536, 119),
]
const BRANCHES := [
	Vector2(0, 72), Vector2(65, 70), Vector2(111, 169), Vector2(190, 129),
	Vector2(267, 84), Vector2(360, 69), Vector2(453, 23), Vector2(581, 32),
	Vector2(688, 5), Vector2(1090, 2), Vector2(1199, 82), Vector2(1328, 85),
	Vector2(1415, 98), Vector2(1496, 175), Vector2(1536, 220),
]
const GARDEN := [
	Vector2(0, 842), Vector2(164, 843), Vector2(233, 830), Vector2(438, 830),
	Vector2(701, 827), Vector2(1010, 838), Vector2(1264, 825), Vector2(1536, 808),
]


func _ready() -> void:
	_make_plane(&"Sky", SKY_PLATE)
	var vista := _make_plane(&"DistantRuins", CLEAN_PLATE, 1.025, VISTA, 1, 20.0)
	var terrain := _make_plane(&"StoneAndBattlefield", CLEAN_PLATE, 1.0, MASONRY, 0, 9.0)
	var canopy := _make_plane(&"Canopy", CLEAN_PLATE, 1.034, BRANCHES, 2, 10.0)
	var garden := _make_plane(&"Garden", CLEAN_PLATE, 1.023, GARDEN, 3, 15.0)
	register_layer(canopy, Vector2(0.85, 0.30))
	register_layer(garden, Vector2(1.35, 0.60))
	_add_receiver(terrain, &"WallLightReceiver", 0, WALL_LIGHT)
	_add_receiver(terrain, &"PavingLightReceiver", 1, PAVING_LIGHT)
	_add_receiver(garden, &"GardenLightReceiver", 2, GARDEN_LIGHT)
	_place_props(PropsRig.new(), vista, terrain, garden)


func _make_plane(layer_name: StringName, texture: Texture2D, framing_scale: float = 1.0,
		outline: Array = [], kind: int = 0, softness: float = 8.0) -> Node2D:
	var plane := Node2D.new()
	plane.name = layer_name
	plane.scale = Vector2.ONE * framing_scale
	plane.position = ART_SIZE * (0.5 * (1.0 - framing_scale))
	var painting := Sprite2D.new()
	painting.name = &"Painting"
	painting.centered = false
	painting.light_mask = 0
	painting.texture = texture
	painting.scale = ART_SIZE / texture.get_size()
	if not outline.is_empty():
		var points := PackedVector2Array(outline)
		var count := points.size()
		points.resize(24)
		var material := ShaderMaterial.new()
		material.shader = MATTE
		material.set_shader_parameter("layer_kind", kind)
		material.set_shader_parameter("contour", points)
		material.set_shader_parameter("contour_count", count)
		material.set_shader_parameter("softness", softness)
		if kind == 0:
			material.set_shader_parameter("statue_patch", STATUE_REDRAW)
			material.set_shader_parameter("statue_rect", Vector4(49, 544, 94, 190))
		elif kind == 3:
			material.set_shader_parameter("garden_patch", GARDEN_PATCH)
		painting.material = material
	plane.add_child(painting)
	add_child(plane)
	return plane


func _add_receiver(plane: Node2D, receiver_name: StringName, channel: int, light_bit: int) -> void:
	var painting := plane.get_node("Painting") as Sprite2D
	var receiver := painting.duplicate(0) as Sprite2D
	var material := painting.material.duplicate() as ShaderMaterial
	material.set_shader_parameter("light_receivers", LIGHT_RECEIVERS)
	material.set_shader_parameter("receiver_channel", channel)
	receiver.name = receiver_name
	receiver.material = material
	receiver.light_mask = light_bit
	plane.add_child(receiver)


func _place_props(rig: PropsRig, vista: Node2D, terrain: Node2D, garden: Node2D) -> void:
	terrain.add_child(rig.create_lantern(&"TowerLantern", Vector2(41, 152), 54.0, 0, Vector2(-24, -14)))
	var far_gate := rig.create_lantern(&"FarGateLantern", Vector2(238, 326), 50.0, 1, Vector2(-15, -11))
	far_gate.add_ground_spill(Vector2(76, 75), 134.0, 0.34, PAVING_LIGHT)
	terrain.add_child(far_gate)
	terrain.add_child(rig.create_lantern(&"NearGateLantern", Vector2(115, 391), 58.0, 2, Vector2(-16, -13)))
	var stair := rig.create_lantern(&"StairLantern", Vector2(168, 608), 54.0, 3, Vector2(-23, -18))
	# Let the lantern graze the original blade and the stone beside it.
	stair.light.texture_scale *= 1.32
	stair.add_ground_spill(Vector2(117, 35), 136.0, 0.30, PAVING_LIGHT)
	terrain.add_child(stair)
	terrain.add_child(rig.create_banner(&"HighFlag", Vector2(145, 95), Vector2(223, 115), 109.0, 0.68))
	terrain.add_child(rig.create_banner(&"GateFlag", Vector2(25, 332), Vector2(94, 316), 171.0, 0.47))
	terrain.add_child(rig.create_brazier(&"WallBrazier", Vector2(276, 225), 43.0, 49.0))
	terrain.add_child(rig.create_lantern(&"RuinLantern", Vector2(1425, 246), 48.0, 4, Vector2(21, -20)))
	terrain.add_child(rig.create_banner(&"RuinFlag", Vector2(1458, 191), Vector2(1532, 208), 141.0, 0.12))
	garden.add_child(rig.create_lantern(&"WestGardenLantern", Vector2(291, 888), 56.0, 5, Vector2(-33, -26), GARDEN_LIGHT))
	garden.add_child(rig.create_lantern(&"EastGardenLantern", Vector2(1410, 855), 49.0, 6, Vector2(20, -12), GARDEN_LIGHT))
	garden.add_child(rig.create_banner(&"GardenFlag", Vector2(152, 864), Vector2(235, 859), 134.0, 0.34, GARDEN_LIGHT))
	vista.add_child(rig.create_spruce(&"BridgeSpruce", Vector2(1157, 341), 101.0, 0.4,
		Color(0.95, 1.04, 1.10), true))
	vista.add_child(rig.create_spruce(&"ValleySpruce", Vector2(614, 338), 115.0, 2.1,
		Color(1.06, 1.18, 1.22)))
