extends RefCounted

const BASKET := preload("res://assets/environment/rebuild/art/props/brazier_basket.png")
const Paint := preload("res://assets/environment/rebuild/painted_clip.gd")
const Library := preload("res://assets/environment/rebuild/painted_library.gd")
const LANTERN_GLASS := preload("res://assets/environment/rebuild/lantern_glass.gdshader")
const FIRE_FLOW := preload("res://assets/environment/rebuild/brazier_flame.gdshader")
const BANNER_BLEND := preload("res://assets/environment/rebuild/banner_blend.gdshader")
const SPRUCE_WIND := preload("res://assets/environment/rebuild/spruce_wind.gdshader")
const SMOKE_FRAMES := preload("res://assets/environment/rebuild/art/particles/smoke_frames.png")
const SPARK_FRAMES := preload("res://assets/environment/rebuild/art/particles/spark_frames.png")
const EMBER_FRAMES := preload("res://assets/environment/rebuild/art/particles/ember_frames.png")

var _brazier_falloff := _radial_texture(Vector2i(192, 160), [1.0, 0.61, 0.20, 0.0])
var _lantern_falloff := _radial_texture(Vector2i(192, 176), [1.0, 0.78, 0.23, 0.0])
var _lantern_halo := _radial_texture(Vector2i(128, 128), [1.0, 0.55, 0.13, 0.0])
var _oil := Library.lantern()
var _cloth := Library.flag()
var _fire := Library.fire()
var _spruce := Library.spruce()


class Mount extends Node2D:
	var offset := Vector2.ZERO
	var straight := false
	var metal := Color(0.30, 0.23, 0.17)

	func _draw() -> void:
		var segment := Curve2D.new()
		segment.add_point(offset, Vector2.ZERO, Vector2.ZERO if straight else Vector2(-offset.x * 0.37, -12.0))
		segment.add_point(Vector2.ZERO, Vector2.ZERO if straight else Vector2(offset.x * 0.35, -3.0))
		var line := segment.tessellate(6, 3.0)
		draw_polyline(line, Color(0.061, 0.054, 0.048), 7.0, true)
		draw_polyline(line, metal, 4.0, true)
		for index in line.size():
			line[index] += Vector2(0.0, -1.3)
		draw_polyline(line, metal.lightened(0.24), 1.3, true)
		draw_circle(offset, 5.0, Color(0.093, 0.078, 0.068), true, -1.0, true)
		draw_circle(offset - Vector2(0.8, 1.0), 2.8, metal.lightened(0.19), true, -1.0, true)


class LanternFixture extends Node2D:
	var art: AnimatedSprite2D
	var clip: Paint
	var light: PointLight2D
	var pane: ShaderMaterial
	var halo: Sprite2D
	var phase: float
	var cadence: float
	var base_energy: float
	var ground_spill: PointLight2D
	var _ground_anchor := Vector2.ZERO
	var _ground_gain := 0.0
	var _lit := true
	var _clock := 0.0
	var _painted_frame := -1
	var _following_frame := -1

	## The floor offset is measured from the fixed hinge, in parent-local canvas pixels.
	func add_ground_spill(offset: Vector2, radius_px := 138.0, gain := 0.34, receiver_mask := 2) -> PointLight2D:
		if ground_spill == null:
			var ramp := Gradient.new()
			ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.58, 1.0])
			ramp.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.74), Color(1, 1, 1, 0.19), Color(1, 1, 1, 0)])
			var ellipse := GradientTexture2D.new()
			ellipse.gradient = ramp
			ellipse.width = 256
			ellipse.height = 120
			ellipse.fill = GradientTexture2D.FILL_RADIAL
			ellipse.fill_from = Vector2(0.5, 0.5)
			ellipse.fill_to = Vector2(1.0, 0.5)
			ground_spill = PointLight2D.new()
			ground_spill.name = "GroundSpill"
			ground_spill.texture = ellipse
			ground_spill.color = Color(1.0, 0.60, 0.22)
			ground_spill.add_to_group(&"rebuild_floor_spill_lights")
			add_child(ground_spill)
		_ground_anchor = offset
		_ground_gain = maxf(0.0, gain)
		ground_spill.texture_scale = 2.0 * maxf(1.0, radius_px) / float(ground_spill.texture.get_width())
		ground_spill.range_item_cull_mask = receiver_mask
		_update_motion()
		return ground_spill

	func set_lit(value: bool) -> void:
		_lit = value
		_update_motion()

	func set_animation_time(seconds: float) -> void:
		_clock = seconds
		_update_motion()

	func _process(delta: float) -> void:
		set_animation_time(_clock + delta)

	func _update_motion() -> void:
		var timeline := _clock * cadence + phase
		var frame_index := clip.frame_at(timeline)
		var following_index := clip.frame_at(timeline, 1)
		if frame_index != _painted_frame or following_index != _following_frame:
			_painted_frame = frame_index
			_following_frame = following_index
			art.frame = frame_index
			clip.bind_emission_frames(pane, frame_index, following_index)
		pane.set_shader_parameter("frame_blend", clip.blend_at(timeline))
		var glass_center := clip.light_at(timeline)
		glass_center.y = lerpf(233.6, glass_center.y, 0.3)
		light.position = (glass_center - clip.anchor) * art.scale
		halo.position = light.position
		var pulse := 0.66 * sin(_clock * 3.14 + phase) + 0.34 * sin(_clock * 7.9 + phase * 1.67)
		light.enabled = _lit
		light.energy = base_energy * (1.0 + pulse * 0.033)
		halo.visible = _lit
		halo.self_modulate.a = 0.14 + pulse * 0.015
		var glow := 0.875 + pulse * 0.034
		pane.set_shader_parameter("emission_strength", glow if _lit else 0.0)
		if ground_spill != null:
			ground_spill.enabled = _lit
			ground_spill.energy = light.energy * _ground_gain
			ground_spill.position = _ground_anchor + Vector2(light.position.x * 0.42, 0.0)


