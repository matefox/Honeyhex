class_name Icons
## Kodla çizilen oyun simgeleri. c = merkez, s = yarı boyut

static func draw(ci: CanvasItem, kind: String, c: Vector2, s: float) -> void:
	match kind:
		"heart": heart(ci, c, s)
		"coin": coin(ci, c, s)
		"star": W.draw_star(ci, c, s * 0.95, true)
		"hammer": hammer(ci, c, s)
		"shuffle": shuffle(ci, c, s)
		"swap": swap(ci, c, s)
		"bomb": bomb(ci, c, s)
		"plus": plus(ci, c, s, Color.WHITE)
		"gift": gift(ci, c, s)
		"hive": hive(ci, c, s)
		"shop": shop(ci, c, s)
		"check": check(ci, c, s)
		"undo": undo(ci, c, s)
		"chest": chest(ci, c, s)
		"trophy": trophy(ci, c, s)


static func heart(ci: CanvasItem, c: Vector2, s: float) -> void:
	var pts := PackedVector2Array()
	for i in 40:
		var t := TAU * i / 40.0
		var x := 16.0 * pow(sin(t), 3)
		var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
		pts.append(c + Vector2(x, y) * s / 17.0)
	var sh := PackedVector2Array()
	for p in pts:
		sh.append(p + Vector2(0, s * 0.1))
	ci.draw_colored_polygon(sh, Color("#A8213A"))
	ci.draw_colored_polygon(pts, Color("#F2385A"))
	ci.draw_circle(c + Vector2(-s * 0.38, -s * 0.3), s * 0.18, Color(1, 1, 1, 0.5))


static func coin(ci: CanvasItem, c: Vector2, s: float) -> void:
	ci.draw_circle(c + Vector2(0, s * 0.12), s * 0.9, Color("#C98A0A"))
	ci.draw_circle(c, s * 0.9, Color("#FFC531"))
	ci.draw_circle(c, s * 0.68, Color("#FFB000"))
	ci.draw_arc(c, s * 0.68, 0, TAU, 24, Color("#E89E00"), s * 0.08, true)
	W.draw_hex(ci, c, s * 0.36, Color("#FFE07A"), Color.TRANSPARENT, 0.0, 1.0)
	ci.draw_circle(c + Vector2(-s * 0.4, -s * 0.4), s * 0.14, Color(1, 1, 1, 0.6))


static func hammer(ci: CanvasItem, c: Vector2, s: float) -> void:
	var handle := PackedVector2Array([c + Vector2(-s * 0.08, -s * 0.1), c + Vector2(s * 0.08, -s * 0.1),
		c + Vector2(s * 0.12, s * 0.9), c + Vector2(-s * 0.12, s * 0.9)])
	ci.draw_colored_polygon(handle, Color("#A0642A"))
	var head := Rect2(c + Vector2(-s * 0.7, -s * 0.62), Vector2(s * 1.4, s * 0.55))
	ci.draw_rect(Rect2(head.position + Vector2(0, s * 0.1), head.size), Color("#4A5568"))
	ci.draw_rect(head, Color("#8C9AAE"))
	ci.draw_rect(Rect2(head.position + Vector2(s * 0.1, s * 0.08), Vector2(s * 1.2, s * 0.12)), Color(1, 1, 1, 0.35))


static func shuffle(ci: CanvasItem, c: Vector2, s: float) -> void:
	var col := Color.WHITE
	for dir: float in [-1.0, 1.0]:
		var a0 := PI * (0.15 if dir > 0 else 1.15)
		ci.draw_arc(c, s * 0.62, a0, a0 + PI * 0.8, 20, col, s * 0.2, true)
		var end := c + Vector2.from_angle(a0 + PI * 0.8) * s * 0.62
		var tang := Vector2.from_angle(a0 + PI * 0.8 + PI / 2.0)
		var nrm := Vector2.from_angle(a0 + PI * 0.8)
		ci.draw_colored_polygon(PackedVector2Array([end + tang * s * 0.32, end + nrm * s * 0.28, end - nrm * s * 0.28]), col)


