extends Node
## Basit çeviri sistemi (Türkçe / İngilizce)

signal changed

var lang := "tr"

var S := {
	"tr": {
		"play": "OYNA",
		"level": "Bölüm %d",
		"level_short": "Bölüm",
		"goal": "Hedef",
		"moves": "Hamle",
		"collect": "%d dilim patlat",
		"hard": "Zor Bölüm",
		"super_hard": "Çok Zor Bölüm",
		"win_title": "Harika!",
		"win_sub": "Bölüm tamamlandı",
		"continue": "Devam",
		"lose_title": "Az kaldı!",
		"lose_sub": "Hedefe sadece %d dilim kaldı",
		"retry": "Tekrar Dene",
		"map": "Harita",
		"paused": "Duraklatıldı",
		"resume": "Devam Et",
		"restart": "Yeniden Başla",
		"settings": "Ayarlar",
		"sound": "Ses",
		"vibrate": "Titreşim",
		"language": "Dil",
		"on": "Açık",
		"off": "Kapalı",
		"close": "Kapat",
		"combo": "Kombo x%d",
		"great": "Süper!",
		"amazing": "Muhteşem!",
		"incredible": "İnanılmaz!",
		"tut1": "Alttaki yığını sürükleyip boş bir peteğe bırak!",
		"tut2": "Aynı renkler birbirine akar. 10 olunca patlar!",
		"tut3": "Hedefe ulaşmak için dilim patlat. Tahta dolarsa kaybedersin!",
		"locked_hint": "Kilitli petekler yanında patlama olunca açılır",
		"stars_total": "%d",
		"new_best": "Yeni rekor!",
		"tap_continue": "Devam etmek için dokun",
		"by": "Matefox",
		"world_1": "Çiçek Bahçesi",
		"world_2": "Ayçiçeği Tarlası",
		"world_3": "Lavanta Vadisi",
		"world_4": "Gece Bahçesi",
		"coins": "Altın",
		"lives": "Can",
		"full": "Dolu",
		"shop": "Mağaza",
		"buy": "Al",
		"not_enough": "Yeterli altının yok",
		"no_lives_title": "Canın kalmadı",
		"no_lives_sub": "Yeni can: %s",
		"refill": "Canları doldur",
		"hammer": "Çekiç",
		"shuffle": "Karıştır",
		"swap": "Takas",
		"bomb": "Renk Bombası",
		"hammer_d": "Seçtiğin yığını yok eder",
		"shuffle_d": "Alttaki yığınları yeniler",
		"swap_d": "İki yığının yerini değiştirir",
		"bomb_d": "Bir rengi tahtanın her yerinden patlatır",
		"tap_stack": "Bir yığına dokun",
		"tap_two": "Yer değiştirecek iki yığına dokun",
		"cancel": "Vazgeç",
		"continue_coins": "+3 boş petek",
		"daily_title": "Günlük Ödül",
		"day": "Gün %d",
		"claim": "Topla",
		"come_back": "Yarın yine gel, ödüller büyüyor!",
		"hive": "Kovan",
		"hive_title": "Kovanım",
		"hive_sub": "Yıldızlarınla kovanını süsle",
		"hive_done": "Kovan tamamlandı! Yenisi yakında.",
		"build": "Kur",
		"reward": "Ödül",
		"lose_life_warn": "Çıkarsan 1 can kaybedersin",
		"booster_intro": "Güçlendiricilerle zor anlardan kurtul!",
		"hive_items": ["Bal Kavanozu", "Çiçek Saksısı", "Petek Raf", "Bal Fıçısı", "Fener", "Salıncak", "Ayçiçekleri", "Bal Fıskiyesi", "Kraliçe Tahtı", "Altın Taç"],
	},
	"en": {
		"play": "PLAY",
		"level": "Level %d",
		"level_short": "Level",
		"goal": "Goal",
		"moves": "Moves",
		"collect": "Pop %d pieces",
		"hard": "Hard Level",
		"super_hard": "Super Hard Level",
		"win_title": "Awesome!",
		"win_sub": "Level complete",
		"continue": "Continue",
		"lose_title": "So close!",
		"lose_sub": "Only %d pieces left to the goal",
		"retry": "Try Again",
		"map": "Map",
		"paused": "Paused",
		"resume": "Resume",
		"restart": "Restart",
		"settings": "Settings",
		"sound": "Sound",
		"vibrate": "Vibration",
		"language": "Language",
		"on": "On",
		"off": "Off",
		"close": "Close",
		"combo": "Combo x%d",
		"great": "Great!",
		"amazing": "Amazing!",
		"incredible": "Incredible!",
		"tut1": "Drag a stack from below onto an empty cell!",
		"tut2": "Same colors flow together. 10 in a row pop!",
		"tut3": "Pop pieces to reach the goal. Don't let the board fill up!",
		"locked_hint": "Locked cells open when something pops next to them",
		"stars_total": "%d",
		"new_best": "New best!",
		"tap_continue": "Tap to continue",
		"by": "Matefox",
		"world_1": "Flower Garden",
		"world_2": "Sunflower Field",
		"world_3": "Lavender Valley",
		"world_4": "Night Garden",
		"coins": "Coins",
		"lives": "Lives",
		"full": "Full",
		"shop": "Shop",
		"buy": "Buy",
		"not_enough": "Not enough coins",
		"no_lives_title": "Out of lives",
		"no_lives_sub": "Next life in %s",
		"refill": "Refill lives",
		"hammer": "Hammer",
		"shuffle": "Shuffle",
		"swap": "Swap",
		"bomb": "Color Bomb",
		"hammer_d": "Destroys the stack you pick",
		"shuffle_d": "Replaces the stacks below",
		"swap_d": "Swaps two stacks",
		"bomb_d": "Pops one color everywhere",
		"tap_stack": "Tap a stack",
		"tap_two": "Tap two stacks to swap",
		"cancel": "Cancel",
		"continue_coins": "+3 free cells",
		"daily_title": "Daily Reward",
		"day": "Day %d",
		"claim": "Claim",
		"come_back": "Come back tomorrow, rewards grow!",
		"hive": "Hive",
		"hive_title": "My Hive",
		"hive_sub": "Decorate your hive with stars",
		"hive_done": "Hive complete! A new one is coming soon.",
		"build": "Build",
		"reward": "Reward",
		"lose_life_warn": "Leaving costs 1 life",
		"booster_intro": "Use boosters to get out of tight spots!",
		"hive_items": ["Honey Jar", "Flower Pot", "Honeycomb Shelf", "Honey Barrel", "Lantern", "Swing", "Sunflowers", "Honey Fountain", "Queen's Throne", "Golden Crown"],
	},
}


func _ready() -> void:
	var saved: String = str(Save.data.get("lang", ""))
	if saved == "tr" or saved == "en":
		lang = saved
	else:
		lang = "tr" if OS.get_locale_language() == "tr" else "en"


func t(key: String) -> String:
	return str(S[lang].get(key, key))


func arr(key: String) -> Array:
	return S[lang].get(key, [])


func f(key: String, value) -> String:
	return t(key) % value


func set_lang(l: String) -> void:
	lang = l
	Save.set_opt("lang", l)
	changed.emit()
