extends Control
## Honeyhex giriş ekranı: Matefox logosundan sonra menünün başlığı kendiliğinden kurulur.
## Altıgenler zıplayarak gelir, "Honeyhex" yazısı oturur, arı uçmaya başlar; sonra menüye
## geçilir. Her şey menüyle aynı yerde olduğu için geçiş fark edilmez.

signal done

var t := 0.0
var hexes := 0.0
var bee: Bee
var title_l: Label
var cover: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_l = UI.label("Honeyhex", 210, Color("#FFC531"), 34, Color("#6B3E12"))
	title_l.modulate.a = 0.0
	add_child(title_l)
	bee = Bee.new()
	bee.size_px = 120
	bee.modulate.a = 0.0
	add_child(bee)
	# Matefox ekranının siyahından yumuşak geçiş
	cover = ColorRect.new()
	cover.color = Color("#111111")
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cover)
	resized.connect(_layout)
	_layout()

	var tw := create_tween()
	tw.tween_property(cover, "modulate:a", 0.0, 0.3)
	tw.tween_property(self, "hexes", 1.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(title_l, "modulate:a", 1.0, 0.3).set_delay(0.25)
	tw.parallel().tween_property(title_l, "scale", Vector2.ONE, 0.45).from(Vector2(0.7, 0.7)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.25)
	tw.parallel().tween_property(bee, "modulate:a", 1.0, 0.3).set_delay(0.45)
	tw.tween_interval(0.35)
	tw.tween_callback(func(): done.emit())


func _layout() -> void:
	title_l.size = Vector2(size.x, 260)
	title_l.position = Vector2(0, size.y * 0.36)
	title_l.pivot_offset = title_l.size / 2.0


func _process(delta: float) -> void:
	t += delta
	# arı, menüdekiyle aynı yolda uçar
	bee.position.x = size.x * 0.5 + sin(t * 0.8) * size.x * 0.28
	bee.position.y = size.y * 0.3 + sin(t * 1.6) * 40.0
	bee.flip = cos(t * 0.8) < 0.0
	bee.scale = Vector2(-1, 1) if bee.flip else Vector2.ONE
	queue_redraw()


func _draw() -> void:
	if hexes <= 0.0:
		return
	var c := Vector2(size.x / 2.0, size.y * 0.26)
	draw_set_transform(c, 0.0, Vector2(hexes, hexes))
	Logos.draw_title_hexes(self, Vector2.ZERO, 115.0, t)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
