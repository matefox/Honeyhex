class_name VolSlider
extends Control
## Ses seviyesi kaydırıcısı (parmakla sürüklenir)

signal value_changed(v: float)
signal released

var value := 0.5
var color := Pal.ORANGE
var dragging := false


func _init() -> void:
	custom_minimum_size = Vector2(460, 96)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _draw() -> void:
	var h := 30.0
	var y := size.y / 2.0
	var x0 := 44.0
	var x1 := size.x - 44.0
	var track := Rect2(Vector2(x0 - h / 2.0, y - h / 2.0), Vector2(x1 - x0 + h, h))
	draw_style_box(UI.box(Color("#E9D4A8"), int(h / 2.0)), Rect2(track.position + Vector2(0, 4), track.size))
	draw_style_box(UI.box(Color("#F6E7C6"), int(h / 2.0)), track)
	var fx := lerpf(x0, x1, value)
	if value > 0.0:
		draw_style_box(UI.box(color, int(h / 2.0)), Rect2(track.position, Vector2(fx - x0 + h, h)))
	var kr := 38.0 if not dragging else 42.0
	draw_circle(Vector2(fx, y + 5), kr, Pal.shade(color, 0.6))
	draw_circle(Vector2(fx, y), kr, Color.WHITE)
	draw_circle(Vector2(fx, y), kr * 0.62, color)
	draw_circle(Vector2(fx - kr * 0.25, y - kr * 0.3), kr * 0.16, Color(1, 1, 1, 0.6))


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		dragging = e.pressed
		if e.pressed:
			_set_from(e.position.x)
		else:
			released.emit()
		queue_redraw()
		accept_event()
	elif e is InputEventMouseMotion and dragging:
		_set_from(e.position.x)
		accept_event()


func _set_from(x: float) -> void:
	var v := clampf((x - 44.0) / (size.x - 88.0), 0.0, 1.0)
	if v < 0.04:
		v = 0.0
	value = v
	value_changed.emit(v)
	queue_redraw()
