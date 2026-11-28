class_name UI
## Ortak arayüz yardımcıları: yazılar, düğmeler, paneller

static var FONT_BOLD: FontFile = preload("res://assets/fonts/Baloo2-800.ttf")
static var FONT_SEMI: FontFile = preload("res://assets/fonts/Baloo2-600.ttf")


static func label(text: String, size: int, color: Color = Color.WHITE, outline: int = 0,
		outline_color: Color = Pal.BROWN, bold: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", FONT_BOLD if bold else FONT_SEMI)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", outline_color)
	return l


static func box(bg: Color, radius: int, border: int = 0, border_color: Color = Color.TRANSPARENT,
		bottom: int = 0, shadow: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	if border > 0:
		sb.set_border_width_all(border)
		sb.border_color = border_color
	if bottom > 0:
		sb.border_width_bottom = bottom
		sb.border_color = border_color
	if shadow > 0:
		sb.shadow_size = shadow
		sb.shadow_color = Color(0.35, 0.18, 0.0, 0.25)
		sb.shadow_offset = Vector2(0, shadow * 0.5)
	sb.anti_aliasing = true
	return sb


## Kalın, alt kenarlı "oyun düğmesi"
static func button(text: String, size: int, color: Color, min_w: int = 420, min_h: int = 140) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, min_h)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", FONT_BOLD)
	b.add_theme_font_size_override("font_size", size)
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(st, Color.WHITE)
	b.add_theme_constant_override("outline_size", 10)
	b.add_theme_color_override("font_outline_color", Pal.shade(color, 0.55))
	var r := int(min_h * 0.36)
	var normal := box(color, r, 0, Pal.shade(color, 0.7), 14, 10)
	normal.border_color = Pal.shade(color, 0.72)
	normal.content_margin_bottom = 18
	var pressed := box(Pal.shade(color, 0.92), r, 0, Pal.shade(color, 0.72), 6, 4)
	pressed.content_margin_top = 8
	pressed.content_margin_bottom = 10
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("focus", normal)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", box(Pal.GRAY, r))
	b.button_down.connect(func(): Sfx.play("button"); bounce(b, 0.94))
	b.button_up.connect(func(): bounce(b, 1.0))
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	return b


## Yuvarlak simge düğmesi (simge kodla çizilir)
static func icon_button(icon: String, color: Color, size: int = 130) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.focus_mode = Control.FOCUS_NONE
	var r := int(size * 0.32)
	var normal := box(color, r, 0, Pal.shade(color, 0.7), 10, 8)
	normal.border_color = Pal.shade(color, 0.72)
	var pressed := box(Pal.shade(color, 0.92), r, 0, Pal.shade(color, 0.72), 4, 3)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("focus", normal)
	b.add_theme_stylebox_override("pressed", pressed)
	var ic := IconDraw.new()
	ic.kind = icon
	ic.hole = color
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ic.offset_bottom = -8
	b.add_child(ic)
	b.button_down.connect(func(): Sfx.play("button"); bounce(b, 0.9))
	b.button_up.connect(func(): bounce(b, 1.0))
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	return b


static func bounce(n: Control, to: float) -> void:
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2(to, to), 0.08).set_trans(Tween.TRANS_QUAD)


## Açılır pencere arka planı
static func panel_style() -> StyleBoxFlat:
	var sb := box(Pal.CREAM, 56, 0, Pal.CREAM_DARK, 0, 24)
	sb.set_border_width_all(10)
	sb.border_color = Color("#F6C25B")
	sb.border_width_bottom = 22
	sb.content_margin_left = 60
	sb.content_margin_right = 60
	sb.content_margin_top = 50
	sb.content_margin_bottom = 60
	return sb


## Başlık şeridi (kurdele)
static func ribbon(text: String, color: Color = Pal.ORANGE) -> Control:
	var p := PanelContainer.new()
	var sb := box(color, 40, 0, Pal.shade(color, 0.7), 12, 0)
	sb.border_color = Pal.shade(color, 0.72)
	sb.content_margin_left = 70
	sb.content_margin_right = 70
	sb.content_margin_top = 6
	sb.content_margin_bottom = 16
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := label(text, 84, Color.WHITE, 14, Pal.shade(color, 0.5))
	p.add_child(l)
	return p
