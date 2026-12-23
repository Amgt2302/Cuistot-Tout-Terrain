class_name World
extends RefCounted
## Construit l'ambiance (ciel de fin de journée, soleil) et le décor de campagne.

const PEN := Rect2(-13.5, -2.5, 7.0, 7.0)          # enclos des vaches (x, z, largeur, profondeur)
const FIELD_ORIGIN := Vector3(6.6, 0, 0.2)        # premier plant de blé
const TRUCK_POS := Vector3(0, 0, -11)
const TRUCK_INSIDE := Rect2(-1.15, -12.1, 3.7, 2.2)   # intérieur de la caisse (x, z)
const TRUCK_DOOR := Vector3(3.4, 0, -11.0)
const BARNUM_POS := Vector3(0.5, 0, -16.4)        # barnum de préparation, derrière le camion
const SERVE_SPOT := Vector3(0.8, 0.85, -10.37)    # fenêtre de service dans le camion

# Zones à débloquer (x, z, largeur, profondeur)
const Z_GARDEN := Rect2(-5, 9.5, 10, 7)
const Z_FOREST := Rect2(-27.5, -4, 10.5, 20)
const Z_GOATS := Rect2(7, 9.5, 10, 8)
const Z_LAKE := Rect2(17, -5, 11.5, 17)
const ZONES := {"z_garden": Z_GARDEN, "z_forest": Z_FOREST, "z_goats": Z_GOATS, "z_lake": Z_LAKE}
const FOREST_CLEARING := Rect2(-24.0, -2.0, 6.0, 14.5)   # là où poussent les champignons
## Gnome caché au fond de la forêt : pas d'arbre devant lui (sinon on ne voit que son « Hé ! »).
const GNOME_POS := Vector3(-26.2, 0, 13.6)
const GNOME_CLEAR := Rect2(-27.6, 12.3, 3.2, 4.2)
const LAKE_CENTER := Vector3(23.7, 0, 3.5)
const PIER_Z := 3.5


static func build_environment(root: Node3D) -> void:
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	var beach := WorldSkin.beach()
	var desert := WorldSkin.desert()
	var arctic := WorldSkin.arctic()
	var japan := WorldSkin.japan()
	var city := WorldSkin.city()
	sky_mat.sky_top_color = Color("4a9fe0") if beach else (Color("4f8fd8") if desert else (Color("3a5fb0") if arctic else Color("6c79c4")))
	sky_mat.sky_horizon_color = Color("bfeaff") if beach else (Color("ffd9a6") if desert else (Color("d8ecff") if arctic else Color("ffb88a")))
	sky_mat.ground_horizon_color = Color("bfeaff") if beach else (Color("ffd9a6") if desert else (Color("d8ecff") if arctic else Color("ffc49a")))
	sky_mat.ground_bottom_color = Color("3cc6d8") if beach else (Desert.SAND if desert else (Arctic.SNOW if arctic else Color("5d7d45")))
	if japan:
		sky_mat.sky_top_color = Color("7aa8e0")
		sky_mat.sky_horizon_color = Color("ffe0ec")
		sky_mat.ground_horizon_color = Color("ffe0ec")
		sky_mat.ground_bottom_color = Japan.GRASS
	elif city:
		sky_mat.sky_top_color = Color("5a8fd8")
		sky_mat.sky_horizon_color = Color("ffd8a8")
		sky_mat.ground_horizon_color = Color("ffd8a8")
		sky_mat.ground_bottom_color = City.COBBLE
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.95
	env.fog_enabled = true
	env.fog_light_color = Color("d6f2ff") if beach else (Color("ffe0b8") if desert else (Color("e4f2ff") if arctic else Color("ffc59a")))
	if japan or city:
		env.fog_light_color = Color("ffd0dc") if japan else Color("ffd0a0")
		env.ambient_light_energy = 0.55
		env.tonemap_exposure = 0.88
		env.adjustment_saturation = 1.3
	env.fog_density = 0.0025
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.2
	var we := WorldEnvironment.new()
	we.name = "WorldEnv"
	we.environment = env
	root.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.add_to_group("sun")
	sun.rotation_degrees = Vector3(-48, 32, 0)
	sun.light_color = Color("fff3dc") if beach else (Color("fff0d0") if desert else (Color("eef6ff") if arctic else Color("ffd6a8")))
	if japan:
		sun.light_color = Color("fff0f4")
	elif city:
		sun.light_color = Color("ffe2b8")
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	root.add_child(sun)


