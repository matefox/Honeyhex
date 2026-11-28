class_name LevelNode
extends Button
## Haritadaki bölüm düğmesi (altıgen)

var n := 1
var t := 0.0


func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(st, empty)
	button_down.connect(func(): scale = Vector2(0.92, 0.92))
	button_up.connect(func(): scale = Vector2.ONE)
	resized.connect(func(): pivot_offset = Vector2(100, 100))


func _process(delta: float) -> void:
	if n == Save.unlocked():
		t += delta
		queue_redraw()


func _draw() -> void:
	var c := Vector2(100, 100)
	var unlocked := n <= Save.unlocked()
	var current := n == Save.unlocked()
	var tier := 0
	if n % 10 == 0:
		tier = 2
	elif n % 5 == 0 and n > 4:
		tier = 1
	var col := Color("#FFB414")
	if tier == 1:
		col = Color("#FF7043")
	elif tier == 2:
		col = Color("#B04BE0")
	if not unlocked:
		col = Color("#C9BBA4")
	var r := 82.0
	if current:
		r += sin(t * 4.0) * 5.0
		W.draw_hex(self, c, r + 18.0 + sin(t * 4.0) * 6.0, Color(1, 1, 1, 0.45), Color.TRANSPARENT, 0.0, 1.0)
	W.draw_hex(self, c + Vector2(0, 12), r, Pal.shade(col, 0.62), Color.TRANSPARENT, 0.0, 1.0)
	W.draw_hex(self, c, r, col, Pal.shade(col, 0.55), 6.0, 1.0)
	W.draw_hex(self, c + Vector2(0, -r * 0.08), r * 0.78, col.lightened(0.15), Color.TRANSPARENT, 0.0, 1.0)
	var font := UI.FONT_BOLD
	if unlocked:
		var txt := str(n)
		var fs := 76
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var tp := c + Vector2(-tw / 2.0, 26)
		draw_string_outline(font, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 14, Pal.shade(col, 0.45))
		draw_string(font, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		var st := Save.stars_for(n)
		if not current or st > 0:
			for k in 3:
				W.draw_star(self, c + Vector2((k - 1) * 50, r + 30 - (8 if k == 1 else 0)), 26.0, k < st)
	else:
		# kilit
		var lc := Color("#8A7A62")
		draw_rect(Rect2(c + Vector2(-26, -6), Vector2(52, 44)), lc)
		draw_arc(c + Vector2(0, -8), 18, PI, TAU, 16, lc, 9.0, true)
