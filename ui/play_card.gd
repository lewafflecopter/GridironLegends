## One play card: a little chalkboard with the formation and routes drawn on it.
## (Used by main.gd as PlayCard.)
extends Control

var title := ""
var num := 1
var selected := false
var lines: Array = []   # {"pts": Array[Vector2] (x = yards sideways, y = yards upfield), "col", "w", "end": "arrow"/"block"/""}
var dots: Array = []    # {"p": Vector2, "col", "sq": bool}
var font: Font

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), Color(0.04, 0.08, 0.2))
	var bc := Color(1.0, 0.84, 0.3) if selected else Color(0.35, 0.45, 0.7)
	draw_rect(Rect2(1, 1, w - 2, h - 2), bc, false, 3.0 if selected else 2.0)
	var fx := 8.0
	var fy := 8.0
	var fw := w - 16.0
	var fh := h - 34.0
	draw_rect(Rect2(fx, fy, fw, fh), Color(0.08, 0.14, 0.32))
	var los_y := fy + fh * 0.74
	var sx := fw / 36.0
	var sy := (fh * 0.72) / 28.0
	var cx := fx + fw * 0.5
	for yd in [5, 10, 15, 20, 25]:
		var gy: float = los_y - float(yd) * sy
		if gy > fy:
			draw_line(Vector2(fx, gy), Vector2(fx + fw, gy), Color(1, 1, 1, 0.06), 1.0)
	draw_line(Vector2(fx, los_y), Vector2(fx + fw, los_y), Color(0.95, 0.2, 0.2), 2.0)
	for l in lines:
		var pts: Array = l["pts"]
		var pv := PackedVector2Array()
		for p in pts:
			var v: Vector2 = p
			pv.append(Vector2(clampf(cx + v.x * sx, fx + 3, fx + fw - 3), clampf(los_y - v.y * sy, fy + 3, fy + fh - 3)))
		if pv.size() < 2:
			continue
		var col: Color = l["col"]
		var lw: float = l["w"]
		draw_polyline(pv, col, lw, true)
		var a: Vector2 = pv[pv.size() - 2]
		var b: Vector2 = pv[pv.size() - 1]
		var dir := (b - a).normalized()
		var perp := Vector2(-dir.y, dir.x)
		match String(l.get("end", "arrow")):
			"arrow":
				draw_colored_polygon(PackedVector2Array([b + dir * 6.0, b - dir * 3.0 + perp * 5.0, b - dir * 3.0 - perp * 5.0]), col)
			"block":
				draw_line(b + perp * 5.0, b - perp * 5.0, col, lw + 1.0)
	for dd in dots:
		var p2: Vector2 = dd["p"]
		var c2 := Vector2(cx + p2.x * sx, los_y - p2.y * sy)
		var dc: Color = dd["col"]
		if dd.get("sq", false):
			draw_rect(Rect2(c2 - Vector2(5, 5), Vector2(10, 10)), dc)
			draw_rect(Rect2(c2 - Vector2(5, 5), Vector2(10, 10)), Color.BLACK, false, 1.0)
		else:
			draw_circle(c2, 5.5, dc)
			draw_arc(c2, 5.5, 0, TAU, 16, Color.BLACK, 1.0)
	var f := font if font else ThemeDB.fallback_font
	draw_string(f, Vector2(0, h - 9), title, HORIZONTAL_ALIGNMENT_CENTER, w, 17, Color(1, 1, 1))
	draw_string(f, Vector2(w - 26, 24), str(num), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, bc)