static func build_scenery(root: Node3D, obstacles: Array[Rect2]) -> void:
	var deco := Node3D.new()
	deco.name = "Decor"
	root.add_child(deco)

	# Sol
	var ground := PlaneMesh.new()
	ground.size = Vector2(200, 200)
	var beach := WorldSkin.beach()
	var desert := WorldSkin.desert()
	var arctic := WorldSkin.arctic()
	var japan := WorldSkin.japan()
	var city := WorldSkin.city()
	Models.add(deco, ground, Beach.SAND if beach else (Desert.SAND if desert else (Arctic.SNOW if arctic else (Japan.GRASS if japan else (City.GRASS if city else Color("86c45a"))))))
	if beach:
		_build_sea(deco)

	# Clairière en terre devant le camion + chemin des clients
	var dirt := Color("ecd096") if beach else (Desert.SAND_LIGHT if desert else (Arctic.SNOW_SHADE if arctic else (Japan.PATH if japan else (City.COBBLE if city else Color("d2ad7f")))))
	var clearing := Models.cyl(deco, 7.5, 0.02, dirt, Vector3(0, 0.01, -7.5), Vector3.ZERO, -1.0, 28)
	clearing.scale = Vector3(1.15, 1, 0.75)
	Models.box(deco, Vector3(30, 0.02, 2.8), dirt, Vector3(21, 0.012, -8.6))
	Models.box(deco, Vector3(2.4, 0.02, 12), dirt.lightened(0.05), Vector3(1.5, 0.013, 1.0))
	# Pavés
	for i in 26:
		var x := -3.0 + (i % 13) * 0.5
		var z := -8.0 + (i / 13) * 0.5
		Models.box(deco, Vector3(0.44, 0.03, 0.42), Color("c9a06a") if beach else (Color("d07a4a") if desert else (Color("a8c0d4") if arctic else (Japan.STONE if japan else (City.COBBLE_DARK if city else Color("bcae9e"))))), Vector3(x + randf_range(-0.03, 0.03), 0.02, z), Vector3(0, randf_range(-6, 6), 0))

	# Terre du champ de blé
	Models.box(deco, Vector3(5.2, 0.08, 4.9), Color("c9a26a") if beach else (Color("a8683c") if desert else Color("8b5e3c")), FIELD_ORIGIN + Vector3(1.8, 0.04, 1.8))

	# Enclos : clôtures avec une porte sur la droite
	var x0 := PEN.position.x
	var z0 := PEN.position.y
	var x1 := PEN.end.x
	var z1 := PEN.end.y
	var f1 := _fence(PEN.size.x, true)
	f1.position = Vector3((x0 + x1) / 2.0, 0, z0)
	deco.add_child(f1)
	var f2 := _fence(PEN.size.x, true)
	f2.position = Vector3((x0 + x1) / 2.0, 0, z1)
	deco.add_child(f2)
	var f3 := _fence(PEN.size.y, false)
	f3.position = Vector3(x0, 0, (z0 + z1) / 2.0)
	deco.add_child(f3)
	var gate_a := 0.0
	var gate_b := 2.2
	var f4 := _fence(gate_a - z0, false)
	f4.position = Vector3(x1, 0, (z0 + gate_a) / 2.0)
	deco.add_child(f4)
	var f5 := _fence(z1 - gate_b, false)
	f5.position = Vector3(x1, 0, (gate_b + z1) / 2.0)
	deco.add_child(f5)
	obstacles.append(Rect2(x0, z0 - 0.1, PEN.size.x, 0.2))
	obstacles.append(Rect2(x0, z1 - 0.1, PEN.size.x, 0.2))
	obstacles.append(Rect2(x0 - 0.1, z0, 0.2, PEN.size.y))
	obstacles.append(Rect2(x1 - 0.1, z0, 0.2, gate_a - z0))
	obstacles.append(Rect2(x1 - 0.1, gate_b, 0.2, z1 - gate_b))
	if beach:
		# Cocoteraie : sable plus foncé et un petit tas de noix
		Models.box(deco, Vector3(PEN.size.x - 0.3, 0.02, PEN.size.y - 0.3), Beach.SAND_DARK, Vector3(PEN.get_center().x, 0.012, PEN.get_center().y))
		for i in 4:
			Models.ball(deco, 0.15, Beach.COCO, Vector3(-12.8 + i * 0.22, 0.15, 3.6 + (i % 2) * 0.2))
	else:
		# Abreuvoir et botte de foin
		Models.box(deco, Vector3(1.4, 0.4, 0.5), Models.WOOD, Vector3(-12.6, 0.2, 3.6))
		Models.box(deco, Vector3(1.3, 0.05, 0.4), Color("6fb3e0"), Vector3(-12.6, 0.41, 3.6))
		Models.cyl(deco, 0.5, 0.9, Color("e3c25a"), Vector3(-12.7, 0.5, -1.6), Vector3(0, 0, 90))

	# Camion
	var truck := Models.truck()
	truck.name = "Truck"
	truck.position = TRUCK_POS
	if beach:
		Beach.decorate_truck(truck)
	elif desert:
		Desert.decorate_truck(truck)
	elif arctic:
		Arctic.decorate_truck(truck)
	elif japan:
		Japan.decorate_truck(truck)
	elif city:
		City.decorate_truck(truck)
	deco.add_child(truck)
	# Cabine pleine + murs de la caisse (on entre par la porte à droite)
	var tx := TRUCK_POS.x
	var tz := TRUCK_POS.z
	obstacles.append(Rect2(tx - 3.3, tz - 1.3, 2.1, 2.6))           # cabine
	obstacles.append(Rect2(tx - 1.25, tz - 1.3, 3.95, 0.15))        # mur du fond
	obstacles.append(Rect2(tx - 1.25, tz + 1.1, 3.95, 0.3))         # mur avant (fenêtre de service)
	obstacles.append(Rect2(tx + 2.55, tz - 1.3, 0.15, 0.35))        # porte : montant arrière
	obstacles.append(Rect2(tx + 2.55, tz + 0.95, 0.15, 0.45))       # porte : montant avant
	obstacles.append(Rect2(tx - 1.0, tz - 1.1, 2.6, 0.2))           # plan de travail
	# Barnum de préparation derrière le camion
	var barn := Props.barnum()
	barn.name = "Barnum"
	barn.position = BARNUM_POS
	deco.add_child(barn)
	for x in [-2.8, 2.8]:
		for z in [-1.8, 1.8]:
			obstacles.append(Rect2(BARNUM_POS.x + x - 0.1, BARNUM_POS.z + z - 0.1, 0.2, 0.2))
	obstacles.append(Rect2(BARNUM_POS.x - 2.5, BARNUM_POS.z - 1.75, 5.0, 0.9))
	Models.box(deco, Vector3(7.5, 0.02, 5.5), Color("d2ad7f"), BARNUM_POS + Vector3(0, 0.011, 0))
	var board := Models.menu_board()
	board.position = Vector3(-3.6, 0, -8.6)
	board.rotation_degrees.y = 20
	deco.add_child(board)
	obstacles.append(Rect2(-4.0, -9.0, 0.8, 0.8))
	# Petites plantes à côté du camion
	for p in [Vector3(-3.6, 0, -10.2), Vector3(3.6, 0, -10.4)]:
		if desert:
			Desert.desert_bush(deco, p, 0.8)
		elif arctic:
			Arctic.snow_bush(deco, p, 0.8)
		elif beach:
			Beach.tropical_bush(deco, p, 0.8)
		elif japan:
			Japan.lantern(deco, p, 0.9)
		elif city:
			City.potted_tree(deco, p)
		else:
			Models.ball(deco, 0.45, Color("4f9a3a"), p + Vector3(0, 0.3, 0), Vector3(1, 0.8, 1))

	# Arbres autour de la zone de jeu
	var tree_spots := [
		Vector3(-14.5, 0, -7.2), Vector3(-17, 0, 2), Vector3(-19, 0, 7), Vector3(-17, 0, 13),
		Vector3(-21, 0, 15), Vector3(19.4, 0, 17.6), Vector3(17, 0, 13), Vector3(18.5, 0, 3),
		Vector3(16, 0, -3.5), Vector3(-7.2, 0, -19.8), Vector3(7, 0, -13.5), Vector3(-9.5, 0, -19.5),
		Vector3(9.5, 0, -12.5), Vector3(-23.5, 0, -8.0), Vector3(19, 0, -14), Vector3(-23, 0, 11),
	]
	for p in tree_spots:
		if _in_zone(p, 1.5):
			continue
		var t := Beach.palm_tree(randf_range(0.9, 1.2)) if beach else (Desert.cactus(randf_range(0.9, 1.2)) if desert else (Arctic.snowy_pine(randf_range(0.9, 1.2)) if arctic else (Japan.cherry_tree(randf_range(0.9, 1.2)) if japan else (City.plane_tree(randf_range(0.9, 1.2)) if city else Models.tree(randf_range(0.9, 1.3))))))
		t.position = p
		t.rotation.y = randf() * TAU
		deco.add_child(t)
	for i in 10:
		var c := Beach.palm_tree(randf_range(1.0, 1.3)) if beach else (Desert.cactus(randf_range(1.1, 1.5)) if desert else (Arctic.snowy_pine(randf_range(1.1, 1.5)) if arctic else (Japan.pine(randf_range(1.0, 1.4)) if japan else Models.cypress(randf_range(0.9, 1.4)))))
		c.position = Vector3(randf_range(-30, 30), 0, randf_range(-21.5, -20.0) if beach else randf_range(-28, -21))
		c.position.x = _clear_of_reserve(c.position.x)
		deco.add_child(c)
	if beach:
		_build_beach_far(deco)
		_build_zone_decor(deco, obstacles)
		_beach_details(deco)
		return
	if arctic:
		_build_arctic_far(deco)
		_build_zone_decor(deco, obstacles)
		_arctic_details(deco)
		return
	if desert:
		_build_desert_far(deco)
		_build_zone_decor(deco, obstacles)
		_desert_details(deco)
		return
	if japan:
		_build_japan_far(deco)
		_build_zone_decor(deco, obstacles)
		_japan_details(deco)
		return
	if city:
		_build_city_far(deco)
		_build_zone_decor(deco, obstacles)
		_city_details(deco)
		return

	# Collines au loin
	var hill_colors := [Color("6fae4a"), Color("7cbb55"), Color("5f9c43"), Color("88c25e")]
	for i in 14:
		var r := randf_range(14, 24)
		var p := Vector3(-70 + i * 11 + randf_range(-3, 3), -r * 0.62, randf_range(-58, -44))
		Models.ball(deco, r, hill_colors[i % 4], p, Vector3(1.4, 1.0, 1.0))
	for i in 6:
		var r := randf_range(12, 18)
		var side := -1.0 if i % 2 == 0 else 1.0
		Models.ball(deco, r, hill_colors[(i + 1) % 4], Vector3(side * randf_range(42, 55), -r * 0.6, randf_range(-30, 10)), Vector3(1, 1, 1.4))

	# Village au loin (à droite)
	var village := Node3D.new()
	village.position = Vector3(20, 0, -30)
	deco.add_child(village)
	var church := Models.church()
	church.position = Vector3(3, 0, -4)
	village.add_child(church)
	for i in 9:
		var h := Models.house(randf_range(2.2, 3.4), randf_range(2.2, 3.0), randf_range(2.0, 3.2))
		h.position = Vector3(-8 + (i % 5) * 4.2 + randf_range(-0.6, 0.6), 0, -(i / 5) * 4.5 + randf_range(-0.6, 0.6))
		h.rotation_degrees.y = randf_range(-12, 12)
		village.add_child(h)

	_build_zone_decor(deco, obstacles)

	# Touffes d'herbe, fleurs et cailloux
	for i in 70:
		var p := Vector3(randf_range(-20, 20), 0, randf_range(-16, 12))
		if _is_busy_spot(p):
			continue
		var r := randi() % 6
		if r < 3:
			Models.cyl(deco, 0.12, 0.3, Color("5f9f3c"), p + Vector3(0, 0.15, 0), Vector3.ZERO, 0.0, 5)
		elif r < 5:
			var fc: Color = [Color("ffffff"), Color("ffd23f"), Color("ff7b9c"), Color("b38cff")][randi() % 4]
			Models.ball(deco, 0.08, fc, p + Vector3(0, 0.12, 0))
		else:
			Models.ball(deco, 0.22, Color("a7a39b"), p + Vector3(0, 0.06, 0), Vector3(1.3, 0.5, 1))


