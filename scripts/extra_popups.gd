class_name ExtraPopups
## Yıldız sandığı ve profil / başarımlar pencereleri

## Başarım basamakları (bronz, gümüş, altın)
const ACH := [
	{"key": "st_levels", "icon": "check", "tiers": [10, 50, 150]},
	{"key": "st_stars", "icon": "star", "tiers": [30, 150, 450]},
	{"key": "st_tiles", "icon": "hive", "tiers": [1000, 10000, 50000]},
	{"key": "st_combo", "icon": "bomb", "tiers": [3, 5, 7]},
	{"key": "st_endless", "icon": "trophy", "tiers": [2000, 6000, 15000]},
]
const MEDALS := [Color("#D08A4E"), Color("#C4CCD6"), Color("#FFC531")]


static func stat_value(key: String) -> int:
	match key:
		"st_levels":
			return int(Save.data.get("levels_won", 0))
		"st_stars":
			return Save.total_stars()
		"st_tiles":
			return int(Save.data.get("tiles_cleared", 0))
		"st_combo":
			return int(Save.data.get("best_combo", 0))
		"st_endless":
			return int(Save.data.get("endless_best", 0))
	return 0


static func medals_earned() -> int:
	var n := 0
	for a in ACH:
		for t in a["tiers"]:
			if stat_value(a["key"]) >= int(t):
				n += 1
	return n


## Bir ödül sözlüğünü simge + sayı olarak göster
static func reward_row(r: Dictionary) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 30)
	for k in r.keys():
		var one := HBoxContainer.new()
		one.add_theme_constant_override("separation", 6)
		var ic := IconDraw.new()
		ic.kind = "coin" if k == "coins" else str(k)
		if k != "coins":
			ic.bg = Pal.ORANGE
		ic.custom_minimum_size = Vector2(96, 96)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		one.add_child(ic)
		one.add_child(UI.label("+" + str(r[k]), 60, Color("#E89E00"), 10, Color.WHITE))
		h.add_child(one)
	return h


# ---------------- Yıldız sandığı ----------------

static func chest(parent: Node, on_change: Callable = Callable()) -> GamePopup:
	var p := GamePopup.new()
	p.set_title(Loc.t("chest"), Color("#D9853A"))
	p.add_text(Loc.t("chest_sub"), 42, Pal.BROWN_SOFT)
	var art := ChestArt.new()
	art.custom_minimum_size = Vector2(300, 260)
	art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add(art)
	var bar := StarProgress.new()
	bar.custom_minimum_size = Vector2(620, 90)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.add(bar)
	var rewards := VBoxContainer.new()
	rewards.custom_minimum_size = Vector2(0, 0)
	p.add(rewards)
	var ready := Save.chests_ready() > 0
	var btn := p.add_button((Loc.t("open") + " x%d" % Save.chests_ready()) if ready else Loc.t("close"),
		Pal.GREEN if ready else Pal.ORANGE, func(): pass, 560, 150, 64)
	btn.pressed.connect(func():
		if Save.chests_ready() <= 0:
			p.close()
			return
		var r := Save.open_chest()
		Sfx.play("unlock")
		Sfx.play("win", 1.15, -4.0)
		Sfx.buzz(40)
		art.pivot_offset = art.size / 2.0
		var tw := art.create_tween()
		tw.tween_property(art, "scale", Vector2(1.25, 0.8), 0.1)
		tw.tween_property(art, "scale", Vector2(0.9, 1.15), 0.1)
		tw.tween_property(art, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		W.burst(p, art.global_position + art.size / 2.0, Color("#FFC531"), 30, 800, 1.5)
		for ch in rewards.get_children():
			ch.queue_free()
		var row := reward_row(r)
		rewards.add_child(row)
		row.modulate.a = 0.0
		row.create_tween().tween_property(row, "modulate:a", 1.0, 0.25)
		bar.queue_redraw()
		var left := Save.chests_ready()
		btn.text = (Loc.t("open") + " x%d" % left) if left > 0 else Loc.t("close")
		if on_change.is_valid():
			on_change.call())
	p.open(parent)
	if ready:
		var tw2 := art.create_tween().set_loops(4)
		art.pivot_offset = Vector2(150, 200)
		tw2.tween_property(art, "rotation", 0.06, 0.08)
		tw2.tween_property(art, "rotation", -0.06, 0.08)
		tw2.tween_property(art, "rotation", 0.0, 0.08)
		tw2.tween_interval(0.5)
	return p


# ---------------- Profil ----------------

static func profile(parent: Node) -> GamePopup:
	var p := GamePopup.new()
	p.set_title(Loc.t("profile"), Pal.BLUE)
	p.vbox.add_theme_constant_override("separation", 18)
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 20)
	var bee := Bee.new()
	bee.size_px = 64
	var bh := Control.new()
	bh.custom_minimum_size = Vector2(150, 140)
	bee.position = Vector2(75, 75)
	bh.add_child(bee)
	head.add_child(bh)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", -10)
	var t1 := UI.label(Loc.t("achievements"), 52, Pal.BROWN, 0)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hv.add_child(t1)
	var t2 := UI.label("%d / %d" % [medals_earned(), ACH.size() * 3], 64, Color("#E89E00"), 10, Color.WHITE)
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hv.add_child(t2)
	head.add_child(hv)
	p.add(head)
	for a in ACH:
		var row := AchRow.new()
		row.data = a
		row.value = stat_value(a["key"])
		row.custom_minimum_size = Vector2(760, 132)
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		p.add(row)
	p.add_button(Loc.t("close"), Pal.GREEN, p.close, 460, 130, 56)
	p.open(parent)
	return p
