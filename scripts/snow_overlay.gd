class_name SnowOverlay
extends CanvasLayer
## Vrais flocons (étoiles à six branches) qui tombent devant l'écran : surtout des petits points blancs,
## quelques petits flocons, et de temps en temps un flocon un peu plus grand. Ne bloque jamais les doigts. Moins de flocons en mode économie.

var canvas: Control
var flakes: Array = []      # {pos, size, speed, drift, phase, rot, spin, alpha}
var big_t := 3.0


func _ready() -> void:
	layer = 0
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_draw_flakes)
	add_child(canvas)
	var n := 20 if Game.low_quality() else 42
	for i in n:
		flakes.append(_new_flake(false, true))


func _new_flake(big: bool, anywhere: bool) -> Dictionary:
	var vs := get_viewport().get_visible_rect().size if get_viewport() else Vector2(1080, 1920)
	# Surtout des petits points blancs, quelques petits flocons, et de temps en temps un flocon moyen
	var dot := not big and randf() < 0.72
	var s := randf_range(8.0, 11.0) if big else (randf_range(1.3, 2.8) if dot else randf_range(4.0, 6.0))
	return {
		"pos": Vector2(randf() * vs.x, randf() * vs.y if anywhere else -s * 2.0),
		"size": s, "dot": dot, "speed": (randf_range(40.0, 60.0) if big else randf_range(45.0, 95.0)),
		"drift": randf_range(12.0, 30.0), "phase": randf() * TAU, "rot": randf() * TAU,
		"spin": randf_range(-0.8, 0.8), "alpha": randf_range(0.55, 0.9), "big": big,
	}


func _process(delta: float) -> void:
	var vs := canvas.size
	big_t -= delta
	if big_t <= 0.0:
		big_t = randf_range(5.0, 11.0)
		flakes.append(_new_flake(true, false))
	for i in range(flakes.size() - 1, -1, -1):
		var f: Dictionary = flakes[i]
		f["phase"] += delta
		f["pos"] += Vector2(sin(f["phase"] * 0.9) * f["drift"], f["speed"]) * delta
		f["rot"] += f["spin"] * delta
		if f["pos"].y > vs.y + 30.0:
			if f["big"]:
				flakes.remove_at(i)
			else:
				flakes[i] = _new_flake(false, false)
	canvas.queue_redraw()


func _draw_flakes() -> void:
	for f in flakes:
		var c := Color(1, 1, 1, f["alpha"])
		var s: float = f["size"]
		var p: Vector2 = f["pos"]
		if f["dot"]:
			canvas.draw_circle(p, s, c)
			continue
		var w: float = max(1.1, s * 0.13)
		for k in 6:
			var a: float = f["rot"] + k * TAU / 6.0
			var d := Vector2(cos(a), sin(a))
			canvas.draw_line(p, p + d * s, c, w, true)
			if s > 5.0:
				# petites branches en V
				var m := p + d * s * 0.55
				var b := s * 0.32
				canvas.draw_line(m, m + Vector2(cos(a + 0.7), sin(a + 0.7)) * b, c, w * 0.8, true)
				canvas.draw_line(m, m + Vector2(cos(a - 0.7), sin(a - 0.7)) * b, c, w * 0.8, true)
		canvas.draw_circle(p, w * 0.9, c)
