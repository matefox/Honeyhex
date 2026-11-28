class_name TileView
extends Node2D
## Tek bir petek dilimi (sadece uçarken/patlarken ayrı nesne olur; yığındakiler StackView içinde çizilir)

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
	draw_prism(self, Vector2.ZERO, color_idx, radius, thick, flash)


## Hafif 3B görünümlü altıgen prizma
static func draw_prism(ci: CanvasItem, o: Vector2, color_idx: int, radius: float, thick: float, flash: float = 0.0) -> void:
	var c: Color = Pal.TILE[color_idx]
	if flash > 0.0:
		c = c.lerp(Color.WHITE, flash)
	var top := Hex.corners(o, radius)
	var d := Vector2(0, thick)
	ci.draw_colored_polygon(PackedVector2Array([top[1], top[2], top[2] + d, top[1] + d]), Pal.shade(c, 0.72))
	ci.draw_colored_polygon(PackedVector2Array([top[2], top[3], top[3] + d, top[2] + d]), Pal.shade(c, 0.6))
	ci.draw_colored_polygon(top, Pal.shade(c, 0.9))
	ci.draw_colored_polygon(Hex.corners(o + Vector2(0, -radius * 0.03), radius * 0.8), c)
	ci.draw_colored_polygon(Hex.corners(o + Vector2(-radius * 0.12, -radius * 0.18), radius * 0.32), Color(1, 1, 1, 0.22))
	var outline := top.duplicate()
	outline.append(top[0])
	ci.draw_polyline(outline, Pal.shade(c, 0.55), 2.5, true)
	if CbSym.enabled:
		CbSym.draw_on(ci, o, color_idx, radius)
