class_name Oven
extends Station
## Four à pain : on y dépose la farine, il cuit les pains un par un.

const BAKE := 4.0
const MAX := 12

var flour: int = 0
var t: float = 0.0
var model: Node3D
var fire: LoopSound      # bruit de cuisson (feu de bois, givreur, gaufrier, cuiseur)


func _ready() -> void:
	model = Beach.waffle_maker() if WorldSkin.beach() else (Arctic.waffle_iron() if WorldSkin.arctic() else Models.oven())
	add_child(model)
	setup_zone(Vector3(0, 0, 1.6), Vector3(0.7, 0, 1.8), "FOUR")
	label = Models.label(self, "FOUR", Vector3(0, 2.2, 0), 46)
	gauge = Gauge.under(label)
	# Feu de bois (campagne, désert, ville), glace râpée (plage), gaufrier qui grésille, riz qui mijote
	var snd := "ice" if WorldSkin.beach() else ("fry" if WorldSkin.arctic() else ("bubble" if WorldSkin.japan() else "crackle"))
	fire = LoopSound.make(snd)
	if fire != null:
		add_child(fire)


func accepts(item: String) -> bool:
	return item == "flour" and flour < MAX


func deposit(_t: String) -> void:
	flour += 1


func busy() -> bool:
	return flour > 0


func _process(delta: float) -> void:
	if fire != null:
		fire.active = flour > 0 and not output_blocked()
	if output_blocked():
		label.text = WorldSkin.t("FOUR\nPLEIN !")
		gauge.put(-1.0)
		return
	if flour > 0:
		t += delta
		model.scale = Vector3.ONE * (1.0 + sin(t * 8.0) * 0.012)
		if t >= BAKE:
			t = 0.0
			flour -= 1
			bump(model)
			spawn_output("bread", Vector3(0, 0.9, 0.7))
		label.text = WorldSkin.t("FOUR\nFarine : %d" % flour if flour > 0 else "FOUR")
		gauge.put(t / BAKE if flour > 0 else -1.0)
	else:
		t = 0.0
		gauge.put(-1.0)
		label.text = WorldSkin.t("FOUR")
