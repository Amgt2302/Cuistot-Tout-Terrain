class_name Beach
extends RefCounted
## Modèles du monde 2 : LA PLAGE. Même style jouet que la campagne (formes simples, couleurs vives, un peu brillant).
## Le camion est un bar à cocktails : verre givré + coco frappé, fruits, chocolat, chantilly, bonbons coquillages, smoothies.

const SAND := Color("e2bc74")
const SAND_DARK := Color("cda363")
const SEA := Color("3cc6d8")
const SEA_DEEP := Color("1f9fc0")
const PALM_TRUNK := Color("b98a55")
const PALM_LEAF := Color("3fae3a")
const COCO := Color("7a4a2a")
const CONE := Color("e8b064")
const PINK := Color("ff8ac2")
const TURQ := Color("2fc4c4")
const BANANA := Color("ffe14a")
const STRAW := Color("ef3b4a")
const CHOCO := Color("6b3a22")
const CACAO_POD := Color("e98a2a")


# --------------------------------------------------------------- objets

static func item(t: String, n: Node3D) -> bool:
	match t:
		"raw_steak":   # noix de coco
			Models.ball(n, 0.2, COCO, Vector3(0, 0.19, 0), Vector3(1, 0.95, 1))
			for i in 3:
				var a := i * TAU / 3.0
				Models.ball(n, 0.03, Color("3a2212"), Vector3(cos(a) * 0.06, 0.37, sin(a) * 0.06))
			for i in 5:
				var a := i * TAU / 5.0 + 0.3
				Models.box(n, Vector3(0.02, 0.3, 0.02), Color("5c3418"), Vector3(cos(a) * 0.19, 0.2, sin(a) * 0.19), Vector3(0, -rad_to_deg(a), 0))
		"steak":       # coco frappé : demi-noix remplie de lait de coco + paille
			Models.ball(n, 0.19, COCO, Vector3(0, 0.12, 0), Vector3(1, 0.75, 1))
			Models.cyl(n, 0.17, 0.03, Color("fbf6ea"), Vector3(0, 0.25, 0), Vector3.ZERO, -1.0, 16)
			Models.cyl(n, 0.19, 0.025, Color("f4ead6"), Vector3(0, 0.235, 0), Vector3.ZERO, -1.0, 16)
			Models.cyl(n, 0.014, 0.34, PINK, Vector3(0.06, 0.38, 0), Vector3(0, 0, -15))
			Models.ball(n, 0.04, Color("bdf0ff"), Vector3(-0.06, 0.27, 0.04), Vector3(1, 0.7, 1))
		"wheat":       # cannes à sucre
			for i in 3:
				var z := -0.08 + i * 0.08
				for k in 4:
					Models.cyl(n, 0.035, 0.18, Color("b7d36a") if k % 2 == 0 else Color("a6c457"), Vector3(-0.27 + k * 0.19, 0.06, z), Vector3(0, 0, 90))
				Models.ball(n, 0.04, Color("8aa840"), Vector3(-0.08, 0.06, z), Vector3(0.6, 1, 1))
		"flour":       # sac de sucre
			Models.box(n, Vector3(0.34, 0.3, 0.26), Color("fbfbf6"), Vector3(0, 0.15, 0))
			Models.ball(n, 0.12, Color("fbfbf6"), Vector3(0, 0.32, 0), Vector3(1.3, 0.6, 1))
			Models.box(n, Vector3(0.35, 0.08, 0.27), PINK, Vector3(0, 0.14, 0))
			for p in [Vector3(-0.05, 0.36, 0.02), Vector3(0.06, 0.35, -0.03)]:
				Models.box(n, Vector3(0.05, 0.05, 0.05), Color.WHITE, p, Vector3(20, 30, 10))
		"bread":       # verre givré au sucre
			_glass(n, 1.0, Color(0, 0, 0, 0))
		"burger":      # cocktail : verre, liquide en dégradé, ombrelle, ananas, paille
			_glass(n, 1.0, Color("ff9a3a"))
			Models.cyl(n, 0.012, 0.42, TURQ, Vector3(0.05, 0.42, 0), Vector3(0, 0, -14))
			_umbrella_pick(n, Vector3(-0.07, 0.42, 0), 1.0)
			Models.cyl(n, 0.07, 0.03, BANANA, Vector3(0.11, 0.37, 0), Vector3(90, 0, 0), -1.0, 10)
			Models.ball(n, 0.035, STRAW, Vector3(-0.02, 0.4, 0.07))
		"lettuce":     # régime de bananes
			Models.cyl(n, 0.025, 0.3, Color("6a8f2f"), Vector3(0, 0.3, 0))
			for i in 5:
				var a := i * TAU / 5.0
				var b := Models.capsule(n, 0.05, 0.3, BANANA, Vector3(cos(a) * 0.1, 0.18, sin(a) * 0.1), Vector3(0, -rad_to_deg(a), 25))
				b.name = "B%d" % i
				Models.ball(n, 0.02, Color("4a3a20"), Vector3(cos(a) * 0.16, 0.06, sin(a) * 0.16))
		"salad":       # rondelles de banane
			for i in 3:
				Models.cyl(n, 0.1, 0.05, Color("fff1b0"), Vector3(-0.12 + i * 0.12, 0.04 + (i % 2) * 0.02, 0), Vector3(0, 0, 0))
				Models.ball(n, 0.015, Color("c9a85a"), Vector3(-0.12 + i * 0.12, 0.07 + (i % 2) * 0.02, 0))
		"tomato":      # fraise
			_strawberry(n, Vector3(0, 0.15, 0), 1.0)
		"tomato_slice":  # fraises coupées
			for i in 2:
				var p := Vector3(-0.08 + i * 0.16, 0.06, 0)
				Models.ball(n, 0.09, STRAW, p, Vector3(1, 0.6, 1.1))
				Models.ball(n, 0.06, Color("ffd0d4"), p + Vector3(0, 0.035, 0), Vector3(1, 0.3, 1.1))
		"mushroom":    # cabosse de cacao
			Models.ball(n, 0.13, CACAO_POD, Vector3(0, 0.13, 0), Vector3(0.8, 0.8, 1.4))
			for i in 4:
				var a := i * TAU / 4.0
				Models.ball(n, 0.04, Color("c96a1a"), Vector3(cos(a) * 0.09, 0.13 + sin(a) * 0.09, 0), Vector3(0.5, 0.5, 3.0))
			Models.cyl(n, 0.02, 0.08, Color("6a4a2a"), Vector3(0, 0.13, -0.2), Vector3(90, 0, 0))
		"mushroom_slice":  # tablette de chocolat
			Models.box(n, Vector3(0.3, 0.05, 0.2), CHOCO, Vector3(0, 0.03, 0))
			for x in 3:
				for z in 2:
					Models.box(n, Vector3(0.085, 0.03, 0.085), CHOCO.lightened(0.15), Vector3(-0.1 + x * 0.1, 0.065, -0.05 + z * 0.1))
		"cheese":      # chantilly
			Models.cyl(n, 0.13, 0.08, TURQ, Vector3(0, 0.04, 0), Vector3.ZERO, 0.16)
			for i in 3:
				Models.ball(n, 0.14 - i * 0.035, Color("fffdf6"), Vector3(0, 0.12 + i * 0.08, 0), Vector3(1, 0.7, 1))
			Models.cyl(n, 0.03, 0.08, Color("fffdf6"), Vector3(0, 0.36, 0), Vector3.ZERO, 0.0)
		"fish":        # coquillage
			_shell(n, Vector3(0, 0.03, 0), 1.0, Color("ffc6b0"))
		"fish_fried":  # bonbons coquillages
			_shell(n, Vector3(-0.09, 0.03, 0), 0.65, PINK)
			_shell(n, Vector3(0.09, 0.03, 0.03), 0.65, Color("8ad0ff"))
			_shell(n, Vector3(0, 0.1, -0.03), 0.65, Color("ffe14a"))
		"potato":      # ananas
			Models.ball(n, 0.15, Color("f2b234"), Vector3(0, 0.17, 0), Vector3(0.9, 1.15, 0.9))
			for i in 8:
				var a := i * TAU / 8.0
				Models.ball(n, 0.025, Color("c98a1a"), Vector3(cos(a) * 0.13, 0.12 + (i % 2) * 0.1, sin(a) * 0.13))
			for i in 6:
				var a := i * TAU / 6.0
				Models.box(n, Vector3(0.04, 0.18, 0.02), Color("3fae3a"), Vector3(cos(a) * 0.04, 0.4, sin(a) * 0.04), Vector3(0, -rad_to_deg(a), 25))
		"potato_cut":  # rondelles d'ananas
			for i in 3:
				var p := Vector3(-0.11 + i * 0.11, 0.05 + i * 0.03, 0)
				Models.cyl(n, 0.13, 0.04, Color("ffd34a"), p, Vector3(0, 0, 12), -1.0, 12)
				Models.cyl(n, 0.045, 0.045, Color("fff0a8"), p, Vector3(0, 0, 12), -1.0, 8)
		"fries":       # smoothie ananas
			_smoothie(n, Color("ff9f24"), PINK)
			Models.cyl(n, 0.075, 0.025, Color("ffe07a"), Vector3(-0.1, 0.33, 0), Vector3(90, 0, 20), -1.0, 12)
			for i in 3:
				Models.box(n, Vector3(0.03, 0.12, 0.015), PALM_LEAF, Vector3(-0.12 + i * 0.025, 0.43, 0), Vector3(0, 0, 20 - i * 20))
		"fries_banana":  # smoothie banane
			_smoothie(n, Color("ffe27a"), TURQ)
			for i in 2:
				Models.cyl(n, 0.055, 0.025, BANANA, Vector3(-0.1 + i * 0.05, 0.335, 0.02 * i), Vector3(75, 0, 20), -1.0, 12)
				Models.cyl(n, 0.045, 0.03, Color("fff8dc"), Vector3(-0.1 + i * 0.05, 0.335, 0.02 * i), Vector3(75, 0, 20), -1.0, 12)
		"fries_straw":   # smoothie fraise
			_smoothie(n, Color("ff6a86"), Color("fff6ea"))
			_strawberry(n, Vector3(-0.09, 0.36, 0), 0.6)
		_:
			return false
	Models.gloss(n)
	return true


