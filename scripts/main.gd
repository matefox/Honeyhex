class_name Main
extends Node
## Ekran yöneticisi: açılış -> menü -> harita -> oyun

const SplashS := preload("res://scripts/splash.gd")
const IntroS := preload("res://scripts/intro.gd")
const MenuS := preload("res://scripts/menu.gd")
const MapS := preload("res://scripts/map.gd")
const GameS := preload("res://scripts/game.gd")
const HiveS := preload("res://scripts/hive.gd")

var bg: Bg
var ui_root: Control
var current: Control
var fade: ColorRect
var shot := ""
static var inst: Main
static var force_winter := false


static func is_winter() -> bool:
	var m := int(Time.get_datetime_dict_from_system()["month"])
	return force_winter or m == 12 or m == 1 or m == 2


static func set_theme(world: int) -> void:
	if inst == null:
		return
	var b = inst.get("bg")
	if b:
		b.call("apply_world", world, is_winter())


static func safe_top() -> float:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return 0.0
	var win := DisplayServer.window_get_size()
	var safe := DisplayServer.get_display_safe_area()
	var vp := tree.root.get_visible_rect().size
	if win.y <= 0:
		return 0.0
	return maxf(0.0, float(safe.position.y) * vp.y / float(win.y))


func _ready() -> void:
	inst = self
	CbSym.enabled = bool(Save.data.get("colorblind", false))
	for a in OS.get_cmdline_user_args():
		if a == "--winter":
			force_winter = true
		elif a.begins_with("--lang="):
			Loc.lang = a.substr(7)
		elif a == "--cb":
			CbSym.enabled = true
	Loc.changed.connect(_on_lang)
	bg = Bg.new()
	add_child(bg)
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_root)
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	fade = ColorRect.new()
	fade.color = Color("#FFF3D1")
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.modulate.a = 0.0
	layer.add_child(fade)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			shot = a.substr(7)
	if shot != "":
		_run_shot()
		return
	_show(SplashS.new())
	current.done.connect(_show_intro)


## Matefox logosundan sonra Honeyhex girişi; bitince menüye fark edilmeden geçilir
func _show_intro() -> void:
	var intro: Control = IntroS.new()
	_show(intro)
	intro.done.connect(func():
		var m := _make_menu()
		m.set("t", intro.get("t"))
		m.set("from_intro", true)
		_show(m)
	)


func _make_menu() -> Control:
	var m: Control = MenuS.new()
	m.play.connect(func(): _go(_make_map()))
	m.settings.connect(func(): SettingsPopup.new().build().open(ui_root))
	m.endless.connect(func(): _go(_make_endless()))
	return m


func _make_endless() -> Control:
	var g: Control = GameS.new()
	g.endless = true
	g.to_map.connect(func(): _go(_make_menu()))
	g.play_endless.connect(func(): _go(_make_endless()))
	return g


func _make_map(no_lives := false) -> Control:
	var m: Control = MapS.new()
	m.start_level.connect(_start_level)
	m.back.connect(func(): _go(_make_menu()))
	m.open_hive.connect(func(): _go(_make_hive()))
	m.show_no_lives = no_lives
	return m


func _make_hive() -> Control:
	var h: Control = HiveS.new()
	h.back.connect(func(): _go(_make_map()))
	return h


## Can varsa bölümü başlat, yoksa haritada "can bitti" penceresi
func _start_level(lvl: int) -> void:
	if Save.lives() <= 0:
		if current and current.get_script() == MapS:
			ShopPopups.no_lives(ui_root)
		else:
			_go(_make_map(true))
		return
	_go(_make_game(lvl))


func _make_game(lvl: int) -> Control:
	var g: Control = GameS.new()
	g.n = lvl
	g.to_map.connect(func(): _go(_make_map()))
	g.play_level.connect(_start_level)
	return g


func _show(scr: Control) -> void:
	if current:
		current.queue_free()
	current = scr
	if scr.get_script() != GameS:
		set_theme(0)
		if scr.get_script() != SplashS:
			Sfx.music("menu")
	else:
		Sfx.music("world3" if scr.get("endless") else "world%d" % LevelGen.world_of(int(scr.get("n"))))
	ui_root.add_child(scr)


## Dil değişince açık ekranı yeni dille yeniden kur
func _on_lang() -> void:
	if current == null:
		return
	var sc: Script = current.get_script()
	if sc == MenuS:
		_show(_make_menu())
	elif sc == MapS:
		_show(_make_map())
	elif sc == HiveS:
		_show(_make_hive())


func _go(scr: Control) -> void:
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 1.0, 0.18)
	await tw.finished
	_show(scr)
	var tw2 := create_tween()
	tw2.tween_property(fade, "modulate:a", 0.0, 0.22)
	await tw2.finished
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if current and current.get_script() == GameS:
			current._on_pause()
		elif current and current.get_script() == MapS:
			_go(_make_menu())


