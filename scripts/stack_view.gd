class_name StackView
extends Node2D
## Bir petek üzerindeki dilim yığını. Tüm dilimler tek nesnede çizilir (hızlı).

var colors: Array[int] = []
var radius := 70.0
var thick := 13.0
var count_label: Label
var mesh: ArrayMesh
var mb := MeshB.new()
var sticky := false
var honey := 0.0:
	set(v):
		honey = v
		queue_redraw()


func setup(r: float, t: float) -> StackView:
	radius = r
	thick = t
	count_label = UI.label("", int(r * 0.62), Color.WHITE, 10, Color(0.25, 0.12, 0.0, 0.85))
	count_label.size = Vector2(r * 2, r)
	count_label.position = Vector2(-r, -r * 0.55)
	add_child(count_label)
	add_to_group("stack_views")
	return self


## Renk körü modu değişince yeniden çiz
func refresh_look() -> void:
	_changed()
	update_count()


func slot_pos(i: int) -> Vector2:
	return Vector2(0, -i * thick)


func _draw() -> void:
	if mesh == null:
		mb.clear()
		for i in colors.size():
			mb.prism(slot_pos(i), colors[i], radius, thick)
		mesh = mb.build()
	draw_mesh(mesh, null)
	if honey > 0.0 and not colors.is_empty():
		_draw_honey()


## Yapışkan bal: üst dilimi kaplayan parlak bal ve damlalar
func _draw_honey() -> void:
	var o := slot_pos(colors.size() - 1)
	var a := honey
	var col := Color(1.0, 0.72, 0.1, 0.78 * a)
	var pts := Hex.corners(o + Vector2(0, -radius * 0.02), radius * 1.02)
	draw_colored_polygon(pts, col)
	for i: int in [1, 2, 3]:
		var p: Vector2 = pts[i]
		var dl := radius * (0.35 + 0.15 * (i % 2))
		draw_line(p, p + Vector2(0, dl), col, radius * 0.14, true)
		draw_circle(p + Vector2(0, dl), radius * 0.1, col)
	draw_circle(o + Vector2(-radius * 0.3, -radius * 0.25), radius * 0.12, Color(1, 1, 1, 0.55 * a))
	draw_circle(o + Vector2(-radius * 0.1, -radius * 0.32), radius * 0.06, Color(1, 1, 1, 0.45 * a))


func set_sticky(on: bool, animate: bool = false) -> void:
	sticky = on
	if animate:
		var tw := create_tween()
		tw.tween_property(self, "honey", 1.0 if on else 0.0, 0.35)
	else:
		honey = 1.0 if on else 0.0
	move_child(count_label, get_child_count() - 1)


func _changed() -> void:
	mesh = null
	queue_redraw()


func add_tile(ci: int) -> void:
	colors.append(ci)
	_changed()


func build(cols: Array) -> void:
	colors.clear()
	for ci in cols:
		colors.append(int(ci))
	_changed()
	update_count()


## En üstteki dilimi ayrı bir nesne olarak çıkarır (uçurmak/patlatmak için)
func detach_top() -> TileView:
	var ci: int = colors.pop_back()
	var tv := TileView.new().setup(ci, radius, thick)
	tv.position = slot_pos(colors.size())
	add_child(tv)
	_changed()
	return tv


## Uçarak gelen dilimi yığına geri kat
func land(tv: TileView, _idx: int) -> void:
	colors.append(tv.color_idx)
	tv.queue_free()
	_changed()


## Üstteki aynı renk sayısını göster
func update_count() -> void:
	if colors.is_empty():
		count_label.text = ""
		return
	var top_c := colors[-1]
	var n := 0
	for i in range(colors.size() - 1, -1, -1):
		if colors[i] == top_c:
			n += 1
		else:
			break
	count_label.text = str(n) if n >= 2 else ""
	count_label.position = Vector2(-radius + (radius * 0.16 if CbSym.enabled else 0.0), -radius * 0.52) + slot_pos(colors.size() - 1)
