class_name StarRow
extends Control
## Kazanma ekranındaki 3 yıldız (tek tek düşerek açılır)

var scales: Array[float] = [0.0, 0.0, 0.0]
var shown := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func reveal(count: int) -> void:
	for i in count:
		var tw := create_tween()
		tw.tween_method(func(v: float): scales[i] = v; queue_redraw(), 0.0, 1.0, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		shown = i + 1
		queue_redraw()
		Sfx.play("star", 1.0 + i * 0.12)
		Sfx.buzz(20)
		await tw.finished


func _draw() -> void:
	var c := size / 2.0
	for i in 3:
		var p := c + Vector2((i - 1) * 190, 20 if i != 1 else -20)
		var r := 95.0 if i == 1 else 78.0
		W.draw_star(self, p, r, false)
		if scales[i] > 0.0:
			W.draw_star(self, p, r * scales[i], true)
