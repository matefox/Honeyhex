class_name HiveItem
extends Node2D
## Kovandaki tek süs (kurulmamışsa gölgesi görünür)

var id := 0
var s := 100.0
var built := false


func _draw() -> void:
	# zemin gölgesi
	draw_set_transform(Vector2(0, s * 0.72), 0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, s * 0.8, Color(0.3, 0.15, 0, 0.18))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	HiveArt.draw(self, id, Vector2.ZERO, s, not built)
