## The Hearthfield campus map, drawn in code: night-time campus, glowing paths from the
## GL plaza to every building, a stadium, practice field and park.
## (Used by main.gd as TownMap.) main.gd sets `spots` and `sel`, and adds the pin labels itself.
extends Control

var spots: Array = []        # [{key, pos (0-1 fractions), kind}]
var sel := ""                # key of the highlighted spot
var locked: Array = []       # keys that aren't open yet (drawn dark)
var t := 0.0
const PLAZA := Vector2(0.5, 0.55)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func P(f: Vector2) -> Vector2:
	return Vector2(f.x * size.x, f.y * size.y)


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.06, 0.1))
	# Grass and campus ground
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 26:
		var c := Vector2(rng.randf() * w, rng.randf() * h)
		var r := rng.randf_range(40.0, 120.0)
		draw_circle(c, r, Color(0.06, 0.13, 0.09, 0.55))
	# Glowing paths
	var plaza := P(PLAZA)
	for s in spots:
		var p := P(s["pos"])
		var on: bool = String(s["key"]) == sel
		var shut: bool = locked.has(String(s["key"]))
		var mid := Vector2(p.x, plaza.y) if absf(p.x - plaza.x) > absf(p.y - plaza.y) else Vector2(plaza.x, p.y)
		var pts := PackedVector2Array([plaza, mid, p])
		if shut:
			draw_polyline(pts, Color(0.35, 0.4, 0.5, 0.18), 3.0, true)
			continue
		var glow := 0.35 + 0.15 * sin(t * 3.0) if on else 0.18
		draw_polyline(pts, Color(0.2, 0.55, 1.0, glow), 14.0, true)
		draw_polyline(pts, Color(0.55, 0.85, 1.0, 0.9 if on else 0.55), 3.0, true)
	# Trees
	rng.seed = 7
	for i in 70:
		var c2 := Vector2(rng.randf() * w, rng.randf() * h)
		if c2.distance_to(plaza) < 90.0:
			continue
		var near_spot := false
		for s in spots:
			if c2.distance_to(P(s["pos"])) < 70.0:
				near_spot = true
		if near_spot:
			continue
		var tr := rng.randf_range(7.0, 13.0)
		draw_circle(c2 + Vector2(2, 3), tr, Color(0.0, 0.03, 0.02, 0.6))
		draw_circle(c2, tr, Color(0.07, 0.22, 0.12))
		draw_circle(c2 - Vector2(tr * 0.3, tr * 0.3), tr * 0.45, Color(0.12, 0.32, 0.17))
	# Buildings
	for s in spots:
		draw_spot(s)
		if locked.has(String(s["key"])):
			draw_circle(P(s["pos"]), 70.0, Color(0.02, 0.025, 0.04, 0.68))
	# GL plaza
	draw_circle(plaza, 64.0, Color(0.05, 0.08, 0.16))
	draw_arc(plaza, 64.0, 0, TAU, 64, Color(0.86, 0.68, 0.3), 4.0, true)
	draw_arc(plaza, 52.0, 0, TAU, 64, Color(0.3, 0.55, 1.0, 0.6), 2.0, true)
	var f := get_theme_default_font()
	draw_string(f, plaza + Vector2(-34, 16), "GL", HORIZONTAL_ALIGNMENT_CENTER, 68, 44, Color(0.85, 0.88, 0.98))
	# Lamp posts along the plaza
	for i in 8:
		var a := TAU * float(i) / 8.0
		var lp := plaza + Vector2(cos(a), sin(a)) * 82.0
		draw_circle(lp, 7.0, Color(1.0, 0.85, 0.45, 0.25 + 0.1 * sin(t * 2.0 + i)))
		draw_circle(lp, 2.5, Color(1.0, 0.92, 0.65))