class BrazierFixture extends Node2D:
	const LIGHT_OFFSET := Vector2(2.0, 4.0)
	const LIGHT_ENERGY := 2.34
	const LIGHT_PULSE := 0.10

	var flame: AnimatedSprite2D
	var clip: Paint
	var emission: ShaderMaterial
	var light: PointLight2D
	var halo: Sprite2D
	var sparks: CPUParticles2D
	var smoke: CPUParticles2D
	var embers: CPUParticles2D
	var coal: Vector2
	var _clock := 0.0
	var _painted_frame := -1
	var _following_frame := -1

	func set_lit(value: bool) -> void:
		for effect in [sparks, smoke, embers]:
			effect.emitting = value
			effect.visible = value
		flame.visible = value
		light.enabled = value
		halo.visible = value

	func set_animation_time(seconds: float) -> void:
		_clock = seconds
		var frame_index := clip.frame_at(_clock)
		var following_index := clip.frame_at(_clock, 1)
		if frame_index != _painted_frame or following_index != _following_frame:
			_painted_frame = frame_index
			_following_frame = following_index
			flame.frame = frame_index
			clip.bind_emission_frames(emission, frame_index, following_index)
		emission.set_shader_parameter("frame_blend", clip.blend_at(_clock))
		emission.set_shader_parameter("flow_time", _clock)
		var air := sin(_clock * 1.16) * 0.32 + sin(_clock * 2.15 + 0.58) * 0.10
		var pulse := sin(_clock * 4.3 + 0.3) * 0.60 + sin(_clock * 7.8 + 0.6) * 0.40
		light.position = coal + LIGHT_OFFSET + Vector2(air, pulse) * 0.56
		light.energy = LIGHT_ENERGY + LIGHT_PULSE * pulse
		halo.self_modulate.a = 0.22 + 0.021 * pulse
		smoke.direction = Vector2(0.25 + air * 0.38, -1.0)
		sparks.direction = Vector2(0.07 + air * 0.19, -1.0)
		embers.direction = Vector2(0.16 + air * 0.28, -1.0)

	func _process(delta: float) -> void:
		set_animation_time(_clock + delta)


class WindProp extends Node2D:
	var art: AnimatedSprite2D
	var clip: Paint
	var phase := 0.0
	var _clock := 0.0

	func set_animation_time(seconds: float) -> void:
		_clock = seconds
		_update_wind()

	func _process(delta: float) -> void:
		set_animation_time(_clock + delta)

	func _update_wind() -> void:
		pass


