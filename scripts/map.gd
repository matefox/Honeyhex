extends Control
## Bölüm haritası: çiçekli yol üzerinde altıgen bölüm düğmeleri

signal start_level(n: int)
signal back

const STEP := 260.0
const SHOWN := 120

var scroll: ScrollContainer
var content: MapContent
var play_btn: Button
var back_btn: Button
var stars_pill: PanelContainer
var stars_l: Label
var bee: Bee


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

	back_btn = UI.icon_button("back", Pal.BLUE, 130)
	back_btn.pressed.connect(func(): back.emit())
	add_child(back_btn)
	stars_pill = PanelContainer.new()
	var sb := UI.box(Color(0.42, 0.24, 0.07, 0.75), 40)
	sb.content_margin_left = 90
	sb.content_margin_right = 40
	stars_pill.add_theme_stylebox_override("panel", sb)
	stars_l = UI.label(str(Save.total_stars()), 64, Color.WHITE, 8, Pal.BROWN)
	stars_pill.add_child(stars_l)
	stars_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stars_pill)
	var star_icon := StarIcon.new()
	star_icon.position = Vector2(48, 50)
	stars_pill.add_child(star_icon)

	play_btn = UI.button(Loc.f("level", Save.unlocked()), 84, Pal.GREEN, 640, 180)
	play_btn.pressed.connect(func(): _on_level(mini(Save.unlocked(), SHOWN)))
	add_child(play_btn)
	resized.connect(_layout)
	_layout()
	await get_tree().process_frame
	_layout()
	_scroll_to_current()


func _layout() -> void:
	var sz := size
	content.custom_minimum_size = Vector2(sz.x, SHOWN * STEP + sz.y * 0.75)
	content.size = content.custom_minimum_size
	content.layout_nodes()
	var top := Main.safe_top()
	back_btn.size = back_btn.custom_minimum_size
	back_btn.position = Vector2(40, top + 40)
	stars_pill.size = Vector2(0, 0)
	stars_pill.reset_size()
	stars_pill.position = Vector2(sz.x - stars_pill.size.x - 40, top + 50)
	play_btn.size = play_btn.custom_minimum_size
	play_btn.position = Vector2(sz.x / 2.0 - play_btn.size.x / 2.0, sz.y - play_btn.size.y - 90)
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