static func swap(ci: CanvasItem, c: Vector2, s: float) -> void:
	var col := Color.WHITE
	for dir: float in [-1.0, 1.0]:
		var y := c.y + dir * s * 0.3
		var x0 := c.x - dir * s * 0.7
		var x1 := c.x + dir * s * 0.45
		ci.draw_line(Vector2(x0, y), Vector2(x1, y), col, s * 0.2, true)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x1 + dir * s * 0.35, y), Vector2(x1, y - s * 0.3),
			Vector2(x1, y + s * 0.3)]), col)


static func bomb(ci: CanvasItem, c: Vector2, s: float) -> void:
	var cols := [Pal.TILE[0], Pal.TILE[1], Pal.TILE[2], Pal.TILE[3], Pal.TILE[4], Pal.TILE[6]]
	for i in 6:
		var col: Color = cols[i]
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, s * 0.1), c + Vector2.from_angle(TAU * i / 6.0) * s * 0.85 + Vector2(0, s * 0.1),
			c + Vector2.from_angle(TAU * (i + 1) / 6.0) * s * 0.85 + Vector2(0, s * 0.1)]), col)
	ci.draw_circle(c + Vector2(0, s * 0.1), s * 0.3, Color.WHITE)
	ci.draw_line(c + Vector2(s * 0.4, -s * 0.55), c + Vector2(s * 0.62, -s * 0.85), Color("#6B3E12"), s * 0.1, true)
	ci.draw_circle(c + Vector2(s * 0.66, -s * 0.9), s * 0.14, Color("#FFD23F"))


static func plus(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	ci.draw_rect(Rect2(c + Vector2(-s * 0.15, -s * 0.6), Vector2(s * 0.3, s * 1.2)), col)
	ci.draw_rect(Rect2(c + Vector2(-s * 0.6, -s * 0.15), Vector2(s * 1.2, s * 0.3)), col)


static func gift(ci: CanvasItem, c: Vector2, s: float) -> void:
	var body := Rect2(c + Vector2(-s * 0.75, -s * 0.2), Vector2(s * 1.5, s * 1.0))
	ci.draw_rect(Rect2(body.position + Vector2(0, s * 0.1), body.size), Color("#B23A48"))
	ci.draw_rect(body, Color("#F2545B"))
	ci.draw_rect(Rect2(c + Vector2(-s * 0.85, -s * 0.5), Vector2(s * 1.7, s * 0.35)), Color("#FF7A7F"))
	ci.draw_rect(Rect2(c + Vector2(-s * 0.13, -s * 0.5), Vector2(s * 0.26, s * 1.3)), Color("#FFC531"))
	ci.draw_circle(c + Vector2(-s * 0.3, -s * 0.66), s * 0.22, Color("#FFC531"))
	ci.draw_circle(c + Vector2(s * 0.3, -s * 0.66), s * 0.22, Color("#FFC531"))


static func hive(ci: CanvasItem, c: Vector2, s: float) -> void:
	var widths := [0.5, 0.8, 0.95, 0.85, 0.6]
	for i in 5:
		var w: float = widths[i] * s
		var y := c.y - s * 0.8 + i * s * 0.36
		var r := Rect2(Vector2(c.x - w, y), Vector2(w * 2, s * 0.4))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#FFB414") if i % 2 == 0 else Color("#F39C12")
		sb.set_corner_radius_all(int(s * 0.2))
		sb.anti_aliasing = true
		ci.draw_style_box(sb, r)
	ci.draw_circle(c + Vector2(0, s * 0.45), s * 0.17, Color("#5A3410"))


static func shop(ci: CanvasItem, c: Vector2, s: float) -> void:
	var body := Rect2(c + Vector2(-s * 0.7, -s * 0.25), Vector2(s * 1.4, s * 1.0))
	ci.draw_rect(body, Color.WHITE)
	for i in 4:
		var x := c.x - s * 0.8 + i * s * 0.4
		var col := Color("#F2545B") if i % 2 == 0 else Color.WHITE
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x, c.y - s * 0.75), Vector2(x + s * 0.4, c.y - s * 0.75),
			Vector2(x + s * 0.4, c.y - s * 0.25), Vector2(x, c.y - s * 0.25)]), col)
	ci.draw_rect(Rect2(c + Vector2(-s * 0.2, s * 0.25), Vector2(s * 0.4, s * 0.5)), Color("#3FA2F7"))