static func _smoothie(n: Node3D, c: Color, straw: Color) -> void:
	Models.cyl(n, 0.1, 0.3, c, Vector3(0, 0.15, 0), Vector3.ZERO, 0.135)
	Models.cyl(n, 0.105, 0.04, Color.WHITE, Vector3(0, 0.02, 0))
	Models.cyl(n, 0.142, 0.03, Color.WHITE, Vector3(0, 0.3, 0))
	Models.cyl(n, 0.12, 0.034, c.lightened(0.3), Vector3(0, 0.302, 0))
	Models.cyl(n, 0.013, 0.3, straw, Vector3(0.05, 0.4, 0), Vector3(0, 0, -12))


## Verre à cocktail (verre clair, bord givré de sucre). liquid.a == 0 : verre vide.
static func _glass(n: Node3D, s: float, liquid: Color) -> void:
	var glass := Models.cyl(n, 0.1 * s, 0.32 * s, Color("d8f4ff"), Vector3(0, 0.16 * s, 0), Vector3.ZERO, 0.14 * s, 14)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.85, 0.96, 1.0, 0.55)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.roughness = 0.1
	glass.material_override = gm
	Models.cyl(n, 0.08 * s, 0.03, Color("cfeefa"), Vector3(0, 0.015, 0))
	Models.cyl(n, 0.145 * s, 0.035, Color("fffdf8"), Vector3(0, 0.32 * s, 0), Vector3.ZERO, -1.0, 14)
	if liquid.a > 0.0:
		Models.cyl(n, 0.095 * s, 0.12 * s, PINK, Vector3(0, 0.09 * s, 0), Vector3.ZERO, 0.115 * s, 12)
		Models.cyl(n, 0.115 * s, 0.13 * s, liquid, Vector3(0, 0.215 * s, 0), Vector3.ZERO, 0.13 * s, 12)


