## One campus building drawn on its own, for the hub's location panel.
## (Used by main.gd as PlaceArt.) main.gd sets `spot` (a hub spot dictionary).
extends "res://ui/town_map.gd"

var spot: Dictionary = {}
var dim := false


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.075, 0.1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 10:
		var c := Vector2(rng.randf() * size.x, rng.randf() * size.y)
		draw_circle(c, rng.randf_range(30.0, 70.0), Color(0.07, 0.13, 0.1, 0.5))
	for i in 18:
		var c2 := Vector2(rng.randf() * size.x, rng.randf() * size.y)
		if absf(c2.x - size.x * 0.5) < 130.0 and absf(c2.y - size.y * 0.6) < 50.0:
			continue
		var tr := rng.randf_range(6.0, 11.0)
		draw_circle(c2, tr, Color(0.07, 0.2, 0.12))
	if spot.is_empty():
		return
	var s := spot.duplicate()
	s["pos"] = Vector2(0.5, 0.64)
	sel = "" if dim else String(s["key"])
	draw_spot(s)
	# fade to the panel at the bottom
	draw_rect(Rect2(0, size.y - 18, size.x, 18), Color(0.06, 0.07, 0.09, 0.6))
	if dim:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.025, 0.035, 0.65))
