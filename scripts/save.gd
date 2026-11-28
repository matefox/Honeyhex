extends Node
## Oyuncu ilerlemesi, ekonomi ve ayarlar (user://save.json)

const PATH := "user://save.json"
const MAX_LIVES := 5
const REGEN := 30 * 60          # 1 can = 30 dakika
const REFILL_PRICE := 500
const BOOSTERS := ["undo", "hammer", "shuffle", "swap", "bomb"]
const PRICES := {"undo": 60, "hammer": 100, "shuffle": 80, "swap": 120, "bomb": 200}
const CHEST_STARS := 20
const DAILY := [
	{"coins": 50},
	{"hammer": 1},
	{"coins": 100},
	{"shuffle": 1},
	{"coins": 150},
	{"swap": 1},
	{"coins": 300, "bomb": 1, "hammer": 1},
]

signal changed

var data := {
	"level": 1,
	"stars": {},
	"music_vol": 0.6,
	"sfx_vol": 0.9,
	"vibrate": true,
	"colorblind": false,
	"low_fx": false,
	"lang": "",
	"tutorial_done": false,
	"best_combo": 0,
	"tiles_cleared": 0,
	"coins": 200,
	"lives": MAX_LIVES,
	"life_time": 0,
	"boosters": {"undo": 3, "hammer": 2, "shuffle": 2, "swap": 1, "bomb": 1},
	"daily_day": -1,
	"daily_streak": 0,
	"stars_spent": 0,
	"hive": [],
	"boosters_intro": false,
	"endless_best": 0,
	"week": -1,
	"tasks": [],
	"streak": 0,
	"chests": 0,
	"levels_won": 0,
	"seen_world": 1,
	"seen_boosters": [],
}

## Haftalık görev şablonları: tür, hedef, ödül
const TASKS := [
	{"type": "pop", "target": 300, "reward": {"coins": 150}},
	{"type": "pop", "target": 700, "reward": {"coins": 300}},
	{"type": "combo", "target": 3, "reward": {"hammer": 1}},
	{"type": "combo", "target": 4, "reward": {"bomb": 1}},
	{"type": "win", "target": 5, "reward": {"coins": 200}},
	{"type": "win", "target": 12, "reward": {"coins": 400}},
	{"type": "three_star", "target": 3, "reward": {"swap": 1}},
	{"type": "booster", "target": 3, "reward": {"coins": 120}},
	{"type": "endless", "target": 1500, "reward": {"shuffle": 2}},
	{"type": "stars", "target": 15, "reward": {"undo": 2}},
]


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
		# eski kayıt: "sound" kapalıysa sesleri kıs
		if parsed.has("sound") and not parsed.has("sfx_vol"):
			if not bool(parsed["sound"]):
				data["music_vol"] = 0.0
				data["sfx_vol"] = 0.0
			data.erase("sound")
			if not parsed.has("chests"):
				data["chests"] = total_stars() / CHEST_STARS
			if not parsed.has("levels_won"):
				data["levels_won"] = int(data["level"]) - 1
			if not parsed.has("seen_world"):
				data["seen_world"] = int((int(data["level"]) - 1) / 15) + 1
	data["level"] = int(data["level"])
	var hv: Array = []
	for x in data["hive"]:
		hv.append(int(x))
	data["hive"] = hv
	for b in BOOSTERS:
		if not data["boosters"].has(b):
			data["boosters"][b] = 3 if b == "undo" else 0


func save_data() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
	changed.emit()


# ---------- Bölümler ve yıldızlar ----------

func unlocked() -> int:
	return int(data["level"])


func stars_for(n: int) -> int:
	return int(data["stars"].get(str(n), 0))


func total_stars() -> int:
	var t := 0
	for v in data["stars"].values():
		t += int(v)
	return t


func stars_available() -> int:
	return total_stars() - int(data["stars_spent"])


func complete_level(n: int, stars: int) -> void:
	data["levels_won"] = int(data.get("levels_won", 0)) + 1
	if stars > stars_for(n):
		data["stars"][str(n)] = stars
	if n >= unlocked():
		data["level"] = n + 1
	save_data()


# ---------- Kazanma serisi ve yıldız sandığı ----------

func streak() -> int:
	return int(data.get("streak", 0))


func set_streak(v: int) -> void:
	data["streak"] = v
	save_data()


## Seriye göre bölüm başında bedava verilen güçlendiriciler
func streak_gifts() -> Array:
	var s := streak()
	if s >= 3:
		return ["hammer", "shuffle", "bomb"]
	if s == 2:
		return ["hammer", "shuffle"]
	if s == 1:
		return ["hammer"]
	return []


func chests_ready() -> int:
	return maxi(0, total_stars() / CHEST_STARS - int(data.get("chests", 0)))


## Sandık içeriği: altın + rastgele güçlendirici
func open_chest() -> Dictionary:
	if chests_ready() <= 0:
		return {}
	var idx := int(data.get("chests", 0))
	data["chests"] = idx + 1
	var rng := RandomNumberGenerator.new()
	rng.seed = idx * 7919 + 13
	var r := {"coins": 80 + mini(idx, 10) * 20}
	var b: String = ["hammer", "shuffle", "swap", "bomb", "undo"][rng.randi() % 5]
	r[b] = 1
	if idx % 3 == 2:
		var b2: String = ["hammer", "bomb"][rng.randi() % 2]
		r[b2] = int(r.get(b2, 0)) + 1
	grant(r)
	return r


## Ödül sözlüğünü ver (altın ve güçlendiriciler)
func grant(r: Dictionary) -> void:
	for k in r.keys():
		if k == "coins":
			data["coins"] = coins() + int(r[k])
		elif BOOSTERS.has(k):
			data["boosters"][k] = booster_count(k) + int(r[k])
	save_data()


