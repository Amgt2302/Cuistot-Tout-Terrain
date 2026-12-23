class_name Props
extends RefCounted
## Modèles des nouvelles zones de la campagne (potager, forêt, chèvres, lac), style jouet.

const LEAF := Color("3cbf1e")
const TOMATO := Color("ee3b2f")
const CHEESE := Color("ffc93c")
const STEEL := Color("c9d2d9")


# --------------------------------------------------------------- objets

static func item(t: String, n: Node3D) -> void:
	match t:
		"tomato":
			Models.ball(n, 0.17, TOMATO, Vector3(0, 0.16, 0), Vector3(1, 0.85, 1))
			for i in 5:
				var a := i * TAU / 5.0
				Models.ball(n, 0.05, Color("2f9a2a"), Vector3(cos(a) * 0.06, 0.29, sin(a) * 0.06), Vector3(1.4, 0.35, 0.6))
			Models.cyl(n, 0.018, 0.07, Color("2f7a22"), Vector3(0, 0.32, 0))
			Models.ball(n, 0.04, Color("ff9a8a"), Vector3(0.08, 0.22, 0.1), Vector3(1, 0.6, 0.6))
		"salad":
			# Trois belles feuilles posées en éventail, la plus claire dessus
			Models.leaf(n, Color("3fae22"), Vector3(-0.02, 0.01, -0.03), 20.0, 1.0)
			Models.leaf(n, Color("56c531"), Vector3(0.02, 0.035, 0.03), -35.0, 0.92)
			Models.leaf(n, Color("7fdb4a"), Vector3(0.0, 0.06, 0.0), 75.0, 0.82)
		"tomato_slice":
			for i in 3:
				Models.cyl(n, 0.14, 0.04, TOMATO, Vector3(-0.1 + i * 0.1, 0.03 + i * 0.03, 0), Vector3(0, 0, 0), -1.0, 16)
				Models.cyl(n, 0.1, 0.045, Color("ff8a72"), Vector3(-0.1 + i * 0.1, 0.031 + i * 0.03, 0), Vector3.ZERO, -1.0, 12)
		"mushroom":
			Models.cyl(n, 0.07, 0.18, Color("f3e6cc"), Vector3(0, 0.09, 0), Vector3.ZERO, 0.06)
			Models.ball(n, 0.17, Color("9a5a2c"), Vector3(0, 0.2, 0), Vector3(1, 0.62, 1))
			Models.ball(n, 0.03, Color("f7ead2"), Vector3(0.07, 0.29, 0.05))
		"mushroom_slice":
			for i in 4:
				var p := Vector3(-0.12 + (i % 2) * 0.2, 0.03 + (i / 2) * 0.04, -0.05 + (i / 2) * 0.1)
				Models.ball(n, 0.09, Color("eadbbd"), p, Vector3(1.2, 0.3, 1))
				Models.ball(n, 0.09, Color("9a5a2c"), p + Vector3(0, 0.0, -0.04), Vector3(1.2, 0.32, 0.5))
		"milk":
			Models.box(n, Vector3(0.24, 0.34, 0.24), Color("fbfbfb"), Vector3(0, 0.17, 0))
			Models.prism(n, Vector3(0.24, 0.12, 0.24), Color("fbfbfb"), Vector3(0, 0.4, 0))
			Models.box(n, Vector3(0.245, 0.11, 0.245), Color("4fa3e0"), Vector3(0, 0.14, 0))
			Models.ball(n, 0.04, Color("4fa3e0"), Vector3(0, 0.27, 0.12), Vector3(1, 1, 0.3))
		"cheese":
			# Part de fromage posée à plat : s'empile bien
			Models.prism(n, Vector3(0.42, 0.34, 0.13), CHEESE, Vector3(0, 0.065, 0), Vector3(90, 0, 0))
			for p in [Vector3(-0.08, 0.135, 0.05), Vector3(0.06, 0.135, -0.06), Vector3(0.0, 0.135, 0.1)]:
				Models.ball(n, 0.035, Color("e8a91f"), p, Vector3(1, 0.3, 1))
		"fish":
			Models.ball(n, 0.16, Color("6f9fc2"), Vector3(0, 0.12, 0), Vector3(1.6, 0.75, 0.55))
			Models.ball(n, 0.12, Color("dfeaf2"), Vector3(0, 0.08, 0), Vector3(1.6, 0.5, 0.5))
			Models.prism(n, Vector3(0.18, 0.2, 0.05), Color("5a8bb0"), Vector3(-0.3, 0.12, 0), Vector3(0, 0, 90))
			Models.ball(n, 0.03, Color("1a1a1a"), Vector3(0.18, 0.16, 0.07))
		"fish_fried":
			# Filet de poisson pané : corps doré en forme de poisson, queue, chapelure et rondelle de citron
			var gold := Color("e3a347")
			Models.ball(n, 0.15, gold, Vector3(0.02, 0.065, 0), Vector3(1.55, 0.42, 0.85))
			Models.ball(n, 0.11, Color("f0bd62"), Vector3(0.0, 0.1, 0), Vector3(1.6, 0.25, 0.8))
			Models.prism(n, Vector3(0.17, 0.2, 0.06), gold.darkened(0.08), Vector3(-0.27, 0.06, 0), Vector3(90, 90, 0))
			for i in 7:
				var a := i * 2.1
				Models.ball(n, 0.022, Color("c9842e"), Vector3(cos(a) * 0.1 * (1 + i % 2), 0.125, sin(a) * 0.05), Vector3(1, 0.5, 1))
			Models.cyl(n, 0.06, 0.02, Color("fff07a"), Vector3(0.14, 0.14, 0.05), Vector3(0, 0, 20))
			Models.cyl(n, 0.045, 0.022, Color("fffbe0"), Vector3(0.14, 0.142, 0.05), Vector3(0, 0, 20))
		"potato":
			Models.ball(n, 0.15, Color("c8955a"), Vector3(0, 0.12, 0), Vector3(1.3, 0.8, 1.0))
			for p in [Vector3(0.08, 0.2, 0.06), Vector3(-0.1, 0.17, -0.04), Vector3(0.02, 0.13, 0.13)]:
				Models.ball(n, 0.02, Color("8a5e34"), p)
		"potato_cut":
			# Bâtonnets crus coupés sur la planche (la couleur suit le légume du monde)
			var col := Color("f4e2a8")
			if WorldSkin.beach():
				col = Color("ffd23f")      # morceaux d'ananas
			elif WorldSkin.desert():
				col = Color("ffcf3a")      # grains de maïs
			elif WorldSkin.arctic():
				col = Color("7a4a2a")      # fèves de cacao
			elif WorldSkin.japan():
				col = Color("f2a23c")      # patate douce
			Models.cyl(n, 0.17, 0.05, Color("c9955a"), Vector3(0, 0.025, 0), Vector3.ZERO, -1.0, 14)
			for i in 10:
				var a := i * 2.39
				var r := 0.03 + (i % 3) * 0.035
				Models.box(n, Vector3(0.045, 0.045, 0.24), col if i % 3 else col.darkened(0.08),
					Vector3(cos(a) * r, 0.075 + (i / 4) * 0.045, sin(a) * r), Vector3(0, a * 40.0, 0))
		"fries":
			# Cornet rouge rempli de frites
			Models.cyl(n, 0.09, 0.26, Color("e0443a"), Vector3(0, 0.13, 0), Vector3.ZERO, 0.13)
			Models.box(n, Vector3(0.2, 0.05, 0.02), Color.WHITE, Vector3(0, 0.15, 0.115))
			for i in 9:
				var a := i * 2.4
				var r := 0.03 + (i % 3) * 0.03
				Models.box(n, Vector3(0.04, 0.2, 0.04), Color("ffd35a"), Vector3(cos(a) * r, 0.33 + (i % 2) * 0.04, sin(a) * r), Vector3(randf_range(-12, 12), a * 20.0, randf_range(-12, 12)))
	Models.gloss(n)