func draw_spot(s: Dictionary) -> void:
	var p := P(s["pos"])
	var on: bool = String(s["key"]) == sel
	var kind := String(s.get("kind", "house"))
	var pulse := 0.5 + 0.5 * sin(t * 3.0)
	if on:
		draw_circle(p, 62.0, Color(1.0, 0.75, 0.3, 0.1 + 0.08 * pulse))
	match kind:
		"stadium":
			draw_ellipse_shape(p, Vector2(120, 52), Color(0.16, 0.2, 0.3))
			draw_ellipse_shape(p, Vector2(104, 42), Color(0.45, 0.48, 0.58))
			draw_ellipse_shape(p, Vector2(82, 30), Color(0.12, 0.42, 0.2))
			for i in 5:
				var x := p.x - 50 + i * 25
				draw_line(Vector2(x, p.y - 22), Vector2(x, p.y + 22), Color(1, 1, 1, 0.5), 1.5)
			for lx in [-118.0, 118.0]:
				draw_line(p + Vector2(lx, 10), p + Vector2(lx, -48), Color(0.5, 0.55, 0.65), 3.0)
				draw_circle(p + Vector2(lx, -50), 9.0, Color(1.0, 0.95, 0.75, 0.6 + 0.3 * pulse))
		"field":
			draw_rect(Rect2(p - Vector2(80, 34), Vector2(160, 68)), Color(0.12, 0.42, 0.2))
			draw_rect(Rect2(p - Vector2(80, 34), Vector2(160, 68)), Color(1, 1, 1, 0.6), false, 2.0)
			for i in 7:
				var x2 := p.x - 60 + i * 20
				draw_line(Vector2(x2, p.y - 34), Vector2(x2, p.y + 34), Color(1, 1, 1, 0.35), 1.0)
			draw_line(p + Vector2(-80, -34), p + Vector2(-80, -60), Color(0.95, 0.85, 0.3), 3.0)
			draw_line(p + Vector2(80, -34), p + Vector2(80, -60), Color(0.95, 0.85, 0.3), 3.0)
		"park":
			draw_ellipse_shape(p + Vector2(22, 8), Vector2(34, 18), Color(0.15, 0.35, 0.6))
			draw_ellipse_shape(p + Vector2(22, 8), Vector2(26, 12), Color(0.3, 0.55, 0.85, 0.8))
			for o in [Vector2(-40, -10), Vector2(-28, 18), Vector2(-50, 10), Vector2(50, -14), Vector2(60, 16)]:
				draw_circle(p + o, 13.0, Color(0.1, 0.3, 0.15))
				draw_circle(p + o - Vector2(4, 4), 6.0, Color(0.16, 0.4, 0.2))
			draw_arc(p + Vector2(-8, -16), 16.0, PI, TAU, 16, Color(0.9, 0.85, 0.75), 3.0)
		_:
			var col: Color = s.get("col", Color(0.3, 0.35, 0.5))
			var bw := 92.0
			var bh := 46.0
			var base := p + Vector2(-bw * 0.5, -bh * 0.3)
			draw_rect(Rect2(base + Vector2(6, 8), Vector2(bw, bh)), Color(0, 0, 0, 0.45))
			draw_rect(Rect2(base, Vector2(bw, bh)), col.darkened(0.35))
			var roof := PackedVector2Array([base + Vector2(-8, 0), base + Vector2(bw + 8, 0), base + Vector2(bw - 6, -18), base + Vector2(6, -18)])
			draw_colored_polygon(roof, col.darkened(0.1))
			for wi in 5:
				for wj in 2:
					var lit := (wi + wj * 3 + int(t * 0.5)) % 4 != 0
					draw_rect(Rect2(base + Vector2(8 + wi * 17, 8 + wj * 18), Vector2(10, 10)),
						Color(1.0, 0.85, 0.45, 0.9) if lit else Color(0.15, 0.2, 0.3))
			draw_rect(Rect2(base + Vector2(bw * 0.5 - 7, bh - 16), Vector2(14, 16)), Color(0.12, 0.08, 0.05))
			if on:
				draw_rect(Rect2(base - Vector2(4, 22), Vector2(bw + 8, bh + 26)), Color(1.0, 0.8, 0.35, 0.5 + 0.4 * pulse), false, 2.0)


func draw_ellipse_shape(c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 40:
		var a := TAU * float(i) / 40.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_colored_polygon(pts, col)
