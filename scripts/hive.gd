extends Control
## Kovan ekranı: yıldızlarla süsleri kur

signal back

var back_btn: Button
var top_bar: TopBar
var items: Array = []        # HiveItem
var buttons: Array = []      # Button
var title: Control
var sub: Label
var progress_l: Label
var bee: Bee
var wall: HiveWall


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	wall = HiveWall.new()
	wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(wall)
	for i in HiveArt.COSTS.size():
		var it := HiveItem.new()
		it.id = i
		it.built = Save.hive_built(i)
		add_child(it)
		items.append(it)
		var b := UI.button("  " + str(HiveArt.COSTS[i]), 44, Pal.GREEN, 170, 92)
		var si := StarIcon.new()
		si.radius = 24
		si.position = Vector2(46, 40)
		b.add_child(si)
		b.pressed.connect(_build.bind(i))
		add_child(b)
		buttons.append(b)
	title = UI.ribbon(Loc.t("hive_title"), Pal.ORANGE)
	add_child(title)
	sub = UI.label(Loc.t("hive_sub"), 42, Color.WHITE, 10, Pal.BROWN)
	add_child(sub)
	progress_l = UI.label("", 50, Color.WHITE, 10, Pal.BROWN)
	add_child(progress_l)
	back_btn = UI.icon_button("back", Pal.BLUE, 120)
	back_btn.pressed.connect(func(): back.emit())
	add_child(back_btn)
	top_bar = TopBar.new()
	add_child(top_bar)
	bee = Bee.new()
	bee.size_px = 80
	add_child(bee)
	resized.connect(_layout)
	_layout()
	_refresh()


func _layout() -> void:
	var sz := size
	var top := Main.safe_top()
	back_btn.size = back_btn.custom_minimum_size
	back_btn.position = Vector2(34, top + 34)
	top_bar.reset_size()
	top_bar.position = Vector2(sz.x - top_bar.size.x - 30, top + 50)
	title.reset_size()
	title.position = Vector2(sz.x / 2.0 - title.size.x / 2.0, top + 215)
	sub.size = Vector2(sz.x, 60)
	sub.position = Vector2(0, top + 335)
	progress_l.size = Vector2(sz.x, 60)
	progress_l.position = Vector2(0, sz.y - 110)
	var s := minf(sz.x, sz.y * 0.56) * 0.11
	for i in items.size():
		var p: Vector2 = HiveArt.POS[i]
		var c := Vector2(p.x * sz.x, top * 0.5 + p.y * sz.y)
		var it: HiveItem = items[i]
		it.position = c
		it.s = s
		it.queue_redraw()
		var b: Button = buttons[i]
		b.size = b.custom_minimum_size
		b.position = c + Vector2(-b.size.x / 2.0, s * 0.95)
		b.pivot_offset = b.size / 2.0
	bee.position = Vector2(sz.x * 0.5, sz.y * 0.88)


func _refresh() -> void:
	var done := 0
	for i in items.size():
		var built := Save.hive_built(i)
		if built:
			done += 1
		var b: Button = buttons[i]
		b.visible = not built
		b.disabled = Save.stars_available() < int(HiveArt.COSTS[i])
	progress_l.text = "%d / %d" % [done, items.size()]
	if done == items.size():
		progress_l.text = Loc.t("hive_done")
	top_bar.refresh()


func _build(i: int) -> void:
	if not Save.build_hive(i, int(HiveArt.COSTS[i])):
		Sfx.play("button", 0.7)
		return
	var it: HiveItem = items[i]
	it.built = true
	it.scale = Vector2(0.2, 0.2)
	var tw := create_tween()
	tw.tween_property(it, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	it.queue_redraw()
	Sfx.play("unlock")
	Sfx.play("star", 1.2)
	Sfx.buzz(40)
	W.burst(self, it.position, Color("#FFC531"), 26, 800, 1.5)
	W.burst(self, it.position, Color("#FF8FB1"), 14, 600, 1.2)
	var bt := create_tween()
	bt.tween_property(bee, "position", it.position + Vector2(it.s * 1.2, -it.s), 0.6).set_trans(Tween.TRANS_SINE)
	bee.set_mood("happy", 2.0)
	_refresh()
