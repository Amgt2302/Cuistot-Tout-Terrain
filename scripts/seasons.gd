class_name Seasons
extends Node3D
## Thèmes de saison et de fêtes, d'après la vraie date du téléphone (réglage « Thèmes de saison » : Auto / Off).
##   Printemps (mars → mai) : arbres en fleurs, pétales qui volent, plus de papillons.
##   Été (juin → août) : tournesols, parasols près des bancs, lucioles le soir.
##   Automne (septembre → novembre) : arbres orange et rouges, feuilles qui tombent, citrouilles et foin.
##   Halloween (20 oct. → 2 nov.) : citrouilles allumées, toiles d'araignée, chauves-souris, chapeau de sorcière à gagner.
##   Noël (1er déc. → 6 janv.) : neige légère, guirlande sur le camion, sapin décoré près de la terrasse, bonnet à gagner.
##   Nouvel An (31 déc. → 7 janv.) : petits feux d'artifice au coucher du soleil et la nuit.
## Les chapeaux de fête se gagnent en allant voir le sapin (ou la grosse citrouille) : rien de payant.

const XMAS_TREE := Vector3(29.0, 0, 15.2)
## Coins libres pour les citrouilles / bottes de foin / tournesols (loin du camion et des chemins).
const SPOTS := [Vector3(-13.4, 0, 8.6), Vector3(-10.4, 0, 15.6), Vector3(-16.6, 0, -11.6), Vector3(22.8, 0, -14.0), Vector3(17.4, 0, -4.9), Vector3(-6.2, 0, 17.4), Vector3(8.0, 0, -5.0)]
const FIREWORK_COLORS := [Color("ff4a5a"), Color("ffd23f"), Color("4ad0ff"), Color("8aff6a"), Color("ff8ae0"), Color.WHITE]

var main: Node
var info := {}
var stat: Node3D            # décor fixe (fusionné)
var bats: Array = []        # [node, wings, phase, radius, height, center]
var fireflies: CPUParticles3D
var fx: Array[Node] = []    # particules coupées en mode économie
var firework_t := 4.0
var hat_spot := Vector3.INF
var hat_id := ""
var check_t := 0.0


## Saison et fête du jour : {"season": spring/summer/autumn/winter, "event": halloween/christmas/newyear/""}.
static func current() -> Dictionary:
	if not Game.seasons_on and Game.season_force == "":
		return {"season": "", "event": ""}
	var md := today()
	var m: int = md[0]
	var day: int = md[1]
	var season := "winter"
	if m >= 3 and m <= 5:
		season = "spring"
	elif m >= 6 and m <= 8:
		season = "summer"
	elif m >= 9 and m <= 11:
		season = "autumn"
	var ev := ""
	if (m == 10 and day >= 20) or (m == 11 and day <= 2):
		ev = "halloween"
	if (m == 12 and day == 31) or (m == 1 and day <= 7):
		ev = "newyear"
	elif m == 12 or (m == 1 and day <= 6):
		ev = "christmas"
	return {"season": season, "event": ev}


## Dates de test (triche « date » et --season=X des tests).
const TEST_DATES := {"spring": "04-15", "summer": "07-15", "autumn": "09-25", "halloween": "10-31", "winter": "02-01", "christmas": "12-24", "newyear": "12-31"}


## [mois, jour] : la date du téléphone, ou la date de test choisie (version de dev).
static func today() -> Array:
	var f: String = TEST_DATES.get(Game.season_force, Game.season_force)
	if f.length() == 5:
		return [int(f.substr(0, 2)), int(f.substr(3, 2))]
	var d := Time.get_date_dict_from_system()
	return [int(d["month"]), int(d["day"])]


## Feuillage des arbres selon la saison (avant la fusion du décor). Pas pour les palmiers, cactus et sapins.
static func tint_trees(deco: Node3D) -> void:
	var s: String = current()["season"]
	if not (s == "spring" or s == "autumn"):
		return
	if WorldSkin.beach() or WorldSkin.desert() or WorldSkin.arctic():
		return
	if s == "spring" and WorldSkin.japan():
		return       # déjà en fleurs
	var autumn := [Color("e08a2a"), Color("d0502a"), Color("e8b83a"), Color("c8402a"), Color("e8a040")]
	var spring := [Color("ffc0d8"), Color("fff0f4"), Color("ffd0e4")]
	for c in deco.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var sm := mi.mesh as SphereMesh
		if sm == null or sm.radius < 0.5:
			continue
		var mat := mi.material_override as StandardMaterial3D
		if mat == null:
			continue
		var col := mat.albedo_color
		var green := col.h > 0.2 and col.h < 0.45 and col.s > 0.3
		var pink := WorldSkin.japan() and (col.h > 0.85 or col.h < 0.02) and col.s > 0.2
		if not (green or pink):
			continue
		var p := mi.global_position if mi.is_inside_tree() else mi.position
		var k := absi(int(p.x * 7.0 + p.z * 13.0 + p.y * 3.0))
		if s == "autumn":
			if k % 5 == 4 and not pink:
				continue      # quelques arbres restent verts
			mi.material_override = Models.mat(autumn[k % autumn.size()])
		elif k % 3 == 0:
			mi.material_override = Models.mat(spring[k % spring.size()])


## Bonnet ou chapeau de fête en jeu (pour les réglages et les tests).
static func event_hat() -> String:
	match current()["event"]:
		"christmas", "newyear":
			return "santa"
		"halloween":
			return "witch"
	return ""


