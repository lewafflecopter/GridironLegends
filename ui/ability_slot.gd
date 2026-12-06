## One ability slot: painted icon, cooldown sweep with seconds, key tag underneath.
## (Used by main.gd as AbilitySlot.)
extends Control

var kind := "blink"
var key := "6"
var frac := 0.0       # 0 = ready, 1 = just used
var secs := 0.0
var note := ""        # e.g. "NEXT DRIVE" when it's out for the drive
var big := false
var glow := 0.0
var font: Font

func _draw() -> void:
	var f := font if font else ThemeDB.fallback_font
	var s := size
	var r := Rect2(Vector2(4, 4), s - Vector2(8, 30))
	var c := r.get_center()
	var col1 := Color(0.1, 0.4, 0.9)
	var col2 := Color(0.02, 0.06, 0.2)
	var rim := Color(0.35, 0.75, 1.0)
	match kind:
		"ki":
			col1 = Color(1.0, 0.8, 0.2)
			col2 = Color(0.3, 0.18, 0.0)
			rim = Color(1.0, 0.9, 0.45)
		"shock":
			col1 = Color(1.0, 0.55, 0.1)
			col2 = Color(0.25, 0.06, 0.0)
			rim = Color(1.0, 0.75, 0.3)
		"iron":
			col1 = Color(0.15, 0.45, 1.0)
			col2 = Color(0.03, 0.08, 0.3)
			rim = Color(0.4, 0.7, 1.0)
		"haste":
			col1 = Color(0.85, 0.2, 0.15)
			col2 = Color(0.2, 0.03, 0.03)
			rim = Color(1.0, 0.4, 0.3)
		"ult":
			col1 = Color(0.7, 0.3, 1.0)
			col2 = Color(0.15, 0.03, 0.3)
			rim = Color(1.0, 0.8, 0.35)
	if big:
		var rad := minf(r.size.x, r.size.y) * 0.5
		if glow > 0.0:
			draw_circle(c, rad + 8.0, Color(1.0, 0.75, 0.3, 0.25 * glow))
		draw_circle(c, rad, Color(0.06, 0.04, 0.12, 0.95))
		draw_circle(c, rad * 0.8, Color(col1.r, col1.g, col1.b, 0.35))
		draw_arc(c, rad, 0, TAU, 64, rim, 3.0, true)
	else:
		# Dark tile, a soft wash of the ability colour from the top, thin coloured rim
		draw_rect(r, Color(0.05, 0.06, 0.1, 0.92))
		var wash := Color(col1.r, col1.g, col1.b, 0.35)
		draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
			PackedColorArray([wash, wash, Color(wash.r, wash.g, wash.b, 0.0), Color(wash.r, wash.g, wash.b, 0.0)]))
		draw_rect(r, Color(rim.r, rim.g, rim.b, 0.85), false, 2.0)
	_icon(c, minf(r.size.x, r.size.y) * 0.5)
	# Cooldown: dark sweep + seconds
	if frac > 0.0:
		var rad2 := minf(r.size.x, r.size.y) * (0.5 if big else 0.72)
		var pts := PackedVector2Array([c])
		var steps := 32
		for i in steps + 1:
			var a := -PI * 0.5 + TAU * frac * float(i) / float(steps)
			pts.append(c + Vector2(cos(a), sin(a)) * rad2)
		if big:
			draw_colored_polygon(pts, Color(0, 0, 0, 0.6))
		else:
			draw_rect(r, Color(0, 0, 0, 0.45))
			draw_arc(c, minf(r.size.x, r.size.y) * 0.46, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - frac), 32, rim, 4.0, true)
		if secs > 0.0:
			draw_string(f, Vector2(r.position.x, c.y + 7), "%ds" % int(ceil(secs)), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 18, Color.WHITE)
	if note != "":
		draw_rect(r, Color(0, 0, 0, 0.6))
		draw_string(f, Vector2(r.position.x, c.y + 5), note, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 10, Color(0.85, 0.85, 0.95))
	# Key tag
	var kt := Rect2(Vector2(s.x * 0.5 - 13, s.y - 24), Vector2(26, 20))
	draw_rect(kt, Color(0.06, 0.07, 0.1, 0.95))
	draw_rect(kt, Color(0.6, 0.52, 0.32), false, 1.0)
	draw_string(f, Vector2(kt.position.x, kt.position.y + 16), key, HORIZONTAL_ALIGNMENT_CENTER, kt.size.x, 15, Color.WHITE)

