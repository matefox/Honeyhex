class_name TopBar
extends HBoxContainer
## Üst bilgi çubuğu: can (+süre), altın (+mağaza), yıldız

signal shop_pressed
signal lives_pressed

var lives_l: Label
var lives_t: Label
var coins_l: Label
var stars_l: Label
var timer := 0.0


func _ready() -> void:
	add_theme_constant_override("separation", 22)
	alignment = BoxContainer.ALIGNMENT_END
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lp := _pill("heart", true)
	lives_l = lp[1]
	lives_t = UI.label("", 30, Color(1, 1, 1, 0.9), 6, Pal.BROWN, false)
	lp[2].add_child(lives_t)
	lp[0].gui_input.connect(_on_lives_input)
	var cp := _pill("coin", true)
	coins_l = cp[1]
	cp[0].gui_input.connect(_on_coins_input)
	var sp := _pill("star", false)
	stars_l = sp[1]
	Save.changed.connect(refresh)
	refresh()


func _pill(icon: String, with_plus: bool) -> Array:
	var p := PanelContainer.new()
	var sb := UI.box(Color(0.42, 0.24, 0.07, 0.78), 36)
	sb.content_margin_left = 6
	sb.content_margin_right = 10 if with_plus else 22
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	var ic := IconDraw.new()
	ic.kind = icon
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.custom_minimum_size = Vector2(78, 78)
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -16)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var l := UI.label("0", 50, Color.WHITE, 8, Pal.BROWN)
	l.custom_minimum_size = Vector2(64, 0)
	v.add_child(l)
	if with_plus:
		var pl := PlusBadge.new()
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pl.custom_minimum_size = Vector2(52, 52)
		pl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(pl)
	add_child(p)
	return [p, l, v]


func _on_lives_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		lives_pressed.emit()


func _on_coins_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		Sfx.play("button")
		shop_pressed.emit()


func refresh() -> void:
	var l := Save.lives()
	lives_l.text = str(l)
	if l >= Save.MAX_LIVES:
		lives_t.text = Loc.t("full")
	else:
		lives_t.text = Save.fmt_time(Save.seconds_to_next_life())
	coins_l.text = str(Save.coins())
	stars_l.text = str(Save.stars_available())


func _process(delta: float) -> void:
	timer += delta
	if timer >= 1.0:
		timer = 0.0
		refresh()
