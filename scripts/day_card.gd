class_name DayCard
extends Control
## Günlük ödül takvimindeki tek gün

var day := 0
var reward: Dictionary = {}
var claimed := false
var current := false
var t := 0.0


func setup(i: int, r: Dictionary, done: bool, cur: bool) -> DayCard:
	day = i
	reward = r
	claimed = done
	current = cur
	custom_minimum_size = Vector2(176, 220) if i < 6 else Vector2(176, 220)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	return self


func _process(delta: float) -> void:
	if current and not claimed:
		t += delta
		queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var col := Color("#FFE7A8")
	if claimed:
		col = Color("#BFE8C3")
	elif current:
		col = Color("#FFD24D").lerp(Color.WHITE, (sin(t * 5.0) + 1.0) * 0.12)
	var sb := UI.box(col, 30, 0, Pal.shade(col, 0.7), 8)
	sb.border_color = Pal.shade(col, 0.7)
	if current and not claimed:
		sb.set_border_width_all(6)
		sb.border_color = Pal.ORANGE
		sb.border_width_bottom = 10
	draw_style_box(sb, r)
	var font := UI.FONT_BOLD
	var txt := Loc.t("day") % (day + 1)
	var fs := 34
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, Vector2(size.x / 2.0 - tw / 2.0, 44), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Pal.BROWN)
	# ödül simgesi
	var icon := "coins"
	var amount := 0
	if reward.size() > 1:
		icon = "gift"
	elif reward.has("coins"):
		icon = "coin"
		amount = int(reward["coins"])
	else:
		icon = reward.keys()[0]
		amount = int(reward[icon])
	var c := Vector2(size.x / 2.0, 118)
	if icon in ["hammer", "shuffle", "swap", "bomb"]:
		draw_circle(c, 46, Pal.ORANGE)
	Icons.draw(self, icon, c, 40)
	if amount > 0:
		var at := ("x%d" % amount) if icon != "coin" else str(amount)
		var aw := font.get_string_size(at, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		var ap := Vector2(size.x / 2.0 - aw / 2.0, 200)
		draw_string_outline(font, ap, at, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 8, Color.WHITE)
		draw_string(font, ap, at, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Pal.BROWN)
	if claimed:
		draw_circle(Vector2(size.x - 30, 30), 24, Pal.GREEN)
		Icons.check(self, Vector2(size.x - 30, 30), 18)
