extends Control
## Oyun ekranı: tahta, alttaki yığınlar, hedef göstergesi, animasyonlar

signal to_map
signal play_level(n: int)

const NONE := Vector2i(999, 999)
const TRAY_SCALE := 0.7

var n := 1
var lv: Dictionary
var board := Board.new()
var rng := RandomNumberGenerator.new()
var seed_override := -1
var auto_bot := false

var R := 80.0
var T := 13.0
var board_root: Node2D
var board_draw: BoardDraw
var fx: Node2D
var tray_root: Node2D
var top_fx: Node2D
var views := {}        # Vector2i -> StackView
var lock_views := {}   # Vector2i -> LockView
var tray: Array = [null, null, null]
var tray_views: Array = [null, null, null]
var tray_pos: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var board_origin := Vector2.ZERO

var busy := true
var ended := false
var popup_open := false
var drag_i := -1
var drag_touch := -1
var hover := NONE
var moves := 0
var shown_cleared := 0.0

var hud_panel: Panel
var goal_bar: GoalBar
var level_l: Label
var moves_l: Label
var moves_t: Label
var pause_btn: Button
var tier_pill: Control
var bee: Bee
var tut_step := 0
var bubble: PanelContainer
var finger: Node2D


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	lv = LevelGen.get_level(n)
	if seed_override >= 0:
		rng.seed = seed_override
	else:
		rng.randomize()
	board.setup(lv["cells"])
	for c in lv["locked"].keys():
		board.locks[c] = lv["locked"][c]
	for c in lv["prefill"].keys():
		board.stacks[c] = lv["prefill"][c].duplicate()

	board_root = Node2D.new()
	add_child(board_root)
	board_draw = BoardDraw.new()
	board_draw.board = board
	board_root.add_child(board_draw)
	fx = Node2D.new()
	fx.z_index = 900
	board_root.add_child(fx)
	tray_root = Node2D.new()
	tray_root.z_index = 1000
	add_child(tray_root)
	_build_hud()
	top_fx = Node2D.new()
	top_fx.z_index = 2500
	add_child(top_fx)

	_layout()
	_build_views()
	resized.connect(_on_resized)
	_intro()


# ---------------- Yerleşim ----------------

func _layout() -> void:
	var sz := size
	if sz.x <= 0:
		sz = get_viewport_rect().size
	var top := Main.safe_top()
	var hud_h := 330.0
	var tray_h := 400.0
	var minp := Vector2(1e9, 1e9)
	var maxp := Vector2(-1e9, -1e9)
	for c in lv["cells"]:
		var p := Hex.to_pixel(c, 1.0)
		minp = minp.min(p)
		maxp = maxp.max(p)
	var wu := maxp.x - minp.x + sqrt(3.0) * 1.1
	var hu := maxp.y - minp.y + 2.0 * Hex.SQ
	var avail_h := sz.y - top - hud_h - tray_h - 40.0
	R = minf(sz.x * 0.95 / wu, avail_h / (hu + 1.2))
	R = minf(R, 105.0)
	T = R * 0.16
	board_draw.R = R
	board_draw.T = T
	var center_units := (minp + maxp) / 2.0
	board_origin = Vector2(sz.x / 2.0, top + hud_h + 30.0 + avail_h / 2.0 + R * 0.45) - center_units * R
	board_root.position = board_origin
	var ty := sz.y - tray_h * 0.48
	for i in 3:
		tray_pos[i] = Vector2(sz.x * (0.2 + 0.3 * i), ty)
	_layout_hud(sz, top, hud_h)
	board_draw.queue_redraw()


func _on_resized() -> void:
	if busy or drag_i >= 0:
		return
	var old_r := R
	_layout()
	if absf(old_r - R) > 0.5:
		_build_views()
		for i in 3:
			if tray[i] != null:
				_make_tray_view(i, false)


func _build_views() -> void:
	for v in views.values():
		v.queue_free()
	views.clear()
	for v in lock_views.values():
		v.queue_free()
	lock_views.clear()
	for c in board.stacks.keys():
		if board.has_tiles(c):
			var v := _new_view(c)
			v.build(board.stacks[c])
	for c in board.locks.keys():
		if int(board.locks[c]) > 0:
			var lk := LockView.new().setup(R, T, int(board.locks[c]))
			lk.position = Hex.to_pixel(c, R)
			lk.z_index = _z_for(c)
			board_root.add_child(lk)
			lock_views[c] = lk


