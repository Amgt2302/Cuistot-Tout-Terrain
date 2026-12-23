class_name MushroomPatch
extends Node3D
## Coin à champignons : on marche dessus pour les cueillir, ils repoussent au même endroit.

## Repousse : 25 s au niveau 1, 16 s au niveau 20.
static func regrow() -> float:
	return Levels.pace(25.0, 16.0)

var ripe: bool = true
var grow_t: float = 0.0
var cluster: Node3D


func _ready() -> void:
	# Petit tapis de mousse qui reste visible même quand c'est cueilli
	Models.cyl(self, 0.42, 0.03, Color("5f9a42"), Vector3(0, 0.02, 0), Vector3.ZERO, -1.0, 12)
	cluster = Models.baked(Game.world + ":patch", _build_cluster)
	add_child(cluster)
	rotation.y = randf() * TAU


static func _build_cluster() -> Node3D:
	var c := Node3D.new()
	if WorldSkin.beach():
		Beach.cacao_bush(c)
		return c
	if WorldSkin.desert():
		Desert.chili_bush(c)
		return c
	if WorldSkin.arctic():
		Arctic.cone_pile(c)
		return c
	var spots := [Vector3(0, 0, 0), Vector3(0.2, 0, 0.12), Vector3(-0.16, 0, 0.15)]
	var sizes := [1.5, 1.0, 0.8]
	for i in 3:
		var m := Models._item_raw("mushroom")
		m.position = spots[i]
		m.scale = Vector3.ONE * sizes[i]
		m.rotation.y = i * 2.1
		c.add_child(m)
	return c


func harvest() -> void:
	ripe = false
	grow_t = 0.0
	cluster.scale = Vector3.ONE * 0.05


func _process(delta: float) -> void:
	if ripe:
		return
	grow_t += delta
	cluster.scale = Vector3.ONE * lerp(0.05, 0.7, clamp(grow_t / regrow(), 0.0, 1.0))
	if grow_t >= regrow():
		ripe = true
		cluster.scale = Vector3.ONE * 0.7
		create_tween().tween_property(cluster, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