static func _umbrella_pick(n: Node3D, p: Vector3, s: float) -> void:
	Models.cyl(n, 0.008, 0.22 * s, Models.WOOD, p + Vector3(0, 0.1 * s, 0), Vector3(0, 0, 18))
	Models.cyl(n, 0.12 * s, 0.06 * s, PINK, p + Vector3(-0.035 * s, 0.22 * s, 0), Vector3(0, 0, 18), 0.0, 8)


## Shaker en métal (posé sur le bar pendant qu'on prépare le coco frappé).
static func shaker() -> Node3D:
	var n := Node3D.new()
	var steel := Color("c9d3da")
	Models.cyl(n, 0.11, 0.26, steel, Vector3(0, 0.13, 0), Vector3.ZERO, 0.13, 14)
	Models.cyl(n, 0.12, 0.1, steel.lightened(0.15), Vector3(0, 0.31, 0), Vector3.ZERO, 0.09, 14)
	Models.cyl(n, 0.05, 0.06, steel.darkened(0.1), Vector3(0, 0.39, 0))
	Models.ball(n, 0.05, steel.darkened(0.1), Vector3(0, 0.43, 0), Vector3(1, 0.5, 1))
	Models.cyl(n, 0.135, 0.02, TURQ, Vector3(0, 0.26, 0))
	Models.gloss(n)
	return n


static func _cone(n: Node3D, s: float) -> void:
	Models.cyl(n, 0.02 * s, 0.32 * s, CONE, Vector3(0, 0.16 * s, 0), Vector3.ZERO, 0.14 * s)
	for i in 3:
		Models.cyl(n, (0.05 + i * 0.04) * s, 0.012, Color("c98a3a"), Vector3(0, (0.08 + i * 0.08) * s, 0), Vector3.ZERO, -1.0, 10)
	Models.cyl(n, 0.15 * s, 0.03, Color("d99a4a"), Vector3(0, 0.32 * s, 0))


