class_name ShopPopups
## Mağaza, can bitti, güçlendirici satın alma ve günlük ödül pencereleri


## Simge + yazı + düğme satırı
static func _row(icon: String, title: String, sub: String, btn: Button) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	row.custom_minimum_size = Vector2(740, 130)
	var ic := IconDraw.new()
	ic.kind = icon
	ic.custom_minimum_size = Vector2(120, 120)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if icon in Save.BOOSTERS:
		ic.bg = Pal.ORANGE
	row.add_child(ic)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", -8)
	var t := UI.label(title, 50, Pal.BROWN, 0)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(t)
	var s := UI.label(sub, 34, Pal.BROWN_SOFT, 0, Pal.BROWN, false)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(s)
	row.add_child(v)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(btn)
	return row


static func _price_button(price: int) -> Button:
	var b := UI.button("    " + str(price), 50, Pal.GREEN, 240, 110)
	var ic := IconDraw.new()
	ic.kind = "coin"
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.position = Vector2(12, 10)
	ic.size = Vector2(76, 76)
	b.add_child(ic)
	return b


static func _coin_header(p: GamePopup) -> Label:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 12)
	var ic := IconDraw.new()
	ic.kind = "coin"
	ic.custom_minimum_size = Vector2(80, 80)
	h.add_child(ic)
	var l := UI.label(str(Save.coins()), 64, Pal.BROWN, 0)
	h.add_child(l)
	p.add(h)
	return l


static func toast(parent: Node, text: String) -> void:
	var l := UI.label(text, 52, Color.WHITE, 12, Color("#B23A48"))
	l.z_index = 4500
	l.size = Vector2(1080, 120)
	var vp := parent.get_viewport().get_visible_rect().size
	l.position = Vector2(vp.x / 2.0 - 540, vp.y * 0.18)
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 60, 1.2)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.2).set_delay(0.6)
	tw.tween_callback(l.queue_free)
	Sfx.play("lose", 1.6, -8.0)


## Mağaza: güçlendiriciler ve can doldurma
static func shop(parent: Node) -> GamePopup:
	var p := GamePopup.new()
	p.set_title(Loc.t("shop"), Pal.BLUE)
	var coins_l := _coin_header(p)
	for b in Save.BOOSTERS:
		var btn := _price_button(int(Save.PRICES[b]))
		var key: String = b
		btn.pressed.connect(func():
			if Save.spend_coins(int(Save.PRICES[key])):
				Save.add_booster(key, 1)
				Sfx.play("star", 1.2)
				coins_l.text = str(Save.coins())
			else:
				toast(parent, Loc.t("not_enough")))
		p.add(_row(key, Loc.t(key) + "  x" + str(Save.booster_count(key)), Loc.t(key + "_d"), btn))
	var rb := _price_button(Save.REFILL_PRICE)
	rb.disabled = Save.lives() >= Save.MAX_LIVES
	rb.pressed.connect(func():
		if Save.spend_coins(Save.REFILL_PRICE):
			Save.refill_lives()
			Sfx.play("unlock")
			coins_l.text = str(Save.coins())
			rb.disabled = true
		else:
			toast(parent, Loc.t("not_enough")))
	p.add(_row("heart", Loc.t("refill"), Loc.t("lives") + " " + str(Save.lives()) + "/" + str(Save.MAX_LIVES), rb))
	p.add_button(Loc.t("close"), Pal.ORANGE, p.close, 460, 130, 56)
	p.open(parent)
	return p


