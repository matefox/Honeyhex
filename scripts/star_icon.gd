class_name StarIcon
extends Control
## Küçük yıldız simgesi (yıldız/sayaç yanında)

var radius := 36.0
var filled := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	W.draw_star(self, Vector2.ZERO, radius, filled)
