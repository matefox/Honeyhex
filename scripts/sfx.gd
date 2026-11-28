extends Node
## Ses efektleri, müzik ve titreşim. "Music" ve "SFX" ses kanalları ayarlardan ayrı ayrı kısılır.

const NAMES := ["pick", "place", "tile", "pop", "clear", "combo", "win", "lose", "button", "star", "unlock", "whoosh"]

var streams := {}
var players: Array[AudioStreamPlayer] = []
var next := 0
var music_a: AudioStreamPlayer
var music_b: AudioStreamPlayer
var current_music := ""


func _ready() -> void:
	_make_bus("Music")
	_make_bus("SFX")
	for n in NAMES:
		var p := "res://assets/sfx/%s.ogg" % n
		if ResourceLoader.exists(p):
			streams[n] = load(p)
	for i in 10:
		var pl := AudioStreamPlayer.new()
		pl.bus = "SFX"
		add_child(pl)
		players.append(pl)
	music_a = AudioStreamPlayer.new()
	music_b = AudioStreamPlayer.new()
	for m in [music_a, music_b]:
		m.bus = "Music"
		add_child(m)
	apply_volumes()


func _make_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")


func apply_volumes() -> void:
	for pair in [["Music", float(Save.data.get("music_vol", 0.6))], ["SFX", float(Save.data.get("sfx_vol", 0.9))]]:
		var idx := AudioServer.get_bus_index(pair[0])
		var v: float = pair[1]
		AudioServer.set_bus_mute(idx, v <= 0.01)
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.001)))


func play(snd: String, pitch: float = 1.0, vol_db: float = 0.0) -> void:
	if float(Save.data.get("sfx_vol", 0.9)) <= 0.01:
		return
	if not streams.has(snd):
		return
	var pl := players[next]
	next = (next + 1) % players.size()
	pl.stream = streams[snd]
	pl.pitch_scale = pitch
	pl.volume_db = vol_db
	pl.play()


## Müzik değiştir (yumuşak geçişle)
func music(track: String) -> void:
	if track == current_music:
		return
	current_music = track
	var p := "res://assets/music/%s.ogg" % track
	if not ResourceLoader.exists(p):
		return
	var st: AudioStreamOggVorbis = load(p)
	st.loop = true
	var old := music_a if music_a.playing else music_b
	var nw := music_b if old == music_a else music_a
	nw.stream = st
	nw.volume_db = -40.0
	nw.play()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(nw, "volume_db", 0.0, 1.2)
	if old.playing:
		tw.tween_property(old, "volume_db", -40.0, 1.0)
		tw.chain().tween_callback(old.stop)


func buzz(ms: int = 20) -> void:
	if Save.data.get("vibrate", true):
		Input.vibrate_handheld(ms)
