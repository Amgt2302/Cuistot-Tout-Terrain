class_name CuttingBoard
extends Station
## Planche à découper : on pose des ingrédients, on tape 3 fois pour couper.
## Deux planches : celle du potager (salade, tomate, champignons) et celle de la friterie (patates),
## qui envoie les bâtonnets droit dans la friterie quand elle a de la place.
## Amélioration « robot coupe » : ça coupe tout seul.

const TAPS := 3
const MAX := 12
const AUTO_STEP := 0.5
## Les livraisons automatiques (récolte, cueilleur) s'arrêtent avant : il reste toujours de la place pour le chef.
const AUTO_MAX := 8
const OUT := {"lettuce": "salad", "tomato": "tomato_slice", "mushroom": "mushroom_slice", "potato": "potato_cut"}

var title := "PLANCHE"
var only: Array = ["lettuce", "tomato", "mushroom"]   # ce que cette planche accepte
var per_type := MAX      # places par sorte (planche à fruits de la Plage : un fruit ne prend pas toute la place)
var side: Crate = null        # cagette à fruits coupés (Plage)
var feed: Station = null                              # machine servie directement (friterie)

var items: Array[String] = []
var progress: int = 0
var auto: bool = false
var auto_t: float = 0.0
var model: Node3D
var knife: Node3D
var shown: Node3D


func _ready() -> void:
	model = Props.cutting_board()
	add_child(model)
	knife = model.get_node("Knife") as Node3D
	setup_zone(Vector3(0, 0, 1.4), Vector3(0.9, 0, 1.6), title.get_slice("\n", 1) if WorldSkin.beach() and "\n" in title else title.replace("\n", " "))
	label = Models.label(self, title, Vector3(0, 2.2, 0), 46)
	gauge = Gauge.under(label, TAPS)


func accepts(t: String) -> bool:
	return t in only and items.size() < MAX and items.count(t) < per_type


## Pour les livraisons automatiques : jamais quand la planche est presque pleine ou bloquée.
func accepts_auto(t: String) -> bool:
	return accepts(t) and items.size() < AUTO_MAX and not output_blocked()


func deposit(t: String) -> void:
	items.append(t)
	_show_top()


func can_tap() -> bool:
	return not items.is_empty()


func on_tap() -> void:
	cut()


func cut() -> void:
	if items.is_empty():
		return
	if side != null:
		# Planche à fruits : on coupe le premier fruit qui a une place dans la cagette, rien ne tombe par terre
		var k := _first_free()
		if k < 0:
			return
		if k > 0:
			items.push_front(items.pop_at(k))
			progress = 0
			_show_top()
	elif output_blocked():
		return
	progress += 1
	Sfx.play("chop", -3.0, 0.08, global_position)
	var tw := knife.create_tween()
	tw.tween_property(knife, "rotation:x", -0.9, 0.06)
	tw.tween_property(knife, "rotation:x", 0.0, 0.1)
	bump(model)
	if progress >= TAPS:
		progress = 0
		var t: String = items.pop_front()
		var out: String = OUT[t]
		if side != null:
			Game.add_stat("made_" + out)
			side.store(out)
			main._fly_item(out, to_global(Vector3(0, 1.0, 0.3)), side.global_position + Vector3(0, 0.6, 0))
		elif feed != null and feed.accepts(out):
			# Planche de la friterie : les bâtonnets glissent directement dans la machine
			Game.add_stat("made_" + out)
			main.send_to(feed, out, to_global(Vector3(0, 1.0, 0.3)))
		else:
			spawn_output(out, Vector3(0, 1.0, 0.3))
		main.on_event("cut")
		_show_top()


## Plage : premier fruit de la pile qui a une place dans la cagette (-1 : tout est plein).
func _first_free() -> int:
	for i in items.size():
		var out: String = OUT[items[i]]
		if side.accepts_auto(out):
			return i
	return -1


func output_blocked() -> bool:
	if side != null:
		return not items.is_empty() and _first_free() < 0
	return super()


func _show_top() -> void:
	if shown != null:
		shown.queue_free()
		shown = null
	if items.is_empty():
		return
	shown = Models.item(items[0])
	shown.position = Vector3(-0.15, 0.93, 0)
	add_child(shown)


func _process(delta: float) -> void:
	pulse_t += delta
	if auto and not items.is_empty():
		auto_t += delta
		if auto_t >= AUTO_STEP:
			auto_t = 0.0
			cut()
	var txt := title
	if not items.is_empty():
		txt += "\n%d à couper" % items.size()
		if not auto:
			txt += "\nTAPE !"
	if output_blocked():
		txt = title + "\nPLEIN !"
	label.text = WorldSkin.t(txt)
	gauge.put(float(progress) / TAPS if not items.is_empty() and not output_blocked() else -1.0)
	label.modulate = Color("ffe08a") if not items.is_empty() and not auto else Color.WHITE