func _ready() -> void:
	info = current()
	stat = Node3D.new()
	add_child(stat)
	var s: String = info["season"]
	var ev: String = info["event"]
	match s:
		"spring":
			_spring()
			if not WorldSkin.japan() and not WorldSkin.arctic():
				_fall([Color("ffc0d8"), Color("fff0f4")], 30)
			if not WorldSkin.arctic():
				var b := Butterflies.new()
				add_child(b)
		"summer":
			_summer()
		"autumn":
			if not WorldSkin.arctic():
				_fall([Color("e08a2a"), Color("d0502a"), Color("e8b83a")], 34)
			if ev != "halloween":
				_harvest()
	if s == "winter":
		_winter()
	match ev:
		"halloween":
			_halloween()
		"christmas", "newyear":
			_christmas()
	Models.bake_static(stat, [], 1000.0)
	_apply()


func _apply() -> void:
	var on := not Game.low_quality()
	for n in fx:
		(n as Node3D).visible = on
	for b in bats:
		(b[0] as Node3D).visible = on


func _particles(colors: Array, amount: int, size: float, gravity: float, glow: bool = false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(16, 0.5, 16)
	p.position = Vector3(0, 8, 0)
	p.direction = Vector3(0.3, -1, 0.1)
	p.spread = 25.0
	p.gravity = Vector3(0.25, gravity, 0)
	p.initial_velocity_min = 0.3
	p.initial_velocity_max = 0.8
	p.angular_velocity_min = -160
	p.angular_velocity_max = 160
	var qm := QuadMesh.new()
	qm.size = Vector2(size, size * 0.8)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
	qm.material = m
	p.mesh = qm
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0])
	g.colors = PackedColorArray([colors[0]])
	for i in range(1, colors.size()):
		g.add_point(float(i) / colors.size(), colors[i])
	p.color_initial_ramp = g
	p.local_coords = false
	return p


## Pétales, feuilles ou neige qui tombent autour du chef.
func _fall(colors: Array, amount: int, size: float = 0.13, gravity: float = -0.5) -> void:
	if main == null or main.player == null:
		return
	var p := _particles(colors, amount, size, gravity)
	main.player.add_child(p)
	fx.append(p)


# ---------------------------------------------------------------- modèles libres de droits (CC0)
## Kenney « Graveyard Kit » et « Holiday Kit » (kenney.nl, CC0), Père Noël de Lyricsz (OpenGameArt, CC0).
static var _scenes := {}


## Pose un modèle : kit = "graveyard" ou "holiday". Fixe = fusionné avec le décor (léger).
func kn(kit: String, model: String, pos: Vector3, s: float = 1.0, rot: float = 0.0, fixed: bool = true) -> Node3D:
	var path := "res://assets/models/kenney_%s/%s.glb" % [kit, model]
	if not _scenes.has(path):
		_scenes[path] = load(path)
	var ps := _scenes[path] as PackedScene
	if ps == null:
		return Node3D.new()
	var n := ps.instantiate() as Node3D
	if kit == "nature":
		# Ce pack est exporté « sans lumière » : on lui rend l'ombrage du jeu
		for c in n.find_children("*", "MeshInstance3D", true, false):
			var mi := c as MeshInstance3D
			for si in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(si) as StandardMaterial3D
				if m != null and m.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL:
					m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
					m.roughness = 0.85
	n.position = pos
	n.rotation.y = rot
	n.scale = Vector3.ONE * s
	(stat if fixed else self).add_child(n)
	return n


func block(p: Vector3, w: float, d: float) -> void:
	if main != null:
		main.obstacles.append(Rect2(p.x - w / 2.0, p.z - d / 2.0, w, d))


# ---------------------------------------------------------------- été

## Printemps : touffes de fleurs, buissons fleuris et champignons (Kenney « Nature Kit », CC0).
const FLOWER_SPOTS := [Vector3(-13.4, 0, 8.4), Vector3(-10.2, 0, 15.4), Vector3(-16.4, 0, -11.2), Vector3(22.6, 0, -13.6),
	Vector3(17.6, 0, -4.8), Vector3(-6.4, 0, 17.6), Vector3(28.4, 0, 13.0), Vector3(-18.6, 0, 3.4)]


func _spring() -> void:
	if WorldSkin.arctic():
		return
	var kinds := ["flower_redA", "flower_yellowA", "flower_purpleA", "flower_redB", "flower_yellowB", "flower_purpleB"]
	for i in FLOWER_SPOTS.size():
		var p: Vector3 = FLOWER_SPOTS[i]
		for k in 3:
			var a := k * 2.1 + i
			kn("nature", kinds[(i + k) % kinds.size()], p + Vector3(cos(a) * 0.45, 0, sin(a) * 0.38), 3.2, a)
		if i % 2 == 0:
			kn("nature", "plant_bush", p + Vector3(-0.6, 0, -0.3), 2.0, i)
		if i % 3 == 1 and not (WorldSkin.beach() or WorldSkin.desert()):
			kn("nature", "mushroom_redGroup", p + Vector3(0.7, 0, -0.2), 2.0, i)


## Été : petit camping au bord du coin sud-ouest, canoë près du lac, melons (Kenney « Nature Kit », CC0).
const CAMP := Vector3(-14.4, 0, 14.0)


