class_name Mill
extends Station
## Moulin : on y dépose le blé, on tape 5 fois pour obtenir un sac de farine.
## Amélioration "moulin auto" : un moulin à vent fait tourner la meule tout seul.

const TAPS := 5
const MAX := 12
const AUTO_STEP := 0.35

var wheat: int = 0
var progress: int = 0
var auto: bool = false
var auto_t: float = 0.0
var model: Node3D
var stone: Node3D
var windmill: Node3D
var loop: LoopSound


func _ready() -> void:
	model = Beach.cane_press() if WorldSkin.beach() else Models.mill()
	add_child(model)
	stone = model.get_node("Stone") as Node3D
	setup_zone(Vector3(0, 0, 1.6), Vector3(0.7, 0, 1.8), "MOULIN")
	label = Models.label(self, "MOULIN", Vector3(0, 2.1, 0), 46)
	gauge = Gauge.under(label, TAPS)


func set_auto(on: bool) -> void:
	auto = on
	if on and windmill == null:
		windmill = Models.windmill()
		windmill.position = Vector3(0, 0, -2.0)
		add_child(windmill)
		windmill.scale = Vector3.ZERO
		windmill.create_tween().tween_property(windmill, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		main.obstacles.append(Rect2(position.x - 0.9, position.z - 2.9, 1.8, 1.8))
	# En automatique : la meule tourne avec son bruit, qui baisse quand on s'éloigne
	if on and loop == null:
		loop = LoopSound.make("poundwork" if WorldSkin.japan() else "millwork")
		if loop != null:
			add_child(loop)


func accepts(t: String) -> bool:
	return t == "wheat" and wheat < MAX


func deposit(_t: String) -> void:
	wheat += 1


func can_tap() -> bool:
	return wheat > 0


func on_tap() -> void:
	if wheat > 0 and not output_blocked():
		Sfx.play("pound" if WorldSkin.japan() else "grind", -4.0, 0.1, global_position)
	grind()


func grind() -> void:
	if wheat <= 0 or output_blocked():
		return
	progress += 1
	var tw := stone.create_tween()
	tw.tween_property(stone, "rotation:y", stone.rotation.y + TAU / 5.0, 0.15)
	bump(model)
	if progress >= TAPS:
		progress = 0
		wheat -= 1
		spawn_output("flour", Vector3(0, 0.9, 0.5))
		main.on_event("flour")


func _process(delta: float) -> void:
	pulse_t += delta
	if loop != null:
		loop.active = auto and wheat > 0 and not output_blocked()
	if auto:
		var blades := windmill.get_node("Blades") as Node3D
		blades.rotation.z += delta * (2.5 if wheat > 0 else 0.6)
		if wheat > 0:
			auto_t += delta
			if auto_t >= AUTO_STEP:
				auto_t = 0.0
				grind()
	var txt := "MOULIN"
	if wheat > 0:
		txt += "\nBlé : %d" % wheat
		if not auto:
			txt += "\nTAPE !"
	if output_blocked():
		txt = "MOULIN\nPLEIN !"
	label.text = WorldSkin.t(txt)
	gauge.put(float(progress) / TAPS if wheat > 0 and not output_blocked() else -1.0)
	label.modulate = Color("ffe08a") if wheat > 0 and not auto else Color.WHITE
