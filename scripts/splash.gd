extends Control
## Matefox açılış logosu: siyah zemin, beyaz "matefox" yazısı, soldan sağa dolan turuncu çizgi.
## Yaklaşık 2,5 saniye sürer, bitince `done` sinyali gelir.

signal done

const BG := Color("#111111")
const INK := Color("#FAFAFA")
const ORANGE := Color("#F97316")
const FONT: FontFile = preload("res://assets/fonts/Fredoka-SemiBold.ttf")

var shown := 0.0   # yazının görünmesi (0..1)
var line := 0.0    # çizginin dolması (0..1)
var out := 1.0     # sonda logonun kararması (1..0)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_interval(0.3)
	tw.tween_property(self, "shown", 1.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "line", 1.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.8)
	tw.tween_property(self, "out", 0.0, 0.35).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): done.emit())


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	var alpha := shown * out
	if alpha <= 0.0:
		return
	var fs := int(minf(size.x * 0.16, 180.0))
	var txt := "matefox"
	var w := FONT.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var cap := fs * 0.72
	var gap := fs * 0.21
	var th := fs * 0.107
	var s := lerpf(0.94, 1.0, shown)
	draw_set_transform(size / 2.0, 0.0, Vector2(s, s))
	var top := -(cap + gap + th) / 2.0
	var base := Vector2(-w / 2.0, top + cap)
	draw_string(FONT, base, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(INK, alpha))
	if line > 0.0:
		draw_rect(Rect2(Vector2(-w / 2.0, base.y + gap), Vector2(w * line, th)), Color(ORANGE, out))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
