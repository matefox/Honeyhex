class_name GamePopup
extends Control
## Ortak açılır pencere: karartılmış arka plan + krem panel

signal closed

var dim: ColorRect
var panel: PanelContainer
var vbox: VBoxContainer
var top_ribbon: Control


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 4000
	dim = ColorRect.new()
	dim.color = Color(0.2, 0.1, 0.0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.panel_style())
	panel.custom_minimum_size = Vector2(860, 0)
	center.add_child(panel)
	vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 34)
	panel.add_child(vbox)


func set_title(text: String, color: Color = Pal.ORANGE) -> void:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, 70)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(holder)
	vbox.move_child(holder, 0)
	top_ribbon = UI.ribbon(text, color)
	holder.add_child(top_ribbon)
	holder.resized.connect(func():
		top_ribbon.position = Vector2(holder.size.x * 0.5 - top_ribbon.size.x * 0.5, -top_ribbon.size.y * 0.5 - 40))
	top_ribbon.resized.connect(func():
		top_ribbon.position = Vector2(holder.size.x * 0.5 - top_ribbon.size.x * 0.5, -top_ribbon.size.y * 0.5 - 40))


func add(c: Control) -> Control:
	vbox.add_child(c)
	return c


func add_text(text: String, size: int = 56, color: Color = Pal.BROWN) -> Label:
	var l := UI.label(text, size, color, 0, Pal.BROWN, false)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(700, 0)
	vbox.add_child(l)
	return l


func add_button(text: String, color: Color, cb: Callable, w: int = 620, h: int = 150, fs: int = 66) -> Button:
	var b := UI.button(text, fs, color, w, h)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(cb)
	vbox.add_child(b)
	return b


func open(parent: Node) -> void:
	parent.add_child(self)
	dim.modulate.a = 0.0
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2(0.6, 0.6)
	panel.modulate.a = 0.0
	await get_tree().process_frame
	panel.pivot_offset = panel.size / 2.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(dim, "modulate:a", 1.0, 0.2)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.15)
	Sfx.play("whoosh", 1.2, -6.0)


func close() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween().set_parallel(true)
	tw.tween_property(dim, "modulate:a", 0.0, 0.18)
	tw.tween_property(panel, "scale", Vector2(0.7, 0.7), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(panel, "modulate:a", 0.0, 0.18)
	await tw.finished
	closed.emit()
	queue_free()
