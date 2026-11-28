class_name BoosterBar
extends HBoxContainer
## Oyun içi güçlendirici düğmeleri (sayı rozetli)

signal picked(b: String)

var buttons := {}
var badges := {}
var active := ""
var free := {}   # bu bölüme özel hediye güçlendiriciler


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 26)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for b in Save.BOOSTERS:
		var btn := UI.icon_button(b, Color("#9B6DFF") if b == "undo" else Pal.ORANGE, 124)
		var key: String = b
		btn.pressed.connect(func(): picked.emit(key))
		add_child(btn)
		buttons[b] = btn
		var badge := CountBadge.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.position = Vector2(80, -16)
		badge.size = Vector2(60, 60)
		btn.add_child(badge)
		badges[b] = badge
	Save.changed.connect(refresh)
	refresh()


func refresh() -> void:
	for b in Save.BOOSTERS:
		var bd: CountBadge = badges[b]
		bd.count = Save.booster_count(b) + int(free.get(b, 0))
		bd.gift = int(free.get(b, 0)) > 0
		bd.queue_redraw()
		var btn: Button = buttons[b]
		var on: bool = b == active
		btn.modulate = Color(1.25, 1.25, 1.25) if on else Color.WHITE
		btn.scale = Vector2(1.12, 1.12) if on else Vector2.ONE


func set_active(b: String) -> void:
	active = b
	refresh()