func _new_view(c: Vector2i) -> StackView:
	var v := StackView.new().setup(R, T)
	v.position = Hex.to_pixel(c, R)
	v.z_index = _z_for(c)
	board_root.add_child(v)
	views[c] = v
	return v


func _z_for(c: Vector2i) -> int:
	return 200 + int(Hex.to_pixel(c, R).y / 4.0)


# ---------------- Üst bilgi alanı ----------------

func _build_hud() -> void:
	hud_panel = Panel.new()
	var sb := UI.box(Color(1, 0.97, 0.88, 0.92), 0, 0, Color.TRANSPARENT, 0, 16)
	sb.corner_radius_bottom_left = 70
	sb.corner_radius_bottom_right = 70
	sb.border_width_bottom = 12
	sb.border_color = Color("#F6C25B")
	hud_panel.add_theme_stylebox_override("panel", sb)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_panel)
	pause_btn = UI.icon_button("pause", Pal.ORANGE, 130)
	pause_btn.pressed.connect(_on_pause)
	add_child(pause_btn)
	level_l = UI.label(Loc.f("level", n), 66, Pal.BROWN, 0)
	add_child(level_l)
	goal_bar = GoalBar.new()
	goal_bar.goal = lv["goal"]
	goal_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(goal_bar)
	moves_t = UI.label(Loc.t("moves"), 38, Pal.BROWN_SOFT, 0, Pal.BROWN, false)
	add_child(moves_t)
	moves_l = UI.label("0", 70, Pal.BROWN, 0)
	add_child(moves_l)
	if lv["tier"] > 0:
		var txt := Loc.t("super_hard") if lv["tier"] == 2 else Loc.t("hard")
		var col := Color("#B04BE0") if lv["tier"] == 2 else Color("#FF5A3C")
		var pc := PanelContainer.new()
		var psb := UI.box(col, 30)
		psb.content_margin_left = 30
		psb.content_margin_right = 30
		pc.add_theme_stylebox_override("panel", psb)
		pc.add_child(UI.label(txt, 36, Color.WHITE, 6, Pal.shade(col, 0.5)))
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pc)
		tier_pill = pc
	bee = Bee.new()
	bee.size_px = 62
	add_child(bee)
	for node in [hud_panel, pause_btn, level_l, goal_bar, moves_t, moves_l, tier_pill, bee]:
		if node != null:
			node.z_index = 1200


func _layout_hud(sz: Vector2, top: float, hud_h: float) -> void:
	hud_panel.position = Vector2(0, -20)
	hud_panel.size = Vector2(sz.x, top + hud_h + 20)
	pause_btn.size = pause_btn.custom_minimum_size
	pause_btn.position = Vector2(40, top + 40)
	level_l.size = Vector2(sz.x * 0.5, 90)
	level_l.position = Vector2(sz.x * 0.25, top + 30)
	goal_bar.size = Vector2(sz.x * 0.56, 120)
	goal_bar.position = Vector2(sz.x * 0.22, top + 140)
	moves_t.size = Vector2(200, 50)
	moves_t.position = Vector2(sz.x - 240, top + 50)
	moves_l.size = Vector2(200, 90)
	moves_l.position = Vector2(sz.x - 240, top + 95)
	if tier_pill:
		tier_pill.reset_size()
		tier_pill.position = Vector2(sz.x / 2.0 - tier_pill.size.x / 2.0, top + hud_h - 40)
	bee.position = Vector2(sz.x - 140, top + hud_h + 40)


func _goal_target() -> Vector2:
	return goal_bar.position + Vector2(goal_bar.size.y * 0.55, goal_bar.size.y * 0.5)


# ---------------- Giriş ----------------

