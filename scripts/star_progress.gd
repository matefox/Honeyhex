class_name StarProgress
extends Control
## Bir sonraki yıldız sandığına ilerleme çubuğu


func _draw() -> void:
	var total := Save.total_stars()
	var need := Save.CHEST_STARS
	var cur := total % need
	if Save.chests_ready() > 0:
		cur = need
	var bar := Rect2(Vector2(60, 18), Vector2(size.x - 70, size.y - 36))
	draw_style_box(UI.box(Color(0.42, 0.24, 0.07, 0.2), int(bar.size.y / 2.0)), bar)
	var frac := float(cur) / float(need)
	if frac > 0.0:
		draw_style_box(UI.box(Color("#FFB414") if frac < 1.0 else Pal.GREEN, int(bar.size.y / 2.0) - 4),
			Rect2(bar.position + Vector2(5, 5), Vector2(maxf((bar.size.x - 10) * frac, 40), bar.size.y - 10)))
	W.draw_star(self, Vector2(52, size.y / 2.0), 46, true)
	var font := UI.FONT_BOLD
	var txt := "%d / %d" % [cur, need]
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
	var pos := Vector2(bar.position.x + bar.size.x / 2.0 - w / 2.0, bar.position.y + bar.size.y / 2.0 + 14)
	draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 9, Color(0.36, 0.2, 0.04))
	draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color.WHITE)
