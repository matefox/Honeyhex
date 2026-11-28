class_name TileIcon
extends Control
## Tek dilim simgesi (renk hedefi için)

var color_idx := 0


func _draw() -> void:
	var r := minf(size.x, size.y) * 0.4
	TileView.draw_prism(self, size / 2.0 - Vector2(0, r * 0.1), color_idx, r, r * 0.22)
