class_name AchRow
extends Control
## Profil satırı: istatistik adı, değer, 3 madalya (bronz / gümüş / altın)

var data: Dictionary
var value := 0


func _draw() -> void:
	draw_style_box(UI.box(Color("#FFE7A8"), 30), Rect2(Vector2.ZERO, size))
	var c := Vector2(70, size.y / 2.0)
	draw_circle(c + Vector2(0, 4), 48, Pal.shade(Pal.ORANGE, 0.7))
	draw_circle(c, 48, Pal.ORANGE)
	Icons.draw(self, str(data["icon"]), c, 30)
	var font := UI.FONT_BOLD
	var name := Loc.t(str(data["key"]))
	var fs := 40
	while fs > 24 and font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 280:
		fs -= 2
	draw_string(font, Vector2(138, 56), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Pal.BROWN)
	draw_string(font, Vector2(138, 108), _fmt(value), HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Color("#E89E00"))
	var tiers: Array = data["tiers"]
	for i in 3:
		var mc := Vector2(size.x - 290 + i * 100, size.y / 2.0 - 10)
		var got := value >= int(tiers[i])
		var col: Color = ExtraPopups.MEDALS[i] if got else Color(0.72, 0.64, 0.52, 0.45)
		draw_circle(mc + Vector2(0, 4), 36, Pal.shade(col, 0.7))
		draw_circle(mc, 36, col)
		draw_circle(mc, 26, col.lightened(0.18))
		if got:
			W.draw_star(self, mc, 18, true)
		var tt := _fmt(int(tiers[i]))
		var tw := font.get_string_size(tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
		draw_string(font, mc + Vector2(-tw / 2.0, 66), tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 28,
			Pal.BROWN if got else Pal.BROWN_SOFT)


static func _fmt(v: int) -> String:
	if v >= 10000:
		return "%dK" % (v / 1000)
	if v >= 1000:
		return "%.1fK" % (v / 1000.0)
	return str(v)
