extends Control
## Açılış: Matefox logosu

signal done

var t := 0.0
var fox_scale := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_property(self, "fox_scale", 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.1)
	tw.tween_callback(func(): done.emit())


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#FFF8E7"))
	var c := size / 2.0 + Vector2(0, -120)
	Logos.draw_fox(self, c, 210.0 * fox_scale)
	var font := UI.FONT_BOLD
	var fs := 150
	var txt := "Matefox"
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var a := clampf((t - 0.35) * 3.0, 0.0, 1.0)
	draw_string(font, Vector2(size.x / 2.0 - w / 2.0, c.y + 380), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
		Color(0.133, 0.133, 0.231, a))
