class_name TileView
extends Node2D
## Tek bir petek dilimi: hafif 3B görünümlü altıgen prizma

var color_idx := 0
var radius := 70.0
var thick := 13.0
var flash := 0.0:
	set(v):
		flash = v
		queue_redraw()


func setup(ci: int, r: float, t: float) -> TileView:
	color_idx = ci
	radius = r
	thick = t
	queue_redraw()
	return self


func _draw() -> void:
	var c: Color = Pal.TILE[color_idx]
	if flash > 0.0:
		c = c.lerp(Color.WHITE, flash)
	var top := Hex.corners(Vector2.ZERO, radius)
	var d := Vector2(0, thick)
	# yan yüzler (görünen iki alt yüz)
	draw_colored_polygon(PackedVector2Array([top[0], top[1], top[1] + d, top[0] + d]), Pal.shade(c, 0.66))
	draw_colored_polygon(PackedVector2Array([top[1], top[2], top[2] + d, top[1] + d]), Pal.shade(c, 0.72))
	draw_colored_polygon(PackedVector2Array([top[2], top[3], top[3] + d, top[2] + d]), Pal.shade(c, 0.6))
	draw_colored_polygon(PackedVector2Array([top[3], top[4], top[4] + d, top[3] + d]), Pal.shade(c, 0.52))
	# üst yüz: kenarda koyu halka + içte açık altıgen (kabartma)
	draw_colored_polygon(top, Pal.shade(c, 0.9))
	draw_colored_polygon(Hex.corners(Vector2(0, -radius * 0.03), radius * 0.8), c)
	draw_colored_polygon(Hex.corners(Vector2(-radius * 0.12, -radius * 0.18), radius * 0.32),
		Color(1, 1, 1, 0.22))
	var outline := top.duplicate()
	outline.append(top[0])
	draw_polyline(outline, Pal.shade(c, 0.55), 2.5, true)