func _summer() -> void:
	if not WorldSkin.arctic():
		kn("nature", "tent_detailedOpen", CAMP, 2.6, 0.5)
		block(CAMP, 2.2, 1.8)
		var fire := CAMP + Vector3(2.0, 0, -0.6)
		kn("nature", "campfire_stones", fire, 2.2)
		_glow_light(fire + Vector3(0, 0.2, 0), Color("ffa040"))
		kn("nature", "log", fire + Vector3(0, 0, 1.1), 2.0, PI / 2.0)
		kn("nature", "log", fire + Vector3(1.1, 0, 0), 2.0, 0.0)
		kn("nature", "log_stack", CAMP + Vector3(-1.6, 0, 0.6), 1.8, 0.3)
		block(fire, 1.4, 1.4)
		kn("nature", "canoe", World.LAKE_CENTER + Vector3(-5.3, 0, 2.5), 2.4, 0.2)
		kn("nature", "canoe_paddle", World.LAKE_CENTER + Vector3(-5.9, 0.05, 1.6), 2.2, 0.5)
		block(World.LAKE_CENTER + Vector3(-5.3, 0, 2.5), 0.9, 2.8)
		for k in 3:
			kn("nature", "crop_melon", Vector3(-12.6 + k * 0.8, 0, 7.2 + (k % 2) * 0.4), 1.5, k)
		# Quelques tournesols
		for i in 5:
			_sunflower(Vector3(-3.0 + i * 0.75, 0, 19.3 + (i % 2) * 0.25), 0.85 + (i % 3) * 0.1)
	# Parasols au-dessus des bancs
	for p in DecorPlus.BENCHES:
		_parasol(p + Vector3(0.9, 0, 0.5), [Color("ff7b9c"), Color("3a9ad9")][DecorPlus.BENCHES.find(p) % 2])
	# Lucioles le soir
	fireflies = _particles([Color("f8ff8a"), Color("d8ff6a")], 40, 0.09, 0.0, true)
	fireflies.position = Vector3(0, 1.2, 0)
	fireflies.emission_box_extents = Vector3(14, 1.0, 14)
	fireflies.direction = Vector3.UP
	fireflies.spread = 180.0
	fireflies.initial_velocity_min = 0.05
	fireflies.initial_velocity_max = 0.25
	fireflies.angular_velocity_min = 0
	fireflies.angular_velocity_max = 0
	var fm := fireflies.mesh.surface_get_material(0) as StandardMaterial3D
	fm.emission_enabled = true
	fm.emission = Color("f8ff8a")
	fm.emission_energy_multiplier = 2.0
	if main != null and main.player != null:
		main.player.add_child(fireflies)
	fireflies.visible = false


func _sunflower(p: Vector3, s: float) -> void:
	Models.cyl(stat, 0.035 * s, 1.3 * s, Color("4f9a3a"), p + Vector3(0, 0.65 * s, 0), Vector3.ZERO, -1.0, 5)
	Models.ball(stat, 0.12 * s, Color("4f9a3a"), p + Vector3(0.1, 0.6 * s, 0), Vector3(1.3, 0.3, 0.8))
	Models.cyl(stat, 0.26 * s, 0.05, Color("ffc81f"), p + Vector3(0, 1.35 * s, 0.05), Vector3(70, 0, 0), -1.0, 12)
	Models.cyl(stat, 0.13 * s, 0.07, Color("6a3a1a"), p + Vector3(0, 1.36 * s, 0.08), Vector3(70, 0, 0), -1.0, 10)


func _parasol(p: Vector3, c: Color) -> void:
	Models.cyl(stat, 0.04, 2.2, Color("f4f1ea"), p + Vector3(0, 1.1, 0), Vector3.ZERO, -1.0, 6)
	Models.cyl(stat, 1.0, 0.4, c, p + Vector3(0, 2.25, 0), Vector3.ZERO, 0.05, 8)
	Models.cyl(stat, 1.02, 0.06, Color.WHITE, p + Vector3(0, 2.05, 0), Vector3.ZERO, -1.0, 8)


# ---------------------------------------------------------------- automne

func _harvest() -> void:
	for i in SPOTS.size():
		var p: Vector3 = SPOTS[i]
		if i % 2 == 0:
			kn("graveyard", "pumpkin", p, 1.3, i * 0.7)
			kn("graveyard", "pumpkin-tall", p + Vector3(0.5, 0, 0.25), 1.1, i)
		else:
			if not WorldSkin.arctic():
				kn("graveyard", "hay-bale" if i % 3 else "hay-bale-bundled", p, 1.25, 0.3 * i)
			kn("graveyard", "pumpkin", p + Vector3(0.8, 0, 0.3), 1.05, i)
		block(p, 1.0, 0.8)


# ---------------------------------------------------------------- Halloween

const GRAVEYARD := Vector3(29.0, 0, 15.0)
const GHOST := Vector3(26.8, 0, 18.2)
const CAULDRON := Vector3(17.4, 0, -4.9)
const CANDY_BUCKETS := [Vector3(14.6, 0, -4.7), Vector3(22.3, 0, 18.4)]
const CANDY_COLS := [Color("ff4a8a"), Color("ffd23f"), Color("6ad0ff"), Color("8aff6a"), Color("b56ad9"), Color("ff8a2a")]
var brew: StandardMaterial3D