class BannerFixture extends WindProp:
	# Ease into a gust, let the fold travel down, then give the heavy hem time to settle.
	const POSE_TIMES: Array[float] = [0.0, 0.33, 0.63, 0.92, 1.22, 1.58, 1.89, 2.36, 3.06]

	var blend_material: ShaderMaterial
	var _following_frame := -1

	func _update_wind() -> void:
		var drift := 0.17 * sin(_clock * 1.21 + phase)
		drift += 0.08 * sin(_clock * 2.04 + phase * 0.54)
		var loop_time := fposmod(_clock + phase + drift, POSE_TIMES[-1])
		var next_key := 1
		while loop_time >= POSE_TIMES[next_key]:
			next_key += 1
		art.frame = next_key - 1
		var following_index := next_key % (POSE_TIMES.size() - 1)
		if _following_frame != following_index:
			_following_frame = following_index
			var following_drawing := clip.frames.get_frame_texture(Paint.LOOP, following_index)
			blend_material.set_shader_parameter("following_drawing", following_drawing)
		var blend := inverse_lerp(POSE_TIMES[next_key - 1], POSE_TIMES[next_key], loop_time)
		blend_material.set_shader_parameter("frame_blend", blend)


class SpruceFixture extends WindProp:
	const UPPER_BRANCH_DELAY := 0.16
	const LOWER_BRANCH_DELAY := 0.32

	var wind_material: ShaderMaterial
	var _frames := Vector3i(-1, -1, -1)
	var _following_frames := Vector3i(-1, -1, -1)

	func _update_wind() -> void:
		var crown := _wind_time(_clock)
		var upper := _wind_time(_clock - UPPER_BRANCH_DELAY)
		var lower := _wind_time(_clock - LOWER_BRANCH_DELAY)
		var frames := Vector3i(clip.frame_at(crown), clip.frame_at(upper), clip.frame_at(lower))
		var following := Vector3i(clip.frame_at(crown, 1), clip.frame_at(upper, 1), clip.frame_at(lower, 1))
		if frames != _frames or following != _following_frames:
			_frames = frames
			_following_frames = following
			art.frame = frames.x
			_bind_drawing(&"crown_next", following.x)
			_bind_drawing(&"upper_current", frames.y)
			_bind_drawing(&"upper_next", following.y)
			_bind_drawing(&"lower_current", frames.z)
			_bind_drawing(&"lower_next", following.z)
		var blend := Vector3(clip.blend_at(crown), clip.blend_at(upper), clip.blend_at(lower))
		wind_material.set_shader_parameter("wind_blend", blend)

	func _wind_time(seconds: float) -> float:
		var breeze := 0.16 * sin(seconds * 0.87 + phase * 0.72)
		breeze += 0.045 * sin(seconds * 1.8 + phase)
		return seconds + phase + breeze

	func _bind_drawing(parameter: StringName, frame: int) -> void:
		wind_material.set_shader_parameter(parameter, clip.frames.get_frame_texture(Paint.LOOP, frame))


## Hinge and bracket are in the eventual parent's canvas coordinates.
func create_lantern(key: StringName, hinge: Vector2, height_px: float, variant := 0,
	bracket := Vector2(-22.0, -14.0), receiver_mask := 1) -> LanternFixture:
	var index := posmod(variant, 4)
	var rig := LanternFixture.new()
	rig.name = key
	rig.position = hinge
	rig.clip = _oil
	rig.phase = [0.07, 0.42, 0.81, 1.20][index]
	rig.cadence = [1.0, 0.88, 1.11, 0.96][index]
	rig.base_energy = [1.78, 1.83, 1.62, 1.61][index]
	var hue: Color = [Color(1.0, 0.64, 0.24), Color(1.0, 0.59, 0.19), Color(1.0, 0.66, 0.25), Color(1.0, 0.58, 0.18)][index]
	var metal: Color = [Color(0.37, 0.25, 0.17), Color(0.30, 0.21, 0.17), Color(0.27, 0.29, 0.25), Color(0.33, 0.22, 0.15)][index]
	var tint: Color = [Color(1, 0.97, 0.92), Color(1.0, 0.91, 0.79), Color(0.88, 0.96, 0.94), Color(1.0, 0.89, 0.77)][index]
	_add_mount(rig, "Mount", bracket, metal)

	var hanger := Node2D.new()
	hanger.name = "Hanger"
	rig.add_child(hanger)
	rig.halo = _add_halo(hanger, &"GlassGlow", _lantern_halo, Vector2(1.08, 1.16) * height_px,
		Color(1.0, 0.58, 0.21))
	rig.art = _oil.sprite(hanger, &"Artwork", 0)
	var aspect: float = [0.94, 1.12, 0.88, 1.04][index]
	rig.art.scale = Vector2(aspect, 1.0) * height_px / _oil.extent.y
	rig.art.position = -_oil.anchor * rig.art.scale
	rig.art.self_modulate = tint
	rig.pane = ShaderMaterial.new()
	rig.pane.shader = LANTERN_GLASS
	rig.pane.set_shader_parameter("emission_color", hue.lightened(0.09))
	rig.art.material = rig.pane

	rig.light = _point_light(hanger, "PointLight", Vector2.ZERO, hue, height_px * 1.16,
		receiver_mask, _lantern_falloff)
	rig.light.add_to_group(&"rebuild_fixture_lights")
	rig.set_animation_time(0.0)
	return rig