static func _in_zone(p: Vector3, margin: float) -> bool:
	for id in ZONES:
		if (ZONES[id] as Rect2).grow(margin).has_point(Vector2(p.x, p.z)):
			return true
	return false


## Décor visible même quand la zone est fermée : la forêt, le lac et son ponton, la grange.
static func _build_zone_decor(deco: Node3D, obstacles: Array[Rect2]) -> void:
	# Forêt
	var f := Z_FOREST
	Models.box(deco, Vector3(f.size.x, 0.02, f.size.y), Color("4f9a4a") if WorldSkin.beach() else (Color("d98a5a") if WorldSkin.desert() else (Arctic.SNOW_SHADE if WorldSkin.arctic() else (Japan.MOSS if WorldSkin.japan() else Color("5f9a42")))), Vector3(f.get_center().x, 0.012, f.get_center().y))
	# Arbres sur le pourtour, clairière au milieu pour bien voir le chef
	Models.box(deco, Vector3(FOREST_CLEARING.size.x + 1.0, 0.022, FOREST_CLEARING.size.y + 1.0), Arctic.SNOW if WorldSkin.arctic() else Color("74b04e"), Vector3(FOREST_CLEARING.get_center().x, 0.014, FOREST_CLEARING.get_center().y))
	var placed := 0
	var tries := 0
	while placed < 30 and tries < 400:
		tries += 1
		var p := Vector3(randf_range(f.position.x + 0.6, f.end.x - 0.6), 0, randf_range(f.position.y + 0.6, f.end.y - 1.2))
		if FOREST_CLEARING.grow(0.8).has_point(Vector2(p.x, p.z)):
			continue
		if not WorldSkin.beach() and GNOME_CLEAR.has_point(Vector2(p.x, p.z)):
			continue
		placed += 1
		var i := placed
		var t: Node3D
		if WorldSkin.arctic():
			t = Arctic.snowy_pine(randf_range(0.8, 1.2))
		elif WorldSkin.japan():
			t = Japan.bamboo(randf_range(0.9, 1.2)) if i % 4 != 0 else Japan.cherry_tree(randf_range(0.8, 1.0))
		elif WorldSkin.city():
			t = City.plane_tree(randf_range(0.9, 1.25))
		elif WorldSkin.desert():
			t = Node3D.new()
			if i % 2 == 0:
				t.add_child(Desert.cactus(randf_range(0.8, 1.1)))
			else:
				Models.ball(t, randf_range(0.6, 1.0), Desert.ROCK, Vector3(0, 0.4, 0), Vector3(1.3, 0.8, 1.1))
				Models.ball(t, 0.5, Desert.ROCK_DARK, Vector3(0.5, 0.3, 0.3), Vector3(1.2, 0.7, 1))
		elif WorldSkin.beach():
			t = Beach.palm_tree(randf_range(0.8, 1.1)) if i % 2 == 0 else Node3D.new()
			if i % 2 == 1:
				Beach.tropical_bush(t, Vector3.ZERO, randf_range(1.0, 1.5))
		else:
			t = Models.tree(randf_range(0.9, 1.3)) if i % 3 != 0 else Models.cypress(randf_range(0.9, 1.3))
		t.position = p
		t.rotation.y = randf() * TAU
		deco.add_child(t)
	# Petit buisson devant le gnome : il reste à moitié caché (on voit son bonnet et sa tête)
	if not WorldSkin.beach():
		var bush := Color("5f9a42")
		if WorldSkin.arctic():
			bush = Arctic.SNOW
		elif WorldSkin.desert():
			bush = Desert.ROCK
		elif WorldSkin.japan():
			bush = Color("4f8a3a")
		var bp := GNOME_POS + Vector3(0.35, 0, 0.75)
		Models.ball(deco, 0.42, bush, bp + Vector3(0, 0.3, 0), Vector3(1.5, 0.85, 1.0))
		Models.ball(deco, 0.3, bush.lightened(0.08), bp + Vector3(-0.45, 0.22, 0.1), Vector3(1.3, 0.8, 1.0))
	# Lac + ponton
	Props.lake(deco, LAKE_CENTER, 4.5, 6.5)
	deco.add_child(LakeLife.new().setup(LAKE_CENTER, 4.5, 6.5))
	Props.pier(deco, 17.6, 21.8, PIER_Z)
	obstacles.append(Rect2(19.4, -3.0, 9.0, 5.9))
	obstacles.append(Rect2(19.4, 4.1, 9.0, 5.9))
	obstacles.append(Rect2(21.9, 2.9, 6.5, 1.2))
	# Chèvres : grange (à la plage : grande paillote)
	if WorldSkin.arctic():
		var ig := Arctic.igloo(1.3)
		ig.position = Vector3(14.5, 0, 16.2)
		deco.add_child(ig)
		for k in 4:
			var pg := Arctic.penguin()
			pg.position = LAKE_CENTER + Vector3(-4.8 + k * 0.7, 0, 7.4 + (k % 2) * 0.4)
			pg.rotation.y = randf_range(-0.6, 0.6)
			deco.add_child(pg)
	elif WorldSkin.desert():
		var ad := Desert.adobe_house(3.4, 2.6, 2.0)
		ad.position = Vector3(14.5, 0, 15.8)
		deco.add_child(ad)
		for k in 3:
			var pt := Beach.palm_tree(1.0)
			pt.position = LAKE_CENTER + Vector3(-5.2 + k * 1.2, 0, 7.6 + (k % 2) * 0.6)
			deco.add_child(pt)
	elif WorldSkin.japan():
		var jh := Japan.house(3.4, 2.6, 2.0)
		jh.position = Vector3(14.5, 0, 15.8)
		deco.add_child(jh)
	elif WorldSkin.city():
		var bd := City.building(3.6, 2.8, 3.4, City.FACADES[1])
		bd.position = Vector3(14.5, 0, 15.8)
		deco.add_child(bd)
	elif WorldSkin.beach():
		var hut := Beach.beach_hut(3.4, 2.6, 1.6)
		hut.position = Vector3(14.5, 0, 15.8)
		deco.add_child(hut)
		Models.box(deco, Vector3(9.4, 0.02, 7.4), Color("9ccf6a"), Vector3(12.0, 0.011, 13.5))
	else:
		Props.barn(deco, Vector3(14.5, 0, 15.8))
	obstacles.append(Rect2(12.7, 14.4, 3.6, 2.8))
	# Potager : terre retournée
	var g := Z_GARDEN
	Models.box(deco, Vector3(g.size.x - 0.6, 0.03, g.size.y - 0.6), Color("a7794e"), Vector3(g.get_center().x, 0.016, g.get_center().y))


