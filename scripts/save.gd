extends Node
## Oyuncu ilerlemesi ve ayarlar (user://save.json)

const PATH := "user://save.json"

var data := {
	"level": 1,          # açılmış en yüksek bölüm
	"stars": {},         # "bölüm" -> yıldız
	"sound": true,
	"vibrate": true,
	"lang": "",
	"tutorial_done": false,
	"best_combo": 0,
	"tiles_cleared": 0,
}


func _ready() -> void:
	load_data()


func load_data() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for k in parsed.keys():
			data[k] = parsed[k]
	data["level"] = int(data["level"])


func save_data() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func unlocked() -> int:
	return int(data["level"])


func stars_for(n: int) -> int:
	return int(data["stars"].get(str(n), 0))


func total_stars() -> int:
	var t := 0
	for v in data["stars"].values():
		t += int(v)
	return t


func complete_level(n: int, stars: int) -> void:
	if stars > stars_for(n):
		data["stars"][str(n)] = stars
	if n >= unlocked():
		data["level"] = n + 1
	save_data()


func add_stat(key: String, amount: int) -> void:
	data[key] = int(data.get(key, 0)) + amount


func set_opt(key: String, value) -> void:
	data[key] = value
	save_data()
