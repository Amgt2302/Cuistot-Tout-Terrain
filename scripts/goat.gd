class_name Goat
extends Node3D
## Chèvre : on RESTE APPUYÉ dessus, la jauge se remplit et elle donne une brique de lait.
## « Traite auto » : chaque chèvre envoie du lait à la fromagerie toute seule.

const FILL := 1.4
const COOLDOWN := 4.0
## Traite auto : un lait toutes les 20 s par chèvre au niveau 1, 12 s au niveau 20.
static func auto_every() -> float:
	return Levels.pace(20.0, 12.0)

var main: Node
var bounds: Rect2
var model: Node3D
var label: Label3D
var gauge: Gauge
var milk: float = 0.0
var held: float = 0.0
var cd: float = 0.0
var target: Vector3
var wait_t: float = 0.0
var t: float = 0.0
var auto_t: float = 0.0


func _ready() -> void:
	if WorldSkin.beach():
		model = Models.cow()
		model.scale = Vector3.ONE * 0.8
	else:
		model = Props.goat()
	add_child(model)
	Models.merge_parts(model)
	label = Models.label(self, "", Vector3(0, 2.0, 0), 44, Color("fff1b8"))
	gauge = Gauge.under(label)
	t = randf() * 10.0
	auto_t = randf() * auto_every()
	_pick_target()


func _pick_target() -> void:
	target = Vector3(randf_range(bounds.position.x + 0.6, bounds.end.x - 0.6), 0, randf_range(bounds.position.y + 0.6, bounds.end.y - 0.6))
	wait_t = randf_range(1.0, 3.0)


## Appelée chaque image tant qu'on reste appuyé. Renvoie true quand une brique est prête.
func milk_step(delta: float) -> bool:
	if cd > 0.0:
		return false
	held = 0.15
	milk += delta / FILL
	if milk >= 1.0:
		milk = 0.0
		cd = COOLDOWN
		var tw := create_tween()
		tw.tween_property(model, "scale", Vector3(1.15, 0.85, 1.15), 0.07)
		tw.tween_property(model, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return true
	return false


func can_milk() -> bool:
	return cd <= 0.0


func _process(delta: float) -> void:
	t += delta
	cd = max(0.0, cd - delta)
	held -= delta
	if held <= 0.0 and milk > 0.0:
		milk = max(0.0, milk - delta * 0.6)
	gauge.put(milk if milk > 0.0 else -1.0)
	if milk > 0.0:
		label.text = WorldSkin.t("LAIT")
		label.modulate = Color("fff1b8")
	elif cd > 0.0:
		label.text = "..."
		label.modulate = Color(1, 1, 1, 0.6)
	else:
		label.text = ""
	if Game.has("auto_milk") and main.crate_milk != null:
		auto_t += delta
		if auto_t >= auto_every() and main.crate_milk.accepts_auto("milk"):
			auto_t = 0.0
			main.send_crate(main.crate_milk, "milk", position + Vector3(0, 1.0, 0))
	var body := model.get_node("Body") as Node3D
	if held > 0.0:
		body.position.y = abs(sin(t * 14.0)) * 0.03
		return
	if wait_t > 0.0:
		wait_t -= delta
		body.position.y = 0.0
		return
	var to := target - position
	if to.length() < 0.1:
		_pick_target()
		return
	position += to.normalized() * 0.9 * delta
	model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), 1.0 - exp(-4.0 * delta))
	body.position.y = abs(sin(t * 8.0)) * 0.05
