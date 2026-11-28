class_name Motes
extends Node2D
## Arka plan parçacıkları: polen (varsayılan), yıldız (gece), kar (kış)

var t := 0.0
var motes: Array = []
var mode := "pollen":
	set(v):
		mode = v
		queue_redraw()


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 28:
		motes.append([rng.randf(), rng.randf(), rng.randf_range(4, 10), rng.randf_range(0.2, 1.0)])


func _process(delta: float) -> void:
	var low: bool = Save.data.get("low_fx", false)
	if low != not visible:
		visible = not low
	if low:
		return
	t += delta
	queue_redraw()


func _draw() -> void:
	var sz := get_viewport_rect().size
	var n := 0
	for m in motes:
		n += 1
		match mode:
			"stars":
				var tw: float = 0.5 + 0.5 * sin(t * (1.5 + m[3] * 2.0) + m[0] * 20.0)
				var p := Vector2(m[0] * sz.x, m[1] * sz.y * 0.75)
				var r: float = m[2] * 0.6
				draw_circle(p, r * (0.6 + tw * 0.5), Color(1, 1, 0.85, 0.35 + 0.55 * tw))
				if n % 4 == 0:
					draw_line(p - Vector2(r * 2.2, 0), p + Vector2(r * 2.2, 0), Color(1, 1, 0.9, 0.4 * tw), 2.0, true)
					draw_line(p - Vector2(0, r * 2.2), p + Vector2(0, r * 2.2), Color(1, 1, 0.9, 0.4 * tw), 2.0, true)
			"snow":
				var x: float = fposmod(m[0] * sz.x + sin(t * 0.8 + m[1] * 9.0) * 50.0, sz.x)
				var y: float = fposmod(m[1] * sz.y + t * 70.0 * (0.4 + m[3]), sz.y)
				draw_circle(Vector2(x, y), m[2] * 1.1, Color(1, 1, 1, 0.75))
			_:
				var x: float = fposmod(m[0] * sz.x + sin(t * 0.5 + m[1] * 9.0) * 40.0, sz.x)
				var y: float = fposmod(m[1] * sz.y - t * 18.0 * m[3], sz.y)
				draw_circle(Vector2(x, y), m[2], Color(1, 1, 1, 0.35 * m[3]))