func _halloween() -> void:
	# Petit cimetière près de la terrasse : tombes, croix, clôture en fer, bougies
	var stones := ["gravestone-round", "gravestone-cross", "gravestone-bevel", "gravestone-decorative", "gravestone-broken", "cross-wood"]
	var k := 0
	for gx in 2:
		for gz in 2:
			var gp := GRAVEYARD + Vector3(-0.6 + gx * 1.5, 0, -1.4 + gz * 2.2)
			kn("graveyard", stones[k % stones.size()], gp, 1.4, randf_range(-0.2, 0.2))
			kn("graveyard", "grave" if k % 2 == 0 else "grave-border", gp + Vector3(0, 0, 0.85), 1.2)
			if k % 2 == 1:
				kn("graveyard", "candle-multiple", gp + Vector3(0.45, 0, 0.35), 1.6)
			block(gp, 0.8, 0.5)
			k += 1
	for fz in 4:
		kn("graveyard", "iron-fence" if fz != 2 else "iron-fence-damaged", GRAVEYARD + Vector3(2.1, 0, -2.0 + fz * 1.1), 1.1, PI / 2.0)
	kn("graveyard", "pine-crooked", GRAVEYARD + Vector3(2.7, 0, -3.0), 1.2, 0.6)
	# Citrouilles sculptées, lanternes et bougies un peu partout
	for i in SPOTS.size():
		if i % 2 == 1:
			continue
		var p: Vector3 = SPOTS[i]
		kn("graveyard", "pumpkin-carved" if i % 4 == 0 else "pumpkin-tall-carved", p, 1.4, i * 0.9)
		kn("graveyard", "pumpkin", p + Vector3(0.5, 0, 0.25), 1.0, i)
		if i % 4 == 0:
			kn("graveyard", "lantern-candle", p + Vector3(-0.45, 0, 0.2), 1.3)
		_glow_light(p + Vector3(0, 0.3, 0.2), Color("ff9a2a"))
		block(p, 0.9, 0.7)
	# La marmite qui bouillonne (pas de modèle libre : faite main, dans le même style)
	_cauldron(CAULDRON)
	# Seaux de bonbons et bonbons par terre
	for p in CANDY_BUCKETS:
		_candy_bucket(p)
		_candies(p, 4)
	_candies(GHOST + Vector3(0.6, 0, -0.2), 4)
	# Toiles d'araignée sur les lanternes, les bancs et le camion
	for p in DecorPlus.LAMPS + DecorPlus.BENCHES:
		_cobweb(p + Vector3(0.3, 0.9, 0.0))
	_cobweb(World.TRUCK_POS + Vector3(2.3, 2.3, 1.05))
	# Le fantôme près des tombes : il offre le chapeau de sorcière
	_giver("graveyard", "character-ghost", GHOST, 1.9, -0.5, "witch")
	# Chauves-souris
	for i in 5:
		var b := Node3D.new()
		var black := Color("2a2030")
		Models.ball(b, 0.09, black, Vector3.ZERO, Vector3(0.9, 0.9, 1.2))
		var wings := []
		for side in [-1.0, 1.0]:
			var piv := Node3D.new()
			piv.position = Vector3(side * 0.06, 0, 0)
			b.add_child(piv)
			Models.prism(piv, Vector3(0.3, 0.02, 0.16), black, Vector3(side * 0.15, 0, 0), Vector3(0, 0, 0))
			wings.append(piv)
		for side in [-1.0, 1.0]:
			Models.ball(b, 0.018, Color("ff4a3a"), Vector3(side * 0.035, 0.03, 0.1))
		add_child(b)
		var center: Vector3 = [World.TRUCK_POS, Vector3(-18, 0, 6), GRAVEYARD][i % 3]
		bats.append([b, wings, randf() * TAU, randf_range(2.5, 5.0), randf_range(3.5, 6.0), center])


## Petite lumière orange (citrouilles) la nuit.
func _glow_light(p: Vector3, c: Color) -> void:
	DayCycle.lamp(self, p + Vector3(0, 0.4, 0), c, 0.9, 3.5)


func _cauldron(p: Vector3) -> void:
	kn("graveyard", "fire-basket", p, 1.9)
	var pot := Color("2b2b33")
	Models.ball(stat, 0.55, pot, p + Vector3(0, 0.72, 0), Vector3(1.0, 0.8, 1.0))
	var rim := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.42
	tm.outer_radius = 0.52
	rim.mesh = tm
	rim.material_override = Models.mat(pot.lightened(0.1))
	rim.position = p + Vector3(0, 1.1, 0)
	stat.add_child(rim)
	for a in 3:
		var ang := a * TAU / 3.0
		Models.cyl(stat, 0.05, 0.45, pot, p + Vector3(cos(ang) * 0.38, 0.22, sin(ang) * 0.38), Vector3.ZERO, -1.0, 6)
	brew = Models.glow_mat(Color("7aff4a"), 1.4)
	DayCycle.glow(brew)
	var liquid := Models.cyl(self, 0.44, 0.05, Color("7aff4a"), p + Vector3(0, 1.08, 0), Vector3.ZERO, -1.0, 16)
	liquid.material_override = brew
	for i in 4:
		var bub := Models.ball(self, 0.07 + i * 0.015, Color("aaff8a"), p + Vector3(randf_range(-0.25, 0.25), 1.12, randf_range(-0.25, 0.25)))
		bub.material_override = brew
		bubbles.append([bub, randf() * TAU, bub.position])
	_glow_light(p + Vector3(0, 0.8, 0), Color("8aff6a"))
	block(p, 1.2, 1.2)


func _candy_bucket(p: Vector3) -> void:
	var orange := Color("f08a1f")
	Models.cyl(stat, 0.32, 0.45, orange, p + Vector3(0, 0.23, 0), Vector3.ZERO, 0.28, 14)
	for s in [-1.0, 1.0]:
		Models.prism(stat, Vector3(0.1, 0.09, 0.02), Color("2b1a10"), p + Vector3(s * 0.1, 0.3, 0.31), Vector3.ZERO)
	Models.box(stat, Vector3(0.2, 0.04, 0.02), Color("2b1a10"), p + Vector3(0, 0.17, 0.31))
	var handle := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.3
	tm.outer_radius = 0.33
	handle.mesh = tm
	handle.material_override = Models.mat(Color("2b2b2b"))
	handle.position = p + Vector3(0, 0.46, 0)
	handle.rotation_degrees = Vector3(90, 0, 0)
	stat.add_child(handle)
	for i in 9:
		var a := i * 2.3
		Models.ball(stat, 0.07, CANDY_COLS[i % CANDY_COLS.size()], p + Vector3(cos(a) * 0.16 * (i % 3) * 0.6, 0.47 + (i % 3) * 0.04, sin(a) * 0.16 * (i % 3) * 0.6))
	block(p, 0.6, 0.6)


