extends Control
## Uygulama simgesi çizimi (yalnızca simge üretmek için)

var with_bg := true


func _draw() -> void:
	var s := size.x
	if with_bg:
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s, 0), Vector2(s, s), Vector2(0, s)]),
			PackedColorArray([Color("#FFE08A"), Color("#FFE08A"), Color("#FFAE2B"), Color("#FFAE2B")]))
	var c := Vector2(s * 0.5, s * 0.56)
	var r := s * 0.15
	var cols := [Pal.TILE[0], Pal.TILE[2], Pal.TILE[1], Pal.TILE[4], Pal.TILE[3], Pal.TILE[5], Pal.TILE[6]]
	var cells := Hex.hexagon(1)
	var order := [1, 2, 3, 0, 4, 5, 6]
	for idx in cells.size():
		var cell: Vector2i = cells[idx]
		var p := Hex.to_pixel(cell, r * 1.02)
		var col: Color = cols[idx]
		var h := 3 if cell == Vector2i.ZERO else 2
		for k in h:
			var tv_c := c + p + Vector2(0, -k * r * 0.2)
			var top := Hex.corners(tv_c, r)
			var d := Vector2(0, r * 0.2)
			draw_colored_polygon(PackedVector2Array([top[1], top[2], top[2] + d, top[1] + d]), Pal.shade(col, 0.7))
			draw_colored_polygon(PackedVector2Array([top[2], top[3], top[3] + d, top[2] + d]), Pal.shade(col, 0.58))
			draw_colored_polygon(top, Pal.shade(col, 0.9))
			draw_colored_polygon(Hex.corners(tv_c + Vector2(0, -r * 0.03), r * 0.8), col)
			draw_colored_polygon(Hex.corners(tv_c + Vector2(-r * 0.12, -r * 0.18), r * 0.32), Color(1, 1, 1, 0.25))