## Arbres du fond : jamais sur les frigos de la réserve (derrière le barnum).
static func _clear_of_reserve(x: float) -> float:
	if abs(x - BARNUM_POS.x) < 3.6:
		return x + (7.4 if x >= BARNUM_POS.x else -7.4)
	return x


static func _is_busy_spot(p: Vector3) -> bool:
	if _in_zone(p, 0.5):
		return true
	if DecorPlus.busy(p):
		return true
	if p.z < -4.0 and p.z > -13.0 and abs(p.x) < 13.0:
		return true
	if p.x > 5.5 and p.x < 11.5 and p.z > -1.0 and p.z < 5.0:
		return true
	if p.x > 13.0 and p.z < -6.0 and p.z > -11.0:
		return true
	# Coin repos de l'équipe (hamacs) et cagettes des automatismes
	if p.x > -26.5 and p.x < -17.0 and p.z > -19.6 and p.z < -10.0:
		return true
	for c in [Vector2(-2.4, 7.8), Vector2(-15.8, -3.2), Vector2(11.2, 8.0), Vector2(15.4, 2.6), Vector2(-4.6, -1.8)]:
		if Vector2(p.x, p.z).distance_to(c) < 1.9:
			return true
	# Planche de la friterie
	if p.x > (-10.6 if WorldSkin.beach() else -8.8) and p.x < -6.4 and p.z > -15.7 and p.z < -12.6:
		return true
	# Terrasse (en bas à droite, sous le lac) et portail magique (en haut à droite)
	if p.x > 20.5 and p.x < 28.5 and p.z > 10.8 and p.z < 18.8:
		return true
	if p.x > 10.0 and p.x < 16.0 and p.z > -19.0 and p.z < -13.5:
		return true
	# Réserve (frigos) derrière le barnum et poubelle à sa droite
	if p.x > -3.0 and p.x < 4.0 and p.z > -23.0 and p.z < -18.5:
		return true
	if p.x > 4.5 and p.x < 6.8 and p.z > -18.4 and p.z < -15.5:
		return true
	return false



