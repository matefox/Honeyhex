class_name ChestArt
extends Control
## Büyük sandık çizimi (arkasında dönen ışık)

var t := 0.0


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0 + Vector2(0, 10)
	var s := size.y * 0.42
	if Save.chests_ready() > 0:
		for i in 12:
			var a := t * 0.6 + TAU * i / 12.0
			var p := PackedVector2Array([c, c + Vector2.from_angle(a - 0.12) * s * 1.6, c + Vector2.from_angle(a + 0.12) * s * 1.6])
			draw_colored_polygon(p, Color(1, 0.85, 0.3, 0.22))
		draw_circle(c, s * 0.95, Color(1, 0.92, 0.55, 0.35))
	Icons.chest(self, c, s)