static func _strawberry(n: Node3D, p: Vector3, s: float) -> void:
	Models.ball(n, 0.13 * s, STRAW, p, Vector3(1, 1.1, 1))
	Models.ball(n, 0.09 * s, STRAW, p + Vector3(0, -0.09 * s, 0))
	for i in 6:
		var a := i * TAU / 6.0
		Models.ball(n, 0.012 * s, Color("ffe14a"), p + Vector3(cos(a) * 0.12 * s, -0.02 * s, sin(a) * 0.12 * s))
	for i in 5:
		var a := i * TAU / 5.0
		Models.ball(n, 0.05 * s, Color("3fae3a"), p + Vector3(cos(a) * 0.06 * s, 0.13 * s, sin(a) * 0.06 * s), Vector3(1.4, 0.3, 0.6))


static func _shell(n: Node3D, p: Vector3, s: float, c: Color) -> void:
	Models.ball(n, 0.14 * s, c, p + Vector3(0, 0.03 * s, 0), Vector3(1, 0.45, 0.9))
	for i in 5:
		var a := -0.9 + i * 0.45
		Models.box(n, Vector3(0.02 * s, 0.03 * s, 0.13 * s), c.lightened(0.25), p + Vector3(sin(a) * 0.06 * s, 0.08 * s, cos(a) * 0.06 * s - 0.02 * s), Vector3(0, rad_to_deg(a), 0))
	Models.ball(n, 0.04 * s, c.darkened(0.15), p + Vector3(0, 0.02 * s, -0.12 * s), Vector3(1.4, 0.8, 0.8))


# --------------------------------------------------------------- arbres & plantes

## Cocotier « chargeable » : le pivot Nuts porte les noix (elles tombent quand on le secoue).
static func coco_palm() -> Node3D:
	var root := Node3D.new()
	var body := Models.pivot(root, "Body", Vector3.ZERO)
	_palm(body, 2.6, 0.0)
	var nuts := Models.pivot(body, "Nuts", Vector3(0, 2.55, 0))
	for i in 3:
		var a := i * TAU / 3.0 + 0.5
		Models.ball(nuts, 0.15, COCO, Vector3(cos(a) * 0.17, -0.12, sin(a) * 0.17))
	Models.cyl(body, 0.7, 0.03, SAND_DARK, Vector3(0, 0.015, 0))
	Models.gloss(root)
	return root


static func _palm(n: Node3D, h: float, lean: float) -> void:
	var seg := 6
	var top := Vector3.ZERO
	for i in seg:
		var y := (i + 0.5) * h / seg
		var x := lean * pow(y / h, 2.0)
		Models.cyl(n, 0.16 - i * 0.012, h / seg + 0.03, PALM_TRUNK if i % 2 == 0 else PALM_TRUNK.darkened(0.1), Vector3(x, y, 0), Vector3(0, 0, -rad_to_deg(lean * 0.25)), 0.14 - i * 0.012, 8)
		top = Vector3(x, h, 0)
	for i in 7:
		var a := i * TAU / 7.0
		var leaf := Node3D.new()
		leaf.position = top
		leaf.rotation = Vector3(0, -a, 0)
		n.add_child(leaf)
		for k in 4:
			var d := 0.25 + k * 0.28
			Models.ball_low(leaf, 0.2 - k * 0.025, PALM_LEAF if i % 2 == 0 else PALM_LEAF.lightened(0.12), Vector3(d, -0.05 - k * k * 0.06, 0), Vector3(1.6, 0.18, 0.9 - k * 0.12))
	Models.ball(n, 0.16, PALM_LEAF.darkened(0.2), top + Vector3(0, 0.05, 0))


static func palm_tree(scale_f: float = 1.0) -> Node3D:
	var n := Node3D.new()
	_palm(n, randf_range(2.6, 3.4), randf_range(-0.6, 0.6))
	n.scale = Vector3.ONE * scale_f
	Models.gloss(n)
	return n


## Touffe de cannes à sucre : tiges à nœuds bien marqués, dorées en haut et rosées au pied, longues feuilles qui retombent.
static func sugarcane(ripe: bool) -> Node3D:
	var n := Node3D.new()
	var low := Color("c4677a") if ripe else Color("9ac95a")
	var high := Color("dfe06a") if ripe else Color("a9dc72")
	var leaves := [Color("4fae35"), Color("6cc244"), Color("3d9a34")]
	for i in 4:
		var a := i * TAU / 4.0 + 0.5
		var h: float = ([1.3, 1.08, 1.42, 1.18][i]) * (1.0 if ripe else 0.72)
		var lean := 9.0 + (i % 2) * 4.0
		var st := Node3D.new()
		st.position = Vector3(cos(a), 0, sin(a)) * 0.12
		st.rotation_degrees = Vector3(sin(a) * lean, 0, -cos(a) * lean)
		n.add_child(st)
		# Chaque morceau s'évase un peu vers le haut : ça dessine les nœuds
		for k in 5:
			var col := low.lerp(high, clampf(k / 2.5, 0.0, 1.0))
			Models.cyl(st, 0.036, h / 5.0, col if k % 2 == 0 else col.darkened(0.08), Vector3(0, (k + 0.5) * h / 5.0, 0), Vector3.ZERO, 0.049, 6)
		# Bouquet de feuilles en fontaine au sommet
		for k in 5:
			var up := k == 4
			BeachPlants._put_blade(st, Vector3(0, h * (0.98 if k % 2 == 0 else 0.86), 0), k * TAU / 4.0 + i * 0.6, leaves[(i + k) % 3], [0.4, 0.035, 86.0, 48.0, 0.35, 0.0, true, 3] if up else [0.52, 0.042, 66.0, -52.0, 0.35, 0.0, true, 4])
	Models.gloss(n)
	return n


