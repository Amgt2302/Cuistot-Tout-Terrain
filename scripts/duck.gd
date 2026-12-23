class_name Duck
extends Node3D
## Easter egg du lac : un petit canard jouet sur la berge.
## Reste 5 secondes à côté de lui pour faire connaissance (succès secret). Ensuite, il te suit partout.

var main: Node
var met := false
var near_t := 0.0
var anim_t := 0.0
var model: Node3D
var hop: Tween


func _ready() -> void:
	model = Beach.crab() if WorldSkin.beach() else (Desert.armadillo() if WorldSkin.desert() else (_baby_penguin() if WorldSkin.arctic() else (City.pigeon() if WorldSkin.city() else Props.duck())))
	add_child(model)
	Models.merge_parts(model)
	met = Game.has("ach_duck")


## Avant la rencontre, il attend sur sa berge. Après, il trottine derrière le chef.
func _process(delta: float) -> void:
	anim_t += delta
	if met:
		_follow(delta)
		return
	if WorldSkin.beach():
		_look_at_chef(delta)
	else:
		model.rotation.y = -0.5 + sin(anim_t * 0.5) * 0.12
	model.scale = Vector3(1.0, 1.0 + sin(anim_t * 1.8) * 0.018, 1.0)
	if WorldSkin.beach():     # le crabe fait quelques pas de côté sur le sable
		var k := sin(anim_t * 0.7)
		model.position = Vector3(cos(model.rotation.y), 0, -sin(model.rotation.y)) * clampf(k * 1.6, -1.0, 1.0) * 0.4
		model.position.y = absf(sin(anim_t * 12.0)) * 0.03 if absf(k) < 0.62 else 0.0
	if main.flat_dist(main.player.position, position) > 1.6:
		near_t = 0.0
		return
	near_t += delta
	if near_t > 5.0:
		met = true
		model.scale = Vector3.ONE
		position += Vector3(model.position.x, 0, model.position.z)
		model.position = Vector3.ZERO
		Game.add_stat("duck")
		_quack()


## Le crabe garde toujours les yeux sur le chef, qu'il bouge ou non.
func _look_at_chef(delta: float) -> void:
	var d: Vector3 = main.player.position - position - Vector3(model.position.x, 0, model.position.z)
	if Vector2(d.x, d.z).length() > 0.05:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(d.x, d.z), 1.0 - exp(-10.0 * delta))


func _follow(delta: float) -> void:
	var to: Vector3 = main.player.position + Vector3(0.7, 0, 0.9) - position
	to.y = 0.0
	var d := to.length()
	if d > 14.0:     # trop loin (retour dans le monde, déplacement éclair) : il réapparaît juste derrière
		position += to * (1.0 - 3.0 / d)
	elif d > 0.6:
		position += to / d * minf(minf(d * 3.0, 12.0) * delta, d)
		if not WorldSkin.beach():
			model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), 1.0 - exp(-10.0 * delta))
	if WorldSkin.beach():
		_look_at_chef(delta)
	if hop == null or not hop.is_running():
		model.position.y = absf(sin(anim_t * 14.0)) * 0.06 if d > 0.6 else 0.0
		if randf() < delta * 0.04:
			_quack()


## Petit saut de joie et « Coin coin ! »
func _quack() -> void:
	Sfx.play("clac" if WorldSkin.beach() else "quack", -2.0, 0.08, global_position)
	main.float_text("Coin coin !", position + Vector3(0, 1.4, 0), Color("fff3c4"))
	hop = model.create_tween()
	for h: float in [0.35, 0.2]:
		hop.tween_property(model, "position:y", h, 0.13).set_ease(Tween.EASE_OUT)
		hop.tween_property(model, "position:y", 0.0, 0.13).set_ease(Tween.EASE_IN)


static func _baby_penguin() -> Node3D:
	var p := Arctic.penguin()
	p.scale = Vector3.ONE * 0.6
	var n := Node3D.new()
	n.add_child(p)
	return n