# --------------------------------------------------------------- postes

static func cutting_board() -> Node3D:
	var n := Node3D.new()
	Models.box(n, Vector3(1.5, 0.12, 0.9), Models.WOOD, Vector3(0, 0.82, 0))
	for x in [-0.62, 0.62]:
		for z in [-0.34, 0.34]:
			Models.box(n, Vector3(0.12, 0.78, 0.12), Models.WOOD.darkened(0.2), Vector3(x, 0.39, z))
	Models.box(n, Vector3(0.9, 0.05, 0.6), Color("e9c99a"), Vector3(0, 0.905, 0))
	var knife := Models.pivot(n, "Knife", Vector3(0.45, 0.95, 0.1))
	Models.box(knife, Vector3(0.08, 0.04, 0.42), Color("e8eef2"), Vector3(0, 0.0, -0.1))
	Models.box(knife, Vector3(0.07, 0.07, 0.16), Color("3b2a1e"), Vector3(0, 0.0, 0.18))
	Models.gloss(n)
	return n


static func cheese_machine() -> Node3D:
	var n := Node3D.new()
	Models.cyl(n, 0.62, 0.9, STEEL, Vector3(0, 0.6, 0), Vector3.ZERO, 0.66, 20)
	Models.cyl(n, 0.58, 0.05, Color("fff7e0"), Vector3(0, 1.06, 0), Vector3.ZERO, -1.0, 20)
	for x in [-0.4, 0.4]:
		Models.cyl(n, 0.06, 0.2, Color("8c969e"), Vector3(x, 0.1, 0.3))
		Models.cyl(n, 0.06, 0.2, Color("8c969e"), Vector3(x, 0.1, -0.3))
	var wheel := Models.cyl(n, 0.34, 0.22, CHEESE, Vector3(0, 1.22, 0), Vector3.ZERO, -1.0, 18)
	wheel.name = "Wheel"
	Models.box(n, Vector3(0.25, 0.1, 0.12), Color("e0443a"), Vector3(0, 0.75, 0.64))
	Models.gloss(n)
	return n


