class_name SettingsPopup
extends GamePopup
## Ayarlar: müzik / efekt ses seviyesi, titreşim, renk körü modu, düşük grafik, dil

const LABEL_W := 420


func build() -> SettingsPopup:
	set_title(Loc.t("settings"), Pal.BLUE)
	vbox.add_theme_constant_override("separation", 22)
	_slider("music", "music_vol", Color("#9B6DFF"))
	_slider("effects", "sfx_vol", Pal.ORANGE)
	_toggle("vibrate")
	_toggle("colorblind")
	_toggle("low_fx")
	var row := _row(Loc.t("language"))
	var lb := UI.button(LocData.NAMES.get(Loc.lang, "English"), 42, Pal.ORANGE, 300, 104)
	lb.pressed.connect(func(): LangPopup.new().build(self).open(get_parent()))
	row.add_child(lb)
	add(row)
	add_button(Loc.t("close"), Pal.GREEN, close, 520, 140, 60)
	return self


func _row(text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	var l := UI.label(text, 50, Pal.BROWN, 0, Pal.BROWN, true)
	l.custom_minimum_size = Vector2(LABEL_W, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	fit(l, LABEL_W, 50)
	row.add_child(l)
	return row


## Uzun yazıları sığacak kadar küçült
static func fit(l: Label, w: float, start: int) -> void:
	var fs := start
	var font: Font = l.get_theme_font("font")
	while fs > 28 and font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 2
	l.add_theme_font_size_override("font_size", fs)


func _slider(label_key: String, key: String, col: Color) -> void:
	var row := _row(Loc.t(label_key))
	var s := VolSlider.new()
	s.color = col
	s.custom_minimum_size = Vector2(300, 96)
	s.value = float(Save.data.get(key, 0.7))
	s.value_changed.connect(func(v: float):
		Save.data[key] = v
		Sfx.apply_volumes())
	s.released.connect(func():
		Save.save_data()
		if key == "sfx_vol":
			Sfx.play("pop", 1.2))
	row.add_child(s)
	add(row)


func _toggle(key: String) -> void:
	var row := _row(Loc.t(key))
	var default_on := key == "vibrate"
	var on: bool = Save.data.get(key, default_on)
	var b := UI.button(Loc.t("on") if on else Loc.t("off"), 46, Pal.GREEN if on else Pal.GRAY, 300, 104)
	b.pressed.connect(func():
		var v: bool = not Save.data.get(key, default_on)
		Save.set_opt(key, v)
		_apply(key, v)
		b.text = Loc.t("on") if v else Loc.t("off")
		var st: StyleBoxFlat = b.get_theme_stylebox("normal").duplicate()
		st.bg_color = Pal.GREEN if v else Pal.GRAY
		st.border_color = Pal.shade(st.bg_color, 0.72)
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("focus", st))
	row.add_child(b)
	add(row)


func _apply(key: String, v: bool) -> void:
	if key == "colorblind":
		CbSym.enabled = v
		get_tree().call_group("stack_views", "refresh_look")
		get_tree().call_group("tile_icons", "queue_redraw")
	elif key == "vibrate" and v:
		Sfx.buzz(30)