static func crop_plant(crop: String, ripe: bool) -> Node3D:
	var n := Node3D.new()
	match crop:
		"lettuce":
			BeachPlants.banana_tree(n, ripe)
		"tomato":
			BeachPlants.strawberry_plant(n, ripe)
		_:
			BeachPlants.pineapple_plant(n, ripe)
	Models.gloss(n)
	return n


## Petit cacaoyer (remplace les champignons à cueillir).
static func cacao_bush(n: Node3D) -> void:
	BeachPlants.cacao_small(n)
	Models.gloss(n)


## Gros cacaoyer (remplace le gros champignon rouge).
static func big_cacao(parent: Node3D, s: float) -> void:
	parent.add_child(Models.baked("beach:item:bigcacao%.2f" % s, func() -> Node3D:
		var n := Node3D.new()
		BeachPlants.cacao_big(n, s)
		Models.gloss(n)
		return n))


# --------------------------------------------------------------- postes

## Bar à shakers tiki (remplace le grill) : comptoir en bambou, 3 places en haut, bouteilles au fond.
static func shaker_bar() -> Node3D:
	var n := Node3D.new()
	Models.box(n, Vector3(1.7, 0.85, 0.85), Color("c98f50"), Vector3(0, 0.43, 0))
	for i in 9:
		Models.cyl(n, 0.07, 0.82, Color("d9a865") if i % 2 == 0 else Color("b98245"), Vector3(-0.78 + i * 0.195, 0.42, 0.43))
	Models.box(n, Vector3(1.85, 0.1, 0.95), Color("8a5a2b"), Vector3(0, 0.91, 0))
	Models.box(n, Vector3(1.86, 0.06, 0.96), TURQ, Vector3(0, 0.84, 0))
	for x in [-0.45, 0.0, 0.45]:
		Models.cyl(n, 0.16, 0.03, Color("f4f8fb"), Vector3(x, 0.975, 0))
	# Bouteilles colorées au fond
	var cols := [PINK, Color("ffb020"), TURQ, Color("8ad0ff"), STRAW]
	for i in 5:
		var c: Color = cols[i]
		var b := Models.cyl(n, 0.055, 0.28, c, Vector3(-0.6 + i * 0.3, 1.1, -0.36), Vector3.ZERO, 0.05, 10)
		b.material_override = Models.glow_mat(c, 0.25)
		Models.cyl(n, 0.022, 0.1, c.darkened(0.2), Vector3(-0.6 + i * 0.3, 1.29, -0.36))
	# Petite ombrelle + citron vert
	_umbrella_pick(n, Vector3(0.82, 0.96, 0.3), 1.6)
	Models.ball(n, 0.07, Color("8fd14f"), Vector3(-0.85, 1.0, 0.3))
	Models.gloss(n)
	return n


## Presse à canne (remplace le moulin) : rouleaux qui tournent (pivot Stone).
static func cane_press() -> Node3D:
	var n := Node3D.new()
	Models.box(n, Vector3(1.4, 0.45, 1.2), Models.WOOD, Vector3(0, 0.22, 0))
	var stone := Models.pivot(n, "Stone", Vector3(0, 0.75, 0))
	for x in [-0.22, 0.22]:
		Models.cyl(stone, 0.2, 0.9, Color("9aa4ac"), Vector3(x, 0, 0), Vector3(90, 0, 0), -1.0, 12)
	Models.cyl(stone, 0.05, 0.7, Models.WOOD.darkened(0.2), Vector3(0, 0.35, 0.5), Vector3(0, 0, 90))
	Models.ball(stone, 0.08, Color("e0443a"), Vector3(0.38, 0.35, 0.5))
	Models.box(n, Vector3(0.5, 0.2, 0.4), PINK, Vector3(0, 0.12, 0.85))
	Models.gloss(n)
	return n


