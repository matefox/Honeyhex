class_name CountBadge
extends Control
## Güçlendirici sayısı rozeti; 0 ise yeşil "+"

var count := 0
var gift := false


func _draw() -> void:
	var c := size / 2.0
	var r := size.x * 0.42
	if count <= 0:
		draw_circle(c + Vector2(0, 3), r, Color("#2E8B3E"))
		draw_circle(c, r, Pal.GREEN)
		Icons.plus(self, c, r * 0.7, Color.WHITE)
		return
	draw_circle(c + Vector2(0, 3), r, Color("#1F6B33") if gift else Color("#8E1F2E"))
	draw_circle(c, r, Pal.GREEN if gift else Color("#F2385A"))
	var font := UI.FONT_BOLD
	var txt := str(count)
	var fs := int(r * 1.2)
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, c + Vector2(-tw / 2.0, fs * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
