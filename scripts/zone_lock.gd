class_name ZoneLock
extends Node3D
## Zone fermée par une haie avec un panneau. Elle bloque le passage tant qu'on ne l'a pas achetée.

var rect: Rect2
var title: String = ""
var obstacle: Rect2
var main: Node


func _ready() -> void:
	# Sol plus sombre pour montrer que c'est fermé
	var patch := Models.box(self, Vector3(rect.size.x, 0.02, rect.size.y), Color("6f9f4a"), Vector3(rect.get_center().x, 0.015, rect.get_center().y))
	patch.name = "Patch"
	var step := 1.3
	var x := rect.position.x
	while x <= rect.end.x + 0.01:
		Props.hedge_bush(self, Vector3(x, 0, rect.position.y), randf_range(0.85, 1.1))
		Props.hedge_bush(self, Vector3(x, 0, rect.end.y), randf_range(0.85, 1.1))
		x += step
	var z := rect.position.y + step
	while z < rect.end.y - 0.01:
		Props.hedge_bush(self, Vector3(rect.position.x, 0, z), randf_range(0.85, 1.1))
		Props.hedge_bush(self, Vector3(rect.end.x, 0, z), randf_range(0.85, 1.1))
		z += step
	var lbl := Models.label(self, "FERMÉ\n" + title, Vector3(rect.get_center().x, 2.6, rect.get_center().y), 64, Color("fff1b8"))
	lbl.no_depth_test = false
	obstacle = rect.grow(0.3)
	main.obstacles.append(obstacle)


func open() -> void:
	main.obstacles.erase(obstacle)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3(1, 0.01, 1), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)
	for i in 6:
		var p := Vector3(randf_range(rect.position.x, rect.end.x), 0.6, randf_range(rect.position.y, rect.end.y))
		Models.puff(main, p)