## Givreur à verres (remplace le four) : bac de sucre, pile de verres, petite lampe.
static func waffle_maker() -> Node3D:
	var n := Node3D.new()
	Models.box(n, Vector3(1.6, 0.6, 1.4), Color("f4f8fb"), Vector3(0, 0.3, 0))
	Models.box(n, Vector3(1.62, 0.1, 1.42), PINK, Vector3(0, 0.62, 0))
	Models.cyl(n, 0.42, 0.14, Color("e9eef2"), Vector3(-0.25, 0.73, 0), Vector3.ZERO, -1.0, 16)
	Models.cyl(n, 0.38, 0.06, Color("fffdf8"), Vector3(-0.25, 0.8, 0), Vector3.ZERO, -1.0, 16)
	for i in 3:
		var g := Node3D.new()
		g.position = Vector3(0.5, 0.67 + i * 0.05, -0.3 + i * 0.25)
		g.scale = Vector3.ONE * 1.1
		n.add_child(g)
		_glass(g, 1.0, Color(0, 0, 0, 0))
	var glow := Models.box(n, Vector3(0.3, 0.1, 0.05), Color("8ad0ff"), Vector3(0.55, 0.4, 0.71))
	glow.material_override = Models.glow_mat(Color("8ad0ff"), 1.5)
	Models.gloss(n)
	return n


## Crèmerie (remplace la fromagerie) : cuve + fouet.
static func creamery() -> Node3D:
	var n := Node3D.new()
	Models.cyl(n, 0.6, 0.9, Color("f4f8fb"), Vector3(0, 0.55, 0), Vector3.ZERO, 0.65, 20)
	Models.cyl(n, 0.62, 0.1, TURQ, Vector3(0, 0.15, 0), Vector3.ZERO, -1.0, 20)
	var wheel := Models.cyl(n, 0.4, 0.2, Color("fffdf6"), Vector3(0, 1.1, 0), Vector3.ZERO, 0.1, 18)
	wheel.name = "Wheel"
	Models.cyl(n, 0.03, 0.6, Color("9aa4ac"), Vector3(0, 1.4, 0))
	Models.gloss(n)
	return n


## Confiserie (remplace la friteuse) : distributeur de bonbons, socle rouge, bocal en verre et molette blanche qui tourne.
static func candy_pot() -> Node3D:
	var n := Node3D.new()
	var red := Color("e8202a")
	var white := Color("fbfbf7")
	# Socle rouge et son rebord
	Models.cyl(n, 0.62, 0.95, red, Vector3(0, 0.475, 0), Vector3.ZERO, 0.54, 28)
	Models.cyl(n, 0.57, 0.08, red.lightened(0.12), Vector3(0, 0.97, 0), Vector3.ZERO, 0.57, 28)
	# Bonbons : un tas en 4 étages, un peu en désordre
	var cols := [Color("2f7ff0"), Color("ffd21f"), Color("f0303a"), Color("35b54a"), Color("ff8a1f"), Color("a04ad8")]
	var k := 0
	for lay: Array in [[10, 0.35, 1.06], [5, 0.17, 1.06], [10, 0.33, 1.18], [5, 0.16, 1.2], [8, 0.29, 1.3], [3, 0.12, 1.33], [4, 0.2, 1.41]]:
		for i in int(lay[0]):
			var a: float = i * TAU / float(lay[0]) + k * 0.37
			var b := Models.ball_low(n, 0.092, cols[(k * 5 + i * 2 + i / 3) % 6], Vector3(cos(a) * lay[1], float(lay[2]) + 0.018 * ((i * 7) % 3 - 1), sin(a) * lay[1]), Vector3(1.0, 0.72, 1.0), 10, 5)
			b.rotation_degrees = Vector3((i * 47) % 50 - 25, 0, (i * 83) % 60 - 30)
		k += 1
	# Bocal en verre à facettes, retourné
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.8, 0.95, 1.0, 0.26)
	glass.roughness = 0.08
	for g: Array in [[0.48, 0.74, 1.38, 0.46], [0.46, 0.08, 1.79, 0.38]]:
		var j := Models.cyl(n, g[0], g[1], Color.WHITE, Vector3(0, g[2], 0), Vector3.ZERO, g[3], 10)
		j.material_override = glass
		j.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Façade arrondie, trou de sortie et petit bac
	Models.box(n, Vector3(0.5, 0.5, 0.2), red.darkened(0.06), Vector3(0, 0.33, 0.56))
	Models.cyl(n, 0.25, 0.2, red.darkened(0.06), Vector3(0, 0.58, 0.56), Vector3(90, 0, 0), -1.0, 20)
	Models.cyl(n, 0.13, 0.03, Color("7a0c14"), Vector3(0, 0.24, 0.665), Vector3(90, 0, 0), -1.0, 16)
	Models.cyl(n, 0.3, 0.07, red, Vector3(0, 0.05, 0.72), Vector3.ZERO, -1.0, 20)
	Models.cyl(n, 0.25, 0.02, Color("a8141c"), Vector3(0, 0.09, 0.73), Vector3.ZERO, -1.0, 20)
	for i in 3:
		Models.ball(n, 0.075, cols[i * 2 % 6], Vector3(-0.11 + i * 0.11, 0.14, 0.78 + (i % 2) * 0.06), Vector3(1, 0.72, 1))
	# Grosse molette blanche à 5 branches
	var knob := Node3D.new()
	knob.name = "Knob"
	knob.position = Vector3(0, 0.56, 0.72)
	n.add_child(knob)
	Models.cyl(knob, 0.13, 0.14, white, Vector3.ZERO, Vector3(90, 0, 0), -1.0, 16)
	for i in 5:
		var a := i * TAU / 5.0 + PI / 2.0
		Models.box(knob, Vector3(0.17, 0.115, 0.12), white, Vector3(cos(a), sin(a), 0) * 0.17, Vector3(0, 0, rad_to_deg(a)))
	return n