static func fryer() -> Node3D:
	var n := Node3D.new()
	Models.box(n, Vector3(1.3, 0.9, 0.9), STEEL, Vector3(0, 0.45, 0))
	Models.box(n, Vector3(1.1, 0.05, 0.7), Color("f0b43a"), Vector3(0, 0.91, 0))
	var basket := Models.pivot(n, "Basket", Vector3(0, 0.95, 0))
	Models.box(basket, Vector3(0.5, 0.2, 0.45), Color("707a82"), Vector3(-0.2, 0.0, 0))
	Models.box(basket, Vector3(0.06, 0.06, 0.5), Color("2b2b2b"), Vector3(-0.2, 0.12, 0.45))
	Models.box(n, Vector3(1.32, 0.12, 0.92), Color("e0443a"), Vector3(0, 0.2, 0))
	Models.gloss(n)
	return n


# --------------------------------------------------------------- potager

static func plot() -> Node3D:
	var n := Node3D.new()
	Models.box(n, Vector3(1.3, 0.16, 1.3), Color("7a4f2e"), Vector3(0, 0.08, 0))
	for i in 3:
		Models.box(n, Vector3(1.1, 0.05, 0.18), Color("6a4225"), Vector3(0, 0.17, -0.4 + i * 0.4))
	return n


static func sprout() -> Node3D:
	var n := Node3D.new()
	Models.cyl(n, 0.02, 0.18, LEAF, Vector3(0, 0.25, 0))
	Models.ball(n, 0.07, LEAF, Vector3(-0.06, 0.34, 0), Vector3(1.2, 0.4, 0.7))
	Models.ball(n, 0.07, Color("6fd93c"), Vector3(0.06, 0.36, 0), Vector3(1.2, 0.4, 0.7))
	Models.gloss(n)
	return n


static func crop_plant(crop: String, ripe: bool) -> Node3D:
	if WorldSkin.beach():
		return Beach.crop_plant(crop, ripe)
	if WorldSkin.desert():
		return Desert.crop_plant(crop, ripe)
	if WorldSkin.arctic():
		return Arctic.crop_plant(crop, ripe)
	return crop_plant_country(crop, ripe)


