class_name Crate
extends Station
## Cagette : les automatismes (récolte auto, cueilleur, traite, filet de pêche) y rangent ce qu'ils produisent.
## Rien n'arrive plus tout seul dans les machines : le chef ou un livreur vient vider la cagette
## (il suffit de marcher sur la zone) et porte le tout à la bonne machine.

## Places par ingrédient (potager : 6 salades + 6 tomates + 6 patates = 18).
const PER_TYPE := 12
const SHOWN_MAX := 9

var title := "CAGETTE"
var types: Array = []                 # ce que la cagette range
var zone_off := Vector3(0, 0, 1.3)
var per_type := PER_TYPE
var items: Array[String] = []
var model: Node3D
var shown: Array[Node3D] = []         # objets visibles, et leur type
var shown_types: Array[String] = []
var take_cd: float = 0.0


func _ready() -> void:
	model = _crate_model()
	add_child(model)
	Models.merge_parts(model)
	setup_zone(zone_off, zone_off, title)
	deposit_r = 1.3
	label = Models.label(self, title, Vector3(0, 1.8, 0), 40)
	_refresh()


func _crate_model() -> Node3D:
	var n := Node3D.new()
	var wood := Color("c98b4f")
	var dark := Color("9a6535")
	# Fond et 4 côtés en lattes
	Models.box(n, Vector3(1.3, 0.06, 0.9), dark, Vector3(0, 0.05, 0))
	for k in 3:
		var y := 0.14 + k * 0.17
		Models.box(n, Vector3(1.3, 0.11, 0.05), wood, Vector3(0, y, 0.43))
		Models.box(n, Vector3(1.3, 0.11, 0.05), wood, Vector3(0, y, -0.43))
		Models.box(n, Vector3(0.05, 0.11, 0.9), wood, Vector3(0.63, y, 0))
		Models.box(n, Vector3(0.05, 0.11, 0.9), wood, Vector3(-0.63, y, 0))
	for x in [-0.62, 0.62]:
		for z in [-0.42, 0.42]:
			Models.box(n, Vector3(0.08, 0.52, 0.08), dark, Vector3(x, 0.28, z))
	return n


## Pour les automatismes : y a-t-il de la place ?
func accepts_auto(t: String) -> bool:
	return t in types and items.count(t) < per_type


func cap() -> int:
	return per_type * types.size()


## Un des ingrédients est au maximum : son automatisme est arrêté.
func is_full() -> bool:
	for t in types:
		if items.count(t) >= per_type:
			return true
	return false


## Les automatismes rangent ici (le chef ne dépose rien dans une cagette).
func store(t: String) -> void:
	items.append(t)
	_refresh()


func has_any(t: String = "") -> bool:
	return not items.is_empty() if t == "" else items.has(t)


## Prend un objet (le premier que le porteur accepte), "" si rien.
func take_for(c: Carrier) -> String:
	for i in items.size():
		var t: String = items[i]
		if c.collects(t):
			items.remove_at(i)
			_refresh()
			return t
	return ""


func _refresh() -> void:
	# Seules les places qui changent sont refaites (tout refaire à chaque légume faisait saccader)
	var n: int = min(items.size(), SHOWN_MAX)
	while shown.size() > n:
		(shown.pop_back() as Node3D).queue_free()
		shown_types.pop_back()
	for i in n:
		if i < shown.size() and shown_types[i] == items[i]:
			continue
		var it := Models.item(items[i])
		it.position = Vector3(-0.38 + (i % 3) * 0.38, 0.5 + (i / 3) * 0.12, -0.25 + (i / 3) * 0.25)
		add_child(it)
		if i < shown.size():
			shown[i].queue_free()
			shown[i] = it
			shown_types[i] = items[i]
		else:
			shown.append(it)
			shown_types.append(items[i])
	if label != null:
		label.text = WorldSkin.t(title + "\n%d / %d" % [items.size(), cap()])
		label.modulate = Color("ffe08a") if is_full() else Color.WHITE


func _process(delta: float) -> void:
	take_cd -= delta
