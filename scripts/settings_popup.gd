class_name SettingsPopup
extends GamePopup
## Ayarlar: ses, titreşim, dil


func build() -> SettingsPopup:
	set_title(Loc.t("settings"), Pal.BLUE)
	_toggle("sound")
	_toggle("vibrate")
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 30)
	var l := UI.label(Loc.t("language"), 56, Pal.BROWN, 0, Pal.BROWN, true)
	l.custom_minimum_size = Vector2(300, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(l)
	for code in ["tr", "en"]:
		var b := UI.button("Türkçe" if code == "tr" else "English", 46,
			Pal.ORANGE if Loc.lang == code else Pal.GRAY, 220, 110)
		b.pressed.connect(func():
			Loc.set_lang(code)
			close())
		row.add_child(b)
	add(row)
	add_button(Loc.t("close"), Pal.GREEN, close, 520, 140, 60)
	return self


func _toggle(key: String) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 30)
	var l := UI.label(Loc.t(key), 56, Pal.BROWN, 0, Pal.BROWN, true)
	l.custom_minimum_size = Vector2(300, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(l)
	var on: bool = Save.data.get(key, true)
	var b := UI.button(Loc.t("on") if on else Loc.t("off"), 50, Pal.GREEN if on else Pal.GRAY, 300, 110)
	b.pressed.connect(func():
		var v: bool = not Save.data.get(key, true)
		Save.set_opt(key, v)
		b.text = Loc.t("on") if v else Loc.t("off")
		var st: StyleBoxFlat = b.get_theme_stylebox("normal").duplicate()
		st.bg_color = Pal.GREEN if v else Pal.GRAY
		st.border_color = Pal.shade(st.bg_color, 0.72)
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("focus", st))
	row.add_child(b)
	add(row)
