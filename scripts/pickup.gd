class_name Pickup
extends Node3D
## Objet posé au sol, ramassé quand on marche dessus.

var type: String = ""
var age: float = 0.0
var vis: Node3D


func _ready() -> void:
	vis = Models.item(type)
	add_child(vis)


func _process(delta: float) -> void:
	age += delta
	vis.rotation.y += delta * 1.2


func ready_to_pick() -> bool:
	return age > 0.5