## Bonbons emballés tombés par terre.
func _candies(p: Vector3, n: int) -> void:
	for i in n:
		var a := i * 2.4 + p.x
		var q := p + Vector3(cos(a) * (0.5 + (i % 3) * 0.3), 0.06, sin(a) * (0.4 + (i % 2) * 0.3))
		var c: Color = CANDY_COLS[(i + int(p.z)) % CANDY_COLS.size()]
		var holder := Node3D.new()
		holder.position = q
		holder.rotation.y = a
		stat.add_child(holder)
		Models.ball(holder, 0.07, c, Vector3.ZERO, Vector3(1.3, 0.8, 0.9))
		for s in [-1.0, 1.0]:
			Models.prism(holder, Vector3(0.08, 0.1, 0.03), c.lightened(0.25), Vector3(s * 0.12, 0, 0), Vector3(0, 0, -s * 90))


func _cobweb(p: Vector3) -> void:
	var c := Color(1, 1, 1, 0.75)
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for k in 4:
		var bx := Models.box(self, Vector3(0.7, 0.015, 0.015), Color.WHITE, p, Vector3(0, 0, k * 45))
		bx.material_override = m
	for r in [0.12, 0.24]:
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = r
		tm.outer_radius = r + 0.015
		tm.rings = 8
		tm.ring_segments = 4
		ring.mesh = tm
		ring.material_override = m
		ring.position = p
		ring.rotation_degrees = Vector3(90, 0, 0)
		add_child(ring)


# ---------------------------------------------------------------- hiver

## Tas de neige, bonshommes de neige, neige au sol, igloo (pas à la plage, au désert ni en Arctique, déjà tout blanc).
const SNOW_SPOTS := [Vector3(-14.2, 0, 10.4), Vector3(-17.2, 0, -14.4), Vector3(20.2, 0, -13.2), Vector3(25.2, 0, -5.0),
	Vector3(-12.0, 0, -1.6), Vector3(10.6, 0, 18.0), Vector3(18.6, 0, 10.0), Vector3(-19.0, 0, 1.0)]
const SNOWMEN := [Vector3(-12.9, 0, 10.9), Vector3(-11.4, 0, -2.2), Vector3(20.6, 0, -11.8)]
## Grandes plaques de neige au sol : [centre, rayon]
const SNOW_FIELDS := [[Vector3(-14.5, 0, 12.0), 3.0], [Vector3(-16.0, 0, -13.0), 2.6], [Vector3(21.0, 0, -13.6), 2.6]]
const IGLOO := Vector3(-15.2, 0, 14.6)
const SNOW := Color("f4f8fc")
const SNOW_SHADE := Color("dfe8f2")

static var crowns: Array = []      # feuillages des arbres (position, rayon) : guirlandes de Noël


static func snowy_world() -> bool:
	return not (WorldSkin.beach() or WorldSkin.desert() or WorldSkin.arctic())


## Avant la fusion du décor : neige sur les arbres (hiver) et liste des feuillages pour les guirlandes (Noël).
static func winter_trees(deco: Node3D) -> void:
	crowns.clear()
	var inf := current()
	if inf["season"] != "winter":
		return
	for c in deco.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var mat := mi.material_override as StandardMaterial3D
		if mat == null or not mi.is_inside_tree():
			continue
		var col := mat.albedo_color
		var green := col.h > 0.2 and col.h < 0.5 and col.s > 0.25 and col.v < 0.85
		if not green:
			continue
		var sph := mi.mesh as SphereMesh
		var cy := mi.mesh as CylinderMesh
		var gp := mi.global_position
		var sc := mi.global_transform.basis.get_scale()
		if sph != null and sph.radius * sc.x >= 0.5:
			var r := sph.radius * sc.x
			crowns.append([gp, r])
			if snowy_world():
				Models.ball(mi.get_parent(), sph.radius * 0.8, SNOW, mi.position + Vector3(0, sph.radius * 0.5, 0), Vector3(1.15, 0.42, 1.15))
		elif cy != null and cy.top_radius < 0.05 and cy.bottom_radius * sc.x >= 0.45:
			# sapins (Arctique) et cyprès : guirlande en spirale
			crowns.append([gp, cy.bottom_radius * sc.x * 0.7, cy.height * sc.y])
	if crowns.size() > 70:
		crowns.shuffle()
		crowns.resize(70)