## Can bitti
static func no_lives(parent: Node) -> GamePopup:
	var p := GamePopup.new()
	p.set_title(Loc.t("no_lives_title"), Color("#F2385A"))
	var ic := IconDraw.new()
	ic.kind = "heart"
	ic.custom_minimum_size = Vector2(220, 200)
	p.add(ic)
	var l := p.add_text(Loc.t("no_lives_sub") % Save.fmt_time(Save.seconds_to_next_life()), 56, Pal.BROWN)
	var tm := Timer.new()
	tm.wait_time = 1.0
	tm.autostart = true
	tm.timeout.connect(func(): l.text = Loc.t("no_lives_sub") % Save.fmt_time(Save.seconds_to_next_life()))
	p.add_child(tm)
	var rb := _price_button(Save.REFILL_PRICE)
	rb.text = "    " + Loc.t("refill") + "  " + str(Save.REFILL_PRICE)
	rb.custom_minimum_size = Vector2(640, 150)
	rb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rb.pressed.connect(func():
		if Save.spend_coins(Save.REFILL_PRICE):
			Save.refill_lives()
			Sfx.play("unlock")
			p.close()
		else:
			toast(parent, Loc.t("not_enough")))
	p.add(rb)
	p.add_button(Loc.t("close"), Pal.BLUE, p.close, 460, 130, 56)
	p.open(parent)
	return p


## Güçlendirici bitince: satın al
static func buy_booster(parent: Node, b: String, on_bought: Callable) -> GamePopup:
	var p := GamePopup.new()
	p.set_title(Loc.t(b), Pal.BLUE)
	var ic := IconDraw.new()
	ic.kind = b
	ic.custom_minimum_size = Vector2(220, 200)
	var holder := PanelContainer.new()
	holder.add_theme_stylebox_override("panel", UI.box(Pal.ORANGE, 60))
	holder.custom_minimum_size = Vector2(220, 220)
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	holder.add_child(ic)
	p.add(holder)
	p.add_text(Loc.t(b + "_d"), 52, Pal.BROWN)
	var coins_l := _coin_header(p)
	coins_l.add_theme_font_size_override("font_size", 50)
	var btn := _price_button(int(Save.PRICES[b]))
	btn.text = "    " + Loc.t("buy") + "  " + str(Save.PRICES[b])
	btn.custom_minimum_size = Vector2(560, 150)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(func():
		if Save.spend_coins(int(Save.PRICES[b])):
			Save.add_booster(b, 1)
			Sfx.play("star", 1.2)
			p.close()
			on_bought.call()
		else:
			toast(parent, Loc.t("not_enough")))
	p.add(btn)
	p.add_button(Loc.t("cancel"), Color("#8A6A45"), p.close, 420, 120, 52)
	p.open(parent)
	return p


## Günlük ödül: 7 günlük takvim
static func daily(parent: Node) -> GamePopup:
	var p := GamePopup.new()
	p.set_title(Loc.t("daily_title"), Pal.GREEN)
	var today := Save.daily_index()
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for i in Save.DAILY.size():
		grid.add_child(DayCard.new().setup(i, Save.DAILY[i], i < today, i == today))
	p.add(grid)
	p.add_text(Loc.t("come_back"), 40, Pal.BROWN_SOFT)
	var claim := func():
		Save.claim_daily()
		Sfx.play("win")
		Sfx.buzz(40)
		var cards := grid.get_children()
		var card: DayCard = cards[today]
		card.claimed = true
		card.queue_redraw()
		W.burst(p, card.global_position + card.size / 2.0, Color("#FFC531"), 24, 700, 1.4)
		await parent.get_tree().create_timer(0.7).timeout
		p.close()
	var cb := p.add_button(Loc.t("claim"), Pal.GREEN, func(): pass, 560, 160, 70)
	cb.pressed.connect(func():
		cb.disabled = true
		claim.call())
	p.open(parent)
	return p


## Haftalık görevler
static func tasks(parent: Node, on_change: Callable = Callable()) -> GamePopup:
	Save.ensure_week()
	var p := GamePopup.new()
	p.set_title(Loc.t("tasks_title"), Color("#B04BE0"))
	p.add_text(Loc.t("tasks_sub"), 40, Pal.BROWN_SOFT)
	for i in Save.data["tasks"].size():
		var row := TaskRow.new().setup(i)
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if on_change.is_valid():
			row.claimed.connect(on_change)
		p.add(row)
	p.add_button(Loc.t("close"), Pal.ORANGE, p.close, 460, 130, 56)
	p.open(parent)
	return p
