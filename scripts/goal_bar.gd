class_name GoalBar
extends Control
## Hedef ilerleme çubuğu (bal kavanozu + dolan çubuk)

var value := 0.0:
	set(v):
		value = v
		queue_redraw()
var goal := 100.0
var color_idx := -1
var is_score := false
var pulse := 0.0:
	set(v):
		pulse = v
		queue_redraw()


func _draw() -> void:
	var h := size.y
	var jar_w := h * 1.05
	var track := Rect2(jar_w * 0.6, h * 0.22, size.x - jar_w * 0.6, h * 0.56)
	var r := track.size.y * 0.5
	# yol
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.42, 0.24, 0.07, 0.25)
	sb.set_corner_radius_all(int(r))
	sb.anti_aliasing = true
	draw_style_box(sb, track)
	var frac := clampf(value / maxf(goal, 1.0), 0.0, 1.0)
	if frac > 0.0:
		var fill := Rect2(track.position + Vector2(4, 4), Vector2(maxf((track.size.x - 8) * frac, r * 1.6), track.size.y - 8))
		var fb := StyleBoxFlat.new()
		fb.bg_color = Color("#FFB414").lerp(Color.WHITE, pulse * 0.5)
		fb.set_corner_radius_all(int(r - 4))
		fb.anti_aliasing = true
		draw_style_box(fb, fill)
		var hl := StyleBoxFlat.new()
		hl.bg_color = Color(1, 1, 1, 0.35)
		hl.set_corner_radius_all(int(r * 0.4))
		draw_style_box(hl, Rect2(fill.position + Vector2(r * 0.5, 4), Vector2(maxf(fill.size.x - r, 2), fill.size.y * 0.25)))
	# yazı
	var txt := "%d / %d" % [mini(int(value), int(goal)), int(goal)]
	if is_score:
		txt = str(int(value)) if value >= goal else "%d / %d" % [int(value), int(goal)]
	var fs := int(h * 0.42)
	var font := UI.FONT_BOLD
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var tp := Vector2(track.position.x + track.size.x * 0.5 - tw * 0.5, track.position.y + track.size.y * 0.5 + fs * 0.36)
	draw_string_outline(font, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 10, Color(0.36, 0.2, 0.04))
	draw_string(font, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
	# kavanoz
	var jc := Vector2(jar_w * 0.5, h * 0.52)
	var s := 1.0 + pulse * 0.15
	if color_idx >= 0:
		TileView.draw_prism(self, jc + Vector2(0, -h * 0.06), color_idx, h * 0.42 * s, h * 0.1)
	else:
		_jar(jc, h * 0.46 * s)


func _jar(c: Vector2, s: float) -> void:
	var body := Rect2(c + Vector2(-s * 0.8, -s * 0.6), Vector2(s * 1.6, s * 1.55))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FFB414")
	sb.set_corner_radius_all(int(s * 0.55))
	sb.set_border_width_all(int(maxf(3.0, s * 0.1)))
	sb.border_color = Color("#9A5A10")
	sb.anti_aliasing = true
	draw_style_box(sb, body)
	var lid := Rect2(c + Vector2(-s * 0.68, -s * 0.95), Vector2(s * 1.36, s * 0.42))
	var lb := StyleBoxFlat.new()
	lb.bg_color = Color("#E9573F")
	lb.set_corner_radius_all(int(s * 0.16))
	lb.set_border_width_all(int(maxf(3.0, s * 0.1)))
	lb.border_color = Color("#9E2F1F")
	lb.anti_aliasing = true
	draw_style_box(lb, lid)
	draw_circle(c + Vector2(-s * 0.35, -s * 0.15), s * 0.16, Color(1, 1, 1, 0.55))
	W.draw_hex(self, c + Vector2(0, s * 0.3), s * 0.36, Color("#FFD866"), Color("#C9851A"), 3.0, 1.0)
