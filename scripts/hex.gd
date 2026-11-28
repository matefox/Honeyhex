class_name Hex
## Altıgen (sivri tepeli, eksenel koordinat) yardımcıları

const SQ := 0.86  # hafif perspektif için dikey basıklık

static var DIRS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1),
	Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, 1),
]


static func to_pixel(c: Vector2i, size: float) -> Vector2:
	return Vector2(size * sqrt(3.0) * (c.x + c.y / 2.0), size * 1.5 * c.y * SQ)


static func corners(center: Vector2, size: float, sy: float = SQ) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 6:
		var a := deg_to_rad(60.0 * i - 30.0)
		pts.append(center + Vector2(cos(a) * size, sin(a) * size * sy))
	return pts


static func neighbors(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in DIRS:
		out.append(c + d)
	return out


static func dist(a: Vector2i, b: Vector2i) -> int:
	var dq := a.x - b.x
	var dr := a.y - b.y
	return (absi(dq) + absi(dr) + absi(dq + dr)) / 2


## Merkezden r yarıçaplı altıgen alan
static func hexagon(r: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for q in range(-r, r + 1):
		for s in range(max(-r, -q - r), min(r, -q + r) + 1):
			out.append(Vector2i(q, s))
	return out
