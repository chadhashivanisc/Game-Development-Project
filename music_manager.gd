extends Node

const MENU := preload("res://assets/audio/music/moon_watch.wav")
const EARLY_BATTLE := preload("res://assets/audio/music/forest_tension.wav")
const LATE_BATTLE := preload("res://assets/audio/music/fortress_last_light.wav")
const LATE_WAVE := 3
const CROSSFADE_SECONDS := 1.4
const RESULT_FADE_SECONDS := 0.65
const RELEASE_SECONDS := 0.18

class MusicVoice extends AudioStreamPlayer:
	# Interpolate power so the crossfade keeps the combined level steady.
	var power := 0.0:
		set(value):
			power = value
			volume_db = linear_to_db(sqrt(maxf(power, 0.00000001)))

var _voices: Array[MusicVoice] = []
var _requested_track: AudioStream
var _transition: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for index in 2:
		var voice := MusicVoice.new()
		voice.name = "Voice%d" % (index + 1)
		voice.bus = &"Music"
		voice.power = 0.0
		add_child(voice)
		_voices.append(voice)


func _exit_tree() -> void:
	if _transition != null:
		_transition.kill()
		_transition = null
	_requested_track = null
	_stop_faded_voices(null)


func play_menu() -> void:
	_request(MENU, CROSSFADE_SECONDS)


func play_battle(wave: int) -> void:
	_request(LATE_BATTLE if wave >= LATE_WAVE else EARLY_BATTLE, CROSSFADE_SECONDS)


func fade_out() -> void:
	_request(null, RESULT_FADE_SECONDS)


func _request(track: AudioStream, duration: float) -> void:
	if track == _requested_track:
		return
	_requested_track = track
	if _transition != null:
		_transition.kill()

	if track == null:
		_fade_to(null, duration)
		return

	var available: MusicVoice
	for voice in _voices:
		if voice.playing and voice.stream == track:
			_fade_to(voice, duration)
			return
		if not voice.playing and available == null:
			available = voice
	if available != null:
		_start_voice(available, track, duration)
		return

	# A third track may arrive while both voices are audible. Release the quieter one first.
	var quieter := _voices[0] if _voices[0].power <= _voices[1].power else _voices[1]
	_transition = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transition.tween_property(quieter, "power", 0.0, RELEASE_SECONDS)
	_transition.tween_callback(_start_voice.bind(quieter, track, duration))


func _start_voice(voice: MusicVoice, track: AudioStream, duration: float) -> void:
	voice.stop()
	voice.power = 0.0
	voice.stream = track
	voice.play()
	_fade_to(voice, duration)


func _fade_to(target: MusicVoice, duration: float) -> void:
	_transition = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for voice in _voices:
		_transition.tween_property(voice, "power", 1.0 if voice == target else 0.0, duration)
	_transition.chain().tween_callback(_stop_faded_voices.bind(target))


func _stop_faded_voices(target: MusicVoice) -> void:
	for voice in _voices:
		if voice != target:
			voice.stop()
			voice.stream = null
