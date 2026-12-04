extends Control
## Ana menü: Honeyhex logosu, arı, OYNA düğmesi

signal play
signal settings
signal endless

var t := 0.0
var bee: Bee
var play_btn: Button
var title_l: Label
var gear: Button
var endless_btn: Button
var from_intro := false  # giriş ekranından gelindiyse düğmeler yumuşakça belirir


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_l = UI.label("Honeyhex", 210, Color("#FFC531"), 34, Color("#6B3E12"))
	add_child(title_l)
	bee = Bee.new()
	bee.size_px = 120
	add_child(bee)
	play_btn = UI.button(Loc.t("play"), 100, Pal.GREEN, 640, 200)
	play_btn.pressed.connect(func(): play.emit())
	add_child(play_btn)
	var open_endless := Save.unlocked() > 10
	endless_btn = UI.button(Loc.t("endless") if open_endless else Loc.t("endless_locked"), 56 if open_endless else 44,
		Color("#B04BE0") if open_endless else Pal.GRAY, 560, 130)
	endless_btn.pressed.connect(func():
		if Save.unlocked() > 10:
			endless.emit())
	add_child(endless_btn)
	gear = UI.icon_button("gear", Pal.BLUE, 140)
	gear.pressed.connect(func(): settings.emit())
	add_child(gear)
	resized.connect(_layout)
	Loc.changed.connect(func(): play_btn.text = Loc.t("play"))
	_layout()
	if from_intro:
		for b in [play_btn, endless_btn, gear]:
			b.modulate.a = 0.0
			create_tween().tween_property(b, "modulate:a", 1.0, 0.3)
	# OYNA düğmesi nefes alır
	var tw := create_tween().set_loops()
	tw.tween_property(play_btn, "scale", Vector2(1.05, 1.05), 0.7).set_trans(Tween.TRANS_SINE)
	tw.tween_property(play_btn, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)


func _layout() -> void:
	var sz := size
	title_l.size = Vector2(sz.x, 260)
	title_l.position = Vector2(0, sz.y * 0.36)
	play_btn.size = play_btn.custom_minimum_size
	play_btn.position = Vector2(sz.x / 2.0 - play_btn.size.x / 2.0, sz.y * 0.66)
	play_btn.pivot_offset = play_btn.size / 2.0
	endless_btn.size = endless_btn.custom_minimum_size
	endless_btn.position = Vector2(sz.x / 2.0 - endless_btn.size.x / 2.0, sz.y * 0.66 + 240)
	gear.size = gear.custom_minimum_size
	gear.position = Vector2(sz.x - gear.size.x - 50, Main.safe_top() + 50)
	bee.position = Vector2(sz.x * 0.72, sz.y * 0.31)


func _process(delta: float) -> void:
	t += delta
	bee.position.x = size.x * 0.5 + sin(t * 0.8) * size.x * 0.28
	bee.position.y = size.y * 0.3 + sin(t * 1.6) * 40.0
	bee.flip = cos(t * 0.8) < 0.0
	bee.scale = Vector2(-1, 1) if bee.flip else Vector2.ONE
	queue_redraw()


func _draw() -> void:
	Logos.draw_title_hexes(self, Vector2(size.x / 2.0, size.y * 0.26), 115.0, t)
	var f := UI.FONT_SEMI
	var txt := "Matefox"
	var fs := 50
	var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(size.x / 2.0 - w / 2.0, size.y - 80), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
		Color(0.42, 0.24, 0.07, 0.6))