func _winter() -> void:
	if not snowy_world():
		return
	add_child(SnowOverlay.new())
	for i in SNOW_SPOTS.size():
		var p: Vector3 = SNOW_SPOTS[i]
		kn("holiday", "snow-pile", p, 1.1 + (i % 2) * 0.3, i * 1.3)
	for f in SNOW_FIELDS:
		var c: Vector3 = f[0]
		var r: float = f[1]
		for k in 4:
			var a := k * 1.7
			var d := Models.cyl(stat, r * (0.55 + (k % 2) * 0.2), 0.03, SNOW, c + Vector3(cos(a) * r * 0.4, 0.02 + k * 0.004, sin(a) * r * 0.3), Vector3.ZERO, -1.0, 14)
			d.scale = Vector3(1.25, 1, 0.9)
			d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kn("holiday", "snow-flat-large", c + Vector3(0, 0.01, 0), r / 1.6, c.x)
	for i in SNOWMEN.size():
		kn("holiday", "snowman-hat" if i % 2 == 0 else "snowman", SNOWMEN[i], 1.0 + (i % 2) * 0.1, randf_range(-0.6, 0.6) + PI * 0.1)
		kn("holiday", "snow-pile", SNOWMEN[i] + Vector3(0.5, 0, 0.4), 1.0, i)
		if main != null:
			main.obstacles.append(Rect2(SNOWMEN[i].x - 0.35, SNOWMEN[i].z - 0.35, 0.7, 0.7))
	var ig := Arctic.igloo(0.8)
	ig.position = IGLOO
	ig.rotation.y = 0.5
	stat.add_child(ig)
	if main != null:
		main.obstacles.append(Rect2(IGLOO.x - 1.2, IGLOO.z - 1.2, 2.4, 2.4))


# ---------------------------------------------------------------- Noël et Nouvel An

const SANTA := Vector3(26.9, 0, 18.4)
const CANES := [Vector3(12.9, 0, -4.6), Vector3(14.3, 0, -4.6), Vector3(30.8, 0, 12.6), Vector3(30.8, 0, 17.4)]
const GINGER := [Vector3(30.2, 0, 15.6), Vector3(-13.6, 0, 13.4)]
const BLINK_COLS := [Color("ff3a4a"), Color("ffd23f"), Color("4ab0ff"), Color("6aff7a")]
var blink: Array[StandardMaterial3D] = []
var blink_t := 0.0


func _christmas() -> void:
	for c in BLINK_COLS:
		var m := Models.glow_mat(c, 1.6)
		blink.append(m)
	if snowy_world():
		_fall([Color.WHITE, Color("eef6ff")], 50, 0.09, -0.9)
	# Grand sapin décoré près de la terrasse, avec des cadeaux
	var t := XMAS_TREE
	kn("holiday", "tree-decorated-snow" if snowy_world() else "tree-decorated", t, 1.3)
	block(t, 1.6, 1.6)
	var star := Models.ball(self, 0.2, Color("ffd23f"), t + Vector3(0, 3.1, 0), Vector3(1, 1, 0.4))
	star.material_override = Models.glow_mat(Color("ffd23f"), 2.0)
	DayCycle.glow(star.material_override)
	for k in 12:
		var h := 0.6 + (k % 6) * 0.36
		var rr := 0.8 - (h - 0.6) * 0.3
		var a := k * 2.4
		var ball := Models.ball(self, 0.08, Color.WHITE, t + Vector3(cos(a) * rr, h, sin(a) * rr))
		ball.material_override = blink[k % blink.size()]
	_gifts(t + Vector3(-0.5, 0, 1.0), 3)
	_gifts(SANTA + Vector3(0.9, 0, -0.5), 2)
	# Guirlande qui clignote, couronne et chaussettes sur le camion
	for k in 19:
		var x := -2.8 + k * 0.3
		var y := 2.5 - sin(fposmod(k, 4) / 4.0 * PI) * 0.18
		var bulb := Models.ball(self, 0.1, Color.WHITE, World.TRUCK_POS + Vector3(x, y, 1.12), Vector3(1, 1.3, 1))
		bulb.material_override = blink[k % blink.size()]
	kn("holiday", "wreath-decorated", World.TRUCK_POS + Vector3(-2.0, 1.7, 1.2), 0.9)
	# Guirlandes qui clignotent dans les arbres
	_tree_lights()
	# Sucres d'orge, bonshommes pain d'épice, casse-noisettes, renne et traîneau
	for i in CANES.size():
		kn("holiday", "candy-cane-red" if i % 2 == 0 else "candy-cane-green", CANES[i], 2.0, PI if i % 2 == 1 else 0.0)
		block(CANES[i], 0.3, 0.3)
	for i in GINGER.size():
		kn("holiday", "gingerbread-man" if i % 2 == 0 else "gingerbread-woman", GINGER[i], 1.8, randf_range(-0.4, 0.4))
		block(GINGER[i], 0.6, 0.4)
	if snowy_world():
		kn("holiday", "reindeer", Vector3(-12.6, 0, 15.8), 1.25, 0.9)
		block(Vector3(-12.6, 0, 15.8), 1.2, 1.2)
	# Corde avec des chaussettes entre les deux sucres d'orge à côté du sapin
	var a0: Vector3 = CANES[2] + Vector3(0, 0.8, 0)
	var a1: Vector3 = CANES[3] + Vector3(0, 0.8, 0)
	var rope := Models.box(stat, Vector3(0.025, 0.025, a0.distance_to(a1)), Color("f4f1ea"), (a0 + a1) * 0.5)
	rope.look_at_from_position((a0 + a1) * 0.5, a1, Vector3.UP)
	for k in 3:
		kn("holiday", ["sock-red", "sock-green", "sock-red-cane"][k], a0.lerp(a1, 0.25 + k * 0.25) + Vector3(0, -0.4, 0), 0.6, PI / 2.0)
	# Lanternes de Noël (allumées la nuit)
	for p in [Vector3(24.2, 0, 19.2)]:
		kn("holiday", "lantern", p, 1.1)
		_glow_light(p + Vector3(0, 1.6, 0), Color("ffd08a"))
		block(p, 0.4, 0.4)
	# Le Père Noël (modèle libre de droits) à côté du sapin : il offre le bonnet
	_giver("santa", "", SANTA, 1.0, SANTA_YAW, "santa")
	if info["event"] == "newyear":
		firework_t = 2.0


