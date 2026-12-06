## Gold rays spinning behind a title.
## (Used by main.gd as Sunburst.)
extends Control

var rot := 0.0
var col := Color(1.0, 0.8, 0.3, 0.14)
var rays := 18

func _process(delta: float) -> void:
	rot += delta * 0.25
	queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	var r := size.length()
	for i in rays:
		var a0 := rot + TAU * float(i) / float(rays)
		var a1 := a0 + TAU / float(rays) * 0.45
		draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(a0), sin(a0)) * r, c + Vector2(cos(a1), sin(a1)) * r]), col)
