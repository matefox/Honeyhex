class_name Logos
## Matefox ve Honeyhex logoları


## Matefox: geometrik tilki başı
static func draw_fox(ci: CanvasItem, c: Vector2, s: float) -> void:
	var orange := Color("#FF7A1A")
	var dark := Color("#C9500A")
	var navy := Color("#22223B")
	var p := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	# gölge
	var head := PackedVector2Array([p.call(-1.0, -0.55), p.call(-0.78, -1.15), p.call(-0.32, -0.68),
		p.call(0.32, -0.68), p.call(0.78, -1.15), p.call(1.0, -0.55), p.call(0.62, 0.22), p.call(0.0, 0.9),
		p.call(-0.62, 0.22)])
	var sh := PackedVector2Array()
	for v in head:
		sh.append(v + Vector2(0, s * 0.08))
	ci.draw_colored_polygon(sh, Color(0, 0, 0, 0.12))
	ci.draw_colored_polygon(head, orange)
	# iç kulaklar
	ci.draw_colored_polygon(PackedVector2Array([p.call(-0.82, -0.62), p.call(-0.74, -0.98), p.call(-0.46, -0.66)]), dark)
	ci.draw_colored_polygon(PackedVector2Array([p.call(0.82, -0.62), p.call(0.74, -0.98), p.call(0.46, -0.66)]), dark)
	# beyaz yanaklar
	ci.draw_colored_polygon(PackedVector2Array([p.call(-1.0, -0.55), p.call(-0.2, 0.18), p.call(0.0, 0.9),
		p.call(-0.62, 0.22)]), Color.WHITE)
	ci.draw_colored_polygon(PackedVector2Array([p.call(1.0, -0.55), p.call(0.2, 0.18), p.call(0.0, 0.9),
		p.call(0.62, 0.22)]), Color.WHITE)
	# gözler + burun
	ci.draw_circle(p.call(-0.36, -0.2), s * 0.09, navy)
	ci.draw_circle(p.call(0.36, -0.2), s * 0.09, navy)
	ci.draw_circle(p.call(-0.39, -0.23), s * 0.03, Color.WHITE)
	ci.draw_circle(p.call(0.33, -0.23), s * 0.03, Color.WHITE)
	ci.draw_colored_polygon(PackedVector2Array([p.call(-0.13, 0.66), p.call(0.13, 0.66), p.call(0.0, 0.86)]), navy)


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