## Mixeur à smoothies (remplace la friterie).
static func blender() -> Node3D:
	var n := Node3D.new()
	Models.box(n, Vector3(1.3, 0.8, 0.9), Color("f4f8fb"), Vector3(0, 0.4, 0))
	Models.box(n, Vector3(1.32, 0.12, 0.92), TURQ, Vector3(0, 0.18, 0))
	Models.cyl(n, 0.2, 0.15, Color("3a3a3a"), Vector3(0, 0.88, 0))
	var jar := Models.cyl(n, 0.17, 0.5, Color("ffb3d9"), Vector3(0, 1.2, 0), Vector3.ZERO, 0.22)
	jar.name = "Jar"
	Models.cyl(n, 0.23, 0.06, Color("3a3a3a"), Vector3(0, 1.47, 0))
	var basket := Models.pivot(n, "Basket", Vector3(0, 1.0, 0))
	basket.scale = Vector3.ONE
	Models.gloss(n)
	return n


# --------------------------------------------------------------- animaux & secrets

static func crab() -> Node3D:
	var n := Node3D.new()
	var r := Color("ef5a3a")
	Models.ball(n, 0.2, r, Vector3(0, 0.15, 0), Vector3(1.3, 0.7, 1.0))
	for side in [-1, 1]:
		Models.cyl(n, 0.02, 0.12, r, Vector3(0.07 * side, 0.28, 0.12))
		Models.ball(n, 0.04, Color.WHITE, Vector3(0.07 * side, 0.35, 0.12))
		Models.ball(n, 0.02, Color("1a1a1a"), Vector3(0.07 * side, 0.36, 0.15))
		Models.ball(n, 0.09, r, Vector3(0.3 * side, 0.18, 0.15), Vector3(1, 0.7, 1.2))
		for k in 3:
			Models.cyl(n, 0.018, 0.2, r.darkened(0.15), Vector3(0.22 * side, 0.07, -0.08 + k * 0.08), Vector3(0, 0, 60 * side))
	Models.gloss(n)
	return n


## Bouteille à la mer à moitié enfouie dans le sable.
static func bottle() -> Node3D:
	var n := Node3D.new()
	var glass := Models.cyl(n, 0.11, 0.38, Color("7fe0c8"), Vector3(0, 0.12, 0), Vector3(70, 20, 0))
	glass.transparency = 0.2
	Models.cyl(n, 0.045, 0.14, Color("7fe0c8"), Vector3(0, 0.2, 0.25), Vector3(70, 20, 0))
	Models.cyl(n, 0.05, 0.06, Color("a8763f"), Vector3(0, 0.23, 0.32), Vector3(70, 20, 0))
	Models.box(n, Vector3(0.12, 0.2, 0.02), Color("fff1c4"), Vector3(0, 0.12, 0), Vector3(70, 20, 0))
	Models.gloss(n)
	return n


# --------------------------------------------------------------- décor

static func beach_hut(w: float, d: float, h: float) -> Node3D:
	var n := Node3D.new()
	var col: Color = [Color("ffd0e0"), Color("bdf0f0"), Color("fff1b0"), Color("d8f0c0")][randi() % 4]
	for x in [-w / 2.0 + 0.1, w / 2.0 - 0.1]:
		for z in [-d / 2.0 + 0.1, d / 2.0 - 0.1]:
			Models.cyl(n, 0.08, 0.8, PALM_TRUNK, Vector3(x, 0.4, z))
	Models.box(n, Vector3(w, h, d), col, Vector3(0, 0.8 + h / 2.0, 0))
	for i in int(w / 0.3):
		Models.box(n, Vector3(0.04, h, 0.02), col.darkened(0.08), Vector3(-w / 2.0 + 0.15 + i * 0.3, 0.8 + h / 2.0, d / 2.0 + 0.01))
	Models.prism(n, Vector3(w + 0.5, 1.0, d + 0.5), Color("d9b25f"), Vector3(0, 0.8 + h + 0.5, 0))
	Models.box(n, Vector3(0.5, 0.8, 0.05), Color("7a4e2d"), Vector3(0, 0.8 + 0.4, d / 2.0 + 0.03))
	Models.gloss(n)
	return n


