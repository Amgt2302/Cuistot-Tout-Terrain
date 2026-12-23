class_name Runner
extends Employee
## Livreur : ramasse les ingrédients prêts (steaks, salade, fromage, poisson...) et les apporte au camion.
## Quand il n'y a rien à livrer, il vide les cagettes et porte les ingrédients bruts aux machines.

const RAW := ["lettuce", "tomato", "potato", "mushroom", "milk", "fish", "raw_steak"]
const LOAD := 4
## Ce que devient chaque ingrédient brut une fois passé à la machine.
const BECOMES := {"lettuce": ["salad"], "tomato": ["tomato_slice"], "mushroom": ["mushroom_slice"], "milk": ["cheese"], "fish": ["fish_fried"], "raw_steak": ["steak"], "potato": ["fries", "fries_banana", "fries_straw", "potato_cut"]}

var unloading: bool = false
var want: String = ""


func _make_model() -> Node3D:
	var m := KayModel.new("Rogue_Hooded")
	m.add_cap(Color("3a7bd5"))
	m.add_apron(Color("f4f1ea"))
	return m


func capacity() -> int:
	return 6


func _wait_reason() -> String:
	return "Machine pleine" if raw_wait > 0.0 and give_back == null else super()


func collects(t: String) -> bool:
	if to_blender and t in Recipes.TOPPINGS:
		return t == want and count(t) < _blender_room(t)
	return t == want and (count(t) < _need(t) if t in RAW else main.staff_room(t) > 0)


## Combien de cet ingrédient brut il doit encore apporter à la machine : juste de quoi remplir la part des employés,
## moins ce qui est déjà prêt par terre ou porté par un collègue. Le reste attend dans la cagette, pour le chef.
func _need(t: String) -> int:
	var room := 0
	var ready := 0
	for out: String in BECOMES[t]:
		if out in Recipes.open_ingredients():
			room = maxi(room, main.staff_room(out))
		ready += main.count_pickups_type(out)
	for h in main.helpers():
		if h != self:
			ready += h.count(t)
	return room - ready


## Évite que les deux livreurs courent après le même objet.
func _taken(p: Pickup) -> bool:
	for h in main.helpers():
		if h != self and h is Runner and (h as Runner).goal == p:
			return true
	return false


func is_baker() -> bool:
	return false


var to_blender := false       # Plage : il porte ses fruits coupés au mixeur (sinon : au barnum)
var goal: Pickup = null
var east_only: bool = false   # le 2e livreur s'occupe des chèvres et du lac
var crate: Crate = null       # cagette qu'il est en train de vider
var crate_turn: bool = false  # après une livraison au camion, c'est le tour d'une cagette pleine
var give_back: Crate = null    # cagette où il rapporte ce que la machine refuse
var raw_wait: float = 0.0     # temps passé devant une machine pleine
## Un vrai employé, pas une machine : de temps en temps il change de poste préféré,
## il ne remplit pas toujours dans le même ordre, et il laisse parfois un coin au chef.
static var variety := true    # coupé par les tests qui mesurent les livraisons
const SPOTS := ["potager", "forêt", "chèvres", "lac", "cuisine"]
var skip_spot := ""           # coin qu'il laisse au chef en ce moment
var skip_t: float = 0.0
var focus_spot := ""          # poste où il travaille surtout en ce moment


## Coin de la carte d'une position.
static func spot_of(p: Vector3) -> String:
	if p.x < -12.0:
		return "forêt"
	if p.x > 14.0:
		return "lac"
	if p.z > 6.0:
		return "chèvres" if p.x > 6.0 else "potager"
	if p.x > 6.0 and p.z > 5.0:
		return "chèvres"
	return "cuisine"


func _skips(p: Vector3) -> bool:
	return variety and skip_spot != "" and spot_of(p) == skip_spot


func _update_variety(dt: float) -> void:
	if not variety:
		skip_spot = ""
		focus_spot = ""
		return
	skip_t -= dt
	if skip_t <= 0.0:
		# Toutes les 40 à 80 s il change de poste : un coin préféré, et parfois un coin laissé au chef
		skip_t = randf_range(40.0, 80.0)
		focus_spot = SPOTS[randi() % SPOTS.size()]
		skip_spot = ""
		if randf() < 0.6:
			var others: Array = SPOTS.filter(func(x: String) -> bool: return x != focus_spot and x != "cuisine")
			skip_spot = others[randi() % others.size()]


func _raw_held() -> String:
	for t in stack:
		if t in RAW:
			return t
	return ""


## Cagette à vider : un ingrédient que sa machine peut prendre.
## urgent = seulement une cagette pleine (elle bloque l'automatisme) : sinon, livrer le camion passe avant.
func _pick_crate(urgent: bool) -> Crate:
	var list: Array = main.crates.duplicate()
	if variety:
		list.shuffle()
		# Le poste préféré d'abord
		list.sort_custom(func(a: Crate, b: Crate) -> bool: return spot_of(a.position) == focus_spot and spot_of(b.position) != focus_spot)
	for cr in list:
		if east_only and cr.position.x < 6.0:
			continue
		if _skips(cr.position):
			continue
		for t in cr.items:
			var d: Station = main.dest_for(t)
			if d == null or not d.accepts(t) or (t in Recipes.TOPPINGS and main.staff_room(t) <= 0):
				continue
			if urgent and not cr.is_full():
				continue
			if t in RAW and _need(t) <= 0:
				continue
			want = t
			return cr
	return null


