class_name HiveArt
## Kovan süsleri (kodla çizilir). mono.a > 0 ise hepsi tek renk (kurulmamış gölge) çizilir.

const COSTS := [1, 2, 2, 3, 3, 4, 4, 5, 5, 6]
## Ekran oranına göre konumlar (x, y)
const POS := [
	Vector2(0.22, 0.84), Vector2(0.78, 0.84), Vector2(0.22, 0.47), Vector2(0.73, 0.67), Vector2(0.18, 0.29),
	Vector2(0.82, 0.29), Vector2(0.8, 0.49), Vector2(0.27, 0.66), Vector2(0.5, 0.5), Vector2(0.5, 0.29),
]

static var mono := Color(0, 0, 0, 0)


static func k(c: Color) -> Color:
	return mono if mono.a > 0.0 else c


static func rect(ci: CanvasItem, r: Rect2, c: Color, rad: float = 0.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = k(c)
	sb.set_corner_radius_all(int(rad))
	sb.anti_aliasing = true
	ci.draw_style_box(sb, r)


static func draw(ci: CanvasItem, id: int, c: Vector2, s: float, silhouette: bool) -> void:
	mono = Color(0.35, 0.18, 0.02, 0.28) if silhouette else Color(0, 0, 0, 0)
	match id:
		0: _jar(ci, c, s)
		1: _pot(ci, c, s)
		2: _shelf(ci, c, s)
		3: _barrel(ci, c, s)
		4: _lantern(ci, c, s)
		5: _swing(ci, c, s)
		6: _sunflowers(ci, c, s)
		7: _fountain(ci, c, s)
		8: _throne(ci, c, s)
		9: _crown(ci, c, s)
	mono = Color(0, 0, 0, 0)


static func _jar(ci: CanvasItem, c: Vector2, s: float) -> void:
	rect(ci, Rect2(c + Vector2(-s * 0.55, -s * 0.5), Vector2(s * 1.1, s * 1.2)), Color("#FFB414"), s * 0.35)
	rect(ci, Rect2(c + Vector2(-s * 0.5, -s * 0.78), Vector2(s * 1.0, s * 0.3)), Color("#E9573F"), s * 0.08)
	rect(ci, Rect2(c + Vector2(-s * 0.3, -s * 0.15), Vector2(s * 0.6, s * 0.5)), Color("#FFF3D1"), s * 0.08)
	ci.draw_circle(c + Vector2(0, s * 0.1), s * 0.13, k(Color("#E89E00")))
	ci.draw_circle(c + Vector2(-s * 0.32, -s * 0.3), s * 0.08, k(Color(1, 1, 1, 0.6)))


static func _pot(ci: CanvasItem, c: Vector2, s: float) -> void:
	ci.draw_line(c + Vector2(0, -s * 0.1), c + Vector2(0, -s * 0.8), k(Color("#4CA64C")), s * 0.08, true)
	for i in 6:
		ci.draw_circle(c + Vector2(0, -s * 0.85) + Vector2.from_angle(TAU * i / 6.0) * s * 0.22, s * 0.17, k(Color("#FF8FB1")))
	ci.draw_circle(c + Vector2(0, -s * 0.85), s * 0.14, k(Color("#FFC531")))
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.5, -s * 0.15), c + Vector2(s * 0.5, -s * 0.15),
		c + Vector2(s * 0.36, s * 0.6), c + Vector2(-s * 0.36, s * 0.6)]), k(Color("#D9733B")))
	rect(ci, Rect2(c + Vector2(-s * 0.58, -s * 0.28), Vector2(s * 1.16, s * 0.2)), Color("#B85A2A"), s * 0.06)


static func _shelf(ci: CanvasItem, c: Vector2, s: float) -> void:
	for row in 2:
		var y := c.y - s * 0.35 + row * s * 0.6
		rect(ci, Rect2(Vector2(c.x - s * 0.9, y + s * 0.18), Vector2(s * 1.8, s * 0.1)), Color("#8A5A2B"), s * 0.03)
		for j in 3:
			var x := c.x - s * 0.55 + j * s * 0.55
			W.draw_hex(ci, Vector2(x, y), s * 0.2, k([Color("#FFB414"), Color("#FF8A3D"), Color("#F5B70A")][j]), Color.TRANSPARENT, 0.0, 1.0)


static func _barrel(ci: CanvasItem, c: Vector2, s: float) -> void:
	rect(ci, Rect2(c + Vector2(-s * 0.55, -s * 0.7), Vector2(s * 1.1, s * 1.4)), Color("#A0642A"), s * 0.3)
	for y: float in [-0.4, 0.35]:
		rect(ci, Rect2(c + Vector2(-s * 0.58, s * y), Vector2(s * 1.16, s * 0.12)), Color("#5A3A1A"), 2)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.2, -s * 0.72), c + Vector2(s * 0.2, -s * 0.72),
		c + Vector2(s * 0.1, -s * 0.3), c + Vector2(0, -s * 0.15), c + Vector2(-s * 0.1, -s * 0.3)]), k(Color("#FFB414")))