static func _fence(length: float, horizontal: bool) -> Node3D:
	return Beach.bamboo_fence(length, horizontal) if WorldSkin.beach() or WorldSkin.japan() else Models.fence(length, horizontal)


## Plage : la mer au nord (derrière le camion), avec l'écume au bord.
static func _build_sea(deco: Node3D) -> void:
	var sea := Models.box(deco, Vector3(200, 0.04, 80), Beach.SEA, Vector3(0, 0.02, -63.5))
	var m := StandardMaterial3D.new()
	m.albedo_color = Beach.SEA
	m.roughness = 0.12
	m.metallic_specular = 0.9
	sea.material_override = m
	Models.box(deco, Vector3(200, 0.042, 2.0), Color("a8f0f0"), Vector3(0, 0.022, -24.0))
	Models.box(deco, Vector3(200, 0.044, 0.5), Color.WHITE, Vector3(0, 0.024, -23.1))
	Models.box(deco, Vector3(200, 0.03, 1.6), Color("e8c98a"), Vector3(0, 0.016, -22.2))


## Plage : îles et phare au loin, cabanes sur pilotis.
static func _build_beach_far(deco: Node3D) -> void:
	for i in 7:
		var r := randf_range(6, 12)
		var p := Vector3(-60 + i * 20 + randf_range(-4, 4), -r * 0.7, randf_range(-70, -55))
		Models.ball(deco, r, Color("5cbf5a") if i % 2 == 0 else Color("4fae4a"), p, Vector3(1.6, 1.0, 1.0))
		Models.ball(deco, r * 1.05, Beach.SAND, p + Vector3(0, -0.4, 0), Vector3(1.65, 0.75, 1.05))
		for k in 3:
			var pt := Beach.palm_tree(1.6)
			pt.position = Vector3(p.x + randf_range(-r, r) * 0.8, 0.2, p.z + randf_range(-2, 2))
			deco.add_child(pt)
	var lh := Beach.lighthouse()
	lh.position = Vector3(-26, 0, -34)
	deco.add_child(lh)
	Models.cyl(deco, 3.0, 0.6, Color("a7a39b"), Vector3(-26, 0.1, -34), Vector3.ZERO, 2.4, 10)
	for i in 5:
		var h := Beach.beach_hut(2.4, 2.2, 1.8)
		h.position = Vector3(12 + i * 3.6, 0, -30 - (i % 2) * 2.0)
		deco.add_child(h)
		Props.pier(deco, 12 + i * 3.6 - 0.6, 12 + i * 3.6 + 0.6, -27.5)
	# Petits voiliers
	for x in [-14.0, 30.0]:
		var b := Node3D.new()
		b.position = Vector3(x, 0, -40)
		deco.add_child(b)
		Models.box(b, Vector3(2.4, 0.5, 0.9), Color.WHITE, Vector3(0, 0.25, 0))
		Models.cyl(b, 0.05, 3.0, Models.WOOD, Vector3(0, 1.8, 0))
		Models.prism(b, Vector3(0.05, 2.4, 1.6), Beach.PINK, Vector3(0, 1.9, 0.0), Vector3(0, 90, 0))