func _crate_ok() -> bool:
	if crate == null or not is_instance_valid(crate) or not crate.items.has(want):
		return false
	var d: Station = main.dest_for(want)
	return d != null and d.accepts(want) and (not want in RAW or count(want) < _need(want))


## Places encore libres au mixeur pour ce fruit.
func _blender_room(t: String) -> int:
	var b := main.friterie as Blender
	return b.max_in - int(b.stock[t]) if b.accepts(t) else 0


## Trajet des fruits coupés : ce qui manque le plus passe d'abord (smoothie d'un parfum, ou morceaux au barnum).
## null : rien à faire de ce côté.
func _fruit_trip() -> Variant:
	var b := main.friterie as Blender
	var cr: Crate = main.crate_fruit
	if want in Recipes.TOPPINGS and crate == cr and not unloading and cr.has_any(want) and count(want) < LOAD and not is_full() and collects(want):
		return cr.zone
	if to_blender:
		for t: String in stack:
			if b.accepts(t):
				return b.zone
		to_blender = false      # tout est posé (ou le mixeur est plein : le reste ira au barnum)
		want = ""
	if not stack.is_empty() or goal != null or unloading:
		return null
	var low := 4
	for t: String in Recipes.TOPPINGS:
		if not cr.has_any(t):
			continue
		var out: String = Blender.OUT[t]
		var smoothies: int = b._smoothies(out) + int(b.stock[t])
		var pieces: int = main.counter.count(t)
		for h in main.helpers():
			if h != self:
				if h is Runner and (h as Runner).to_blender:
					smoothies += h.count(t)
				else:
					pieces += h.count(t)
		if smoothies < low and _blender_room(t) > 0 and main.staff_room(out) > 0:
			low = smoothies
			want = t
			to_blender = true
			crate = cr
		if pieces < mini(low, 3) and main.staff_room(t) > 0:
			low = pieces
			want = t
			to_blender = false
			crate = cr
	return cr.zone if low < 4 else null


func _decide() -> Vector3:
	# Ingrédients bruts dans les bras : direction la machine (on finit de charger d'abord)
	var raw := _raw_held()
	if raw != "":
		if _crate_ok() and count(want) < LOAD and not is_full():
			return crate.zone
		crate = null
		want = ""
		var d: Station = main.dest_for(raw)
		if d != null:
			if give_back != null:
				# La machine n'en veut toujours pas : il rapporte le tout à la cagette et passe à autre chose
				if d.accepts(raw):
					give_back = null
					return d.zone
				if main.flat_dist(position, give_back.zone) < 0.9:
					for t in stack.duplicate():
						if t in give_back.types:
							take_item(t)
							give_back.store(t)
					give_back = null
					raw_wait = 0.0
					return position
				return give_back.zone
			if not d.accepts(raw):
				if main.flat_dist(position, d.zone) < 2.0:
					raw_wait += get_process_delta_time()
					if raw_wait > 4.0:
						give_back = main.crate_for(raw)
				return d.zone + Vector3(0.8, 0, 0.8)   # machine pleine : il attend un peu à côté
			raw_wait = 0.0
			return d.zone
	# Fruits coupés (Plage) : de la cagette au mixeur, ou au barnum pour les morceaux
	if main.crate_fruit != null:
		var f: Variant = _fruit_trip()
		if f is Vector3:
			return f
	give_back = null
	raw_wait = 0.0
	_update_variety(get_process_delta_time())
	if stack.is_empty():
		if unloading:
			crate_turn = true
		unloading = false
	if is_full():
		unloading = true
	# Tournée de cagette commencée : on la finit (sinon il repart dès qu'un steak traîne)
	if stack.is_empty() and goal == null:
		if _crate_ok():
			return crate.zone
		if crate_turn:
			crate = _pick_crate(true)
			if crate != null:
				crate_turn = false
				return crate.zone
	# On garde l'objet choisi tant qu'il est encore par terre
	if goal != null and (not is_instance_valid(goal) or not goal in main.pickups or main.staff_room(goal.type) <= 0):
		goal = null
	if goal == null and not unloading:
		var bd := 999.0
		# Tas au sol par type : un gros tas bloque la machine qui le produit, il devient prioritaire
		var piles := {}
		for p in main.pickups:
			piles[p.type] = int(piles.get(p.type, 0)) + 1
		for p in main.pickups:
			if east_only and p.position.x < 6.0:
				continue
			if _skips(p.position):
				continue
			if p.type in Recipes.ingredients() and main.staff_room(p.type) > 0 and not _taken(p):
				# Priorité à ce qui manque le plus dans le camion, puis au plus proche
				var n: int = main.counter.count(p.type) + count(p.type)
				var d: float = main.flat_dist(p.position, position) + n * 5.0 - (15.0 if n == 0 else 0.0)
				if int(piles[p.type]) >= 6:
					d -= 25.0
				if variety:
					d += randf_range(0.0, 8.0)   # il ne remplit pas toujours dans le même ordre
					if spot_of(p.position) == focus_spot:
						d -= 12.0
				if d < bd:
					bd = d
					goal = p
	if goal != null and not unloading:
		want = goal.type
		return goal.position
	want = ""
	if stack.size() > 0:
		unloading = true
		# Barnum plein pour ce qu'il porte : il patiente un peu, puis va à la poubelle (jamais par terre)
		return _to_counter(5.0)
	crate = _pick_crate(false)
	if crate != null:
		return crate.zone
	return idle_spot
