class_name Motes
extends Node2D
## Arka planda yavaşça yükselen polenler (az sayıda, hafif)

var t := 0.0
var motes: Array = []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 18:
		motes.append([rng.randf(), rng.randf(), rng.randf_range(4, 10), rng.randf_range(0.2, 1.0)])


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	var sz := get_viewport_rect().size
	for m in motes:
		var x: float = fposmod(m[0] * sz.x + sin(t * 0.5 + m[1] * 9.0) * 40.0, sz.x)
		var y: float = fposmod(m[1] * sz.y - t * 18.0 * m[3], sz.y)
		draw_circle(Vector2(x, y), m[2], Color(1, 1, 1, 0.35 * m[3]))
