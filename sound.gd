extends Node

const SFX_PATH := "res://assets/audio/sfx/%s.wav"

# every tower has its own projectile scene, so the shot sound is picked from that
const SHOT_SOUNDS := {
	"res://ember_projectile.tscn": "ember_shot",
	"res://thorn_projectile.tscn": "thorn_shot",
	"res://frost_projectile.tscn": "frost_shot",
	"res://soul_projectile.tscn": "soul_shot",
	"res://shell_projectile.tscn": "rune_shot",
}

const VOICES := 12

var players: Array[AudioStreamPlayer] = []
var streams := {}
var next_player: int = 0


func _ready() -> void:
	# sounds still play when the game is paused (win / lose screen)
	process_mode = Node.PROCESS_MODE_ALWAYS

	for i in range(VOICES):
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)

	get_tree().node_added.connect(_on_node_added)


func play(sound_name: String, volume_db: float = 0.0, pitch_range: float = 0.0) -> void:
	if not streams.has(sound_name):
		streams[sound_name] = load(SFX_PATH % sound_name)

	var stream: AudioStream = streams[sound_name]
	if stream == null:
		return

	# take the next player in the list so sounds can overlap
	var p := players[next_player]
	next_player = (next_player + 1) % players.size()

	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = 1.0 + randf_range(-pitch_range, pitch_range)
	p.play()


func _on_node_added(node: Node) -> void:
	if SHOT_SOUNDS.has(node.scene_file_path):
		play(SHOT_SOUNDS[node.scene_file_path], -8.0, 0.08)