func add_stat(key: String, amount: int) -> void:
	data[key] = int(data.get(key, 0)) + amount


func set_opt(key: String, value) -> void:
	data[key] = value
	save_data()


# ---------- Altın ----------

func coins() -> int:
	return int(data["coins"])


func add_coins(n: int) -> void:
	data["coins"] = coins() + n
	save_data()


func spend_coins(n: int) -> bool:
	if coins() < n:
		return false
	data["coins"] = coins() - n
	save_data()
	return true


# ---------- Canlar ----------

func _now() -> int:
	return int(Time.get_unix_time_from_system())


func lives() -> int:
	var l := int(data["lives"])
	var lt := int(data["life_time"])
	var now := _now()
	if l >= MAX_LIVES:
		return MAX_LIVES
	if lt <= 0:
		lt = now
	var gained := int((now - lt) / REGEN)
	if gained > 0:
		l = mini(MAX_LIVES, l + gained)
		lt += gained * REGEN
		data["lives"] = l
		data["life_time"] = lt
	return l


func seconds_to_next_life() -> int:
	if lives() >= MAX_LIVES:
		return 0
	return maxi(0, REGEN - (_now() - int(data["life_time"])))


func lose_life() -> void:
	data["streak"] = 0
	var l := lives()
	if l <= 0:
		return
	if l >= MAX_LIVES:
		data["life_time"] = _now()
	data["lives"] = l - 1
	save_data()


func refill_lives() -> void:
	data["lives"] = MAX_LIVES
	data["life_time"] = _now()
	save_data()


static func fmt_time(sec: int) -> String:
	return "%02d:%02d" % [sec / 60, sec % 60]


# ---------- Güçlendiriciler ----------

func booster_count(b: String) -> int:
	return int(data["boosters"].get(b, 0))


func add_booster(b: String, n: int = 1) -> void:
	data["boosters"][b] = booster_count(b) + n
	save_data()


func use_booster(b: String) -> bool:
	if booster_count(b) <= 0:
		return false
	data["boosters"][b] = booster_count(b) - 1
	save_data()
	return true


# ---------- Günlük ödül ----------

func _today() -> int:
	var bias := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	return int((_now() + bias) / 86400)


func daily_available() -> bool:
	return int(data["daily_day"]) != _today()


## Bugün alınacak ödülün sırası (0..6)
func daily_index() -> int:
	var last := int(data["daily_day"])
	var streak := int(data["daily_streak"])
	if last == _today() - 1:
		return streak % DAILY.size()
	if last == _today():
		return (streak - 1) % DAILY.size()
	return 0


func claim_daily() -> Dictionary:
	var idx := daily_index()
	var reward: Dictionary = DAILY[idx]
	data["daily_streak"] = idx + 1
	data["daily_day"] = _today()
	for k in reward.keys():
		if k == "coins":
			data["coins"] = coins() + int(reward[k])
		else:
			data["boosters"][k] = booster_count(k) + int(reward[k])
	save_data()
	return reward


# ---------- Kovan ----------

func hive_built(id: int) -> bool:
	return data["hive"].has(id)


func build_hive(id: int, cost: int) -> bool:
	if stars_available() < cost or hive_built(id):
		return false
	data["stars_spent"] = int(data["stars_spent"]) + cost
	data["hive"].append(id)
	save_data()
	return true


# ---------- Haftalık görevler ----------

func _week() -> int:
	return int((_today() + 3) / 7)


func ensure_week() -> void:
	var w := _week()
	if int(data["week"]) == w and not data["tasks"].is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = w * 977 + 31
	var pool: Array = range(TASKS.size())
	var chosen: Array = []
	var types: Array = []
	while chosen.size() < 3 and not pool.is_empty():
		var idx: int = pool.pop_at(rng.randi() % pool.size())
		var tt: String = TASKS[idx]["type"]
		if types.has(tt):
			continue
		types.append(tt)
		chosen.append({"id": idx, "progress": 0, "claimed": false})
	data["week"] = w
	data["tasks"] = chosen
	save_data()


func _task_def(t: Dictionary) -> Dictionary:
	return TASKS[int(t["id"])]


func task_add(type: String, amount: int) -> void:
	ensure_week()
	var changed_any := false
	for t in data["tasks"]:
		if _task_def(t)["type"] == type and not t["claimed"]:
			t["progress"] = mini(int(t["progress"]) + amount, int(_task_def(t)["target"]))
			changed_any = true
	if changed_any:
		save_data()


func task_max(type: String, value: int) -> void:
	ensure_week()
	var changed_any := false
	for t in data["tasks"]:
		if _task_def(t)["type"] == type and not t["claimed"] and value > int(t["progress"]):
			t["progress"] = mini(value, int(_task_def(t)["target"]))
			changed_any = true
	if changed_any:
		save_data()


func task_ready(t: Dictionary) -> bool:
	return not t["claimed"] and int(t["progress"]) >= int(_task_def(t)["target"])


func tasks_claimable() -> int:
	ensure_week()
	var n := 0
	for t in data["tasks"]:
		if task_ready(t):
			n += 1
	return n


func claim_task(i: int) -> Dictionary:
	var t: Dictionary = data["tasks"][i]
	if not task_ready(t):
		return {}
	t["claimed"] = true
	var reward: Dictionary = _task_def(t)["reward"]
	for k in reward.keys():
		if k == "coins":
			data["coins"] = coins() + int(reward[k])
		else:
			data["boosters"][k] = booster_count(k) + int(reward[k])
	save_data()
	return reward
