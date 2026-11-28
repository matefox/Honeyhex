class_name IconDraw
extends Control
## Düğmeler için kodla çizilen basit simgeler

var kind := "pause"
var color := Color.WHITE
var hole := Color.TRANSPARENT
var bg := Color.TRANSPARENT


func _draw() -> void:
	var c := size / 2.0
	var s: float = min(size.x, size.y) * 0.5
	var sh := Color(0, 0, 0, 0.18)
	if bg.a > 0.0:
		draw_circle(c + Vector2(0, 5), s * 0.92, Pal.shade(bg, 0.7))
		draw_circle(c, s * 0.92, bg)
	match kind:
		"pause":
			for dx: float in [-0.22, 0.22]:
				var r := Rect2(c + Vector2(dx * s - s * 0.1, -s * 0.36), Vector2(s * 0.2, s * 0.72))
				draw_rect(Rect2(r.position + Vector2(0, 5), r.size), sh)
				draw_rect(r, color)
		"gear":
			_gear(c + Vector2(0, 4), s, sh)
			_gear(c, s, color)
		"back":
			var pts := PackedVector2Array([c + Vector2(-s * 0.4, 0), c + Vector2(s * 0.1, -s * 0.42),
				c + Vector2(s * 0.1, -s * 0.16), c + Vector2(s * 0.42, -s * 0.16),
				c + Vector2(s * 0.42, s * 0.16), c + Vector2(s * 0.1, s * 0.16), c + Vector2(s * 0.1, s * 0.42)])
			draw_colored_polygon(_off(pts, 5), sh)
			draw_colored_polygon(pts, color)
		"heart", "coin", "star", "hammer", "shuffle", "swap", "bomb", "plus", "gift", "hive", "shop", "check", "undo", "chest", "trophy":
			Icons.draw(self, kind, c, s * 0.62)
		"close":
			for a: float in [45.0, -45.0]:
				var d := Vector2.from_angle(deg_to_rad(a)) * s * 0.42
				draw_line(c - d + Vector2(0, 5), c + d + Vector2(0, 5), sh, s * 0.2, true)
				draw_line(c - d, c + d, color, s * 0.2, true)


func _gear(c: Vector2, s: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 48:
		var a := TAU * i / 48.0
		var tooth := 1.0 if (i / 3) % 2 == 0 else 0.78
		pts.append(c + Vector2.from_angle(a) * s * 0.46 * tooth)
	draw_colored_polygon(pts, col)
	if col == color:
		draw_circle(c, s * 0.16, hole)


func _off(p: PackedVector2Array, dy: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for v in p:
		o.append(v + Vector2(0, dy))
	return o