func _gifts(p: Vector3, n: int) -> void:
	var gifts := ["present-a-cube", "present-b-round", "present-a-rectangle", "present-b-cube", "present-a-round", "present-b-rectangle"]
	for k in n:
		var gp := p + Vector3(k * 0.45, 0, (k % 2) * 0.4)
		if n == 3 and k == 1:
			_surprise(gp + Vector3(0, 0, 0.15))
			continue
		kn("holiday", gifts[(k + n) % gifts.size()], gp, 1.05 + (k % 2) * 0.2, k * 0.6)


## Le gros cadeau rond : le bonnet est dedans. On parle d'abord au Père Noël, puis on tape le cadeau.
var gift: Node3D
var gift_mark: Label3D
var santa_talked := false


func _surprise(p: Vector3) -> void:
	gift = Node3D.new()
	gift.position = p
	add_child(gift)
	var m := kn("holiday", "present-a-round", Vector3.ZERO, 1.5, 0.6, false)
	if m.get_parent() != null:
		m.get_parent().remove_child(m)
	m.position = Vector3.ZERO
	gift.add_child(m)
	gift_mark = Models.label(gift, "!", Vector3(0, 1.1, 0), 130, Color("ff5a4a"))
	gift_mark.visible = false


## Appui sur le Père Noël ou sur le gros cadeau. Renvoie vrai si l'appui était pour eux.
func tap(screen: Vector2) -> bool:
	if hat_id != "santa" or giver == null or gift == null or main == null:
		return false
	var cam: Camera3D = main.camera
	var on_gift := _tap_dist(cam, screen, gift.position + Vector3(0, 0.45, 0))
	var on_santa := minf(_tap_dist(cam, screen, giver.position + Vector3(0, 0.6, 0)), _tap_dist(cam, screen, giver.position + Vector3(0, 1.3, 0)))
	if minf(on_gift, on_santa) > 60.0:
		return false
	var who := gift if on_gift < on_santa else giver
	if main.flat_dist(who.position, main.player.position) > main.TAP_RANGE + 1.5:
		main.ui.toast("Approche-toi !")
		return true
	var tw := who.create_tween()
	tw.tween_property(who, "position:y", 0.3, 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_property(who, "position:y", 0.0, 0.16).set_ease(Tween.EASE_IN)
	Sfx.play("pop", -2.0, 0.2, who.global_position)
	if who == giver:
		santa_talked = true
	elif Hats.owned("santa"):
		main.ui.toast("Le cadeau est vide : tu as déjà le bonnet !")
	elif not santa_talked:
		main.ui.toast("Parle d'abord au Père Noël !")
	else:
		Models.puff(main, gift.global_position + Vector3(0, 0.8, 0))
		_give_hat()
	return true


func _tap_dist(cam: Camera3D, screen: Vector2, p: Vector3) -> float:
	return 9999.0 if cam.is_position_behind(p) else cam.unproject_position(p).distance_to(screen)


func _give_hat() -> void:
	Hats.give(hat_id)
	Sfx.play("ach")
	main.player.set_hat(hat_id)
	main.ui.show_banner("Cadeau de fête : " + String(Hats.info(hat_id)["name"]) + " !", "Il est à toi pour toujours. Change de tenue au panneau-menu (onglet Tenue).")


## Guirlandes qui clignotent autour des feuillages (une seule « multi-mesh » par couleur : léger).
func _tree_lights() -> void:
	if crowns.is_empty():
		return
	var per: Array = [[], [], [], []]
	for c in crowns:
		var cp: Vector3 = c[0]
		var r: float = c[1]
		if c.size() > 2:
			# cône : spirale de bas en haut
			var h: float = c[2]
			for k in 10:
				var u := k / 10.0
				var a := u * TAU * 2.0
				per[k % 4].append(cp + Vector3(cos(a) * r * (1.0 - u * 0.85) * 1.05, (u - 0.45) * h, sin(a) * r * (1.0 - u * 0.85) * 1.05))
		else:
			for k in 8:
				var a := k * TAU / 8.0 + cp.x
				per[k % 4].append(cp + Vector3(cos(a) * r * 0.97, (fposmod(k, 3) - 1.0) * r * 0.35, sin(a) * r * 0.97))
	var sm := SphereMesh.new()
	sm.radius = 0.07
	sm.height = 0.14
	sm.radial_segments = 6
	sm.rings = 3
	for i in 4:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = sm
		mm.instance_count = per[i].size()
		for k in per[i].size():
			mm.set_instance_transform(k, Transform3D(Basis(), per[i][k]))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = blink[i]
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)


## Personnage qui offre le chapeau de fête (Père Noël, fantôme...) : bulle de texte quand le chef approche.
var giver: Node3D
var giver_say: Label3D
var giver_t := 0.0
var bubbles: Array = []


func _giver(kit: String, model: String, pos: Vector3, s: float, rot: float, hat: String) -> void:
	giver = Node3D.new()
	giver.position = pos
	giver.rotation.y = rot
	add_child(giver)
	var m: Node3D
	if kit == "santa":
		m = Santa.build()
		giver.add_child(m)
		_fit(m, 1.75)
		Models.merge_parts(m)
	else:
		var path := "res://assets/models/kenney_%s/%s.glb" % [kit, model]
		m = (load(path) as PackedScene).instantiate() as Node3D
		m.scale = Vector3.ONE * s
		giver.add_child(m)
		var ap := m.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap != null and ap.has_animation("idle"):
			ap.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
			ap.play("idle")
	giver_say = Label3D.new()
	giver_say.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	giver_say.font_size = Game.fs(64)
	giver_say.outline_size = 14
	giver_say.outline_modulate = Color("c0202a") if hat == "santa" else Color("5a2a8a")
	giver_say.position = Vector3(0, 2.4, 0)
	giver_say.pixel_size = 0.006
	giver_say.visible = false
	giver.add_child(giver_say)
	if hat == "santa":
		giver_say.offset = Vector2(-190, 50)     # à gauche : le sapin et le gros cadeau restent visibles
	hat_spot = pos
	hat_id = hat
	block(pos, 0.9, 0.9)