## Plage : parasols, serviettes, coquillages, étoiles de mer.
static func _beach_details(deco: Node3D) -> void:
	for p in [Vector3(-8.6, 0, -18.0), Vector3(7, 0, -18.5), Vector3(-19.5, 0, -14), Vector3(18, 0, -18), Vector3(-20, 0, 18), Vector3(20, 0, 18)]:
		Beach.umbrella(deco, p)
	for i in 70:
		var p := Vector3(randf_range(-22, 22), 0, randf_range(-19, 14))
		if _is_busy_spot(p):
			continue
		var r := randi() % 5
		if r == 0:
			Beach.starfish(deco, p)
		elif r < 3:
			Models.ball(deco, 0.07, [Color("ffd0c0"), Color("fff6e8"), Color("ffc6dc")][randi() % 3], p + Vector3(0, 0.03, 0), Vector3(1.2, 0.5, 1))
		elif r == 3:
			Models.cyl(deco, 0.1, 0.3, Color("6fbf4a"), p + Vector3(0, 0.15, 0), Vector3.ZERO, 0.0, 5)
		else:
			Models.ball(deco, 0.2, Color("c8bca8"), p + Vector3(0, 0.06, 0), Vector3(1.3, 0.5, 1))



## Désert : mesas rouges au loin, village en adobe avec sa mission, guirlandes.
static func _build_desert_far(deco: Node3D) -> void:
	for i in 9:
		var w := randf_range(8, 16)
		var h := randf_range(5, 11)
		Desert.mesa(deco, Vector3(-70 + i * 17 + randf_range(-3, 3), 0, randf_range(-60, -42)), w, randf_range(6, 10), h)
	for i in 4:
		var side := -1.0 if i % 2 == 0 else 1.0
		Desert.mesa(deco, Vector3(side * randf_range(42, 55), 0, randf_range(-30, 10)), randf_range(6, 10), randf_range(8, 14), randf_range(4, 8))
	var village := Node3D.new()
	village.position = Vector3(20, 0, -30)
	deco.add_child(village)
	var m := Desert.mission()
	m.position = Vector3(3, 0, -4)
	village.add_child(m)
	for i in 9:
		var h := Desert.adobe_house(randf_range(2.2, 3.4), randf_range(2.2, 3.0), randf_range(1.8, 2.6))
		h.position = Vector3(-8 + (i % 5) * 4.2 + randf_range(-0.6, 0.6), 0, -(i / 5) * 4.5 + randf_range(-0.6, 0.6))
		h.rotation_degrees.y = randf_range(-12, 12)
		village.add_child(h)
	for i in 3:
		Desert.garland(village, Vector3(-8 + i * 6, 2.6, 2.0), Vector3(-4 + i * 6, 2.6, 2.0))
	# Guirlande au-dessus du chemin des clients
	Desert.garland(deco, Vector3(6, 3.0, -7.4), Vector3(12, 3.0, -7.4))
	Desert.garland(deco, Vector3(14, 3.0, -7.4), Vector3(20, 3.0, -7.4))
	for x in [6.0, 12.0, 14.0, 20.0]:
		Models.cyl(deco, 0.06, 3.0, Models.WOOD, Vector3(x, 1.5, -7.4))


