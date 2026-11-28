class_name LangPopup
extends GamePopup
## Dil seçimi (11 dil)


func build(settings: GamePopup) -> LangPopup:
	set_title(Loc.t("language"), Pal.ORANGE)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 20)
	for code in LocData.ORDER:
		var nm: String = LocData.NAMES[code]
		var b := UI.button(nm, 42, Pal.ORANGE if code == Loc.lang else Color("#C9A77A"), 360, 100)
		var c: String = code
		b.pressed.connect(func():
			Loc.set_lang(c)
			if is_instance_valid(settings):
				settings.close()
			close())
		grid.add_child(b)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add(grid)
	add_button(Loc.t("close"), Pal.GREEN, close, 460, 130, 56)
	return self
