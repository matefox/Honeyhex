extends Control
## Bölüm haritası: çiçekli yol üzerinde altıgen bölüm düğmeleri + üst bilgi + kovan/mağaza

signal start_level(n: int)
signal back
signal open_hive

const STEP := 260.0
const SHOWN := 200

var scroll: ScrollContainer
var content: MapContent
var play_btn: Button
var back_btn: Button
var hive_btn: Button
var shop_btn: Button
var tasks_btn: Button
var tasks_dot: CountBadge
var chest_btn: Button
var chest_dot: CountBadge
var profile_btn: Button
var top_bar: TopBar
var bee: Bee
var show_no_lives := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scroll_deadzone = 20
	add_child(scroll)
	content = MapContent.new()
	content.count = SHOWN
	content.step = STEP
	scroll.add_child(content)
	for n in range(1, SHOWN + 1):
		var b := LevelNode.new()
		b.n = n
		b.pressed.connect(_on_level.bind(n))
		content.add_child(b)
		content.nodes.append(b)
	bee = Bee.new()
	bee.size_px = 70
	content.add_child(bee)

	# üst şerit
	var band := Panel.new()
	band.name = "Band"
	var bsb := UI.box(Color(1, 0.97, 0.88, 0.9), 0, 0, Color.TRANSPARENT, 0, 12)
	bsb.corner_radius_bottom_left = 50
	bsb.corner_radius_bottom_right = 50
	band.add_theme_stylebox_override("panel", bsb)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	back_btn = UI.icon_button("back", Pal.BLUE, 120)
	back_btn.pressed.connect(func(): back.emit())
	add_child(back_btn)
	top_bar = TopBar.new()
	top_bar.shop_pressed.connect(_open_shop)
	top_bar.lives_pressed.connect(_open_shop)
	add_child(top_bar)

	play_btn = UI.button(Loc.f("level", Save.unlocked()), 76, Pal.GREEN, 560, 170)
	play_btn.pressed.connect(func(): _on_level(mini(Save.unlocked(), SHOWN)))
	add_child(play_btn)
	hive_btn = _side_button("hive", Loc.t("hive"))
	hive_btn.pressed.connect(func(): open_hive.emit())
	shop_btn = _side_button("shop", Loc.t("shop"))
	shop_btn.pressed.connect(_open_shop)
	tasks_btn = _side_button("check", Loc.t("tasks"))
	tasks_btn.add_theme_stylebox_override("normal", UI.box(Color("#B04BE0"), 48, 0, Color("#7A2F9E"), 10, 8))
	tasks_btn.pressed.connect(func(): ShopPopups.tasks(self, _update_tasks_dot))
	tasks_dot = CountBadge.new()
	tasks_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tasks_dot.position = Vector2(104, -14)
	tasks_dot.size = Vector2(58, 58)
	tasks_btn.add_child(tasks_dot)
	_update_tasks_dot()
	chest_btn = _side_button("chest", Loc.t("chest"))
	chest_btn.add_theme_stylebox_override("normal", UI.box(Color("#D9853A"), 48, 0, Color("#8A4C17"), 10, 8))
	chest_btn.pressed.connect(func(): ExtraPopups.chest(self, _update_chest_dot))
	chest_dot = CountBadge.new()
	chest_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chest_dot.position = Vector2(104, -14)
	chest_dot.size = Vector2(58, 58)
	chest_btn.add_child(chest_dot)
	_update_chest_dot()
	profile_btn = UI.icon_button("trophy", Color("#B04BE0"), 120)
	profile_btn.pressed.connect(func(): ExtraPopups.profile(self))
	add_child(profile_btn)
	resized.connect(_layout)
	_layout()
	await get_tree().process_frame
	_layout()
	_scroll_to_current()
	await get_tree().create_timer(0.45).timeout
	if show_no_lives:
		ShopPopups.no_lives(self)
	elif Save.daily_available():
		ShopPopups.daily(self)


func _side_button(icon: String, text: String) -> Button:
	var b := UI.icon_button(icon, Color("#FFB414"), 150)
	var l := UI.label(text, 34, Color.WHITE, 8, Pal.BROWN)
	l.position = Vector2(-30, 128)
	l.size = Vector2(210, 50)
	SettingsPopup.fit(l, 206, 34)
	b.add_child(l)
	add_child(b)
	return b


func _update_tasks_dot() -> void:
	var n := Save.tasks_claimable()
	tasks_dot.count = n
	tasks_dot.visible = n > 0
	tasks_dot.queue_redraw()


func _update_chest_dot() -> void:
	var n := Save.chests_ready()
	chest_dot.count = n
	chest_dot.visible = n > 0
	chest_dot.queue_redraw()
	if n > 0 and not chest_btn.has_meta("wiggle"):
		var tw := chest_btn.create_tween().set_loops()
		chest_btn.pivot_offset = Vector2(75, 75)
		tw.tween_property(chest_btn, "rotation", 0.08, 0.09)
		tw.tween_property(chest_btn, "rotation", -0.08, 0.09)
		tw.tween_property(chest_btn, "rotation", 0.0, 0.09)
		tw.tween_interval(1.6)
		chest_btn.set_meta("wiggle", tw)
	elif n == 0 and chest_btn.has_meta("wiggle"):
		var tw2: Tween = chest_btn.get_meta("wiggle")
		tw2.kill()
		chest_btn.rotation = 0.0
		chest_btn.remove_meta("wiggle")


func _open_shop() -> void:
	ShopPopups.shop(self)


func _layout() -> void:
	var sz := size
	content.custom_minimum_size = Vector2(sz.x, SHOWN * STEP + sz.y * 0.75)
	content.size = content.custom_minimum_size
	content.layout_nodes()
	var top := Main.safe_top()
	var band: Panel = get_node("Band")
	band.position = Vector2(0, -20)
	band.size = Vector2(sz.x, top + 200)
	back_btn.size = back_btn.custom_minimum_size
	back_btn.position = Vector2(34, top + 34)
	top_bar.reset_size()
	top_bar.position = Vector2(sz.x - top_bar.size.x - 30, top + 50)
	play_btn.size = play_btn.custom_minimum_size
	play_btn.position = Vector2(sz.x / 2.0 - play_btn.size.x / 2.0, sz.y - play_btn.size.y - 90)
	hive_btn.size = hive_btn.custom_minimum_size
	hive_btn.position = Vector2(40, sz.y - 300)
	shop_btn.size = shop_btn.custom_minimum_size
	shop_btn.position = Vector2(sz.x - 190, sz.y - 300)
	tasks_btn.size = tasks_btn.custom_minimum_size
	tasks_btn.position = Vector2(40, sz.y - 520)
	chest_btn.size = chest_btn.custom_minimum_size
	chest_btn.position = Vector2(sz.x - 190, sz.y - 520)
	profile_btn.size = profile_btn.custom_minimum_size
	profile_btn.position = Vector2(174, top + 34)
	var cur := mini(Save.unlocked(), SHOWN)
	bee.position = content.node_pos(cur) + Vector2(110, -120)


func _scroll_to_current() -> void:
	var cur := mini(Save.unlocked(), SHOWN)
	var y := content.node_pos(cur).y - size.y * 0.55
	scroll.scroll_vertical = int(clampf(y, 0.0, content.size.y))


func _on_level(n: int) -> void:
	if n > Save.unlocked():
		Sfx.play("button", 0.7)
		return
	start_level.emit(n)