static func _lantern(ci: CanvasItem, c: Vector2, s: float) -> void:
	ci.draw_line(c + Vector2(0, -s * 1.4), c + Vector2(0, -s * 0.55), k(Color("#5A3A1A")), s * 0.05, true)
	if mono.a == 0.0:
		ci.draw_circle(c, s * 0.75, Color(1, 0.85, 0.4, 0.25))
	rect(ci, Rect2(c + Vector2(-s * 0.35, -s * 0.45), Vector2(s * 0.7, s * 0.85)), Color("#FFE07A"), s * 0.15)
	rect(ci, Rect2(c + Vector2(-s * 0.42, -s * 0.6), Vector2(s * 0.84, s * 0.18)), Color("#5A3A1A"), s * 0.05)
	rect(ci, Rect2(c + Vector2(-s * 0.42, s * 0.38), Vector2(s * 0.84, s * 0.15)), Color("#5A3A1A"), s * 0.05)
	ci.draw_circle(c, s * 0.15, k(Color("#FF9F1C")))


static func _swing(ci: CanvasItem, c: Vector2, s: float) -> void:
	ci.draw_line(c + Vector2(-s * 0.5, -s * 1.4), c + Vector2(-s * 0.5, s * 0.2), k(Color("#8A5A2B")), s * 0.05, true)
	ci.draw_line(c + Vector2(s * 0.5, -s * 1.4), c + Vector2(s * 0.5, s * 0.2), k(Color("#8A5A2B")), s * 0.05, true)
	rect(ci, Rect2(c + Vector2(-s * 0.65, s * 0.15), Vector2(s * 1.3, s * 0.18)), Color("#C27A3A"), s * 0.06)
	for i in 3:
		ci.draw_circle(c + Vector2(-s * 0.5 + i * s * 0.5, -s * 1.0), s * 0.1, k(Color("#FF8FB1")))


static func _sunflowers(ci: CanvasItem, c: Vector2, s: float) -> void:
	for j in 3:
		var x := c.x + (j - 1) * s * 0.45
		var top := c.y - s * (0.6 + 0.2 * (j % 2))
		ci.draw_line(Vector2(x, c.y + s * 0.6), Vector2(x, top), k(Color("#4CA64C")), s * 0.07, true)
		for i in 10:
			ci.draw_circle(Vector2(x, top) + Vector2.from_angle(TAU * i / 10.0) * s * 0.22, s * 0.11, k(Color("#FFC531")))
		ci.draw_circle(Vector2(x, top), s * 0.15, k(Color("#6B3E12")))


static func _fountain(ci: CanvasItem, c: Vector2, s: float) -> void:
	rect(ci, Rect2(c + Vector2(-s * 0.75, s * 0.15), Vector2(s * 1.5, s * 0.45)), Color("#B8B0A0"), s * 0.2)
	rect(ci, Rect2(c + Vector2(-s * 0.6, s * 0.18), Vector2(s * 1.2, s * 0.15)), Color("#FFB414"), s * 0.08)
	rect(ci, Rect2(c + Vector2(-s * 0.1, -s * 0.5), Vector2(s * 0.2, s * 0.7)), Color("#A39A88"), s * 0.05)
	rect(ci, Rect2(c + Vector2(-s * 0.4, -s * 0.6), Vector2(s * 0.8, s * 0.18)), Color("#B8B0A0"), s * 0.08)
	for dx: float in [-0.3, 0.3]:
		ci.draw_arc(c + Vector2(s * dx * 1.3, -s * 0.55), s * 0.35, PI * (1.0 if dx < 0 else 1.5), PI * (1.5 if dx < 0 else 2.0), 10, k(Color("#FFB414")), s * 0.08, true)


static func _throne(ci: CanvasItem, c: Vector2, s: float) -> void:
	rect(ci, Rect2(c + Vector2(-s * 0.55, -s * 1.0), Vector2(s * 1.1, s * 1.2)), Color("#B04BE0"), s * 0.4)
	rect(ci, Rect2(c + Vector2(-s * 0.4, -s * 0.85), Vector2(s * 0.8, s * 0.9)), Color("#D18BFF"), s * 0.3)
	rect(ci, Rect2(c + Vector2(-s * 0.7, s * 0.05), Vector2(s * 1.4, s * 0.3)), Color("#FFC531"), s * 0.12)
	rect(ci, Rect2(c + Vector2(-s * 0.6, s * 0.35), Vector2(s * 0.15, s * 0.35)), Color("#C98A0A"), 3)
	rect(ci, Rect2(c + Vector2(s * 0.45, s * 0.35), Vector2(s * 0.15, s * 0.35)), Color("#C98A0A"), 3)
	W.draw_hex(ci, c + Vector2(0, -s * 0.95), s * 0.18, k(Color("#FFC531")), Color.TRANSPARENT, 0.0, 1.0)


static func _crown(ci: CanvasItem, c: Vector2, s: float) -> void:
	rect(ci, Rect2(c + Vector2(-s * 0.35, s * 0.2), Vector2(s * 0.7, s * 0.55)), Color("#C9BBA4"), s * 0.08)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.6, s * 0.15), c + Vector2(-s * 0.6, -s * 0.45),
		c + Vector2(-s * 0.3, -s * 0.15), c + Vector2(0, -s * 0.6), c + Vector2(s * 0.3, -s * 0.15), c + Vector2(s * 0.6, -s * 0.45),
		c + Vector2(s * 0.6, s * 0.15)]), k(Color("#FFC531")))
	for dx: float in [-0.6, 0.0, 0.6]:
		ci.draw_circle(c + Vector2(s * dx, -s * (0.6 if dx == 0.0 else 0.45)), s * 0.09, k(Color("#F2545B")))
	rect(ci, Rect2(c + Vector2(-s * 0.6, s * 0.0), Vector2(s * 1.2, s * 0.15)), Color("#E89E00"), 2)