## Désert : petits cactus, cailloux, boules d'herbe sèche.
static func _desert_details(deco: Node3D) -> void:
	for i in 70:
		var p := Vector3(randf_range(-22, 22), 0, randf_range(-19, 14))
		if _is_busy_spot(p):
			continue
		var r := randi() % 6
		if r < 2:
			Desert.desert_bush(deco, p, randf_range(0.35, 0.55))
		elif r < 4:
			Models.ball(deco, randf_range(0.15, 0.3), [Desert.ROCK, Color("c9a080"), Desert.ROCK_DARK][randi() % 3], p + Vector3(0, 0.06, 0), Vector3(1.3, 0.6, 1))
		elif r == 4:
			Desert.tumbleweed(deco, p)
		else:
			Models.cyl(deco, 0.1, 0.25, Color("9cb860"), p + Vector3(0, 0.12, 0), Vector3.ZERO, 0.0, 5)



## Arctique : mer gelée au nord avec icebergs, igloos, pingouins, aurore boréale.
static func _build_arctic_far(deco: Node3D) -> void:
	# Mer gelée et eau libre au loin
	Models.box(deco, Vector3(220, 0.03, 60), Arctic.ICE, Vector3(0, 0.02, -60))
	Models.box(deco, Vector3(220, 0.02, 40), Arctic.ICE_DEEP, Vector3(0, 0.01, -95))
	for i in 9:
		Arctic.iceberg(deco, Vector3(-64 + i * 16 + randf_range(-3, 3), 0, randf_range(-70, -45)), randf_range(1.0, 2.2))
	for i in 5:
		var ig := Arctic.igloo(randf_range(0.9, 1.3))
		ig.position = Vector3(14 + i * 4.2 + randf_range(-0.5, 0.5), 0, -28 + randf_range(-1.5, 1.5))
		ig.rotation_degrees.y = randf_range(-20, 20)
		deco.add_child(ig)
	for i in 10:
		var pg := Arctic.penguin()
		pg.position = Vector3(randf_range(-28, -12), 0, randf_range(-30, -24))
		pg.rotation.y = randf_range(-0.8, 0.8)
		pg.scale = Vector3.ONE * randf_range(0.9, 1.2)
		deco.add_child(pg)
	Arctic.aurora(deco)
	# Collines enneigées sur les côtés
	for i in 6:
		var side := -1.0 if i % 2 == 0 else 1.0
		Models.ball(deco, randf_range(6, 10), Arctic.SNOW, Vector3(side * randf_range(38, 50), -2.0, randf_range(-30, 15)), Vector3(1.4, 0.6, 1.0))


## Arctique : petits tas de neige, cailloux givrés, bonshommes de glace.
static func _arctic_details(deco: Node3D) -> void:
	for i in 60:
		var p := Vector3(randf_range(-22, 22), 0, randf_range(-19, 14))
		if _is_busy_spot(p):
			continue
		var r := randi() % 5
		if r < 3:
			Models.ball(deco, randf_range(0.2, 0.45), Arctic.SNOW_SHADE if r == 0 else Color.WHITE, p + Vector3(0, 0.05, 0), Vector3(1.4, 0.5, 1.1))
		elif r == 3:
			Models.ball(deco, randf_range(0.12, 0.25), Color("8a9aa8"), p + Vector3(0, 0.06, 0), Vector3(1.3, 0.6, 1))
		else:
			Models.box(deco, Vector3(0.25, 0.25, 0.25), Arctic.ICE, p + Vector3(0, 0.12, 0), Vector3(15, randf() * 90, 10))


