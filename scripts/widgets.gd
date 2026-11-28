class_name W
## Küçük çizim yardımcıları

static func star_points(c: Vector2, r_out: float, r_in: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + i * PI / 5.0
		var r := r_out if i % 2 == 0 else r_in
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


static func draw_star(ci: CanvasItem, c: Vector2, r: float, filled: bool) -> void:
	var outer := star_points(c + Vector2(0, r * 0.08), r, r * 0.5)
	ci.draw_colored_polygon(outer, Color("#B9761A") if filled else Color(0.45, 0.33, 0.2, 0.35))
	var pts := star_points(c, r, r * 0.5)
	ci.draw_colored_polygon(pts, Color("#FFC531") if filled else Color(0.85, 0.78, 0.66))
	if filled:
		ci.draw_colored_polygon(star_points(c + Vector2(-r * 0.08, -r * 0.1), r * 0.55, r * 0.27), Color("#FFE07A"))
	var o := pts.duplicate()
	o.append(pts[0])
	ci.draw_polyline(o, Color("#B9761A") if filled else Color(0.6, 0.5, 0.38), maxf(2.0, r * 0.07), true)


## Altıgen dolgu + kenar
static func draw_hex(ci: CanvasItem, c: Vector2, r: float, fill: Color, border: Color = Color.TRANSPARENT,
		bw: float = 0.0, sy: float = 1.0) -> void:
	var pts := Hex.corners(c, r, sy)
	ci.draw_colored_polygon(pts, fill)
	if bw > 0.0:
		var o := pts.duplicate()
		o.append(pts[0])
		ci.draw_polyline(o, border, bw, true)


## Tek kullanımlık parçacık patlaması
static func burst(parent: Node, pos: Vector2, color: Color, amount: int = 14, speed: float = 420.0,
		size: float = 1.0) -> void:
	if Save.data.get("low_fx", false):
		return
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.7
	p.spread = 180.0
	p.direction = Vector2.UP
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 900)
	p.scale_amount_min = 0.35 * size
	p.scale_amount_max = 0.8 * size
	p.texture = dot_texture()
	p.color = color
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = g
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0.2))
	p.scale_amount_curve = curve
	p.z_index = 600
	parent.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


static var _dot: Texture2D


static func dot_texture() -> Texture2D:
	if _dot == null:
		var gt := GradientTexture2D.new()
		gt.width = 32
		gt.height = 32
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.add_point(0.55, Color(1, 1, 1, 0.9))
		g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0))
		gt.gradient = g
		_dot = gt
	return _dot
