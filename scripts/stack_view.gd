class_name StackView
extends Node2D
## Bir petek üzerindeki dilim yığını (görsel)

var tiles: Array[TileView] = []
var radius := 70.0
var thick := 13.0
var count_label: Label


func setup(r: float, t: float) -> StackView:
	radius = r
	thick = t
	count_label = UI.label("", int(r * 0.62), Color.WHITE, 10, Color(0.25, 0.12, 0.0, 0.85))
	count_label.size = Vector2(r * 2, r)
	count_label.position = Vector2(-r, -r * 0.55)
	count_label.z_index = 50
	add_child(count_label)
	return self


func slot_pos(i: int) -> Vector2:
	return Vector2(0, -i * thick)


func top_pos() -> Vector2:
	return slot_pos(tiles.size())


func add_tile(ci: int) -> TileView:
	var tv := TileView.new().setup(ci, radius, thick)
	tv.position = slot_pos(tiles.size())
	tiles.append(tv)
	add_child(tv)
	_fix_order()
	return tv


func attach(tv: TileView) -> void:
	tv.reparent(self, true)
	tiles.append(tv)
	_fix_order()


func detach_top() -> TileView:
	var tv: TileView = tiles.pop_back()
	_fix_order()
	return tv


func build(colors: Array) -> void:
	for t in tiles:
		t.queue_free()
	tiles.clear()
	for ci in colors:
		add_tile(int(ci))
	update_count()


func _fix_order() -> void:
	for i in tiles.size():
		move_child(tiles[i], i)
	if count_label:
		move_child(count_label, get_child_count() - 1)


## Üstteki aynı renk sayısını göster
func update_count() -> void:
	if tiles.is_empty():
		count_label.text = ""
		return
	var top_c := tiles[-1].color_idx
	var n := 0
	for i in range(tiles.size() - 1, -1, -1):
		if tiles[i].color_idx == top_c:
			n += 1
		else:
			break
	count_label.text = str(n) if n >= 2 else ""
	count_label.position = Vector2(-radius, -radius * 0.52) + slot_pos(tiles.size() - 1)


## Uçarak gelen dilimi idx konumuna yerleştir
func land(tv: TileView, idx: int) -> void:
	tv.reparent(self, true)
	tv.position = slot_pos(idx)
	tv.scale = Vector2.ONE
	tiles.append(tv)
	_fix_order()
