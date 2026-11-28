extends Control
## Açılış: Matefox logosu (turuncu çıkartma rozet + "matefox" yazısı)

signal done

const BG := Color("#17120F")
const ORANGE := Color("#F26B1D")
const CREAM := Color("#FFF3E6")
const SHADOW := Color("#7A2A0C")
const TEXT_SHADOW := Color("#B5430F")

var t := 0.0
var alpha := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_interval(0.15)
	tw.tween_property(self, "alpha", 1.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.2)
	tw.tween_callback(func(): done.emit())


func _process(_delta: float) -> void:
	if alpha < 1.0:
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	if alpha <= 0.0:
		return
	var c := size / 2.0
	var w := minf(size.x * 0.56, 620.0)
	var h := w * 0.34
	draw_set_transform(c, 0.0, Vector2.ONE)
	var r := Rect2(Vector2(-w / 2.0, -h / 2.0), Vector2(w, h))
	var border := h * 0.05
	# alt gölge
	_pill(r.grow(border).grow_side(SIDE_BOTTOM, h * 0.09), Color(SHADOW, alpha))
	# krem kenar
	_pill(r.grow(border), Color(CREAM, alpha))
	# turuncu gövde
	_pill(r, Color(ORANGE, alpha))
	# yazı
	var font := UI.FONT_BOLD
	var fs := int(h * 0.66)
	var txt := "matefox"
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var base := Vector2(-tw / 2.0, fs * 0.33)
	draw_string(font, base + Vector2(0, h * 0.05), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(TEXT_SHADOW, alpha))
	draw_string(font, base, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(CREAM, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _pill(r: Rect2, col: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(minf(r.size.y, r.size.x) / 2.0))
	sb.corner_detail = 16
	sb.anti_aliasing = true
	draw_style_box(sb, r)
