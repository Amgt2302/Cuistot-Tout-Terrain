class_name Cow
extends Node3D
## Vache qui se promène dans l'enclos. On la tape : pouf, elle lâche un steak cru.

const RESPAWN := 6.0

var alive: bool = true
var respawn_t: float = 0.0
var target: Vector3
var wait_t: float = 0.0
var bounds: Rect2
var model: Node3D
var t: float = 0.0
var hits: int = 0
var hit_reset: float = 0.0


func _ready() -> void:
	model = Beach.coco_palm() if WorldSkin.beach() else (Desert.chicken() if WorldSkin.desert() else (Arctic.reindeer() if WorldSkin.arctic() else (Desert.chicken() if WorldSkin.japan() else (City.pig() if WorldSkin.city() else Models.cow()))))
	add_child(model)
	Models.merge_parts(model)
	if WorldSkin.beach():
		model.rotation.y = randf() * TAU
	t = randf() * 10.0
	_pick_target()


func _pick_target() -> void:
	target = Vector3(
		randf_range(bounds.position.x + 0.8, bounds.end.x - 0.8), 0,
		randf_range(bounds.position.y + 0.8, bounds.end.y - 0.8))
	wait_t = randf_range(1.0, 3.5)


func _process(delta: float) -> void:
	t += delta
	if hits > 0:
		hit_reset -= delta
		if hit_reset <= 0.0:
			hits = 0
	if not alive:
		respawn_t -= delta
		if respawn_t <= 0.0:
			_respawn()
		return
	var body := model.get_node("Body") as Node3D
	if WorldSkin.beach():
		# Le cocotier ne se promène pas : il se balance doucement
		body.rotation.z = sin(t * 0.9) * 0.03
		return
	if wait_t > 0.0:
		wait_t -= delta
		body.position.y = 0.0
		body.rotation.x = sin(t * 1.5) * 0.02
		return
	var to := target - position
	if to.length() < 0.1:
		_pick_target()
		return
	position += to.normalized() * 0.8 * delta
	model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), 1.0 - exp(-4.0 * delta))
	body.position.y = abs(sin(t * 6.0)) * 0.04


func hit() -> bool:
	if not alive:
		return false
	hits += 1
	hit_reset = 3.0
	if hits < 2:
		# Premier coup : la vache sursaute
		var w := create_tween()
		w.tween_property(model, "scale", Vector3(1.15, 0.85, 1.15), 0.07)
		w.tween_property(model, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return false
	hits = 0
	alive = false
	respawn_t = RESPAWN
	var tw := create_tween()
	if WorldSkin.beach():
		# Les noix tombent, le cocotier reste
		tw.tween_property(model.get_node("Body/Nuts"), "scale", Vector3.ZERO, 0.15)
		return true
	tw.tween_property(model, "scale", Vector3(1.3, 0.6, 1.3), 0.08)
	tw.tween_property(model, "scale", Vector3.ZERO, 0.12)
	return true


func _respawn() -> void:
	alive = true
	if WorldSkin.beach():
		var nuts := model.get_node("Body/Nuts") as Node3D
		nuts.scale = Vector3.ZERO
		create_tween().tween_property(nuts, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		return
	position = Vector3(
		randf_range(bounds.position.x + 0.8, bounds.end.x - 0.8), 0,
		randf_range(bounds.position.y + 0.8, bounds.end.y - 0.8))
	model.scale = Vector3.ZERO
	create_tween().tween_property(model, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_pick_target()
