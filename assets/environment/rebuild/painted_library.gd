extends RefCounted

const Clip := preload("res://assets/environment/rebuild/painted_clip.gd")
const OIL := preload("res://assets/environment/rebuild/art/props/lantern_frames.png")
const OIL_MASK := preload("res://assets/environment/rebuild/art/lighting/lantern_emission.png")
const FIRE := preload("res://assets/environment/rebuild/art/props/fire_frames.png")
const FIRE_MASK := preload("res://assets/environment/rebuild/art/lighting/fire_emission.png")
const FLAG := preload("res://assets/environment/rebuild/art/props/flag_frames.png")
const SPRUCE := preload("res://assets/environment/rebuild/art/props/spruce_frames.png")


static func lantern() -> Clip:
	return Clip.new(OIL, Vector2i(288, 384), Vector2(144, 48), Vector2(174, 333),
		PackedInt32Array([0, 0, 1, 2, 2, 1]),
		3.25, OIL_MASK, PackedVector2Array([
			Vector2(139.37, 230.87), Vector2(147.78, 235.11), Vector2(152.15, 231.96),
		]))


static func fire() -> Clip:
	return Clip.new(FIRE, Vector2i(320, 384), Vector2(160, 355), Vector2(228, 310),
		PackedInt32Array([0, 1, 2, 3, 4, 5, 6, 7]), 11.0, FIRE_MASK)


static func flag() -> Clip:
	return Clip.new(FLAG, Vector2i(228, 244), Vector2(120, 16), Vector2(120, 217),
		PackedInt32Array([0, 1, 2, 3, 4, 5, 6, 7]), 2.6)


static func spruce() -> Clip:
	return Clip.new(SPRUCE, Vector2i(208, 244), Vector2(104, 226), Vector2(95, 219),
		PackedInt32Array([0, 1, 2, 3, 4, 5, 6]), 2.35)
