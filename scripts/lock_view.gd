class_name LockView
extends Node2D
## Kilitli petek: mum kapak + kilit + sayaç

var R := 80.0
var T := 13.0
var left := 2
var label: Label


func setup(r: float, t: float, l: int) -> LockView:
	R = r
	T = t
	left = l
	label = UI.label(str(l), int(R * 0.55), Color.WHITE, 10, Color("#6B3E12"))
	label.size = Vector2(R * 2, R)
	label.position = Vector2(-R, -R * 0.2 - T * 1.5)
	add_child(label)
	return self


func set_left(v: int) -> void:
	left = v
	label.text = str(v)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.2, 1.2), 0.08)
	tw.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	queue_redraw()


func _draw() -> void:
	var lid := Color("#F2B544")
	var top := -Vector2(0, T * 1.5)
	var pts := Hex.corners(top, R * 0.94)
	var d := Vector2(0, T * 1.5)
	for i in [0, 1, 2, 3]:
		var j: int = i + 1
		draw_colored_polygon(PackedVector2Array([pts[i], pts[j], pts[j] + d, pts[i] + d]), Pal.shade(lid, 0.62 + 0.04 * i))
	draw_colored_polygon(pts, lid)
	# petek deseni
	for k in 3:
		var a := TAU * k / 3.0 + 0.5
		W.draw_hex(self, top + Vector2.from_angle(a) * R * 0.38 * Vector2(1, Hex.SQ), R * 0.22,
			Color(1, 1, 1, 0.16), Color.TRANSPARENT, 0.0, Hex.SQ)
	var o := pts.duplicate()
	o.append(pts[0])
	draw_polyline(o, Pal.shade(lid, 0.55), 3.0, true)
	# kilit simgesi
	var lc := Color("#7A4A14")
	var lp := top + Vector2(0, -R * 0.28)
	draw_arc(lp + Vector2(0, -R * 0.02), R * 0.16, PI, TAU, 16, lc, R * 0.07, true)
	draw_rect(Rect2(lp + Vector2(-R * 0.22, 0), Vector2(R * 0.44, R * 0.3)), lc)
