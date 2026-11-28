class_name PlusBadge
extends Control
## Küçük yeşil "+" rozeti

func _draw() -> void:
	var c := Vector2(size.x / 2.0, size.y / 2.0)
	var r := minf(size.x, size.y) * 0.36
	draw_circle(c + Vector2(0, 4), r, Color("#2E8B3E"))
	draw_circle(c, r, Pal.GREEN)
	Icons.plus(self, c, r * 0.75, Color.WHITE)
