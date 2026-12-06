## A slanted panel with a left-to-right gradient and an optional border.
## (Used by main.gd as SlantBox.)
extends Control

var c1 := Color(0.05, 0.1, 0.3, 0.92)
var c2 := Color(0.02, 0.04, 0.12, 0.92)
var border := Color(0.86, 0.68, 0.3)
var border_w := 2.0
var skew := 16.0
var flip := false
var glow := 0.0:
	set(v):
		glow = v
		queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	var pts: PackedVector2Array
	if flip:
		pts = PackedVector2Array([Vector2(0, 0), Vector2(w - skew, 0), Vector2(w, h), Vector2(skew, h)])
	else:
		pts = PackedVector2Array([Vector2(skew, 0), Vector2(w, 0), Vector2(w - skew, h), Vector2(0, h)])
	var cols := PackedColorArray([c1, c2, c2, c1]) if not flip else PackedColorArray([c2, c1, c1, c2])
	draw_polygon(pts, cols)
	if glow > 0.0:
		var gp := pts.duplicate()
		gp.append(pts[0])
		draw_polyline(gp, Color(1.0, 0.85, 0.3, glow * 0.5), border_w + 6.0, true)
	if border_w > 0.0:
		var bp := pts.duplicate()
		bp.append(pts[0])
		draw_polyline(bp, border, border_w, true)