## Japon : mont Fuji, pagode, torii, maisons et cerisiers au loin.
static func _build_japan_far(deco: Node3D) -> void:
	Japan.fuji(deco, Vector3(-18, -2, -95), 42.0)
	var hill := [Color("7fbf5a"), Color("8fcf6a"), Color("6fae4a")]
	for i in 12:
		var r := randf_range(12, 20)
		Models.ball(deco, r, hill[i % 3], Vector3(-70 + i * 13 + randf_range(-3, 3), -r * 0.65, randf_range(-58, -46)), Vector3(1.4, 1.0, 1.0))
	for i in 6:
		var side := -1.0 if i % 2 == 0 else 1.0
		var r := randf_range(10, 15)
		Models.ball(deco, r, hill[(i + 1) % 3], Vector3(side * randf_range(42, 55), -r * 0.6, randf_range(-30, 10)), Vector3(1, 1, 1.4))
	Japan.pagoda(deco, Vector3(-24, 0, -36), 1.4)
	Japan.torii(deco, Vector3(9.5, 0, -20.5), 1.0)
	var village := Node3D.new()
	village.position = Vector3(20, 0, -30)
	deco.add_child(village)
	for i in 8:
		var h := Japan.house(randf_range(2.4, 3.4), randf_range(2.2, 2.8), randf_range(1.8, 2.4))
		h.position = Vector3(-8 + (i % 4) * 5.0 + randf_range(-0.6, 0.6), 0, -(i / 4) * 5.0 + randf_range(-0.6, 0.6))
		h.rotation_degrees.y = randf_range(-8, 8)
		village.add_child(h)
	for i in 6:
		var c := Japan.cherry_tree(randf_range(1.1, 1.5))
		c.position = Vector3(randf_range(-30, 30), 0, randf_range(-28, -21))
		c.position.x = _clear_of_reserve(c.position.x)
		deco.add_child(c)
	# Lanternes en papier au-dessus du chemin des clients
	for x in [6.0, 10.0, 14.0, 18.0]:
		Models.cyl(deco, 0.06, 3.0, Japan.WOOD_DARK, Vector3(x, 1.5, -7.0))
		Japan.paper_lantern(deco, Vector3(x, 2.6, -7.2))


## Japon : pierres moussues, lanternes, petits buissons taillés, pétales au sol.
static func _japan_details(deco: Node3D) -> void:
	for i in 60:
		var p := Vector3(randf_range(-22, 22), 0, randf_range(-19, 14))
		if _is_busy_spot(p):
			continue
		var r := randi() % 6
		if r == 0:
			Japan.zen_rock(deco, p, randf_range(0.2, 0.4))
		elif r < 3:
			Models.ball(deco, 0.06, Japan.SAKURA, p + Vector3(0, 0.02, 0), Vector3(1.4, 0.2, 1))
		elif r < 5:
			Models.ball(deco, randf_range(0.25, 0.4), Color("4f9a4a"), p + Vector3(0, 0.2, 0), Vector3(1.2, 0.7, 1.2))
		else:
			Models.cyl(deco, 0.1, 0.3, Color("6fbf4a"), p + Vector3(0, 0.15, 0), Vector3.ZERO, 0.0, 5)
	for p in [Vector3(-8, 0, -14), Vector3(8, 0, -18), Vector3(-18.5, 0, -11)]:
		Japan.lantern(deco, p, 1.0)


## Ville : immeubles colorés, dôme et campanile, lampadaires.
static func _build_city_far(deco: Node3D) -> void:
	for i in 14:
		var w := randf_range(4.0, 6.5)
		var h := randf_range(5.0, 10.0)
		var b := City.building(w, 4.0, h, City.FACADES[i % City.FACADES.size()])
		b.position = Vector3(-46 + i * 6.8 + randf_range(-0.4, 0.4), 0, randf_range(-34, -30))
		deco.add_child(b)
	for i in 8:
		var side := -1.0 if i % 2 == 0 else 1.0
		var b := City.building(randf_range(4, 6), 5.0, randf_range(5, 9), City.FACADES[(i + 3) % City.FACADES.size()])
		b.position = Vector3(side * randf_range(34, 40), 0, -24 + (i / 2) * 9.0)
		b.rotation_degrees.y = -90 * side
		deco.add_child(b)
	City.dome(deco, Vector3(-6, 0, -48), 2.2)
	for x in [-6.0, 6.0, 19.0]:
		City.street_lamp(deco, Vector3(x, 0, -15.5))
	for x in [8.0, 13.0, 18.0]:
		City.street_lamp(deco, Vector3(x, 0, -6.6))


## Ville : bancs, pigeons, pots de fleurs, fontaine près du chemin.
static func _city_details(deco: Node3D) -> void:
	City.fountain(deco, Vector3(-13, 0, -6.5))
	City.bench(deco, Vector3(-15.5, 0, -9.0), 0)
	City.bench(deco, Vector3(18, 0, -12.5), 0)
	for i in 55:
		var p := Vector3(randf_range(-22, 22), 0, randf_range(-19, 14))
		if _is_busy_spot(p):
			continue
		var r := randi() % 5
		if r == 0:
			Models.cyl(deco, 0.18, 0.3, City.TERRACOTTA, p + Vector3(0, 0.15, 0), Vector3.ZERO, 0.14)
			Models.ball(deco, 0.16, [Color("ff6a8a"), Color("ffd23f"), Color("b38cff")][randi() % 3], p + Vector3(0, 0.38, 0))
		elif r < 3:
			var fc: Color = [Color("ffffff"), Color("ffd23f"), Color("ff7b9c")][randi() % 3]
			Models.ball(deco, 0.07, fc, p + Vector3(0, 0.1, 0))
		else:
			Models.cyl(deco, 0.12, 0.28, Color("5f9f3c"), p + Vector3(0, 0.14, 0), Vector3.ZERO, 0.0, 5)
