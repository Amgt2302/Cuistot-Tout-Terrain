class_name TrashBin
extends Station
## Poubelle à côté du barnum : le chef reste dessus pour vider son sac quand il est bloqué.
## Les employés y jettent aussi ce que le barnum refuse.

var model: Node3D
var lid: Node3D
var thrown: int = 0


func _ready() -> void:
	deposit_r = 1.0
	model = Node3D.new()
	add_child(model)
	var body := Color("4f8a5b") if not WorldSkin.city() else Color("5a6470")
	Models.cyl(model, 0.42, 0.95, body, Vector3(0, 0.475, 0), Vector3.ZERO, 0.36, 18)
	for k in 3:
		Models.cyl(model, 0.43 - k * 0.025, 0.05, body.darkened(0.2), Vector3(0, 0.2 + k * 0.3, 0), Vector3.ZERO, -1.0, 18)
	lid = Models.pivot(model, "Lid", Vector3(0, 0.97, -0.42))
	Models.cyl(lid, 0.47, 0.08, body.lightened(0.1), Vector3(0, 0.0, 0.42), Vector3.ZERO, -1.0, 18)
	Models.box(lid, Vector3(0.26, 0.07, 0.08), Color("2b2b2b"), Vector3(0, 0.07, 0.42))
	# Petit logo « recyclage » sur le devant
	Models.cyl(model, 0.13, 0.02, Color("f4f4f4"), Vector3(0, 0.55, 0.405), Vector3(90, 0, 0), -1.0, 12)
	Models.gloss(model)
	setup_zone(Vector3(0, 0, 1.2), Vector3.ZERO, "POUBELLE", 0.75)
	label = Models.label(self, "POUBELLE", Vector3(0, 1.75, 0), 34)


## Accepte tout : on jette le haut de la pile, un objet à la fois.
func accepts(_t: String) -> bool:
	return true


func deposit(_t: String) -> void:
	thrown += 1
	var tw := lid.create_tween()
	tw.tween_property(lid, "rotation:x", -1.1, 0.07)
	tw.tween_property(lid, "rotation:x", 0.0, 0.16)
	bump(model)
	Sfx.play("drop", -8.0, 0.1, global_position)


func drop_point() -> Vector3:
	return position + Vector3(0, 1.0, 0)


func _process(delta: float) -> void:
	pulse_t += delta
	label.text = WorldSkin.t("POUBELLE")