# ---------- Ekran görüntüsü (geliştirme testi) ----------

func _run_shot() -> void:
	var parts := shot.split(":")
	var what := parts[0]
	var lvl := int(parts[1]) if parts.size() > 1 else 1
	var steps := int(parts[2]) if parts.size() > 2 else 0
	var wait := 1.2
	match what:
		"splash":
			_show(SplashS.new())
			wait = 0.9
		"menu":
			Save.data["level"] = lvl
			_show(_make_menu())
		"icon", "iconfg":
			bg.visible = false
			var ic: Control = load("res://scripts/icon_art.gd").new()
			ic.with_bg = what == "icon"
			ic.position = Vector2.ZERO
			ic.size = Vector2(1080, 1080)
			ui_root.add_child(ic)
			if what == "icon":
				var b := Bee.new()
				b.size_px = 170
				b.position = Vector2(780, 330)
				b.t = 1.0
				ui_root.add_child(b)
			RenderingServer.set_default_clear_color(Color(0, 0, 0, 0))
			get_viewport().transparent_bg = true
			wait = 0.4
		"map":
			Save.data["daily_day"] = Save._today()
			Save.data["level"] = lvl
			for i in range(1, lvl):
				Save.data["stars"][str(i)] = 1 + (i * 7) % 3
			_show(_make_map())
		"hive":
			for i in range(1, 15):
				Save.data["stars"][str(i)] = 3
			Save.data["hive"] = [0, 2, 4, 8]
			Save.data["stars_spent"] = 13
			_show(_make_hive())
		"daily":
			Save.data["daily_day"] = Save._today() - 1
			Save.data["daily_streak"] = 3
			_show(_make_map())
			wait = 1.6
		"shop":
			Save.data["daily_day"] = Save._today()
			Save.data["lives"] = 3
			Save.data["life_time"] = Save._now() - 600
			_show(_make_map())
			await get_tree().create_timer(0.8).timeout
			ShopPopups.shop(current)
		"nolives":
			Save.data["daily_day"] = Save._today()
			Save.data["lives"] = 0
			Save.data["life_time"] = Save._now() - 400
			_show(_make_map(true))
			wait = 1.8
		"boostuse":
			var gu: Control = _make_game(lvl)
			gu.seed_override = 77
			_show(gu)
			await get_tree().create_timer(2.8).timeout
			var cells: Array = []
			for c in gu.board.stacks.keys():
				if gu.board.has_tiles(c):
					cells.append(c)
			print("stacks before: ", cells.size(), " cleared ", gu.board.cleared)
			gu._on_booster("hammer")
			await gu._booster_tap(gu.board_root.to_global(Hex.to_pixel(cells[0], gu.R)))
			print("after hammer: busy=", gu.busy, " cleared ", gu.board.cleared)
			gu._on_booster("bomb")
			var c2: Vector2i = cells[1]
			await gu._booster_tap(gu.board_root.to_global(Hex.to_pixel(c2, gu.R)))
			print("after bomb: cleared ", gu.board.cleared, " busy=", gu.busy)
			gu._on_booster("swap")
			var a: Vector2i = Vector2i(999, 999)
			var b: Vector2i = Vector2i(999, 999)
			for c in gu.board.stacks.keys():
				if gu.board.has_tiles(c) and a == Vector2i(999, 999):
					a = c
				elif gu.board.is_empty_cell(c) and b == Vector2i(999, 999):
					b = c
			await gu._booster_tap(gu.board_root.to_global(Hex.to_pixel(a, gu.R)))
			await gu._booster_tap(gu.board_root.to_global(Hex.to_pixel(b, gu.R)))
			print("after swap: busy=", gu.busy)
			gu._on_booster("shuffle")
			await get_tree().create_timer(1.2).timeout
			print("after shuffle: busy=", gu.busy, " boosters ", Save.data["boosters"], " coins ", Save.coins())
			wait = 0.5
		"boost":
			var gb: Control = _make_game(lvl)
			gb.seed_override = 77
			_show(gb)
			await get_tree().create_timer(2.8).timeout
			gb._on_booster("hammer")
			wait = 0.6
		"langpick":
			_show(_make_menu())
			await get_tree().create_timer(0.3).timeout
			var sp := SettingsPopup.new().build()
			sp.open(ui_root)
			await get_tree().create_timer(0.3).timeout
			LangPopup.new().build(sp).open(ui_root)
		"profile", "chest":
			Save.data["daily_day"] = Save._today()
			Save.data["level"] = 64
			for i in range(1, 64):
				Save.data["stars"][str(i)] = 1 + (i * 7) % 3
			Save.data["tiles_cleared"] = 12400
			Save.data["best_combo"] = 5
			Save.data["endless_best"] = 3200
			Save.data["levels_won"] = 70
			Save.data["chests"] = 5
			_show(_make_map())
			await get_tree().create_timer(0.8).timeout
			if what == "profile":
				ExtraPopups.profile(current)
			else:
				var cp := ExtraPopups.chest(current)
				if steps > 0:
					await get_tree().create_timer(0.6).timeout
					var btns: Array = cp.vbox.get_children().filter(func(x): return x is Button)
					btns[-1].pressed.emit()
			wait = 1.5
		"world":
			Save.data["seen_world"] = 1
			Save.data["boosters_intro"] = true
			var gw: Control = _make_game(16)
			_show(gw)
			wait = float(steps) / 10.0 if steps > 0 else 1.2
		"gift":
			Save.data["streak"] = 3
			Save.data["boosters_intro"] = true
			var gg: Control = _make_game(lvl)
			_show(gg)
			wait = float(steps) / 10.0 if steps > 0 else 3.2
		"undo", "hint":
			Save.data["boosters_intro"] = true
			var gu2: Control = _make_game(lvl)
			gu2.seed_override = 1234
			_show(gu2)
			await get_tree().create_timer(2.8).timeout
			if what == "hint":
				await get_tree().create_timer(9.8).timeout
			else:
				gu2.auto_bot = true
				gu2._bot_step()
				await get_tree().create_timer(2.0).timeout
				gu2.auto_bot = false
				while gu2.busy:
					await get_tree().process_frame
				print("after move: moves=", gu2.moves, " stacks=", gu2.views.size(), " undo=", Save.booster_count("undo"))
				gu2._on_booster("undo")
				await get_tree().create_timer(1.0).timeout
				print("after undo: moves=", gu2.moves, " stacks=", gu2.views.size(), " undo=", Save.booster_count("undo"), " busy=", gu2.busy)
			wait = 0.6
		"settings":
			_show(_make_menu())
			await get_tree().create_timer(0.3).timeout
			SettingsPopup.new().build().open(ui_root)
		"win", "lose":
			var g2: Control = _make_game(lvl)
			g2.seed_override = 99
			_show(g2)
			await get_tree().create_timer(2.6).timeout
			g2.moves = 12
			if what == "win":
				g2.board.cleared = g2.lv["goal"]
				g2._win()
			else:
				g2.board.cleared = int(g2.lv["goal"] * 0.8)
				g2._lose()
			wait = 2.6
		"endless":
			Save.data["level"] = 20
			Save.data["endless_best"] = 1800
			var ge: Control = _make_endless()
			ge.seed_override = 5
			ge.auto_bot = true
			_show(ge)
			Engine.time_scale = 3.0
			while ge.moves < steps and not ge.ended:
				await get_tree().create_timer(0.3).timeout
			ge.auto_bot = false
			Engine.time_scale = 1.0
			wait = 2.5
		"tasks":
			Save.data["daily_day"] = Save._today()
			Save.ensure_week()
			Save.task_add("pop", 9999)
			Save.task_add("win", 3)
			_show(_make_map())
			await get_tree().create_timer(0.8).timeout
			ShopPopups.tasks(current)
		"game", "auto":
			var g: Control = _make_game(lvl)
			g.seed_override = 1234
			g.auto_bot = what == "auto"
			_show(g)
			wait = 3.0
			if steps > 0:
				Engine.time_scale = 3.0
				while g.moves < steps and not g.ended:
					await get_tree().create_timer(0.3).timeout
				g.auto_bot = false
				Engine.time_scale = 1.0
				wait = float(parts[3]) if parts.size() > 3 else 0.2
	if OS.get_cmdline_user_args().has("--perf"):
		var t_proc := 0.0
		var frames := 0
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 3000:
			await get_tree().process_frame
			t_proc += Performance.get_monitor(Performance.TIME_PROCESS)
			frames += 1
		var counts := {}
		var stack := [get_tree().root]
		while not stack.is_empty():
			var nd: Node = stack.pop_back()
			var k := nd.get_class() + ("/" + str(nd.get_script().get_global_name()) if nd.get_script() else "")
			counts[k] = int(counts.get(k, 0)) + 1
			for ch in nd.get_children():
				stack.append(ch)
		print("NODES ", counts)
		print("PERF %s fps=%d frames=%d avg_process_ms=%.2f draw_calls=%d objects=%d" % [shot, Engine.get_frames_per_second(), frames,
			t_proc / frames * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	img.save_png("/tmp/shots/%s.png" % shot.replace(":", "_"))
	get_tree().quit()
