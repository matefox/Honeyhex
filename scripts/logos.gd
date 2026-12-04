class_name Logos
## Honeyhex logosu


## Honeyhex başlığı için arka plandaki altıgen kümesi
static func draw_title_hexes(ci: CanvasItem, c: Vector2, s: float, t: float) -> void:
	var cols := [Pal.TILE[6], Pal.TILE[0], Pal.TILE[1], Pal.TILE[2], Pal.TILE[3], Pal.TILE[4], Pal.TILE[5]]
	var cells := Hex.hexagon(1)
	for i in cells.size():
		var p := Hex.to_pixel(cells[i], s) * Vector2(1, 1.0 / Hex.SQ)
		var bob := sin(t * 2.0 + i) * s * 0.06
		var col: Color = cols[i]
		W.draw_hex(ci, c + p + Vector2(0, bob + s * 0.12), s * 0.95, Pal.shade(col, 0.65), Color.TRANSPARENT, 0.0, 1.0)
		W.draw_hex(ci, c + p + Vector2(0, bob), s * 0.95, col, Pal.shade(col, 0.55), 4.0, 1.0)
		W.draw_hex(ci, c + p + Vector2(-s * 0.15, bob - s * 0.2), s * 0.35, Color(1, 1, 1, 0.25), Color.TRANSPARENT, 0.0, 1.0)
