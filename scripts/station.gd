class_name Station
extends Node3D
## Base des postes de travail : une zone de dépôt au sol, une sortie où tombent les produits.

var main: Node
var zone: Vector3
var out_spot: Vector3
var tap_radius: float = 1.6
var deposit_r: float = 1.4
var label: Label3D
var gauge: Gauge          # barre de chargement sous le texte
var pulse_t: float = 0.0


func setup_zone(zone_offset: Vector3, out_offset: Vector3, text: String, pad_scale: float = 1.0) -> void:
	zone = position + zone_offset
	out_spot = position + out_offset
	Models.zone_pad(self, zone_offset, text, pad_scale)


func accepts(_t: String) -> bool:
	return false


func deposit(_t: String) -> void:
	pass


func can_tap() -> bool:
	return false


func on_tap() -> void:
	pass


func drop_point() -> Vector3:
	return position + Vector3(0, 1.1, 0)


const OUT_MAX := 10

## Plus de 10 objets non ramassés à la sortie : la machine s'arrête.
func output_blocked() -> bool:
	return main != null and main.count_pickups_near(out_spot, 1.8) >= OUT_MAX


func spawn_output(t: String, from_local: Vector3) -> void:
	Game.add_stat("made_" + t)
	var to := out_spot + Vector3(randf_range(-0.25, 0.25), 0, randf_range(-0.2, 0.2))
	main.spawn_pickup(t, to_global(from_local), to)


func bump(node: Node3D) -> void:
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector3(1.08, 0.9, 1.08), 0.06)
	tw.tween_property(node, "scale", Vector3.ONE, 0.12)
