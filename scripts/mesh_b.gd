class_name MeshB
extends RefCounted
## Çok sayıda şekli tek bir ağa (mesh) toplar: ekran kartına tek seferde gider, oyun akıcı olur.

var verts := PackedVector2Array()
var cols := PackedColorArray()


func clear() -> void:
	verts.clear()
	cols.clear()


## Dışbükey çokgen (yelpaze üçgenleri)
func poly(pts: PackedVector2Array, c: Color) -> void:
	for i in range(1, pts.size() - 1):
		verts.append(pts[0])
		verts.append(pts[i])
		verts.append(pts[i + 1])
		cols.append(c)
		cols.append(c)
		cols.append(c)


func quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color) -> void:
	poly(PackedVector2Array([a, b, c, d]), col)


## Kapalı çokgenin kenar çizgisi (içe doğru kalınlık)
func ring(pts: PackedVector2Array, center: Vector2, width: float, c: Color) -> void:
	var n := pts.size()
	var inner := PackedVector2Array()
	for p in pts:
		var dir := p - center
		var l := dir.length()
		inner.append(center + dir * maxf(0.0, (l - width) / l))
	for i in n:
		var j := (i + 1) % n
		quad(pts[i], pts[j], inner[j], inner[i], c)


func circle(c: Vector2, r: float, col: Color, seg: int = 16) -> void:
	var pts := PackedVector2Array()
	for i in seg:
		pts.append(c + Vector2.from_angle(TAU * i / seg) * r)
	poly(pts, col)


func hexagon(c: Vector2, r: float, col: Color, sy: float = Hex.SQ) -> void:
	poly(Hex.corners(c, r, sy), col)


## Altıgen prizma (petek dilimi)
func prism(o: Vector2, color_idx: int, radius: float, thick: float, flash: float = 0.0) -> void:
	var c: Color = Pal.TILE[color_idx]
	if flash > 0.0:
		c = c.lerp(Color.WHITE, flash)
	var top := Hex.corners(o, radius)
	var d := Vector2(0, thick)
	quad(top[1], top[2], top[2] + d, top[1] + d, Pal.shade(c, 0.72))
	quad(top[2], top[3], top[3] + d, top[2] + d, Pal.shade(c, 0.6))
	poly(top, Pal.shade(c, 0.9))
	poly(Hex.corners(o + Vector2(0, -radius * 0.03), radius * 0.8), c)
	poly(Hex.corners(o + Vector2(-radius * 0.12, -radius * 0.18), radius * 0.32), Color(1, 1, 1, 0.22))
	ring(top, o, 2.6, Pal.shade(c, 0.55))
	if CbSym.enabled:
		var sc := CbSym.pos(o, radius)
		var sr := radius * 0.2
		for p in CbSym.shapes(color_idx, sc + Vector2(0, sr * 0.18), sr):
			any_poly(p, Color(0, 0, 0, 0.28))
		for p in CbSym.shapes(color_idx, sc, sr):
			any_poly(p, Color(1, 1, 1, 0.92))


## İçbükey olabilen çokgen (üçgenlere bölünür)
func any_poly(pts: PackedVector2Array, c: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(pts)
	for i in idx:
		verts.append(pts[i])
		cols.append(c)


func build() -> ArrayMesh:
	var m := ArrayMesh.new()
	if verts.is_empty():
		return m
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cols
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m