static func crop_plant_country(crop: String, ripe: bool) -> Node3D:
	var n := Node3D.new()
	if crop == "potato":
		var bed := Node3D.new()
		bed.position = Vector3(0, 0.2, 0)      # posé sur la terre de la parcelle
		n.add_child(bed)
		_potato_plant(bed, ripe)
		Models.gloss(n)
	elif crop == "lettuce":
		var c := Node3D.new()
		c.position = Vector3(0, 0.12, 0)
		c.scale = Vector3.ONE * 1.5
		n.add_child(c)
		Models.lettuce(c)
		if not ripe:
			c.scale = Vector3.ONE * 1.1
	else:
		# Plant de tomate fin : tuteur en bois, tige, petites feuilles dentelées, grappes de tomates
		Models.cyl(n, 0.025, 1.15, Color("b5895a"), Vector3(0.06, 0.6, -0.04))
		Models.cyl(n, 0.018, 0.95, Color("4a9a32"), Vector3(0, 0.55, 0))
		for i in 6:
			var y := 0.3 + i * 0.13
			var a := i * 2.2
			var dir := Vector3(cos(a), 0, sin(a))
			Models.cyl(n, 0.01, 0.2, Color("4a9a32"), Vector3(0, y, 0) + dir * 0.09, Vector3(0, -rad_to_deg(a), 70))
			for k in 3:
				var p := Vector3(0, y + 0.03 + k * 0.015, 0) + dir * (0.13 + k * 0.05) + Vector3(-dir.z, 0, dir.x) * (0.03 if k % 2 == 0 else -0.03)
				Models.ball(n, 0.04, Color("3fae2a") if k % 2 == 0 else Color("4cbf32"), p, Vector3(1.3, 0.35, 0.8))
		for i in 3:
			var a := i * 2.1 + 0.6
			var p := Vector3(cos(a) * 0.12, 0.38 + i * 0.17, sin(a) * 0.12)
			for k in 2:
				var tp := p + Vector3(0.06 * k, -0.07 * k, 0.04 * k)
				Models.ball(n, 0.075, TOMATO if ripe else Color("8fd25a"), tp, Vector3(1, 0.9, 1))
				Models.ball(n, 0.025, Color("2f7a22"), tp + Vector3(0, 0.07, 0), Vector3(1.5, 0.4, 1.5))
		Models.gloss(n)
	return n


## Plant de pomme de terre : butte de terre, tiges à vraies feuilles (folioles par paires), fleurs blanches en étoile,
## et de belles patates qui sortent de terre quand c'est mûr.
static func _potato_plant(n: Node3D, ripe: bool) -> void:
	var soil := Color("8a4f30")
	Models.ball(n, 0.4, soil, Vector3(0, 0.0, 0), Vector3(1.15, 0.36, 1.0))
	for i in 5:
		var a := i * TAU / 5.0 + 0.5
		Models.ball_low(n, 0.07, soil.darkened(0.12), Vector3(cos(a) * 0.4, 0.03, sin(a) * 0.36), Vector3(1.2, 0.7, 1.0), 6, 2)
	var greens := [Color("3b8f2c"), Color("56ad38"), Color("2f7d2a")]
	# Deux étages de tiges : le bas s'étale, le haut se dresse
	for ring: Array in [[7, 0.40, 28.0, -12.0, 0.0], [5, 0.34, 62.0, 30.0, 0.45]]:
		for i in int(ring[0]):
			var a: float = i * TAU / float(ring[0]) + float(ring[4])
			var len: float = ring[1]
			var stem := Node3D.new()
			stem.position = Vector3(0, 0.12, 0)
			stem.rotation = Vector3(0, -a, 0)
			n.add_child(stem)
			var up := deg_to_rad((float(ring[2]) + float(ring[3])) / 2.0)
			var g: Color = greens[i % 3]
			Models.cyl(stem, 0.013, len, Color("6fae3e"), Vector3(cos(up), sin(up), 0) * len * 0.5, Vector3(0, 0, rad_to_deg(up) - 90.0), 0.008, 5)
			# Folioles : deux paires, puis une grande au bout
			for k in 2:
				var at := Vector3(cos(up), sin(up), 0) * len * (0.5 + k * 0.27)
				for side in [-1.0, 1.0]:
					BeachPlants._put_blade(stem, at, side * 1.15, g, [0.17 - k * 0.015, 0.062, 18.0, -22.0, 0.3, 0.0, false, 4])
			BeachPlants._put_blade(stem, Vector3(cos(up), sin(up), 0) * len * 0.94, 0.0, g.lightened(0.06), [0.2, 0.075, float(ring[2]) * 0.6, float(ring[3]) - 22.0, 0.3, 0.0, false, 4], Color("a9cf58"))
	# Fleurs blanches à 5 pétales, cœur jaune
	for i in 3:
		var a := i * TAU / 3.0 + 0.4
		var at := Vector3(cos(a) * 0.13, 0.5 + (i % 2) * 0.05, sin(a) * 0.13)
		Models.cyl(n, 0.009, 0.2, Color("6fae3e"), at - Vector3(0, 0.1, 0), Vector3.ZERO, -1.0, 5)
		for k in 5:
			var b := k * TAU / 5.0
			Models.ball_low(n, 0.034, Color("fffdf8"), at + Vector3(cos(b), 0, sin(b)) * 0.036, Vector3(1.0, 0.35, 1.0), 6, 2)
		Models.ball_low(n, 0.022, Color("ffc91f"), at + Vector3(0, 0.014, 0), Vector3.ONE, 6, 2)
	if not ripe:
		return
	# Patates : posées autour de la butte, à moitié sorties de terre, avec leurs petits yeux
	var skins := [Color("d9a866"), Color("cf9a58"), Color("e2b676")]
	for p: Array in [[0.95, 0.47, 0.125], [1.75, 0.5, 0.15], [2.6, 0.45, 0.115], [4.1, 0.46, 0.12], [5.6, 0.48, 0.135], [1.36, 0.36, 0.1]]:
		var a: float = p[0]
		var r: float = p[2]
		var at := Vector3(cos(a) * p[1], r * 0.62, sin(a) * p[1] * 0.92)
		var t := Models.ball(n, r, skins[int(a * 10.0) % 3], at, Vector3(1.32, 0.86, 0.98))
		t.rotation = Vector3(0, a * 2.3, 0.12)
		for e in 4:
			var b := e * 1.7 + a
			BeachPlants._dot(n, r * 0.09, Color("9a6a38"), at + Vector3(cos(b) * 0.55, 0.62, sin(b) * 0.5) * r)


