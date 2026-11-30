extends RefCounted

const LOOP := &"painted"

var frames := SpriteFrames.new()
var emission: Array[Texture2D] = []
var emission_gain := PackedFloat32Array()
var emitters := PackedVector2Array()
var anchor: Vector2
var extent: Vector2
var cell_size: Vector2i
var _sequence := PackedInt32Array()
var _fps: float


func _init(art: Texture2D, cell: Vector2i, pivot: Vector2, art_extent: Vector2,
		sequence: PackedInt32Array, fps: float, emissive: Texture2D = null,
		light_positions := PackedVector2Array()) -> void:
	cell_size = cell
	anchor = pivot
	extent = art_extent
	_sequence = sequence
	_fps = fps
	emitters = light_positions
	var sheet := art.get_image()
	var mask_sheet: Image = emissive.get_image() if emissive != null else null
	var total_flux := 0.0
	frames.remove_animation(&"default")
	frames.add_animation(LOOP)
	frames.set_animation_speed(LOOP, _fps)
	for index in floori(float(sheet.get_width()) / cell.x):
		var region := Rect2i(Vector2i(cell.x * index, 0), cell)
		var drawing := sheet.get_region(region)
		drawing.fix_alpha_edges()
		drawing.generate_mipmaps()
		frames.add_frame(LOOP, ImageTexture.create_from_image(drawing))
		if mask_sheet != null:
			var mask := mask_sheet.get_region(region)
			var flux := _masked_flux(drawing, mask)
			emission_gain.append(flux)
			total_flux += flux
			mask.generate_mipmaps()
			emission.append(ImageTexture.create_from_image(mask))
	if not emission_gain.is_empty():
		var mean_flux := total_flux / emission_gain.size()
		for index in emission_gain.size():
			emission_gain[index] = mean_flux / maxf(0.001, emission_gain[index])


func sprite(parent: Node2D, label: StringName, receiver_mask: int) -> AnimatedSprite2D:
	var result := AnimatedSprite2D.new()
	result.name = label
	result.sprite_frames = frames
	result.animation = LOOP
	result.centered = false
	result.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	result.light_mask = receiver_mask
	parent.add_child(result)
	return result


func frame_at(seconds: float, offset := 0) -> int:
	return _pose(floori(seconds * _fps) + offset)


func blend_at(seconds: float) -> float:
	return fposmod(seconds * _fps, 1.0)


func bind_emission_frames(material: ShaderMaterial, current: int, following: int) -> void:
	material.set_shader_parameter("following_drawing", frames.get_frame_texture(LOOP, following))
	material.set_shader_parameter("emission_mask", emission[current])
	material.set_shader_parameter("following_mask", emission[following])
	material.set_shader_parameter("emission_gain", Vector2(emission_gain[current], emission_gain[following]))


## The cyclic spline keeps the light's position and tangent continuous through the loop.
func light_at(seconds: float) -> Vector2:
	var time := seconds * _fps
	var start := floori(time)
	var a := emitters[_pose(start)]
	var b := emitters[_pose(start + 1)]
	return a.cubic_interpolate(b, emitters[_pose(start - 1)], emitters[_pose(start + 2)], time - start)


func _pose(slot: int) -> int:
	return _sequence[posmod(slot, _sequence.size())]


func _masked_flux(art: Image, mask: Image) -> float:
	# A small sample preserves the total emissive contribution independently of shape.
	const SAMPLE_SIZE := 48
	var color_sample := art.duplicate() as Image
	var mask_sample := mask.duplicate() as Image
	color_sample.resize(SAMPLE_SIZE, SAMPLE_SIZE, Image.INTERPOLATE_LANCZOS)
	mask_sample.resize(SAMPLE_SIZE, SAMPLE_SIZE, Image.INTERPOLATE_LANCZOS)
	var total := 0.0
	for y in SAMPLE_SIZE:
		for x in SAMPLE_SIZE:
			total += mask_sample.get_pixel(x, y).r * color_sample.get_pixel(x, y).a
	return total
