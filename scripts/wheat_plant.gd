class_name WheatPlant
extends Node3D
## Plant de blé : on le récolte en marchant dessus, il repousse tout seul.

## Repousse du blé : 14 s au niveau 1, 9 s au niveau 20.
static func regrow() -> float:
	return Levels.pace(14.0, 9.0)

var ripe: bool = true
var grow_t: float = 0.0
var golden: Node3D
var green: Node3D
var sway: float = 0.0


func _ready() -> void:
	golden = Models.baked(Game.world + ":wheat_ripe", func() -> Node3D: return Beach.sugarcane(true) if WorldSkin.beach() else Models.wheat_plant(Models.GOLD))
	green = Models.baked(Game.world + ":wheat_green", func() -> Node3D: return Beach.sugarcane(false) if WorldSkin.beach() else Models.wheat_plant(Color("8fc95a")))
	golden.rotation.y = randf() * TAU
	green.rotation.y = golden.rotation.y
	add_child(golden)
	add_child(green)
	green.visible = false
	sway = randf() * TAU


func harvest() -> void:
	ripe = false
	grow_t = 0.0
	golden.visible = false
	green.visible = true
	green.scale = Vector3(1, 0.15, 1)


func _process(delta: float) -> void:
	sway += delta
	rotation.z = sin(sway * 1.6) * 0.05
	if ripe:
		return
	grow_t += delta
	green.scale = Vector3(1, lerp(0.15, 1.0, clamp(grow_t / regrow(), 0.0, 1.0)), 1)
	if grow_t >= regrow():
		ripe = true
		green.visible = false
		golden.visible = true
		golden.scale = Vector3(1, 0.7, 1)
		create_tween().tween_property(golden, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