static func water_drop() -> Node3D:
	var n := Node3D.new()
	var d := Models.ball(n, 0.13, Color("4fb3ff"), Vector3.ZERO, Vector3(1, 1.25, 1))
	d.material_override = Models.glow_mat(Color("4fb3ff"), 0.6)
	var tip := Models.cyl(n, 0.0, 0.14, Color("4fb3ff"), Vector3(0, 0.19, 0), Vector3.ZERO, 0.0, 10)
	tip.material_override = d.material_override
	(tip.mesh as CylinderMesh).bottom_radius = 0.1
	return n


# --------------------------------------------------------------- animaux

static func goat() -> Node3D:
	var root := Node3D.new()
	var body := Models.pivot(root, "Body", Vector3.ZERO)
	var w := Color("fbf8f2")
	var tan := Color("c99a6b")
	Models.ball(body, 0.42, w, Vector3(0, 0.72, -0.05), Vector3(0.9, 0.8, 1.2))
	Models.ball(body, 0.28, w, Vector3(0, 1.08, 0.45), Vector3(0.9, 1.0, 1.0))
	Models.ball(body, 0.17, Color("f4d6c8"), Vector3(0, 1.0, 0.68), Vector3(1.0, 0.8, 0.8))
	Models.ball(body, 0.08, w, Vector3(0, 0.82, 0.62), Vector3(0.8, 1.6, 0.8))
	for side in [-1, 1]:
		Models.ball(body, 0.055, Color("1a1a1a"), Vector3(0.14 * side, 1.15, 0.66))
		Models.ball(body, 0.02, Color.WHITE, Vector3(0.14 * side + 0.02, 1.17, 0.71))
		Models.ball(body, 0.1, tan, Vector3(0.3 * side, 1.12, 0.42), Vector3(1.4, 0.45, 0.7))
		Models.cyl(body, 0.045, 0.3, Color("8a7a6a"), Vector3(0.11 * side, 1.38, 0.36), Vector3(-35, 0, -12 * side), 0.015)
	for x in [-0.22, 0.22]:
		for z in [-0.35, 0.28]:
			Models.cyl(body, 0.08, 0.42, w, Vector3(x, 0.21, z))
			Models.cyl(body, 0.085, 0.1, Color("3b3b44"), Vector3(x, 0.05, z))
	Models.ball(body, 0.1, Color("f6a29c"), Vector3(0, 0.4, -0.15))
	Models.ball(body, 0.07, w, Vector3(0, 0.9, -0.55), Vector3(1, 1.3, 1))
	Models.gloss(root)
	return root


# --------------------------------------------------------------- décor

