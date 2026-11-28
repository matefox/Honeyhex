extends Node
## Ses efektleri ve titreşim

const NAMES := ["pick", "place", "tile", "pop", "clear", "combo", "win", "lose", "button", "star", "unlock", "whoosh"]

var streams := {}
var players: Array[AudioStreamPlayer] = []
var next := 0


func _ready() -> void:
	for n in NAMES:
		var p := "res://assets/sfx/%s.ogg" % n
		if ResourceLoader.exists(p):
			streams[n] = load(p)
	for i in 10:
		var pl := AudioStreamPlayer.new()
		add_child(pl)
		players.append(pl)


func play(snd: String, pitch: float = 1.0, vol_db: float = 0.0) -> void:
	if not Save.data.get("sound", true):
		return
	if not streams.has(snd):
		return
	var pl := players[next]
	next = (next + 1) % players.size()
	pl.stream = streams[snd]
	pl.pitch_scale = pitch
	pl.volume_db = vol_db
	pl.play()


func buzz(ms: int = 20) -> void:
	if Save.data.get("vibrate", true):
		Input.vibrate_handheld(ms)
