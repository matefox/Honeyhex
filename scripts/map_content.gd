class_name MapContent
extends Control
## Harita içeriği: yol, çiçekler, bölge başlıkları (bir kez tek ağ olarak çizilir)

var count := 100
var step := 260.0
var nodes: Array = []
var flowers: Array = []
var mesh: ArrayMesh
var built_size := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in count * 2:
		flowers.append([rng.randf(), rng.randf(), rng.randf_range(0.6, 1.2), rng.randi() % 4, rng.randf() * TAU])


## Bölüm n'in içerikteki konumu (1. bölüm en altta)
func node_pos(n: int) -> Vector2:
	var y := size.y - 420.0 - (n - 1) * step
	var x := size.x * 0.5 + sin((n - 1) * 0.85) * size.x * 0.26
	return Vector2(x, y)


func layout_nodes() -> void:
	for b in nodes:
		var lb: LevelNode = b
		lb.size = Vector2(200, 230)
		lb.position = node_pos(lb.n) - Vector2(100, 100)
	mesh = null
	queue_redraw()


func _build() -> ArrayMesh:
	var mb := MeshB.new()
	var wcs: Array[Color] = [Color("#C9F2A4"), Color("#FFE28A"), Color("#E3D2FF"), Color("#B9C8F0")]
	for w in range(0, int(ceil(count / float(LevelGen.WORLD_SIZE)))):
		var y0 := node_pos(w * LevelGen.WORLD_SIZE + 1).y + step * 0.6
		var y1 := node_pos((w + 1) * LevelGen.WORLD_SIZE + 1).y + step * 0.6
		var wc: Color = wcs[w % 4]
		mb.quad(Vector2(0, y1), Vector2(size.x, y1), Vector2(size.x, y0), Vector2(0, y0), Color(wc, 0.45))
	var petal_cols: Array[Color] = [Color("#FF8FB1"), Color("#FFFFFF"), Color("#B48CFF"), Color("#FFB347")]
	for f in flowers:
		var p := Vector2(f[0] * size.x, f[1] * size.y)
		var path_x := node_pos(int((size.y - 420.0 - p.y) / step) + 1).x
		if absf(p.x - path_x) < 170.0:
			continue
		var s: float = 18.0 * f[2]
		mb.quad(p + Vector2(-2.5, 0), p + Vector2(2.5, 0), p + Vector2(2.5, s * 2.4), p + Vector2(-2.5, s * 2.4), Color("#5DAA4C"))
		var pc: Color = petal_cols[int(f[3])]
		for k in 5:
			var a: float = f[4] + k * TAU / 5.0
			mb.circle(p + Vector2.from_angle(a) * s * 0.7, s * 0.55, pc, 10)
		mb.circle(p, s * 0.45, Color("#FFC531"), 10)
	for n in range(1, count):
		var a := node_pos(n)
		var b := node_pos(n + 1)
		var done := n < Save.unlocked()
		for k in range(1, 6):
			var q := a.lerp(b, k / 6.0)
			mb.circle(q + Vector2(0, 5), 13.0, Color(0.4, 0.22, 0.05, 0.2), 10)
			mb.circle(q, 13.0, Color("#FFB414") if done else Color(1, 1, 1, 0.8), 10)
	return mb.build()


func _draw() -> void:
	if mesh == null or built_size != size:
		mesh = _build()
		built_size = size
	draw_mesh(mesh, null)
	# bölge başlıkları
	for w in range(0, int(ceil(count / float(LevelGen.WORLD_SIZE)))):
		var first := w * LevelGen.WORLD_SIZE + 1
		var pos := node_pos(first) + Vector2(0, step * 0.55)
		var txt := Loc.t("world_%d" % (w % 4 + 1))
		var font := UI.FONT_BOLD
		var fs := 58
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var r := Rect2(Vector2(size.x / 2.0 - tw / 2.0 - 50, pos.y - 60), Vector2(tw + 100, 92))
		var sb := UI.box(Color("#6B3E12"), 46)
		draw_style_box(sb, r)
		draw_string(font, Vector2(size.x / 2.0 - tw / 2.0, pos.y + 8), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