static func hedge_bush(parent: Node3D, pos: Vector3, s: float) -> void:
	if WorldSkin.beach():
		Beach.tropical_bush(parent, pos, s)
		return
	if WorldSkin.desert():
		Desert.desert_bush(parent, pos, s)
		return
	if WorldSkin.arctic():
		Arctic.snow_bush(parent, pos, s)
		return
	Models.ball(parent, 0.6 * s, Color("3f8f34"), pos + Vector3(0, 0.45 * s, 0), Vector3(1.1, 0.9, 1.1))
	Models.ball(parent, 0.4 * s, Color("4fa63f"), pos + Vector3(0.25 * s, 0.75 * s, 0.1), Vector3.ONE)


static func pier(parent: Node3D, from_x: float, to_x: float, z: float) -> void:
	var len := to_x - from_x
	for i in int(len / 0.35):
		Models.box(parent, Vector3(0.3, 0.08, 1.25), Color("a8763f") if i % 2 == 0 else Color("9a6a36"), Vector3(from_x + 0.18 + i * 0.35, 0.1, z))
	for x in [from_x + 1.0, to_x - 0.2]:
		for dz in [-0.6, 0.6]:
			Models.cyl(parent, 0.08, 0.6, Color("6b4a2a"), Vector3(x, 0.05, z + dz))


static func lake(parent: Node3D, center: Vector3, rx: float, rz: float) -> void:
	var sand := Models.cyl(parent, rx + 0.9, 0.03, Color("fbe9bd") if WorldSkin.beach() else (Desert.SAND_LIGHT if WorldSkin.desert() else (Arctic.SNOW if WorldSkin.arctic() else (Japan.STONE if WorldSkin.japan() else (City.COBBLE if WorldSkin.city() else Color("e6cf9a"))))), center + Vector3(0, 0.015, 0), Vector3.ZERO, -1.0, 32)
	sand.scale = Vector3(1, 1, (rz + 0.9) / (rx + 0.9))
	var wc := Beach.SEA if WorldSkin.beach() or WorldSkin.desert() else (Arctic.ICE_DEEP if WorldSkin.arctic() else (Japan.POND if WorldSkin.japan() else (City.CANAL if WorldSkin.city() else Color("4fb6e0"))))
	var water := Models.cyl(parent, rx, 0.04, wc, center + Vector3(0, 0.03, 0), Vector3.ZERO, -1.0, 32)
	water.scale = Vector3(1, 1, rz / rx)
	var m := StandardMaterial3D.new()
	m.albedo_color = wc
	m.roughness = 0.15
	m.metallic_specular = 0.8
	water.material_override = m
	var deep := Models.cyl(parent, rx * 0.55, 0.045, Beach.SEA_DEEP if WorldSkin.beach() else Color("3a9cc9"), center + Vector3(0.6, 0.032, 0), Vector3.ZERO, -1.0, 28)
	deep.scale = Vector3(1, 1, rz / rx)
	for i in 5:
		var a := randf() * TAU
		var p := center + Vector3(cos(a) * rx * 0.6, 0.06, sin(a) * rz * 0.6)
		Models.cyl(parent, 0.28, 0.02, Color("5fb84a"), p)
		if i % 2 == 0:
			Models.ball(parent, 0.07, Color("ff9ac2"), p + Vector3(0.05, 0.05, 0))
	for i in 10:
		var a := randf() * TAU
		var p := center + Vector3(cos(a) * (rx + 0.5), 0, sin(a) * (rz + 0.5))
		for k in 3:
			Models.cyl(parent, 0.025, randf_range(0.5, 0.9), Color("5f8f3a"), p + Vector3(k * 0.08, 0.35, 0))


static func barn(parent: Node3D, pos: Vector3) -> void:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	Models.box(n, Vector3(3.4, 2.0, 2.6), Color("c8463a"), Vector3(0, 1.0, 0))
	Models.prism(n, Vector3(3.6, 1.2, 2.8), Color("f4f1ea"), Vector3(0, 2.6, 0))
	Models.box(n, Vector3(1.3, 1.5, 0.05), Color("f4f1ea"), Vector3(0, 0.75, 1.31))
	Models.box(n, Vector3(1.1, 1.3, 0.06), Color("8e2f27"), Vector3(0, 0.7, 1.32))
	Models.cyl(n, 0.5, 0.8, Color("e3c25a"), Vector3(2.3, 0.45, 0.8), Vector3(0, 0, 90))


