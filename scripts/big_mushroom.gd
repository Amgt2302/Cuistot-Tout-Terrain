class_name BigMushroom
extends Station
## Gros champignon rouge de la forêt : on tape 3 fois, il éclate et donne 3 champignons, puis repousse.

const TAPS := 3
const GIVES := 3
## Repousse du gros champignon : 30 s au niveau 1, 20 s au niveau 20.
static func regrow() -> float:
	return Levels.pace(30.0, 20.0)

var size: float = 1.0
var hits: int = 0
var hit_reset: float = 0.0
var ripe: bool = true
var grow_t: float = 0.0
var model: Node3D


func _ready() -> void:
	tap_radius = 1.0
	model = Node3D.new()
	add_child(model)
	Models.merge_parts(model)
	if WorldSkin.arctic():
		Arctic.big_pine(model, size)
	elif WorldSkin.desert():
		Desert.big_chili(model, size)
	elif WorldSkin.beach():
		Beach.big_cacao(model, size)
	else:
		Props.big_mushroom(model, Vector3.ZERO, size)
	label = Models.label(self, "", Vector3(0, (1.9 if WorldSkin.beach() or WorldSkin.arctic() else (1.4 if WorldSkin.desert() else 1.2)) * size + 0.4, 0), 36, Color("fff1b8"))
	gauge = Gauge.under(label, TAPS)


func can_tap() -> bool:
	return ripe


func on_tap() -> void:
	if not ripe:
		return
	if main.count_pickups_type("mushroom") >= Station.OUT_MAX:
		main.ui.toast("Ramasse d'abord les champignons !")
		return
	hits += 1
	hit_reset = 3.0
	if hits < TAPS:
		var w := model.create_tween()
		w.tween_property(model, "scale", Vector3(1.2, 0.8, 1.2), 0.06)
		w.tween_property(model, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		gauge.put(float(hits) / TAPS)
		Sfx.play("rustle", -4.0, 0.15, global_position)
		return
	# Pouf : il éclate et lâche des champignons autour
	hits = 0
	ripe = false
	grow_t = 0.0
	gauge.put(-1.0)
	Models.puff(main, position + Vector3(0, 0.6, 0))
	var tw := model.create_tween()
	tw.tween_property(model, "scale", Vector3(1.4, 0.5, 1.4), 0.08)
	tw.tween_property(model, "scale", Vector3.ONE * 0.05, 0.12)
	# Les champignons tombent côté clairière : avant, certains roulaient derrière les arbres
	# (inaccessibles, ils restaient par terre pour toujours).
	var inward := signf(World.FOREST_CLEARING.get_center().x - position.x)
	for i in GIVES:
		var a := (i - (GIVES - 1) / 2.0) * 0.7
		main.spawn_pickup("mushroom", position + Vector3(0, 0.8, 0), position + Vector3(inward * (0.9 + cos(a) * 0.3), 0, sin(a) * 0.9))
	Game.add_stat("red_mushroom")
	Sfx.play("pop", 0.0, 0.08, global_position)
	main.on_event("red_mushroom")


func _process(delta: float) -> void:
	if hits > 0:
		hit_reset -= delta
		if hit_reset <= 0.0:
			hits = 0
			gauge.put(-1.0)
	if ripe:
		return
	grow_t += delta
	model.scale = Vector3.ONE * lerp(0.05, 0.8, clamp(grow_t / regrow(), 0.0, 1.0))
	if grow_t >= regrow():
		ripe = true
		model.create_tween().tween_property(model, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