func _icon(c: Vector2, rad: float) -> void:
	var w := Color(1, 1, 1, 0.92)
	match kind:
		"ki":
			# glowing energy ball with a burst of rays and a crackle ring
			for i in 10:
				var a := TAU * float(i) / 10.0 + 0.2
				draw_line(c + Vector2(cos(a), sin(a)) * rad * 0.45, c + Vector2(cos(a), sin(a)) * rad * (0.75 if i % 2 == 0 else 0.6), Color(1.0, 0.85, 0.35, 0.9), 2.0)
			draw_circle(c, rad * 0.42, Color(1.0, 0.75, 0.2, 0.55))
			draw_circle(c, rad * 0.3, Color(1.0, 0.92, 0.5))
			draw_circle(c, rad * 0.16, Color(1, 1, 0.95))
			draw_arc(c, rad * 0.5, 0.3, 2.4, 16, Color(0.6, 0.85, 1.0, 0.9), 2.0, true)
		"blink":
			for i in 4:
				var y := c.y - rad * 0.45 + float(i) * rad * 0.3
				draw_line(Vector2(c.x - rad * 0.75, y), Vector2(c.x + rad * (0.0 - 0.15 * i), y), Color(0.6, 0.9, 1.0, 0.8), 3.0)
			draw_colored_polygon(PackedVector2Array([c + Vector2(rad * 0.05, -rad * 0.5), c + Vector2(rad * 0.65, 0), c + Vector2(rad * 0.05, rad * 0.5), c + Vector2(rad * 0.25, 0)]), w)
		"shock":
			for i in 3:
				draw_arc(c, rad * (0.25 + 0.22 * i), 0, TAU, 32, Color(1.0, 0.9, 0.6, 0.9 - 0.25 * i), 3.0, true)
			for i in 8:
				var a := TAU * float(i) / 8.0
				draw_line(c + Vector2(cos(a), sin(a)) * rad * 0.55, c + Vector2(cos(a), sin(a)) * rad * 0.85, Color(1, 0.95, 0.7), 3.0)
		"iron":
			var sh := PackedVector2Array([c + Vector2(0, -rad * 0.7), c + Vector2(rad * 0.55, -rad * 0.45), c + Vector2(rad * 0.45, rad * 0.25),
				c + Vector2(0, rad * 0.72), c + Vector2(-rad * 0.45, rad * 0.25), c + Vector2(-rad * 0.55, -rad * 0.45)])
			draw_colored_polygon(sh, Color(0.35, 0.65, 1.0))
			var cl := sh.duplicate()
			cl.append(sh[0])
			draw_polyline(cl, Color(0.85, 0.95, 1.0), 3.0, true)
			draw_line(c + Vector2(0, -rad * 0.6), c + Vector2(0, rad * 0.6), Color(0.85, 0.95, 1.0, 0.7), 2.0)
		"haste":
			var bolt := PackedVector2Array([c + Vector2(rad * 0.15, -rad * 0.7), c + Vector2(-rad * 0.35, rad * 0.05), c + Vector2(0, rad * 0.05),
				c + Vector2(-rad * 0.15, rad * 0.7), c + Vector2(rad * 0.4, -rad * 0.1), c + Vector2(rad * 0.05, -rad * 0.1)])
			draw_colored_polygon(bolt, Color(1.0, 0.9, 0.35))
		"ult":
			var star := PackedVector2Array()
			for i in 8:
				var a := -PI * 0.5 + TAU * float(i) / 8.0
				var rr := rad * (0.62 if i % 2 == 0 else 0.22)
				star.append(c + Vector2(cos(a), sin(a)) * rr)
			draw_colored_polygon(star, Color(1.0, 0.92, 0.6))