static func big_mushroom(parent: Node3D, pos: Vector3, s: float) -> void:
	Models.cyl(parent, 0.12 * s, 0.4 * s, Color("f3e6cc"), pos + Vector3(0, 0.2 * s, 0))
	Models.ball(parent, 0.32 * s, Color("d8433a"), pos + Vector3(0, 0.42 * s, 0), Vector3(1, 0.6, 1))
	for i in 4:
		var a := i * TAU / 4.0 + 0.3
		Models.ball(parent, 0.05 * s, Color.WHITE, pos + Vector3(cos(a) * 0.18 * s, 0.56 * s, sin(a) * 0.18 * s))


static func bobber() -> Node3D:
	var n := Node3D.new()
	Models.ball(n, 0.1, Color("e0443a"), Vector3(0, 0.05, 0))
	Models.ball(n, 0.1, Color.WHITE, Vector3(0, 0.12, 0), Vector3(1, 0.6, 1))
	Models.cyl(n, 0.012, 0.18, Color("2b2b2b"), Vector3(0, 0.25, 0))
	return n


static func portal() -> Node3D:
	# Arche « vers la plage » : palmiers stylisés et panneau
	var n := Node3D.new()
	for x in [-1.3, 1.3]:
		Models.cyl(n, 0.13, 2.6, Color("b5824a"), Vector3(x, 1.3, 0), Vector3(0, 0, -6 if x < 0 else 6), 0.1)
		for i in 5:
			var a := i * TAU / 5.0
			Models.ball(n, 0.35, Color("3fae4a"), Vector3(x + cos(a) * 0.45, 2.7, sin(a) * 0.45), Vector3(1.6, 0.3, 0.6))
	Models.box(n, Vector3(2.8, 0.5, 0.12), Color("4fb6e0"), Vector3(0, 2.4, 0))
	Models.gloss(n)
	return n


## Barnum rayé derrière le camion : c'est là qu'on prépare (dépôt des ingrédients).
static func barnum() -> Node3D:
	var n := Node3D.new()
	var red := Beach.TURQ if WorldSkin.beach() else (Desert.ORANGE if WorldSkin.desert() else (Arctic.BLUE if WorldSkin.arctic() else (Japan.LACQUER if WorldSkin.japan() else (City.GREEN if WorldSkin.city() else Color("e0443a")))))
	var white := Color("f8f4ea")
	var roof := Node3D.new()
	roof.name = "Roof"
	n.add_child(roof)
	for x in [-2.8, 2.8]:
		for z in [-1.8, 1.8]:
			Models.cyl(n, 0.07, 2.6, Color("8a8f96"), Vector3(x, 1.3, z))
	# Toit à deux pans, bandes rouges et blanches
	for i in 8:
		var x := -2.62 + i * 0.75
		var c := red if i % 2 == 0 else white
		Models.box(roof, Vector3(0.76, 0.06, 2.15), c, Vector3(x, 3.05, -0.98), Vector3(25, 0, 0))
		Models.box(roof, Vector3(0.76, 0.06, 2.15), c, Vector3(x, 3.05, 0.98), Vector3(-25, 0, 0))
		# Festons devant et derrière
		for z in [-1.95, 1.95]:
			Models.ball(roof, 0.22, c, Vector3(x, 2.6, z), Vector3(1.6, 1.0, 0.3))
	Models.cyl(roof, 0.05, 6.2, Color("8a8f96"), Vector3(0, 3.5, 0), Vector3(0, 0, 90))
	# Grande table de préparation au fond + planches
	Models.box(n, Vector3(5.0, 0.12, 0.9), Models.WOOD, Vector3(0, 0.86, -1.3))
	for x in [-2.3, 2.3]:
		Models.box(n, Vector3(0.12, 0.8, 0.8), Models.WOOD.darkened(0.25), Vector3(x, 0.4, -1.3))
	Models.box(n, Vector3(4.9, 0.03, 0.8), Color("f4efe4"), Vector3(0, 0.935, -1.3))
	# Guirlande lumineuse
	for i in 9:
		var b := Models.ball(n, 0.06, Color("ffd36b"), Vector3(-2.7 + i * 0.67, 2.45 - abs(sin(i * 0.7)) * 0.12, 1.9))
		b.material_override = Models.glow_mat(Color("ffd36b"), 2.0)
		DayCycle.glow(b.material_override)
	Models.gloss(n)
	return n