func _intro() -> void:
	busy = true
	board_root.scale = Vector2(0.85, 0.85)
	board_root.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(board_root, "modulate:a", 1.0, 0.35)
	tw.tween_property(board_root, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _banner()
	_refill()
	await get_tree().create_timer(0.35).timeout
	busy = false
	if n == 1 and not Save.data.get("tutorial_done", false):
		tut_step = 1
		_show_bubble(Loc.t("tut1"))
		_show_finger()
	elif n == 6:
		_show_bubble(Loc.t("locked_hint"), 4.5)
	if auto_bot:
		_bot_step()


func _banner() -> void:
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.z_index = 1400
	add_child(holder)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 20)
	holder.add_child(box)
	var col := Pal.ORANGE
	if lv["tier"] == 1:
		col = Color("#FF5A3C")
	elif lv["tier"] == 2:
		col = Color("#B04BE0")
	var rib := UI.ribbon(Loc.f("level", n), col)
	rib.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(rib)
	if lv["tier"] > 0:
		var hl := UI.label(Loc.t("super_hard") if lv["tier"] == 2 else Loc.t("hard"), 64, Color.WHITE, 14, Pal.shade(col, 0.5))
		box.add_child(hl)
	var gl := UI.label(Loc.f("collect", lv["goal"]), 58, Color.WHITE, 14, Pal.BROWN)
	box.add_child(gl)
	await get_tree().process_frame
	box.reset_size()
	box.position = Vector2(size.x / 2.0 - box.size.x / 2.0, size.y * 0.42 - box.size.y / 2.0)
	box.pivot_offset = box.size / 2.0
	box.scale = Vector2(0.3, 0.3)
	box.modulate.a = 0.0
	Sfx.play("whoosh")
	var tw := create_tween()
	tw.tween_property(box, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(box, "modulate:a", 1.0, 0.2)
	tw.tween_interval(1.0)
	tw.tween_property(box, "position:y", box.position.y - 160, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(box, "modulate:a", 0.0, 0.3)
	await tw.finished
	holder.queue_free()


# ---------------- Alttaki yığınlar ----------------

func _refill() -> void:
	for i in 3:
		tray[i] = board.gen_stack(rng, lv["stack"])
		_make_tray_view(i, true)
	Sfx.play("whoosh", 1.1, -4.0)


func _make_tray_view(i: int, animate: bool) -> void:
	if tray_views[i] != null:
		tray_views[i].queue_free()
	var v := StackView.new().setup(R, T)
	v.build(tray[i])
	tray_root.add_child(v)
	v.position = _tray_home(i)
	tray_views[i] = v
	if animate:
		v.scale = Vector2.ZERO
		var tw := create_tween()
		tw.tween_interval(i * 0.08)
		tw.tween_property(v, "scale", Vector2(TRAY_SCALE, TRAY_SCALE), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		v.scale = Vector2(TRAY_SCALE, TRAY_SCALE)


func _tray_home(i: int) -> Vector2:
	var cnt: int = tray[i].size() if tray[i] != null else 0
	return tray_pos[i] + Vector2(0, cnt * T * TRAY_SCALE * 0.5)


# ---------------- Dokunma ----------------

func _unhandled_input(e: InputEvent) -> void:
	if busy or ended or popup_open:
		return
	if e is InputEventScreenTouch:
		if e.pressed and drag_i == -1:
			_try_pick(e.position, e.index)
		elif not e.pressed and e.index == drag_touch:
			_drop()
	elif e is InputEventScreenDrag and e.index == drag_touch:
		_drag_to(e.position)


func _try_pick(pos: Vector2, idx: int) -> void:
	var best := -1
	var best_d := 230.0
	for i in 3:
		if tray_views[i] == null:
			continue
		var d := pos.distance_to(tray_pos[i])
		if d < best_d:
			best_d = d
			best = i
	if best < 0:
		return
	drag_i = best
	drag_touch = idx
	var v: StackView = tray_views[best]
	v.z_index = 500
	var tw := create_tween()
	tw.tween_property(v, "scale", Vector2.ONE, 0.1)
	Sfx.play("pick")
	_drag_to(pos)


func _drag_to(pos: Vector2) -> void:
	var v: StackView = tray_views[drag_i]
	v.position = pos + Vector2(0, -R * 1.9)
	var local := board_root.to_local(v.global_position)
	var best := NONE
	var best_d := R * 1.0
	for c in board.empty_cells():
		var d := local.distance_to(Hex.to_pixel(c, R))
		if d < best_d:
			best_d = d
			best = c
	if best != hover:
		hover = best
		board_draw.hover = hover
		board_draw.queue_redraw()


func _drop() -> void:
	var i := drag_i
	drag_i = -1
	drag_touch = -1
	var c := hover
	hover = NONE
	board_draw.hover = NONE
	board_draw.queue_redraw()
	if c != NONE:
		_place(i, c)
	else:
		var v: StackView = tray_views[i]
		v.z_index = 0
		var tw := create_tween().set_parallel(true)
		tw.tween_property(v, "position", _tray_home(i), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(v, "scale", Vector2(TRAY_SCALE, TRAY_SCALE), 0.22)


# ---------------- Hamle ----------------

func _place(i: int, c: Vector2i) -> void:
	busy = true
	moves += 1
	moves_l.text = str(moves)
	var v: StackView = tray_views[i]
	var stack: Array = tray[i]
	tray[i] = null
	tray_views[i] = null
	var gp := v.global_position
	v.reparent(board_root, false)
	v.position = board_root.to_local(gp)
	v.scale = Vector2.ONE
	v.z_index = _z_for(c)
	views[c] = v
	var target := Hex.to_pixel(c, R)
	var tw := create_tween()
	tw.tween_property(v, "position", target, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(v, "scale", Vector2(1.08, 0.9), 0.06)
	tw.tween_property(v, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK)
	await get_tree().create_timer(0.13).timeout
	Sfx.play("place")
	Sfx.buzz(12)
	W.burst(fx, target + Vector2(0, R * 0.4), Color("#FFE7A0"), 8, 260, 0.7)
	await tw.finished
	var events := board.place(c, stack)
	await _play(events)
	for k in views.keys():
		views[k].update_count()
	await _after_move()


func _after_move() -> void:
	if tut_step > 0:
		_tutorial_next()
	if board.cleared >= int(lv["goal"]):
		await _win()
		return
	if tray[0] == null and tray[1] == null and tray[2] == null:
		_refill()
	if board.empty_cells().is_empty():
		await _lose()
		return
	busy = false
	if auto_bot:
		_bot_step.call_deferred()


func _play(events: Array) -> void:
	var chain := 0
	var total := 0
	for e in events:
		match e["t"]:
			"move":
				await _anim_move(e)
			"clear":
				chain += 1
				total += int(e["n"])
				await _anim_clear(e, chain)
			"unlock":
				_anim_unlock(e)
	if chain >= 2:
		Sfx.play("combo", 1.0 + mini(chain - 2, 4) * 0.06)
		Sfx.buzz(40)
		_big_text(Loc.f("combo", chain), Color("#FFC531"))
		bee.set_mood("wow")
		if chain > int(Save.data.get("best_combo", 0)):
			Save.data["best_combo"] = chain
	elif chain == 1:
		bee.set_mood("happy")
	if total >= 30:
		_big_text(Loc.t("incredible"), Color("#FF5A8A"), 0.6)
	elif total >= 20:
		_big_text(Loc.t("amazing"), Color("#9B6DFF"), 0.6)
	elif chain == 1 and total >= 12:
		_big_text(Loc.t("great"), Color("#3CCB8E"), 0.6)
	if total > 0:
		Save.add_stat("tiles_cleared", total)


func _bez(a: Vector2, c: Vector2, b: Vector2, t: float) -> Vector2:
	return a.lerp(c, t).lerp(c.lerp(b, t), t)


func _anim_move(e: Dictionary) -> void:
	var from: Vector2i = e["from"]
	var to: Vector2i = e["to"]
	var a: StackView = views[from]
	var b: StackView = views[to]
	var base := b.tiles.size()
	var cnt := int(e["n"])
	var last: Tween = null
	var gap := 0.055 if cnt < 6 else 0.04
	for k in cnt:
		var tile := a.detach_top()
		var gp := tile.global_position
		tile.reparent(fx, false)
		tile.position = fx.to_local(gp)
		tile.z_index = k
		var p0 := tile.position
		var p1 := b.position + b.slot_pos(base + k)
		var ctrl := (p0 + p1) / 2.0 + Vector2(0, -R * 1.3)
		var tw := create_tween()
		tw.tween_interval(k * gap)
		tw.tween_method(func(t: float):
			tile.position = _bez(p0, ctrl, p1, t)
			tile.scale = Vector2(1.0 + sin(t * PI) * 0.08, 1.0 - sin(t * PI) * 0.45)
			, 0.0, 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_callback(func():
			b.land(tile, base + k)
			Sfx.play("tile", minf(1.0 + k * 0.05, 1.8), -3.0))
		last = tw
	a.update_count()
	if last:
		await last.finished
	b.update_count()
	if a.tiles.is_empty():
		views.erase(from)
		a.queue_free()


func _anim_clear(e: Dictionary, chain: int) -> void:
	var at: Vector2i = e["at"]
	var v: StackView = views[at]
	var cnt := int(e["n"])
	var col: Color = Pal.TILE[int(e["color"])]
	await get_tree().create_timer(0.06).timeout
	var last: Tween = null
	for k in cnt:
		var tile := v.detach_top()
		var gp := tile.global_position
		tile.reparent(fx, false)
		tile.position = fx.to_local(gp)
		var tw := create_tween()
		tw.tween_interval(k * 0.032)
		tw.tween_property(tile, "flash", 1.0, 0.07)
		tw.parallel().tween_property(tile, "scale", Vector2(1.25, 1.25), 0.07)
		tw.tween_callback(func():
			Sfx.play("pop", minf(0.9 + k * 0.035 + chain * 0.05, 2.0), -2.0)
			W.burst(fx, tile.position, col, 7, 420, 0.8))
		tw.tween_property(tile, "scale", Vector2.ZERO, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_callback(tile.queue_free)
		last = tw
		if k % 2 == 0:
			_drop_to_goal(gp, mini(2, cnt - k), k * 0.032 + 0.1)
	v.update_count()
	if last:
		await last.finished
	if v.tiles.is_empty():
		views.erase(at)
		v.queue_free()
	Sfx.play("clear", 1.0 + (chain - 1) * 0.08)
	Sfx.buzz(25)
	_float_text("+%d" % cnt, board_root.to_global(Hex.to_pixel(at, R)) + Vector2(0, -R), col)
	if cnt >= 12 or chain >= 2:
		_shake(14.0 + chain * 4.0)


func _drop_to_goal(from_global: Vector2, amount: int, delay: float) -> void:
	var d := HoneyDrop.new()
	d.position = from_global
	d.scale = Vector2.ZERO
	top_fx.add_child(d)
	var target := _goal_target()
	var ctrl := from_global.lerp(target, 0.4) + Vector2(rng.randf_range(-200, 200), -150)
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_property(d, "scale", Vector2.ONE, 0.1)
	tw.tween_method(func(t: float): d.position = _bez(from_global, ctrl, target, t), 0.0, 1.0, 0.55) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		shown_cleared = minf(shown_cleared + amount, float(board.cleared))
		goal_bar.value = shown_cleared
		goal_bar.pulse = 1.0
		var pt := create_tween()
		pt.tween_property(goal_bar, "pulse", 0.0, 0.25)
		d.queue_free())


func _anim_unlock(e: Dictionary) -> void:
	var at: Vector2i = e["at"]
	if not lock_views.has(at):
		return
	var lk: LockView = lock_views[at]
	var left := int(e["left"])
	if left > 0:
		lk.set_left(left)
		Sfx.play("tile", 0.7)
		return
	lock_views.erase(at)
	Sfx.play("unlock")
	W.burst(fx, lk.position, Color("#FFD866"), 18, 500, 1.1)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(lk, "scale", Vector2(1.4, 1.4), 0.25)
	tw.tween_property(lk, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(lk.queue_free)
	board_draw.queue_redraw()


# ---------------- Efekt yardımcıları ----------------

func _float_text(text: String, pos: Vector2, col: Color) -> void:
	var l := UI.label(text, 72, col.lightened(0.2), 14, Pal.shade(col, 0.45))
	l.size = Vector2(300, 100)
	l.position = pos - Vector2(150, 50)
	l.pivot_offset = Vector2(150, 50)
	top_fx.add_child(l)
	l.scale = Vector2(0.4, 0.4)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "position:y", l.position.y - 110, 0.6)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tw.tween_callback(l.queue_free)


func _big_text(text: String, col: Color, delay: float = 0.0) -> void:
	var l := UI.label(text, 120, Color.WHITE, 26, Pal.shade(col, 0.6))
	l.add_theme_color_override("font_color", col.lightened(0.35))
	l.size = Vector2(size.x, 180)
	l.position = Vector2(0, board_origin.y - 90 - (0.0 if delay == 0.0 else -170.0))
	l.pivot_offset = Vector2(size.x / 2.0, 90)
	l.scale = Vector2.ZERO
	top_fx.add_child(l)
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_property(l, "scale", Vector2(1.15, 1.15), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector2.ONE, 0.1)
	tw.tween_interval(0.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.parallel().tween_property(l, "position:y", l.position.y - 80, 0.3)
	tw.tween_callback(l.queue_free)


func _shake(amount: float) -> void:
	var tw := create_tween()
	for i in 6:
		var off := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * amount * (1.0 - i / 6.0)
		tw.tween_property(board_root, "position", board_origin + off, 0.035)
	tw.tween_property(board_root, "position", board_origin, 0.05)


# ---------------- Öğretici ----------------

func _show_bubble(text: String, auto_hide: float = 0.0) -> void:
	_hide_bubble()
	bubble = PanelContainer.new()
	var sb := UI.box(Color.WHITE, 40, 6, Color("#F6C25B"), 0, 12)
	sb.content_margin_left = 40
	sb.content_margin_right = 40
	sb.content_margin_top = 24
	sb.content_margin_bottom = 28
	bubble.add_theme_stylebox_override("panel", sb)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.z_index = 1300
	var l := UI.label(text, 50, Pal.BROWN, 0, Pal.BROWN, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(size.x * 0.72, 0)
	bubble.add_child(l)
	add_child(bubble)
	await get_tree().process_frame
	if not is_instance_valid(bubble):
		return
	bubble.reset_size()
	bubble.position = Vector2(size.x / 2.0 - bubble.size.x / 2.0, Main.safe_top() + 360)
	bubble.pivot_offset = bubble.size / 2.0
	bubble.scale = Vector2(0.5, 0.5)
	var tw := create_tween()
	tw.tween_property(bubble, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bee.set_mood("happy", 1.0)
	if auto_hide > 0.0:
		var b := bubble
		await get_tree().create_timer(auto_hide).timeout
		if is_instance_valid(b) and b == bubble:
			_hide_bubble()


func _hide_bubble() -> void:
	if is_instance_valid(bubble):
		var b := bubble
		bubble = null
		var tw := create_tween()
		tw.tween_property(b, "modulate:a", 0.0, 0.2)
		tw.tween_callback(b.queue_free)


func _show_finger() -> void:
	finger = Finger.new()
	top_fx.add_child(finger)
	var from := tray_pos[1]
	var to := board_root.to_global(Hex.to_pixel(Vector2i(0, 0), R))
	var tw := finger.create_tween().set_loops()
	tw.tween_callback(func(): finger.position = from; finger.modulate.a = 0.0)
	tw.tween_property(finger, "modulate:a", 1.0, 0.25)
	tw.tween_property(finger, "pressed", 1.0, 0.15)
	tw.tween_property(finger, "position", to + Vector2(0, R * 1.9), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(finger, "pressed", 0.0, 0.15)
	tw.tween_property(finger, "modulate:a", 0.0, 0.3)
	tw.tween_interval(0.3)


func _tutorial_next() -> void:
	if is_instance_valid(finger):
		finger.queue_free()
		finger = null
	tut_step += 1
	if tut_step == 2:
		_show_bubble(Loc.t("tut2"))
	elif tut_step == 3:
		_show_bubble(Loc.t("tut3"), 5.0)
	else:
		tut_step = 0
		Save.set_opt("tutorial_done", true)


# ---------------- Duraklat / Bitiş ----------------

func _on_pause() -> void:
	if busy or ended or popup_open:
		return
	popup_open = true
	var p := GamePopup.new()
	p.set_title(Loc.t("paused"), Pal.ORANGE)
	p.add_button(Loc.t("resume"), Pal.GREEN, func(): p.close())
	p.add_button(Loc.t("restart"), Pal.ORANGE, func(): play_level.emit(n))
	p.add_button(Loc.t("settings"), Pal.BLUE, func():
		var s := SettingsPopup.new().build()
		s.open(self))
	p.add_button(Loc.t("map"), Color("#8A6A45"), func(): to_map.emit())
	p.closed.connect(func(): popup_open = false)
	p.open(self)


func _stars() -> int:
	var par := int(lv["par"])
	if moves <= par:
		return 3
	if moves <= int(par * 1.3):
		return 2
	return 1


func _win() -> void:
	ended = true
	busy = true
	_hide_bubble()
	shown_cleared = board.cleared
	goal_bar.value = shown_cleared
	await get_tree().create_timer(0.7).timeout
	var stars := _stars()
	Save.complete_level(n, stars)
	Sfx.play("win")
	Sfx.buzz(60)
	bee.set_mood("happy", 3.0)
	_confetti()
	var p := GamePopup.new()
	p.set_title(Loc.t("win_title"), Pal.GREEN)
	var sr := StarRow.new()
	sr.custom_minimum_size = Vector2(600, 220)
	p.add(sr)
	p.add_text(Loc.f("level", n) + " · " + Loc.t("moves") + " " + str(moves), 52, Pal.BROWN_SOFT)
	p.add_button(Loc.t("continue"), Pal.GREEN, func(): play_level.emit(n + 1), 620, 160, 72)
	p.add_button(Loc.t("map"), Pal.BLUE, func(): to_map.emit(), 460, 130, 56)
	popup_open = true
	await p.open(self)
	await get_tree().create_timer(0.3).timeout
	sr.reveal(stars)


func _lose() -> void:
	ended = true
	busy = true
	_hide_bubble()
	Sfx.play("lose")
	Sfx.buzz(80)
	bee.set_mood("sad", 5.0)
	_shake(10.0)
	await get_tree().create_timer(0.9).timeout
	var left := int(lv["goal"]) - board.cleared
	var p := GamePopup.new()
	p.set_title(Loc.t("lose_title"), Color("#FF5A3C"))
	p.add_text(Loc.f("lose_sub", left), 58, Pal.BROWN)
	var gb := GoalBar.new()
	gb.goal = lv["goal"]
	gb.value = board.cleared
	gb.custom_minimum_size = Vector2(660, 120)
	gb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.add(gb)
	p.add_button(Loc.t("retry"), Pal.GREEN, func(): play_level.emit(n), 620, 160, 72)
	p.add_button(Loc.t("map"), Pal.BLUE, func(): to_map.emit(), 460, 130, 56)
	popup_open = true
	p.open(self)


func _confetti() -> void:
	for side in [0.15, 0.85]:
		var p := CPUParticles2D.new()
		p.position = Vector2(size.x * side, size.y * 0.35)
		p.one_shot = true
		p.explosiveness = 0.9
		p.amount = 70
		p.lifetime = 2.2
		p.direction = Vector2(0.5 - side, -1.0).normalized()
		p.spread = 35.0
		p.initial_velocity_min = 900.0
		p.initial_velocity_max = 1500.0
		p.gravity = Vector2(0, 1400)
		p.angular_velocity_min = -400
		p.angular_velocity_max = 400
		p.scale_amount_min = 14.0
		p.scale_amount_max = 24.0
		p.damping_min = 80.0
		p.damping_max = 160.0
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
		g.colors = PackedColorArray([Pal.TILE[0], Pal.TILE[1], Pal.TILE[2], Pal.TILE[3], Pal.TILE[4], Pal.TILE[6]])
		p.color_initial_ramp = g
		p.z_index = 3000
		add_child(p)
		p.emitting = true
		p.finished.connect(p.queue_free)


# ---------------- Bot (otomatik test) ----------------

func _bot_step() -> void:
	if busy or ended:
		return
	var empties := board.empty_cells()
	if empties.is_empty():
		return
	var best_s := -1e9
	var best_i := -1
	var best_c := empties[0]
	for i in 3:
		if tray[i] == null:
			continue
		for c in empties:
			var tb := board.clone()
			tb.place(c, tray[i])
			var sc := (tb.cleared - board.cleared) * 6.0 + tb.empty_cells().size() + rng.randf() * 0.5
			if sc > best_s:
				best_s = sc
				best_i = i
				best_c = c
	if best_i >= 0:
		var v: StackView = tray_views[best_i]
		v.scale = Vector2.ONE
		_place(best_i, best_c)
