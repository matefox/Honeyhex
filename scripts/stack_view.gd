class_name StackView
extends Node2D
## Bir petek üzerindeki dilim yığını. Tüm dilimler tek nesnede çizilir (hızlı).

var colors: Array[int] = []
var radius := 70.0
var thick := 13.0
var count_label: Label
var mesh: ArrayMesh
var mb := MeshB.new()


func setup(r: float, t: float) -> StackView:
	radius = r
	thick = t
	count_label = UI.label("", int(r * 0.62), Color.WHITE, 10, Color(0.25, 0.12, 0.0, 0.85))
	count_label.size = Vector2(r * 2, r)
	count_label.position = Vector2(-r, -r * 0.55)
	add_child(count_label)
	return self


func slot_pos(i: int) -> Vector2:
	return Vector2(0, -i * thick)


func _draw() -> void:
	if mesh == null:
		mb.clear()
		for i in colors.size():
			mb.prism(slot_pos(i), colors[i], radius, thick)
		mesh = mb.build()
	draw_mesh(mesh, null)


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
	count_label.position = Vector2(-radius, -radius * 0.52) + slot_pos(colors.size() - 1)
