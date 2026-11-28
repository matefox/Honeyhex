extends Node
## Çeviri sistemi: 11 dil (metinler loc_data.gd içinde)

signal changed

var lang := "en"


func _ready() -> void:
	_setup_fonts()
	var saved: String = str(Save.data.get("lang", ""))
	if LocData.ORDER.has(saved):
		lang = saved
	else:
		lang = detect()


## Telefonun diline göre seç; desteklenmiyorsa İngilizce
static func detect() -> String:
	var l := OS.get_locale_language()
	if l == "in":  # eski Android Endonezce kodu
		l = "id"
	return l if LocData.ORDER.has(l) else "en"


## Kiril, Japonca ve Korece harfler için yedek yazı tipleri
func _setup_fonts() -> void:
	var fb: Array[Font] = []
	for p in ["res://assets/fonts/Nunito-900-cyr.ttf", "res://assets/fonts/MPlusRounded-800.ttf", "res://assets/fonts/Jua-400.ttf"]:
		if ResourceLoader.exists(p):
			fb.append(load(p))
	for p in ["res://assets/fonts/Baloo2-800.ttf", "res://assets/fonts/Baloo2-600.ttf"]:
		var ff: FontFile = load(p)
		ff.fallbacks = fb


func t(key: String) -> String:
	var d: Dictionary = LocData.DATA.get(lang, LocData.DATA["en"])
	return str(d.get(key, LocData.DATA["en"].get(key, key)))


func arr(key: String) -> Array:
	var d: Dictionary = LocData.DATA.get(lang, LocData.DATA["en"])
	return d.get(key, LocData.DATA["en"].get(key, []))


func f(key: String, value) -> String:
	return t(key) % value


func set_lang(l: String) -> void:
	lang = l
	Save.set_opt("lang", l)
	changed.emit()