## Petit trophée doré posé sur le toit du camion à la fin d'un monde.
static func trophy() -> Node3D:
	var n := Node3D.new()
	var gold := Color("ffc93c")
	Models.box(n, Vector3(0.5, 0.15, 0.5), Color("6b4a2a"), Vector3(0, 0.075, 0))
	Models.cyl(n, 0.08, 0.3, gold, Vector3(0, 0.3, 0))
	Models.cyl(n, 0.12, 0.45, gold, Vector3(0, 0.68, 0), Vector3.ZERO, 0.3)
	for x in [-0.32, 0.32]:
		var h := Models.cyl(n, 0.1, 0.04, gold, Vector3(x, 0.72, 0), Vector3(90, 0, 0))
		h.scale = Vector3(1, 1, 1)
	var star := Models.ball(n, 0.12, Color("fff2a8"), Vector3(0, 1.0, 0))
	star.material_override = Models.glow_mat(Color("fff2a8"), 1.5)
	Models.gloss(n)
	return n


## Gnome de jardin : chapeau pointu rouge, barbe blanche.
static func gnome() -> Node3D:
	var n := Node3D.new()
	Models.cyl(n, 0.16, 0.3, Color("3a7bd5"), Vector3(0, 0.18, 0), Vector3.ZERO, 0.12)
	Models.ball(n, 0.15, Color("f2c9a0"), Vector3(0, 0.45, 0))
	Models.ball(n, 0.13, Color("fbf6e8"), Vector3(0, 0.38, 0.07), Vector3(1, 1.1, 0.8))
	Models.ball(n, 0.04, Color("f09a8a"), Vector3(0, 0.46, 0.15))
	Models.cyl(n, 0.17, 0.42, Color("e0443a"), Vector3(0, 0.75, 0), Vector3(-10, 0, 0), 0.0)
	for x in [-0.06, 0.06]:
		Models.ball(n, 0.022, Color("1a1a1a"), Vector3(x, 0.5, 0.13))
	for x in [-0.08, 0.08]:
		Models.ball(n, 0.06, Color("6b4a2a"), Vector3(x, 0.03, 0.03), Vector3(1, 0.6, 1.4))
	Models.gloss(n)
	return n


## Canard jouet jaune.
static func duck() -> Node3D:
	var n := Node3D.new()
	var y := Color("ffd23f")
	Models.ball(n, 0.2, y, Vector3(0, 0.18, 0), Vector3(1.1, 0.85, 1.35))
	Models.ball(n, 0.08, y, Vector3(0, 0.3, -0.24), Vector3(1, 0.8, 1.2))
	Models.ball(n, 0.14, y, Vector3(0, 0.42, 0.16))
	Models.ball(n, 0.07, Color("ff8a2a"), Vector3(0, 0.4, 0.3), Vector3(1.3, 0.5, 1.1))
	for x in [-0.07, 0.07]:
		Models.ball(n, 0.025, Color("1a1a1a"), Vector3(x, 0.47, 0.27))
	Models.gloss(n)
	return n


## Planche de passerelle en bois.
static func walkway(length: float, along_x: bool) -> Node3D:
	var n := Node3D.new()
	var count := int(length / 0.42)
	for i in count:
		var off := -length / 2.0 + 0.21 + i * 0.42
		var c := Models.WOOD if i % 2 == 0 else Models.WOOD.lightened(0.1)
		if along_x:
			Models.box(n, Vector3(0.36, 0.06, 0.8), c, Vector3(off, 0.03, 0))
		else:
			Models.box(n, Vector3(0.8, 0.06, 0.36), c, Vector3(0, 0.03, off))
	Models.gloss(n)
	return n


## Couronne dorée du client VIP.
static func crown() -> Node3D:
	var n := Node3D.new()
	var gold := Color("ffc93c")
	Models.cyl(n, 0.2, 0.12, gold, Vector3(0, 0.06, 0))
	for i in 5:
		var a := i * TAU / 5.0
		Models.cyl(n, 0.05, 0.14, gold, Vector3(cos(a) * 0.17, 0.18, sin(a) * 0.17), Vector3.ZERO, 0.0)
	var gem := Models.ball(n, 0.04, Color("e0443a"), Vector3(0, 0.07, 0.2))
	gem.material_override = Models.glow_mat(Color("ff6a5a"), 0.8)
	Models.gloss(n)
	return n