static func lighthouse() -> Node3D:
	var n := Node3D.new()
	for i in 6:
		Models.cyl(n, 0.9 - i * 0.07, 1.0, Color("e0443a") if i % 2 == 0 else Color.WHITE, Vector3(0, 0.5 + i, 0), Vector3.ZERO, 0.83 - i * 0.07, 14)
	var lamp := Models.cyl(n, 0.42, 0.6, Color("fff2a8"), Vector3(0, 6.3, 0))
	lamp.material_override = Models.glow_mat(Color("fff2a8"), 2.0)
	Models.cyl(n, 0.55, 0.5, Color("e0443a"), Vector3(0, 6.85, 0), Vector3.ZERO, 0.0, 14)
	return n


static func umbrella(parent: Node3D, pos: Vector3) -> void:
	var c1: Color = [PINK, TURQ, Color("ffd23f"), Color("ff8a4a")][randi() % 4]
	Models.cyl(parent, 0.04, 2.0, Color.WHITE, pos + Vector3(0, 1.0, 0), Vector3(0, 0, 6))
	for i in 8:
		var a := i * TAU / 8.0
		var piv := Node3D.new()
		piv.position = pos + Vector3(0.1, 2.0, 0)
		piv.rotation = Vector3(0, -a, 0)
		parent.add_child(piv)
		Models.box(piv, Vector3(0.9, 0.04, 0.38), c1 if i % 2 == 0 else Color.WHITE, Vector3(0.45, -0.18, 0), Vector3(0, 0, -20))
	var towel := Models.box(parent, Vector3(0.8, 0.02, 1.6), c1, pos + Vector3(0.9, 0.02, 0.4), Vector3(0, randf_range(-20, 20), 0))
	towel.name = "Towel"


static func starfish(parent: Node3D, pos: Vector3) -> void:
	var c: Color = [Color("ff8a4a"), PINK, Color("ffd23f")][randi() % 3]
	for i in 5:
		var a := i * TAU / 5.0
		Models.ball(parent, 0.07, c, pos + Vector3(cos(a) * 0.08, 0.03, sin(a) * 0.08), Vector3(1.6, 0.35, 0.6)).rotation.y = -a


static func bamboo_fence(length: float, horizontal: bool) -> Node3D:
	var n := Node3D.new()
	var posts := int(ceil(length / 0.7)) + 1
	for i in posts:
		var o := -length / 2.0 + i * (length / float(posts - 1))
		var p := Vector3(o, 0.45, 0) if horizontal else Vector3(0, 0.45, o)
		Models.cyl(n, 0.07, 0.9, Color("c8b26a"), p)
		Models.cyl(n, 0.075, 0.04, Color("9a8a4a"), p + Vector3(0, 0.15, 0))
	for y in [0.45, 0.75]:
		var s := Vector3(length, 0.05, 0.05) if horizontal else Vector3(0.05, 0.05, length)
		Models.box(n, s, Color("e8d9a8"), Vector3(0, y, 0))
	return n


static func tropical_bush(parent: Node3D, pos: Vector3, s: float) -> void:
	Models.ball(parent, 0.55 * s, Color("2f9a4a"), pos + Vector3(0, 0.42 * s, 0), Vector3(1.1, 0.9, 1.1))
	Models.ball(parent, 0.38 * s, Color("3fb35a"), pos + Vector3(0.25 * s, 0.72 * s, 0.1), Vector3.ONE)
	for i in 3:
		var a := randf() * TAU
		Models.ball(parent, 0.07 * s, [PINK, Color("ffd23f"), Color("ff6a4a")][i], pos + Vector3(cos(a) * 0.45 * s, 0.6 * s, sin(a) * 0.45 * s))


## Décoration du camion-bar : rayures roses/turquoise et cocktail géant sur la cabine.
static func decorate_truck(truck: Node3D) -> void:
	var cone := Node3D.new()
	cone.position = Vector3(-2.0, 2.65, 0)
	cone.scale = Vector3.ONE * 2.6
	truck.add_child(cone)
	item("burger", cone)
	for m in truck.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var mat := mi.material_override as StandardMaterial3D
		if mat == null and mi.mesh != null and mi.mesh.surface_get_material(0) != null:
			mat = mi.mesh.surface_get_material(0) as StandardMaterial3D
		if mat == null:
			continue
		var c := mat.albedo_color
		if c.is_equal_approx(Models.RED):
			mi.material_override = Models.mat(TURQ)
		elif c.is_equal_approx(Models.WHITE):
			mi.material_override = Models.mat(Color("ffe6f0"))
