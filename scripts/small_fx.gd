class_name HoneyDrop
extends Node2D
## Hedefe uçan bal damlası


func _draw() -> void:
	draw_circle(Vector2(0, 4), 22, Color(0.5, 0.25, 0, 0.25))
	draw_colored_polygon(PackedVector2Array([Vector2(0, -34), Vector2(16, -8), Vector2(-16, -8)]), Color("#FFB414"))
	draw_circle(Vector2.ZERO, 20, Color("#FFB414"))
	draw_circle(Vector2(-6, -6), 7, Color(1, 1, 1, 0.6))