## Keep the drawn top seam on the static mounting rail.
func create_banner(key: StringName, rail_start: Vector2, rail_end: Vector2, height_px: float,
	phase := 0.0, receiver_mask := 1) -> BannerFixture:
	var rig := BannerFixture.new()
	rig.name = key
	var left := rail_start if rail_start.x <= rail_end.x else rail_end
	var right := rail_end if rail_start.x <= rail_end.x else rail_start
	var span := right - left
	rig.position = left
	rig.phase = phase
	rig.clip = _cloth
	rig.art = _cloth.sprite(rig, &"Cloth", receiver_mask)
	rig.art.scale = Vector2(span.length(), height_px) / _cloth.extent
	rig.art.rotation = span.angle()
	rig.art.position = span * 0.5 - (_cloth.anchor * rig.art.scale).rotated(rig.art.rotation)
	rig.blend_material = ShaderMaterial.new()
	rig.blend_material.shader = BANNER_BLEND
	rig.art.material = rig.blend_material
	var rail := _add_mount(rig, "Mount", -span, Color(0.36, 0.255, 0.16), true)
	rail.position = span
	rig.set_animation_time(0.0)
	return rig


func create_spruce(key: StringName, foot: Vector2, height_px: float, phase := 0.0,
	tint := Color.WHITE, flipped := false) -> SpruceFixture:
	var rig := SpruceFixture.new()
	rig.name = key
	rig.position = foot
	rig.phase = phase
	rig.clip = _spruce
	rig.art = _spruce.sprite(rig, &"Artwork", 0)
	rig.art.scale = Vector2.ONE * height_px / _spruce.extent.y
	var root_anchor := _spruce.anchor
	if flipped:
		root_anchor.x = _spruce.cell_size.x - root_anchor.x
	rig.art.position = -root_anchor * rig.art.scale
	rig.art.flip_h = flipped
	rig.art.self_modulate = tint * Color(0.77, 0.81, 0.89)
	rig.wind_material = ShaderMaterial.new()
	rig.wind_material.shader = SPRUCE_WIND
	rig.wind_material.set_shader_parameter("still_drawing", _spruce.frames.get_frame_texture(Paint.LOOP, 0))
	rig.art.material = rig.wind_material
	rig.set_animation_time(0.0)
	return rig


func create_brazier(key: StringName, foot: Vector2, basket_height := 54.0, flame_height := 68.0,
	receiver_mask := 1) -> BrazierFixture:
	var rig := BrazierFixture.new()
	rig.name = key
	rig.position = foot
	rig.clip = _fire
	rig.coal = Vector2(0.0, -basket_height * 0.66)
	var effect_size := flame_height / 68.0

	var fire_glow := _radial_texture(Vector2i(192, 224), [1.0, 0.62, 0.20, 0.0])
	rig.halo = _add_halo(rig, &"FireGlow", fire_glow, Vector2(1.9, 2.1) * flame_height, Color(1.0, 0.43, 0.13))
	rig.halo.position = rig.coal + Vector2(0, -flame_height * 0.43)

	rig.smoke = _particles(rig, "Smoke", rig.coal + Vector2(0, -flame_height * 0.27), SMOKE_FRAMES, 14, 2.6,
		Vector2(7.0, 17.0) * effect_size, Vector2(5.0, -10.0) * effect_size, Color(0.45, 0.49, 0.54, 0.39), false)
	rig.smoke.scale_amount_min = 0.37 * effect_size
	rig.smoke.scale_amount_max = 1.27 * effect_size
	rig.smoke.angular_velocity_min = -21.0
	rig.smoke.angular_velocity_max = 23.0

	rig.flame = _fire.sprite(rig, &"Flame", 0)
	rig.flame.scale = Vector2.ONE * flame_height / _fire.extent.y
	rig.flame.position = rig.coal - _fire.anchor * rig.flame.scale
	rig.emission = ShaderMaterial.new()
	rig.emission.shader = FIRE_FLOW
	rig.flame.material = rig.emission

	var basket := Sprite2D.new()
	basket.name = "Basket"
	basket.texture = BASKET
	basket.centered = false
	basket.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	basket.light_mask = receiver_mask
	var basket_size := BASKET.get_size()
	basket.scale = Vector2.ONE * basket_height / basket_size.y
	basket.position = Vector2(-basket_size.x * 0.5 * basket.scale.x, -basket_height)
	rig.add_child(basket)

	rig.sparks = _particles(rig, "Sparks", rig.coal + Vector2(0, -flame_height * 0.13), SPARK_FRAMES, 7, 0.90,
		Vector2(42.0, 82.0) * effect_size, Vector2(4, 13) * effect_size, Color(1.0, 0.85, 0.47, 0.84), true)
	rig.sparks.scale_amount_min = 0.38 * effect_size
	rig.sparks.scale_amount_max = 0.75 * effect_size
	rig.sparks.spread = 16.0

	rig.embers = _particles(rig, "Embers", rig.coal + Vector2(0, -5), EMBER_FRAMES, 8, 1.46,
		Vector2(13.0, 29.0) * effect_size, Vector2(5, -2) * effect_size, Color(1.0, 0.32, 0.075, 0.85), true)
	rig.embers.scale_amount_min = 0.48 * effect_size
	rig.embers.scale_amount_max = 0.98 * effect_size
	rig.embers.spread = 22.0

	rig.light = _point_light(rig, "Firelight", rig.coal, Color(1.0, 0.60, 0.25), basket_height * 1.94,
		receiver_mask, _brazier_falloff)
	rig.light.add_to_group(&"rebuild_fixture_lights")
	rig.set_animation_time(0.0)
	return rig


