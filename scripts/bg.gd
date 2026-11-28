class_name Bg
extends Node2D
## Ekran arka planı: bal renkli geçiş + soluk petek deseni + uçuşan polenler

var top_color := Pal.BG_TOP
var bottom_color := Pal.BG_BOTTOM
var pattern_alpha := 0.07
var t := 0.0
var motes: Array = []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 26:
		motes.append([rng.randf(), rng.randf(), rng.randf_range(4, 11), rng.randf_range(0.2, 1.0)])
	get_viewport().size_changed.connect(queue_redraw)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	var sz := get_viewport_rect().size
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(sz.x, 0), sz, Vector2(0, sz.y)]),
		PackedColorArray([top_color, top_color, bottom_color, bottom_color]))
	# petek deseni
	var r := 90.0
	var w := r * sqrt(3.0)
	var h := r * 1.5
	var rows := int(sz.y / h) + 2
	var cols := int(sz.x / w) + 2
	var col := Color(1, 1, 1, pattern_alpha)
	for j in rows:
		for i in cols:
			var c := Vector2(i * w + (w * 0.5 if j % 2 == 1 else 0.0), j * h)
			var pts := Hex.corners(c, r * 0.92, 1.0)
			pts.append(pts[0])
			draw_polyline(pts, col, 5.0, true)
	# polenler
	for m in motes:
		var x: float = fmod(m[0] * sz.x + sin(t * 0.5 + m[1] * 9.0) * 40.0, sz.x)
		var y: float = fmod(m[1] * sz.y - t * 18.0 * m[3] + sz.y * 4.0, sz.y)
		draw_circle(Vector2(x, y), m[2], Color(1, 1, 1, 0.35 * m[3]))
