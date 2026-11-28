class_name BoardDraw
extends Node2D
## Bal peteği tahtası: mum duvarlar ve boş petek gözleri

var board: Board
var R := 80.0
var T := 13.0
var hover := Vector2i(999, 999)
var t := 0.0


func _process(delta: float) -> void:
	t += delta
	if hover != Vector2i(999, 999):
		queue_redraw()


func _draw() -> void:
	if board == null:
		return
	var cells: Array = board.locks.keys()
	# alt gölge + mum kenarı (komşularla birleşip duvar oluşturur)
	for c in cells:
		var p := Hex.to_pixel(c, R)
		W.draw_hex(self, p + Vector2(0, T * 1.6), R * 1.08, Color(0.45, 0.25, 0.02, 0.25), Color.TRANSPARENT, 0.0, Hex.SQ)
	for c in cells:
		var p := Hex.to_pixel(c, R)
		W.draw_hex(self, p + Vector2(0, T * 0.7), R * 1.06, Pal.WAX_DARK, Color.TRANSPARENT, 0.0, Hex.SQ)
	for c in cells:
		var p := Hex.to_pixel(c, R)
		W.draw_hex(self, p, R * 1.06, Pal.WAX, Color.TRANSPARENT, 0.0, Hex.SQ)
	for c in cells:
		var p := Hex.to_pixel(c, R)
		W.draw_hex(self, p, R * 0.9, Color("#B8741A"), Color.TRANSPARENT, 0.0, Hex.SQ)
		W.draw_hex(self, p + Vector2(0, R * 0.07), R * 0.82, Color("#D8962C"), Color.TRANSPARENT, 0.0, Hex.SQ)
		W.draw_hex(self, p + Vector2(0, R * 0.12), R * 0.55, Color(1, 0.85, 0.4, 0.18), Color.TRANSPARENT, 0.0, Hex.SQ)
		if c == hover:
			var a := 0.45 + sin(t * 10.0) * 0.15
			W.draw_hex(self, p, R * 0.9, Color(1, 1, 1, a), Color(1, 1, 1, 0.9), 6.0, Hex.SQ)