## Met un modèle à la bonne taille (hauteur en mètres), posé au sol et centré.
func _fit(m: Node3D, h: float) -> void:
	var box := AABB()
	var first := true
	for c in m.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var b: AABB = (m.global_transform.affine_inverse() * mi.global_transform) * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	if box.size.y > 0.01:
		var k := h / box.size.y
		m.scale = Vector3.ONE * k
		m.position = Vector3(-box.get_center().x * k, -box.position.y * k, -box.get_center().z * k)


func _update_giver(delta: float) -> void:
	giver_t += delta
	for b in bubbles:
		b[1] += delta * 2.0
		var n: Node3D = b[0]
		n.position = b[2] + Vector3(0, fposmod(b[1], 1.0) * 0.15, 0)
		n.scale = Vector3.ONE * (1.0 - fposmod(b[1], 1.0) * 0.6)
	if giver == null:
		return
	if hat_id == "witch":
		giver.position.y = 0.25 + sin(giver_t * 1.8) * 0.15     # le fantôme flotte
	else:
		# il se balance doucement en riant
		giver.rotation.z = sin(giver_t * 1.5) * 0.025
		giver.scale.y = 1.0 + sin(giver_t * 3.0) * 0.012
	if main != null and main.player != null:
		var d := Vector2(main.player.position.x - hat_spot.x, main.player.position.z - hat_spot.z).length()
		giver_say.visible = d < 6.0
		if hat_id == "santa":
			if Hats.owned("santa"):
				giver_say.text = "Joyeux Noël !"
			elif santa_talked:
				giver_say.text = "J'ai un cadeau pour toi !\nOuvre le gros cadeau rond\nsous le sapin !"
			else:
				giver_say.text = "Ho ho ho !\nViens me parler !"
			if gift_mark != null:
				gift_mark.visible = santa_talked and not Hats.owned("santa")
				gift_mark.position.y = 1.1 + absf(sin(giver_t * 4.0)) * 0.15
		else:
			giver_say.text = "Bouh !\nViens chercher ton\nchapeau de sorcière !" if not Hats.owned("witch") else "Joyeux Halloween !"


const SANTA_YAW := -0.3


func _update_christmas(delta: float) -> void:
	blink_t += delta
	var boost := 1.0
	if main != null and main.day != null:
		boost = 1.0 + 1.4 * main.day.night
	for i in blink.size():
		var on := sin(blink_t * 2.2 + i * 1.6) > -0.2
		blink[i].emission_energy_multiplier = (1.8 if on else 0.15) * boost


func _firework() -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = 40
	p.lifetime = 1.6
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 4.0
	p.gravity = Vector3(0, -2.0, 0)
	p.damping_min = 1.5
	p.damping_max = 2.0
	var sm := SphereMesh.new()
	sm.radius = 0.07
	sm.height = 0.14
	sm.radial_segments = 4
	sm.rings = 2
	var c: Color = FIREWORK_COLORS[randi() % FIREWORK_COLORS.size()]
	sm.material = Models.glow_mat(c, 3.0)
	p.mesh = sm
	var center := World.TRUCK_POS
	if main != null and main.player != null:
		center = main.player.position
	p.position = center + Vector3(randf_range(-9, 9), randf_range(9, 12), randf_range(-12, -4))
	add_child(p)
	Sfx.play("pop", -12.0, 0.2)
	get_tree().create_timer(2.5).timeout.connect(p.queue_free)


func _process(delta: float) -> void:
	check_t -= delta
	if check_t <= 0.0:
		check_t = 2.0
		_apply()
		if fireflies != null and main != null and main.day != null:
			fireflies.visible = main.day.is_evening() and not Game.low_quality()
	# Chapeau de sorcière : il suffit d'aller voir le fantôme (celui de Noël est dans le gros cadeau rond)
	if hat_id == "witch" and main != null and main.player != null and not Hats.owned(hat_id):
		if Vector2(main.player.position.x - hat_spot.x, main.player.position.z - hat_spot.z).length() < 2.2:
			_give_hat()
	if not blink.is_empty():
		_update_christmas(delta)
	_update_giver(delta)
	if Game.low_quality():
		return
	for b in bats:
		b[2] += delta * 0.9
		var n: Node3D = b[0]
		var c: Vector3 = b[5]
		var prev := n.position
		n.position = c + Vector3(cos(b[2]) * b[3], b[4] + sin(b[2] * 4.0) * 0.5, sin(b[2] * 1.3) * b[3])
		var v := n.position - prev
		if v.length() > 0.0001:
			n.rotation.y = atan2(v.x, v.z)
		for w in b[1]:
			(w as Node3D).rotation.z = sin(b[2] * 40.0) * 0.9 * (1.0 if (w as Node3D).position.x > 0 else -1.0)
	if info.get("event", "") == "newyear" and main != null and main.day != null and main.day.is_evening():
		firework_t -= delta
		if firework_t <= 0.0:
			firework_t = randf_range(6.0, 12.0)
			_firework()
			if randf() < 0.5:
				get_tree().create_timer(0.4).timeout.connect(_firework)
