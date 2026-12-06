## Gold ring around the round portrait.
## (Used by main.gd as RingFrame.)
extends Control

var col := Color(0.86, 0.68, 0.3)
func _draw() -> void:
	var r := minf(size.x, size.y) * 0.5
	draw_arc(size * 0.5, r - 2.0, 0, TAU, 48, Color(0.02, 0.03, 0.08), 6.0, true)
	draw_arc(size * 0.5, r - 2.0, 0, TAU, 48, col, 3.0, true)
