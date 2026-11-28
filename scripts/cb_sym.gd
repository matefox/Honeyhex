class_name CbSym
## Renk körü modu: her renge ayrı bir şekil (dilimin üst yüzüne çizilir)

static var enabled := false


## Şekli çokgen listesi olarak verir. c = merkez, r = yarıçap
static func shapes(idx: int, c: Vector2, r: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var sy := 0.8  # üst yüz hafif basık
	match idx % 8:
		0:  # daire
			out.append(_ngon(c, r, 18, 0.0, sy))
		1:  # üçgen
			out.append(_ngon(c + Vector2(0, r * 0.12), r * 1.15, 3, -PI / 2.0, sy))
		2:  # kare
			out.append(_ngon(c, r * 1.1, 4, PI / 4.0, sy))
		3:  # elmas
			var d := PackedVector2Array([c + Vector2(0, -r * 1.15 * sy), c + Vector2(r * 0.8, 0),
				c + Vector2(0, r * 1.15 * sy), c + Vector2(-r * 0.8, 0)])
			out.append(d)
		4:  # artı
			var w := r * 0.36
			out.append(_rect(c, Vector2(w, r * sy)))
			out.append(_rect(c, Vector2(r, w * sy)))
		5:  # kalp yerine halka benzeri iki daire (sonsuzluk)
			out.append(_ngon(c + Vector2(-r * 0.48, 0), r * 0.52, 14, 0.0, sy))
			out.append(_ngon(c + Vector2(r * 0.48, 0), r * 0.52, 14, 0.0, sy))
		6:  # yıldız
			var st := PackedVector2Array()
			for i in 10:
				var rr := r * (1.15 if i % 2 == 0 else 0.5)
				st.append(c + Vector2.from_angle(-PI / 2.0 + TAU * i / 10.0) * rr * Vector2(1.0, sy))
			out.append(st)
		7:  # yatay çizgiler
			for dy: float in [-0.45, 0.45]:
				out.append(_rect(c + Vector2(0, dy * r * sy), Vector2(r, r * 0.2 * sy)))
	return out


static func _ngon(c: Vector2, r: float, n: int, a0: float, sy: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		p.append(c + Vector2.from_angle(a0 + TAU * i / n) * r * Vector2(1.0, sy))
	return p


static func _rect(c: Vector2, half: Vector2) -> PackedVector2Array:
	return PackedVector2Array([c - half, c + Vector2(half.x, -half.y), c + half, c + Vector2(-half.x, half.y)])


static func pos(o: Vector2, radius: float) -> Vector2:
	return o + Vector2(-radius * 0.42, -radius * 0.04)


static func draw_on(ci: CanvasItem, o: Vector2, idx: int, radius: float) -> void:
	var c := pos(o, radius)
	var r := radius * 0.2
	for p in shapes(idx, c + Vector2(0, r * 0.18), r):
		ci.draw_colored_polygon(p, Color(0, 0, 0, 0.28))
	for p in shapes(idx, c, r):
		ci.draw_colored_polygon(p, Color(1, 1, 1, 0.92))
