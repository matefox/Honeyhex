class_name HiveWall
extends Control
## Kovanın içi: sıcak bal renkli petek duvar ve zemin (tek ağ, bir kez çizilir)

var mesh: ArrayMesh
var built_size := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if mesh == null or built_size != size:
		built_size = size
		var mb := MeshB.new()
		mb.quad(Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y), Color("#F2A93B"))
		var r := 120.0
		var w := r * sqrt(3.0)
		var h := r * 1.5
		for j in int(size.y / h) + 2:
			for i in int(size.x / w) + 2:
				var c := Vector2(i * w + (w * 0.5 if j % 2 == 1 else 0.0), j * h)
				var shade := 0.94 + 0.06 * sin(i * 1.7 + j * 2.3)
				mb.poly(Hex.corners(c, r * 0.93, 1.0), Pal.shade(Color("#FFC861"), shade))
				mb.poly(Hex.corners(c + Vector2(0, r * 0.06), r * 0.78, 1.0), Pal.shade(Color("#FFD27F"), shade))
		# zemin
		var fy := size.y * 0.72
		mb.quad(Vector2(0, fy), Vector2(size.x, fy), size, Vector2(0, size.y), Color("#C9832A"))
		mb.quad(Vector2(0, fy), Vector2(size.x, fy), Vector2(size.x, fy + 18), Vector2(0, fy + 18), Color("#A86A1E"))
		mesh = mb.build()
	draw_mesh(mesh, null)
