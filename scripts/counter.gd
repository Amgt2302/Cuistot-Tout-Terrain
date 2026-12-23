class_name Counter
extends Station
## Préparation sous le barnum derrière le camion (PRÉPA) ; on sert à la fenêtre du camion (SERVICE).

const MAX := 20   # stock du barnum au maximum (3 agrandissements achetés)
const BASE := 8   # stock de départ : 8 de chaque ingrédient, +4 par agrandissement


## Places par ingrédient : 8, 12, 16 puis 20 avec la boutique (« Barnum plus grand »).
static func cap() -> int:
	return min(BASE + 4 * Game.shop_level("barnum_plus"), MAX)

const RESERVE := 20   # frigos de la réserve (pad « RÉSERVE ») : 20 de plus par ingrédient
const RESERVE_POS := Vector3(0, 0, -4.4)   # derrière le barnum (relatif)

var stock: Dictionary = {}
var reserve: Dictionary = {}
var refill_t: float = 0.0
var display: Node3D
var needs_server: bool = false
var missing: String = ""
var t: float = 0.0
var serve_spot: Vector3
var bread_delivered: int = 0
var received: Dictionary = {}

var bread: int:
	get:
		return int(stock.get("bread", 0))
	set(v):
		stock["bread"] = v
		_refresh()
var steak: int:
	get:
		return int(stock.get("steak", 0))
	set(v):
		stock["steak"] = v
		_refresh()


func _ready() -> void:
	deposit_r = 1.3
	setup_zone(Vector3(0, 0, 0.3), Vector3.ZERO, "PRÉPA")
	serve_spot = World.SERVE_SPOT
	var pad := Models.zone_pad(main, Vector3(serve_spot.x, 0.86, serve_spot.z), "SERVICE", 0.5)
	pad.name = "ServePad"
	display = Node3D.new()
	add_child(display)
	label = Models.label(self, "", Vector3(0, 4.3, -0.5), 36)
	_refresh()


func count(t_: String) -> int:
	return int(stock.get(t_, 0))


func in_reserve(t_: String) -> int:
	return int(reserve.get(t_, 0))


func has_reserve() -> bool:
	return Game.has("reserve")


func accepts(t_: String) -> bool:
	if not t_ in Recipes.ingredients():
		return false
	return count(t_) < cap() or (has_reserve() and in_reserve(t_) < RESERVE)


func deposit(t_: String) -> void:
	if count(t_) >= cap() and has_reserve():
		# Barnum plein : ça part au frigo, il ressortira tout seul
		reserve[t_] = in_reserve(t_) + 1
		received[t_] = int(received.get(t_, 0)) + 1
		_update_label()
		return
	stock[t_] = count(t_) + 1
	received[t_] = int(received.get(t_, 0)) + 1
	if t_ == "bread":
		bread_delivered += 1
	_refresh()


func drop_point() -> Vector3:
	return position + Vector3(0, 1.1, -1.3)


func can_serve(r: Dictionary = {}) -> bool:
	return missing_for(r).is_empty()


func missing_for(r: Dictionary) -> Array:
	if r.is_empty():
		r = Recipes.classic()
	var out := []
	for i in r["items"]:
		if count(i) < r["items"].count(i) and not i in out:
			out.append(i)
	return out


func serve(r: Dictionary = {}) -> void:
	if r.is_empty():
		r = Recipes.classic()
	for i in r["items"]:
		stock[i] = count(i) - 1
	_refresh()


func _refresh() -> void:
	if display == null:
		return
	for c in display.get_children():
		c.queue_free()
	# Chaque ingrédient a sa petite pile sur le plan de travail au fond du camion
	var i := 0
	var all := Recipes.ingredients()
	for ing in all:
		var n: int = min(count(ing), 3)
		for k in n:
			var it := Models.item(ing)
			it.scale = Vector3.ONE * 0.75
			it.position = Vector3(-2.2 + i * 4.4 / all.size(), 0.96 + k * 0.12, -1.3)
			display.add_child(it)
		i += 1
	_update_label()


func _update_label() -> void:
	if needs_server:
		label.text = WorldSkin.t("VA À LA FENÊTRE\nPOUR SERVIR !")
		label.modulate = Color("ff6b5a")
		return
	var parts := []
	var smoothies := WorldSkin.beach() and Recipes.ingredient_open("fries")
	for ing in Recipes.open_ingredients():
		if not (smoothies and ing in Recipes.FLAVORS):
			parts.append("%s %d" % [Recipes.label_of(ing), count(ing)])
	var lines := []
	for k in range(0, parts.size(), 3):
		lines.append("  ".join(parts.slice(k, k + 3)))
	var txt := "\n".join(lines)
	if smoothies:
		txt += "\nSmoothies : ananas %d  banane %d  fraise %d" % [count("fries"), count("fries_banana"), count("fries_straw")]
	if has_reserve():
		var tot := 0
		for v in reserve.values():
			tot += int(v)
		txt += "\nRéserve : %d" % tot
	if missing != "":
		txt = "MANQUE : " + missing + "\n" + txt
		label.modulate = Color("ffd0a0")
	else:
		label.modulate = Color.WHITE
	label.text = WorldSkin.t(txt)


func _process(delta: float) -> void:
	t += delta
	# La réserve remplit le barnum dès qu'il y a de la place
	if has_reserve() and not reserve.is_empty():
		refill_t -= delta
		if refill_t <= 0.0:
			refill_t = 0.35
			for ing in reserve.keys():
				if in_reserve(ing) > 0 and count(ing) < cap():
					reserve[ing] = in_reserve(ing) - 1
					if in_reserve(ing) <= 0:
						reserve.erase(ing)
					stock[ing] = count(ing) + 1
					_refresh()
					if main != null:
						main._fly_item(ing, to_global(RESERVE_POS + Vector3(0, 1.4, 0)), drop_point())
					break
	_update_label()
	label.scale = Vector3.ONE * ((1.0 + abs(sin(t * 6.0)) * 0.12) if needs_server else 1.0)