static func check(ci: CanvasItem, c: Vector2, s: float) -> void:
	ci.draw_polyline(PackedVector2Array([c + Vector2(-s * 0.55, 0), c + Vector2(-s * 0.15, s * 0.4), c + Vector2(s * 0.6, -s * 0.45)]),
		Color.WHITE, s * 0.28, true)


static func undo(ci: CanvasItem, c: Vector2, s: float) -> void:
	var col := Color.WHITE
	ci.draw_arc(c + Vector2(0, s * 0.12), s * 0.55, PI * 1.05, PI * 2.25, 22, col, s * 0.22, true)
	var tip := c + Vector2(0, s * 0.12) + Vector2.from_angle(PI * 1.05) * s * 0.55
	ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-s * 0.32, -s * 0.05), tip + Vector2(s * 0.3, -s * 0.12),
		tip + Vector2(0.0, s * 0.42)]), col)


static func chest(ci: CanvasItem, c: Vector2, s: float) -> void:
	var body := Rect2(c + Vector2(-s * 0.85, -s * 0.1), Vector2(s * 1.7, s * 0.9))
	ci.draw_rect(Rect2(body.position + Vector2(0, s * 0.1), body.size), Color("#6E3B12"))
	ci.draw_rect(body, Color("#B8692A"))
	var lid := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		lid.append(c + Vector2(cos(a) * s * 0.85, -s * 0.1 + sin(a) * s * 0.55))
	ci.draw_colored_polygon(lid, Color("#D9853A"))
	ci.draw_rect(Rect2(c + Vector2(-s * 0.85, -s * 0.16), Vector2(s * 1.7, s * 0.14)), Color("#FFC531"))
	for x: float in [-0.55, 0.55]:
		ci.draw_rect(Rect2(c + Vector2(x * s - s * 0.08, -s * 0.6), Vector2(s * 0.16, s * 1.4)), Color("#FFC531"))
	ci.draw_rect(Rect2(c + Vector2(-s * 0.16, -s * 0.24), Vector2(s * 0.32, s * 0.36)), Color("#FFE07A"))
	ci.draw_circle(c + Vector2(0, -s * 0.06), s * 0.06, Color("#6E3B12"))


static func trophy(ci: CanvasItem, c: Vector2, s: float) -> void:
	var gold := Color("#FFC531")
	var dark := Color("#E89E00")
	for side: float in [-1.0, 1.0]:
		ci.draw_arc(c + Vector2(side * s * 0.55, -s * 0.35), s * 0.24, 0, TAU, 16, dark, s * 0.12, true)
	var cup := PackedVector2Array()
	for i in 13:
		var a := PI * i / 12.0
		cup.append(c + Vector2(cos(a) * s * 0.6, -s * 0.15 + sin(a) * s * 0.45))
	cup.append(c + Vector2(-s * 0.6, -s * 0.7))
	cup.append(c + Vector2(s * 0.6, -s * 0.7))
	ci.draw_colored_polygon(cup, gold)
	ci.draw_rect(Rect2(c + Vector2(-s * 0.1, s * 0.25), Vector2(s * 0.2, s * 0.35)), dark)
	ci.draw_rect(Rect2(c + Vector2(-s * 0.45, s * 0.58), Vector2(s * 0.9, s * 0.24)), dark)
	W.draw_star(ci, c + Vector2(0, -s * 0.28), s * 0.26, true)
