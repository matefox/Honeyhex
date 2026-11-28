class_name Bee
extends Node2D
## Honeyhex'in maskotu: sevimli arı (kodla çizilir)

var t := 0.0
var mood := "idle"   # idle, happy, sad, wow
var mood_time := 0.0
var size_px := 90.0
var flip := false
var base_y := 0.0


func _ready() -> void:
	base_y = position.y


func set_mood(m: String, dur: float = 1.4) -> void:
	mood = m
	mood_time = dur
	if m == "happy" or m == "wow":
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2(1.18, 0.86) * _sx(), 0.08)
		tw.tween_property(self, "scale", Vector2(0.9, 1.15) * _sx(), 0.12)
		tw.tween_property(self, "scale", Vector2.ONE * _sx(), 0.2).set_trans(Tween.TRANS_BACK)


func _sx() -> Vector2:
	return Vector2(-1, 1) if flip else Vector2.ONE


func _process(delta: float) -> void:
	t += delta
	if mood_time > 0.0:
		mood_time -= delta
		if mood_time <= 0.0:
			mood = "idle"
	queue_redraw()


func _draw() -> void:
	var s := size_px
	var bob := sin(t * 3.0) * s * 0.06
	if mood == "happy":
		bob -= abs(sin(t * 12.0)) * s * 0.12
	var o := Vector2(0, bob)
	# gölge
	draw_set_transform(Vector2(0, s * 0.95), 0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, s * 0.55 * (1.0 - bob / s), Color(0.4, 0.2, 0, 0.12))
	# kanatlar (çırpınma)
	var flap := sin(t * 38.0) * 0.35
	for side: float in [-1.0, 1.0]:
		draw_set_transform(o + Vector2(side * s * 0.28, -s * 0.52), side * (0.5 + flap), Vector2(0.55, 1.0))
		draw_circle(Vector2.ZERO, s * 0.42, Color(1, 1, 1, 0.75))
		draw_arc(Vector2.ZERO, s * 0.42, 0, TAU, 32, Color(0.55, 0.75, 0.95, 0.9), 3.0, true)
	# gövde
	draw_set_transform(o, 0, Vector2(1.12, 1.0))
	draw_circle(Vector2.ZERO, s * 0.6, Color("#5A3410"))
	draw_circle(Vector2.ZERO, s * 0.56, Color("#FFCC2E"))
	# çizgiler
	draw_set_transform(o, 0, Vector2.ONE)
	for i: float in [-1.0, 1.0]:
		var x := i * s * 0.3
		var pts := PackedVector2Array()
		for k in 9:
			var yy := lerpf(-0.47, 0.47, k / 8.0) * s
			pts.append(Vector2(x + sin(k / 8.0 * PI) * i * s * 0.05, yy))
		draw_polyline(pts, Color("#5A3410"), s * 0.13, true)
	# yüz
	var eye_y := -s * 0.05
	var blink := fmod(t, 3.6) > 3.45
	for side: float in [-1.0, 1.0]:
		var ep := o + Vector2(side * s * 0.14 - s * 0.02, eye_y)
		if blink or mood == "happy":
			draw_arc(ep, s * 0.08, PI * 1.1, PI * 1.9, 10, Color("#2B1606"), s * 0.04, true)
		elif mood == "sad":
			draw_circle(ep, s * 0.075, Color("#2B1606"))
			draw_line(ep + Vector2(-side * s * 0.1, -s * 0.16), ep + Vector2(side * s * 0.04, -s * 0.11), Color("#2B1606"), s * 0.03, true)
		else:
			var er := s * (0.1 if mood == "wow" else 0.085)
			draw_circle(ep, er, Color("#2B1606"))
			draw_circle(ep + Vector2(-er * 0.3, -er * 0.35), er * 0.38, Color.WHITE)
		# yanak
		draw_set_transform(o + Vector2(side * s * 0.3 - s * 0.02, s * 0.12), 0, Vector2(1.4, 0.8))
		draw_circle(Vector2.ZERO, s * 0.06, Color(1, 0.45, 0.4, 0.55))
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# ağız
	var mo := o + Vector2(-s * 0.02, s * 0.14)
	if mood == "sad":
		draw_arc(mo + Vector2(0, s * 0.06), s * 0.07, PI * 1.15, PI * 1.85, 10, Color("#2B1606"), s * 0.035, true)
	elif mood == "wow":
		draw_circle(mo + Vector2(0, s * 0.02), s * 0.055, Color("#7A2E12"))
	else:
		draw_arc(mo, s * 0.08, PI * 0.15, PI * 0.85, 12, Color("#2B1606"), s * 0.035, true)
	# antenler
	for side: float in [-1.0, 1.0]:
		var a0 := o + Vector2(side * s * 0.12 - s * 0.02, -s * 0.52)
		var a1 := o + Vector2(side * s * 0.26 - s * 0.02, -s * 0.82 + sin(t * 4.0 + side) * s * 0.03)
		draw_line(a0, a1, Color("#5A3410"), s * 0.04, true)
		draw_circle(a1, s * 0.06, Color("#5A3410"))
	# kış şapkası
	if Main.is_winter():
		var hb := o + Vector2(-s * 0.02, -s * 0.5)
		draw_colored_polygon(PackedVector2Array([hb + Vector2(-s * 0.42, 0), hb + Vector2(s * 0.42, 0),
			hb + Vector2(s * 0.15, -s * 0.55), hb + Vector2(-s * 0.05, -s * 0.62)]), Color("#E63946"))
		var band := Rect2(hb + Vector2(-s * 0.46, -s * 0.06), Vector2(s * 0.92, s * 0.16))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color.WHITE
		sb.set_corner_radius_all(int(s * 0.08))
		draw_style_box(sb, band)
		draw_circle(hb + Vector2(-s * 0.05, -s * 0.64), s * 0.11, Color.WHITE)
	# iğne
	draw_colored_polygon(PackedVector2Array([o + Vector2(s * 0.64, -s * 0.06), o + Vector2(s * 0.86, 0),
		o + Vector2(s * 0.64, s * 0.06)]), Color("#5A3410"))
