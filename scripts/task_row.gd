class_name TaskRow
extends Control
## Haftalık görev satırı: açıklama, ilerleme çubuğu, ödül veya "Topla" düğmesi

signal claimed

var idx := 0
var btn: Button


func setup(i: int) -> TaskRow:
	idx = i
	custom_minimum_size = Vector2(760, 170)
	mouse_filter = Control.MOUSE_FILTER_PASS
	btn = UI.button(Loc.t("claim"), 44, Pal.GREEN, 190, 100)
	btn.position = Vector2(560, 36)
	btn.pressed.connect(_claim)
	add_child(btn)
	_refresh()
	return self


func _task() -> Dictionary:
	return Save.data["tasks"][idx]


func _def() -> Dictionary:
	return Save.TASKS[int(_task()["id"])]


func _refresh() -> void:
	var t := _task()
	btn.visible = Save.task_ready(t)
	queue_redraw()


func _claim() -> void:
	var r := Save.claim_task(idx)
	if r.is_empty():
		return
	Sfx.play("win", 1.2)
	Sfx.buzz(30)
	W.burst(self, Vector2(650, 80), Color("#FFC531"), 20, 600, 1.2)
	_refresh()
	claimed.emit()


func _draw() -> void:
	var t := _task()
	var d := _def()
	var done: bool = t["claimed"]
	var sb := UI.box(Color("#FFE7A8") if not done else Color("#D7F0D9"), 30)
	draw_style_box(sb, Rect2(Vector2.ZERO, size))
	var font := UI.FONT_BOLD
	var key := "task_" + str(d["type"])
	var txt := Loc.t(key) % int(d["target"])
	var tfs := 42
	while tfs > 26 and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x > 520:
		tfs -= 2
	draw_string(font, Vector2(28, 58), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs, Pal.BROWN)
	# ilerleme çubuğu
	var bar := Rect2(Vector2(28, 92), Vector2(500, 44))
	var track := UI.box(Color(0.42, 0.24, 0.07, 0.2), 22)
	draw_style_box(track, bar)
	var frac := clampf(float(t["progress"]) / float(d["target"]), 0.0, 1.0)
	if frac > 0.0:
		var fill := UI.box(Pal.GREEN if frac >= 1.0 else Color("#FFB414"), 18)
		draw_style_box(fill, Rect2(bar.position + Vector2(4, 4), Vector2(maxf((bar.size.x - 8) * frac, 36), bar.size.y - 8)))
	var pt := "%d / %d" % [int(t["progress"]), int(d["target"])]
	var pw := font.get_string_size(pt, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	draw_string_outline(font, Vector2(bar.position.x + bar.size.x / 2.0 - pw / 2.0, bar.position.y + 33), pt, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 8, Color(0.36, 0.2, 0.04))
	draw_string(font, Vector2(bar.position.x + bar.size.x / 2.0 - pw / 2.0, bar.position.y + 33), pt, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
	# sağ taraf: ödül
	if done:
		draw_circle(Vector2(655, 85), 42, Pal.GREEN)
		Icons.check(self, Vector2(655, 85), 30)
	elif not Save.task_ready(t):
		var r: Dictionary = d["reward"]
		var k: String = r.keys()[0]
		var icon := "coin" if k == "coins" else k
		var c := Vector2(625, 85)
		if icon != "coin":
			draw_circle(c, 40, Pal.ORANGE)
		Icons.draw(self, icon, c, 34)
		var at := ("x%d" % int(r[k])) if k != "coins" else str(r[k])
		draw_string_outline(font, Vector2(672, 100), at, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, 8, Color.WHITE)
		draw_string(font, Vector2(672, 100), at, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Pal.BROWN)
