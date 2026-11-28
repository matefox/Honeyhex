class_name BoardDraw
extends Node2D
## Bal peteği tahtası: mum duvarlar ve boş petek gözleri (tek ağ olarak çizilir)

var board: Board
var R := 80.0
var T := 13.0
var hover := Vector2i(999, 999):
	set(v):
		hover = v
		queue_redraw()
var t := 0.0
var mesh: ArrayMesh
var built_r := -1.0


func _process(delta: float) -> void:
	if hover != Vector2i(999, 999):
		t += delta
		queue_redraw()


func invalidate() -> void:
	mesh = null
	queue_redraw()


func _draw() -> void:
	if board == null:
		return
	if mesh == null or built_r != R:
		mesh = _build()
		built_r = R
	draw_mesh(mesh, null)
	if hover != Vector2i(999, 999):
		var p := Hex.to_pixel(hover, R)
		var a := 0.45 + sin(t * 10.0) * 0.15
		W.draw_hex(self, p, R * 0.9, Color(1, 1, 1, a), Color(1, 1, 1, 0.9), 6.0, Hex.SQ)


func _build() -> ArrayMesh:
	var mb := MeshB.new()
	var cells: Array = board.locks.keys()
	for c in cells:
		mb.hexagon(Hex.to_pixel(c, R) + Vector2(0, T * 1.6), R * 1.08, Color(0.45, 0.25, 0.02, 0.25))
	for c in cells:
		mb.hexagon(Hex.to_pixel(c, R) + Vector2(0, T * 0.7), R * 1.06, Pal.WAX_DARK)
	for c in cells:
		mb.hexagon(Hex.to_pixel(c, R), R * 1.06, Pal.WAX)
	for c in cells:
		var p := Hex.to_pixel(c, R)
		mb.hexagon(p, R * 0.9, Color("#B8741A"))
		mb.hexagon(p + Vector2(0, R * 0.07), R * 0.82, Color("#D8962C"))
		mb.hexagon(p + Vector2(0, R * 0.12), R * 0.55, Color(1, 0.85, 0.4, 0.18))
	return mb.build()
