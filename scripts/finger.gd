class_name Finger
extends Node2D
## Öğreticideki parmak işareti

var pressed := 0.0:
	set(v):
		pressed = v
		queue_redraw()


func _draw() -> void:
	var s := 1.0 - pressed * 0.15
	draw_circle(Vector2(6, 10), 46 * s, Color(0, 0, 0, 0.2))
	draw_circle(Vector2.ZERO, 46 * s, Color.WHITE)
	draw_arc(Vector2.ZERO, 46 * s, 0, TAU, 32, Color("#6B3E12"), 6.0, true)
	if pressed > 0.0:
		draw_arc(Vector2.ZERO, 46 + pressed * 40.0, 0, TAU, 32, Color(1, 1, 1, 0.8 * pressed), 8.0, true)
