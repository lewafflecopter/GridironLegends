## Little camera flashes going off in the crowd of reporters.
## (Used by main.gd as FlashField.)
extends Control

var flashes: Array = []   # [pos, life]
var t := 0.0

func _process(delta: float) -> void:
	t -= delta
	if t <= 0.0:
		t = randf_range(0.15, 0.6)
		flashes.append([Vector2(randf() * size.x, size.y * randf_range(0.55, 0.95)), 1.0])
	for f in flashes:
		f[1] = float(f[1]) - delta * 3.0
	flashes = flashes.filter(func(f): return float(f[1]) > 0.0)
	queue_redraw()

func _draw() -> void:
	for f in flashes:
		var k: float = f[1]
		var p: Vector2 = f[0]
		draw_circle(p, 26.0 * k, Color(1, 1, 1, 0.12 * k))
		draw_circle(p, 9.0 * k, Color(1, 1, 1, 0.7 * k))
		draw_line(p - Vector2(22, 0) * k, p + Vector2(22, 0) * k, Color(1, 1, 1, 0.6 * k), 2.0)
		draw_line(p - Vector2(0, 22) * k, p + Vector2(0, 22) * k, Color(1, 1, 1, 0.6 * k), 2.0)
