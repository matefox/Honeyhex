class_name Main
extends Node
## Ekran yöneticisi: açılış -> menü -> harita -> oyun

const SplashS := preload("res://scripts/splash.gd")
const MenuS := preload("res://scripts/menu.gd")
const MapS := preload("res://scripts/map.gd")
const GameS := preload("res://scripts/game.gd")

var bg: Bg
var ui_root: Control
var current: Control
var fade: ColorRect
var shot := ""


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
	current.done.connect(func(): _go(_make_menu()))


func _make_menu() -> Control:
	var m: Control = MenuS.new()
	m.play.connect(func(): _go(_make_map()))
	m.settings.connect(func(): SettingsPopup.new().build().open(ui_root))
	return m


func _make_map() -> Control:
	var m: Control = MapS.new()
	m.start_level.connect(func(lvl: int): _go(_make_game(lvl)))
	m.back.connect(func(): _go(_make_menu()))
	return m


func _make_game(lvl: int) -> Control:
	var g: Control = GameS.new()
	g.n = lvl
	g.to_map.connect(func(): _go(_make_map()))
	g.play_level.connect(func(x: int): _go(_make_game(x)))
	return g


func _show(scr: Control) -> void:
	if current:
		current.queue_free()
	current = scr
	ui_root.add_child(scr)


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
			Save.data["level"] = lvl
			for i in range(1, lvl):
				Save.data["stars"][str(i)] = 1 + (i * 7) % 3
			_show(_make_map())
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
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	img.save_png("/tmp/shots/%s.png" % shot.replace(":", "_"))
	get_tree().quit()