func _add_halo(parent: Node2D, label: StringName, texture: Texture2D, size: Vector2, color: Color) -> Sprite2D:
	var glow := Sprite2D.new()
	glow.name = label
	glow.texture = texture
	glow.scale = size / texture.get_size()
	glow.light_mask = 0
	glow.self_modulate = color
	var material := CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = material
	parent.add_child(glow)
	return glow


func _add_mount(parent: Node2D, label: String, offset: Vector2, tint: Color, straight := false) -> Mount:
	var mount := Mount.new()
	mount.name = label
	mount.offset = offset
	mount.metal = tint
	mount.straight = straight
	parent.add_child(mount)
	return mount


func _point_light(parent: Node2D, label: String, anchor: Vector2, hue: Color, radius: float, mask: int,
	falloff: GradientTexture2D) -> PointLight2D:
	var light := PointLight2D.new()
	light.name = label
	light.texture = falloff
	light.texture_scale = 2.0 * radius / float(falloff.get_width())
	light.position = anchor
	light.color = hue
	light.range_item_cull_mask = mask
	parent.add_child(light)
	return light


func _radial_texture(dimensions: Vector2i, alpha: Array[float]) -> GradientTexture2D:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.24, 0.58, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, alpha[0]), Color(1, 1, 1, alpha[1]), Color(1, 1, 1, alpha[2]), Color(1, 1, 1, alpha[3])])
	var image := GradientTexture2D.new()
	image.gradient = ramp
	image.width = dimensions.x
	image.height = dimensions.y
	image.fill = GradientTexture2D.FILL_RADIAL
	image.fill_from = Vector2(0.5, 0.5)
	image.fill_to = Vector2(1.0, 0.5)
	return image


func _particles(parent: Node2D, label: String, anchor: Vector2, image: Texture2D, amount: int, lifetime: float,
	velocities: Vector2, gravity: Vector2, tint: Color, add: bool) -> CPUParticles2D:
	var particle := CPUParticles2D.new()
	particle.name = label
	particle.position = anchor
	particle.local_coords = true
	particle.light_mask = 0
	particle.texture = image
	particle.amount = amount
	particle.lifetime = lifetime
	particle.preprocess = lifetime
	particle.randomness = 0.41
	particle.lifetime_randomness = 0.25
	particle.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particle.emission_rect_extents = Vector2(11.0, 2.0)
	particle.direction = Vector2.UP
	particle.spread = 18.0
	particle.gravity = gravity
	particle.initial_velocity_min = velocities.x
	particle.initial_velocity_max = velocities.y
	var style := CanvasItemMaterial.new()
	style.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	style.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD if add else CanvasItemMaterial.BLEND_MODE_MIX
	style.particles_animation = true
	style.particles_anim_h_frames = 4
	style.particles_anim_v_frames = 1
	particle.anim_speed_min = 0.72
	particle.anim_speed_max = 0.98
	particle.material = style
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.17, 0.55, 1.0])
	fade.colors = PackedColorArray([Color(tint, 0.0), tint, Color(tint, tint.a * 0.66), Color(tint, 0.0)])
	particle.color_ramp = fade
	parent.add_child(particle)
	return particle
