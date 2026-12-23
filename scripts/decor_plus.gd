class_name DecorPlus
extends RefCounted
## Décor permanent en plus (adapté à chaque monde), placé dans les coins libres de la carte :
## massifs fleuris, pierres de gué vers la terrasse, petites barrières, bancs et lanternes le long
## de la route, caisses et tonneaux près du barnum, et quelques objets propres au monde.
## Tout est statique : le décor est fusionné ensuite (peu d'appels de dessin, léger pour le téléphone).
## Les abords du camion restent dégagés.

## Massifs fleuris (coins libres : sud-ouest, ancien coin terrasse, nord-est, bas du potager).
const BEDS := [Vector3(-12.0, 0, 9.5), Vector3(-15.0, 0, -12.8), Vector3(21.5, 0, -15.0)]
## Bancs le long de la route des clients (face à la route).
const BENCHES := [Vector3(16.2, 0, -5.8), Vector3(22.4, 0, -5.8)]
const LAMPS := [Vector3(11.0, 0, -6.2), Vector3(19.3, 0, -6.2)]
## Coin « affaires » de chaque monde (en haut à gauche, là où était la terrasse).
const CORNER := Vector3(-12.2, 0, -16.4)
## Petit objet au bord de la route (boîte aux lettres, bouche d'incendie...).
const ROADSIDE := Vector3(9.4, 0, -5.4)
## Coin du sud-ouest (château de sable, bonhomme de neige, mare aux carpes...).
const SOUTH := Vector3(-11.2, 0, 11.8)
const CRATES := Vector3(-4.6, 0, -17.6)

## Fleurs qui ondulent : un matériau « vent » par couleur (amplitude coupée en mode économie).
static var sway_mats: Array[ShaderMaterial] = []
const SWAY_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 color : source_color;
uniform float amp = 0.05;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = max(w.y - 0.05, 0.0);
	VERTEX.x += sin(TIME * 1.8 + w.x * 0.7 + w.z * 0.4) * amp * h;
	VERTEX.z += cos(TIME * 1.4 + w.z * 0.6) * amp * 0.6 * h;
}
void fragment() {
	ALBEDO = color.rgb;
	ROUGHNESS = 0.85;
}
"""
static var _shader: Shader


static func sway_mat(c: Color) -> ShaderMaterial:
	for m in sway_mats:
		if (m.get_shader_parameter("color") as Color).is_equal_approx(c):
			return m
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SWAY_SHADER
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("color", c)
	m.set_shader_parameter("amp", 0.0 if Game.low_quality() else 0.18)
	sway_mats.append(m)
	return m


## Mode économie : les fleurs arrêtent d'onduler.
static func set_sway(on: bool) -> void:
	for m in sway_mats:
		m.set_shader_parameter("amp", 0.18 if on else 0.0)


static func _sway_ball(parent: Node3D, r: float, c: Color, pos: Vector3, scl: Vector3 = Vector3.ONE) -> void:
	var mi := Models.ball(parent, r, c, pos, scl)
	mi.material_override = sway_mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _sway_cyl(parent: Node3D, r: float, h: float, c: Color, pos: Vector3) -> void:
	var mi := Models.cyl(parent, r, h, c, pos, Vector3.ZERO, -1.0, 5)
	mi.material_override = sway_mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Pas de cailloux ni de touffes au hasard sur ce décor.
static func busy(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for b in BEDS:
		if q.distance_to(Vector2(b.x, b.z - 0.4)) < 1.8:
			return true
	for b in BENCHES + LAMPS + [ROADSIDE, CRATES, Vector3(12.3, 0, 1.2), Vector3(17.0, 0, -4.6)]:
		if q.distance_to(Vector2(b.x, b.z)) < 1.2:
			return true
	if Rect2(CORNER.x - 1.0, CORNER.z - 1.5, 4.5, 3.2).has_point(q):
		return true
	if Rect2(SOUTH.x - 2.4, SOUTH.z - 1.6, 4.8, 3.2).has_point(q):
		return true
	# Pierres de gué jusqu'à la terrasse
	if p.x > 12.8 and p.x < 14.4 and p.z > -5.5 and p.z < 8.5:
		return true
	return false


static func build(deco: Node3D, obstacles: Array[Rect2]) -> void:
	sway_mats.clear()
	for p in ([] if WorldSkin.beach() else BEDS):     # pas de massif de fleurs sur le sable
		var holder := Node3D.new()
		holder.position = p
		holder.scale = Vector3.ONE * 0.78
		deco.add_child(holder)
		_bed(holder, Vector3.ZERO)
	_stepping_stones(deco)
	if not WorldSkin.city():
		for p in BENCHES:
			_bench(deco, p, obstacles)
	if not WorldSkin.city() and not WorldSkin.japan():
		for p in LAMPS:
			_lamp(deco, p, obstacles)
	_crates(deco, CRATES, obstacles)
	if WorldSkin.beach():
		_beach(deco, obstacles)
	elif WorldSkin.desert():
		_desert(deco, obstacles)
	elif WorldSkin.arctic():
		_arctic(deco, obstacles)
	elif WorldSkin.japan():
		_japan(deco, obstacles)
	elif WorldSkin.city():
		_city(deco, obstacles)
	else:
		_country(deco, obstacles)


# ---------------------------------------------------------------- massifs fleuris

static func _palette() -> Array:
	if WorldSkin.beach():
		return [Color("ff3b5c"), Color("ff8ac2"), Color("ffb03a"), Color("fff06a")]
	if WorldSkin.desert():
		return [Color("ff6ab0"), Color("ff8a2a"), Color("ffd23f"), Color("e0302a")]
	if WorldSkin.arctic():
		return [Color("e0406a"), Color("c8102e"), Color("e0406a"), Color("ffffff")]
	if WorldSkin.japan():
		return [Color("6a8aff"), Color("9a6aff"), Color("ff94b8"), Color("8ab0ff")]
	if WorldSkin.city():
		return [Color("e0302a"), Color("ffd23f"), Color("ff8a2a"), Color("ffffff")]
	return [Color("ffffff"), Color("ffd23f"), Color("ff7b9c"), Color("b38cff"), Color("ff6a5a")]


static func _bed(deco: Node3D, p: Vector3) -> void:
	var pal := _palette()
	var leaf := Color("4f9a3a")
	if WorldSkin.city():
		# Jardinière carrée en terre cuite
		Models.box(deco, Vector3(1.7, 0.32, 1.0), City.TERRACOTTA, p + Vector3(0, 0.16, 0))
		Models.box(deco, Vector3(1.5, 0.04, 0.8), Color("6a4a2a"), p + Vector3(0, 0.33, 0))
		for i in 7:
			var q := p + Vector3(-0.6 + i * 0.2, 0.33, (-0.2 if i % 2 == 0 else 0.15))
			_sway_cyl(deco, 0.02, 0.3, leaf, q + Vector3(0, 0.15, 0))
			_sway_ball(deco, 0.07, pal[i % pal.size()], q + Vector3(0, 0.33, 0), Vector3(1, 1.3, 1))
		return
	var border := Color("a7a39b")
	var soil := Color("7a5236")
	if WorldSkin.beach():
		border = Color("f4e3c8")
		soil = Beach.SAND_DARK
		leaf = Beach.PALM_LEAF
	elif WorldSkin.desert():
		border = Desert.ROCK_DARK
		soil = Desert.SAND_LIGHT
		leaf = Desert.CACTUS
	elif WorldSkin.arctic():
		border = Arctic.ICE
		soil = Arctic.SNOW_SHADE
		leaf = Arctic.PINE
	elif WorldSkin.japan():
		border = Japan.STONE
		soil = Japan.MOSS
		leaf = Color("3f8a3a")
	var bed := Models.cyl(deco, 0.95, 0.1, border, p + Vector3(0, 0.05, 0), Vector3.ZERO, -1.0, 12)
	bed.scale = Vector3(1.3, 1, 1)
	var dirt := Models.cyl(deco, 0.82, 0.12, soil, p + Vector3(0, 0.06, 0), Vector3.ZERO, -1.0, 12)
	dirt.scale = Vector3(1.3, 1, 1)
	# Feuillage qui couvre la terre
	if not WorldSkin.arctic() and not WorldSkin.desert():
		for k in 5:
			var a2 := k * TAU / 5.0
			Models.ball(deco, 0.34, leaf, p + Vector3(cos(a2) * 0.55, 0.14, sin(a2) * 0.38), Vector3(1.3, 0.55, 1.1))
		Models.ball(deco, 0.4, leaf, p + Vector3(0, 0.16, 0), Vector3(1.3, 0.6, 1.1))
	for i in 13:
		var a := i * TAU / 13.0 + 0.3
		var rr := 0.2 + (i % 3) * 0.25
		var q := p + Vector3(cos(a) * rr * 1.3, 0.12, sin(a) * rr)
		var c: Color = pal[i % pal.size()]
		if WorldSkin.desert():
			# Petits cactus boule avec une fleur sur le dessus
			Models.ball(deco, 0.17, leaf, q + Vector3(0, 0.14, 0), Vector3(1, 1.15, 1))
			_sway_ball(deco, 0.08, c, q + Vector3(0, 0.35, 0))
		elif WorldSkin.arctic():
			# Petits sapins de neige et baies rouges
			if i % 3 == 0:
				Models.cyl(deco, 0.16, 0.42, leaf, q + Vector3(0, 0.21, 0), Vector3.ZERO, 0.0, 6)
			else:
				Models.ball(deco, 0.14, Arctic.SNOW, q + Vector3(0, 0.08, 0), Vector3(1.2, 0.7, 1))
				_sway_ball(deco, 0.07, c, q + Vector3(0.05, 0.2, 0))
		elif WorldSkin.japan():
			# Hortensias : grosses boules de petites fleurs
			Models.ball(deco, 0.14, leaf, q + Vector3(0, 0.1, 0), Vector3(1.2, 0.8, 1.2))
			_sway_ball(deco, 0.16, c, q + Vector3(0, 0.3, 0))
		else:
			_sway_cyl(deco, 0.025, 0.4, leaf, q + Vector3(0, 0.2, 0))
			_sway_ball(deco, 0.15 if WorldSkin.beach() else 0.12, c, q + Vector3(0, 0.44, 0), Vector3(1.2, 0.75, 1.2))
			_sway_ball(deco, 0.05, Color("ffe14a"), q + Vector3(0, 0.5, 0))
	# Petite barrière derrière le massif
	_fence(deco, p + Vector3(0, 0, -1.15), 2.6)


static func _fence(deco: Node3D, p: Vector3, length: float) -> void:
	var post := Models.WOOD
	var rail := Color("c9a06a")
	if WorldSkin.arctic():
		post = Arctic.ICE
		rail = Arctic.SNOW
	elif WorldSkin.japan():
		post = Color("a8b86a")       # bambou
		rail = Color("c8d08a")
	elif WorldSkin.beach():
		post = Beach.PALM_TRUNK
		rail = Color("e8d8b0")       # corde
	var n := int(length / 0.65) + 1
	for i in n:
		Models.cyl(deco, 0.04, 0.5, post, p + Vector3(-length / 2.0 + i * length / (n - 1), 0.25, 0), Vector3.ZERO, -1.0, 6)
	for y in [0.2, 0.4]:
		Models.box(deco, Vector3(length, 0.04, 0.04), rail, p + Vector3(0, y, 0))


# ---------------------------------------------------------------- pierres de gué vers la terrasse

static func _stepping_stones(deco: Node3D) -> void:
	var c := Color("bcae9e")
	if WorldSkin.beach():
		c = Color("d8c39a")
	elif WorldSkin.desert():
		c = Color("d07a4a")
	elif WorldSkin.arctic():
		c = Color("a8c0d4")
	elif WorldSkin.japan():
		c = Japan.STONE
	elif WorldSkin.city():
		c = City.COBBLE_DARK
	var way: Array = [Vector3(13.6, 0, -5.0)] + Festival.PATH_IN.slice(3) + [Festival.DINE_GATE]
	var k := 0
	for i in way.size() - 1:
		var a: Vector3 = way[i]
		var b: Vector3 = way[i + 1]
		var n := int(a.distance_to(b) / 0.9)
		var side := (b - a).normalized().cross(Vector3.UP)
		for j in n:
			var q := a.lerp(b, (j + 0.5) / n) + side * (0.18 if k % 2 == 0 else -0.18)
			var s := Models.cyl(deco, 0.26, 0.04, c, q + Vector3(0, 0.02, 0), Vector3(0, randf() * 90, 0), -1.0, 7)
			s.scale = Vector3(1.2, 1, 0.9)
			s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			k += 1


# ---------------------------------------------------------------- mobilier le long de la route

static func _bench(deco: Node3D, p: Vector3, obstacles: Array[Rect2]) -> void:
	var wood := Color("b07a45")
	var feet := Color("4a4a4a")
	if WorldSkin.arctic():
		wood = Color("9a6a45")
	elif WorldSkin.beach():
		wood = Beach.PALM_TRUNK
	elif WorldSkin.japan():
		wood = Japan.WOOD_DARK
	for dx in [-0.55, 0.55]:
		Models.box(deco, Vector3(0.08, 0.4, 0.4), feet, p + Vector3(dx, 0.2, 0))
	for k in 3:
		Models.box(deco, Vector3(1.4, 0.05, 0.12), wood, p + Vector3(0, 0.42, -0.14 + k * 0.14))
	for k in 2:
		Models.box(deco, Vector3(1.4, 0.1, 0.05), wood, p + Vector3(0, 0.62 + k * 0.16, 0.2), Vector3(-12, 0, 0))
	if WorldSkin.arctic():
		Models.box(deco, Vector3(1.3, 0.06, 0.36), Arctic.SNOW, p + Vector3(0, 0.47, 0))
	obstacles.append(Rect2(p.x - 0.75, p.z - 0.25, 1.5, 0.5))


static func _lamp(deco: Node3D, p: Vector3, obstacles: Array[Rect2]) -> void:
	if WorldSkin.beach():
		# Torche tiki
		Models.cyl(deco, 0.05, 1.6, Beach.PALM_TRUNK, p + Vector3(0, 0.8, 0), Vector3.ZERO, -1.0, 6)
		Models.cyl(deco, 0.12, 0.25, Color("c9a06a"), p + Vector3(0, 1.7, 0), Vector3.ZERO, 0.08, 8)
		var fl := Models.ball(deco, 0.1, Color("ffb03a"), p + Vector3(0, 1.9, 0), Vector3(1, 1.6, 1))
		fl.material_override = Models.glow_mat(Color("ffb03a"), 1.5)
		DayCycle.glow(fl.material_override)
		DayCycle.lamp(deco, p + Vector3(0, 2.0, 0), Color("ffb060"))
	elif WorldSkin.arctic():
		# Lampe de glace
		Models.box(deco, Vector3(0.35, 0.9, 0.35), Arctic.ICE, p + Vector3(0, 0.45, 0))
		var gl := Models.ball(deco, 0.16, Color("cfeaff"), p + Vector3(0, 1.05, 0))
		gl.material_override = Models.glow_mat(Color("bfe6ff"), 1.2)
		DayCycle.glow(gl.material_override)
		DayCycle.lamp(deco, p + Vector3(0, 1.3, 0), Color("cfe8ff"))
	else:
		# Poteau en bois et lanterne
		var dark := Color("4a3a2a")
		Models.cyl(deco, 0.06, 2.0, dark, p + Vector3(0, 1.0, 0), Vector3.ZERO, -1.0, 6)
		Models.box(deco, Vector3(0.5, 0.05, 0.05), dark, p + Vector3(0.22, 1.95, 0))
		Models.box(deco, Vector3(0.2, 0.26, 0.2), dark, p + Vector3(0.42, 1.75, 0))
		var gl := Models.box(deco, Vector3(0.15, 0.2, 0.15), Color("ffd27a"), p + Vector3(0.42, 1.75, 0))
		gl.material_override = Models.glow_mat(Color("ffd27a"), 1.2)
		DayCycle.glow(gl.material_override)
		DayCycle.lamp(deco, p + Vector3(0.42, 1.6, 0))
	obstacles.append(Rect2(p.x - 0.15, p.z - 0.15, 0.3, 0.3))


## Caisses et tonneaux à côté du barnum.
static func _crates(deco: Node3D, p: Vector3, obstacles: Array[Rect2]) -> void:
	var wood := Color("c08a50")
	Models.box(deco, Vector3(0.6, 0.5, 0.6), wood, p + Vector3(0, 0.25, 0), Vector3(0, 8, 0))
	Models.box(deco, Vector3(0.5, 0.42, 0.5), wood.darkened(0.1), p + Vector3(0.05, 0.71, 0.02), Vector3(0, -12, 0))
	Models.cyl(deco, 0.27, 0.62, Color("8b5a2b"), p + Vector3(-0.65, 0.31, 0.15), Vector3.ZERO, 0.24, 12)
	for y in [0.12, 0.5]:
		Models.cyl(deco, 0.28, 0.04, Color("4a4a4a"), p + Vector3(-0.65, y, 0.15), Vector3.ZERO, -1.0, 12)
	if WorldSkin.arctic():
		Models.box(deco, Vector3(0.52, 0.06, 0.52), Arctic.SNOW, p + Vector3(0.05, 0.95, 0.02))
	obstacles.append(Rect2(p.x - 1.0, p.z - 0.4, 1.4, 0.85))


# ---------------------------------------------------------------- un monde, ses objets

static func _scarecrow(deco: Node3D, sc: Vector3) -> void:
	var inf := Seasons.current()
	var look := str(inf["event"]) if str(inf["event"]) != "" else str(inf["season"])
	var shirt: Color = {"spring": Color("6fbf73"), "summer": Color("ff8a4a"), "autumn": Color("b5522a"), "halloween": Color("5a2f86"),
		"winter": Color("3f7fc0"), "christmas": Color("c8262e"), "newyear": Color("2f3560")}.get(look, Color("3a6ab0"))
	var straw := Color("e3c25a")
	var skin := Color("f2d6a0")
	Models.cyl(deco, 0.05, 1.8, Models.WOOD, sc + Vector3(0, 0.9, 0), Vector3.ZERO, -1.0, 6)
	Models.cyl(deco, 0.035, 1.25, Models.WOOD, sc + Vector3(0, 1.42, 0), Vector3(0, 0, 90), -1.0, 6)
	# Chemise évasée, manches et paille qui dépasse
	Models.cyl(deco, 0.3, 0.62, shirt, sc + Vector3(0, 1.22, 0), Vector3.ZERO, 0.2, 10)
	for s in [-1.0, 1.0]:
		Models.cyl(deco, 0.12, 0.4, shirt.darkened(0.06), sc + Vector3(s * 0.33, 1.42, 0), Vector3(0, 0, s * 90.0), 0.1, 8)
		Models.cyl(deco, 0.09, 0.14, straw, sc + Vector3(s * 0.58, 1.42, 0), Vector3(0, 0, s * 90.0), 0.03, 7)
	Models.cyl(deco, 0.28, 0.1, straw, sc + Vector3(0, 0.88, 0), Vector3.ZERO, -1.0, 9)
	Models.box(deco, Vector3(0.13, 0.13, 0.03), shirt.lightened(0.35), sc + Vector3(0.1, 1.12, 0.26), Vector3(-8, 0, 12))
	var head := sc + Vector3(0, 1.76, 0)
	if look == "halloween":
		skin = Color("ee7a22")
		for a in 5:
			Models.ball(deco, 0.15, skin, head + Vector3(cos(a * TAU / 5.0) * 0.1, 0, sin(a * TAU / 5.0) * 0.1), Vector3(1, 1.25, 1))
	else:
		Models.ball(deco, 0.23, skin, head)
	var eye := Color("ffd23f") if look == "halloween" else Color("2b2b2b")
	for s in [-1.0, 1.0]:
		Models.ball(deco, 0.035, eye, head + Vector3(s * 0.08, 0.04, 0.24 if look == "halloween" else 0.205))
	Models.box(deco, Vector3(0.14, 0.025, 0.03), eye if look == "halloween" else Color("8a3a2a"), head + Vector3(0, -0.08, 0.24 if look == "halloween" else 0.21))
	var top := head + Vector3(0, 0.17, 0)
	match look:
		"christmas":
			Models.cyl(deco, 0.22, 0.4, Color("d8262e"), top + Vector3(0, 0.18, 0), Vector3(0, 0, 8), 0.04, 12)
			Models.cyl(deco, 0.26, 0.1, Color("fbfbf7"), top, Vector3.ZERO, -1.0, 12)
			Models.ball(deco, 0.07, Color("fbfbf7"), top + Vector3(-0.04, 0.4, 0))
		"winter":
			Models.ball(deco, 0.24, Color("e8b23a"), top + Vector3(0, 0.0, 0), Vector3(1, 0.8, 1))
			Models.cyl(deco, 0.25, 0.09, Color("fbfbf7"), top + Vector3(0, -0.02, 0), Vector3.ZERO, -1.0, 12)
			Models.ball(deco, 0.08, Color("fbfbf7"), top + Vector3(0, 0.22, 0))
		"halloween":
			Models.cyl(deco, 0.42, 0.04, Color("3a3442"), top, Vector3.ZERO, -1.0, 14)
			Models.cyl(deco, 0.22, 0.42, Color("3a3442"), top + Vector3(0, 0.22, 0), Vector3(0, 0, 8), 0.03, 12)
			Models.cyl(deco, 0.225, 0.07, Color("8a3ad0"), top + Vector3(0, 0.05, 0), Vector3.ZERO, 0.2, 12)
		"newyear":
			Models.cyl(deco, 0.32, 0.04, Color("20222e"), top, Vector3.ZERO, -1.0, 14)
			Models.cyl(deco, 0.19, 0.34, Color("20222e"), top + Vector3(0, 0.18, 0), Vector3.ZERO, 0.21, 14)
			Models.cyl(deco, 0.2, 0.06, Color("ffd23f"), top + Vector3(0, 0.05, 0), Vector3.ZERO, -1.0, 14)
		_:
			Models.cyl(deco, 0.4, 0.04, straw, top, Vector3.ZERO, -1.0, 14)
			Models.cyl(deco, 0.2, 0.22, straw, top + Vector3(0, 0.11, 0), Vector3.ZERO, 0.15, 12)
			Models.cyl(deco, 0.205, 0.06, {"spring": Color("ff8ac0"), "summer": Color("3a9ad9"), "autumn": Color("7a4a24")}.get(look, Color("c0443a")), top + Vector3(0, 0.04, 0), Vector3.ZERO, 0.19, 12)
	if look in ["winter", "christmas"]:
		var scarf := Color("d8404a") if look == "winter" else Color("3f9a55")
		Models.cyl(deco, 0.19, 0.1, scarf, sc + Vector3(0, 1.55, 0), Vector3.ZERO, -1.0, 12)
		Models.box(deco, Vector3(0.11, 0.34, 0.05), scarf, sc + Vector3(0.11, 1.38, 0.24), Vector3(-12, 0, 6))
	elif look == "spring":
		for k in 5:
			var a := k * TAU / 5.0
			Models.ball(deco, 0.055, [Color("ff8ac0"), Color("fff3c4"), Color("b58aff")][k % 3], top + Vector3(cos(a) * 0.24, 0.05, sin(a) * 0.24))
	elif look == "summer":
		for s in [-1.0, 1.0]:
			Models.box(deco, Vector3(0.13, 0.09, 0.03), Color("20222e"), head + Vector3(s * 0.08, 0.04, 0.225))
	elif look == "autumn":
		for k in 4:
			Models.box(deco, Vector3(0.11, 0.02, 0.09), [Color("e8882a"), Color("c8402a"), Color("e8c03a")][k % 3], top + Vector3(-0.24 + k * 0.16, 0.04, 0.16 + (k % 2) * 0.08), Vector3(0, k * 40, 8))
	elif look == "newyear":
		Models.box(deco, Vector3(0.18, 0.07, 0.04), Color("ffd23f"), sc + Vector3(0, 1.5, 0.22))


static func _country(deco: Node3D, obstacles: Array[Rect2]) -> void:
	# Bottes de foin et brouette
	var hay := Color("e3c25a")
	for q in [CORNER, CORNER + Vector3(1.05, 0, 0.1), CORNER + Vector3(0.5, 0.75, 0.05)]:
		Models.box(deco, Vector3(1.0, 0.7, 0.7), hay, q + Vector3(0, 0.35, 0), Vector3(0, randf_range(-6, 6), 0))
		Models.box(deco, Vector3(1.02, 0.05, 0.72), Color("c9a640"), q + Vector3(0, 0.35, 0))
	obstacles.append(Rect2(CORNER.x - 0.6, CORNER.z - 0.45, 2.2, 0.9))
	var wb := CORNER + Vector3(2.6, 0, 1.0)
	# Brouette : bac évasé vert, roue à l'avant, deux brancards et deux pieds à l'arrière
	var tray := Color("3f8a5a")
	Models.box(deco, Vector3(0.62, 0.05, 0.46), tray.darkened(0.15), wb + Vector3(0, 0.36, 0))
	Models.box(deco, Vector3(0.05, 0.3, 0.62), tray, wb + Vector3(-0.36, 0.5, 0), Vector3(0, 0, 12))
	Models.box(deco, Vector3(0.05, 0.3, 0.62), tray, wb + Vector3(0.42, 0.5, 0), Vector3(0, 0, -35))
	for s in [-1.0, 1.0]:
		Models.box(deco, Vector3(0.84, 0.3, 0.05), tray, wb + Vector3(0.02, 0.5, s * 0.3), Vector3(s * 10, 0, 0))
		Models.box(deco, Vector3(1.35, 0.05, 0.05), Models.WOOD, wb + Vector3(-0.1, 0.33, s * 0.2), Vector3(0, 0, -8))   # brancards
		Models.cyl(deco, 0.035, 0.12, Models.WOOD, wb + Vector3(-0.78, 0.44, s * 0.2), Vector3(0, 0, 90), -1.0, 6)
		Models.box(deco, Vector3(0.04, 0.3, 0.04), Models.WOOD, wb + Vector3(-0.35, 0.15, s * 0.2))
	Models.cyl(deco, 0.17, 0.07, Color("2b2b2b"), wb + Vector3(0.58, 0.17, 0), Vector3(90, 0, 0), -1.0, 14)
	Models.cyl(deco, 0.07, 0.09, Color("c8c8c8"), wb + Vector3(0.58, 0.17, 0), Vector3(90, 0, 0), -1.0, 8)
	Models.ball(deco, 0.16, Color("e8781f"), wb + Vector3(-0.05, 0.52, 0.05), Vector3(1.1, 0.8, 1.1))
	Models.ball(deco, 0.12, Color("e8b83a"), wb + Vector3(0.18, 0.5, -0.1), Vector3(1.1, 0.8, 1.1))
	Models.cyl(deco, 0.02, 0.08, Color("4f6a2a"), wb + Vector3(-0.05, 0.66, 0.05), Vector3.ZERO, -1.0, 5)
	obstacles.append(Rect2(wb.x - 1.1, wb.z - 0.35, 1.8, 0.7))
	# Épouvantail au bout du champ de blé, habillé selon la saison (si les thèmes sont activés)
	var sc := Vector3(12.3, 0, 1.2)
	_scarecrow(deco, sc)
	obstacles.append(Rect2(sc.x - 0.55, sc.z - 0.2, 1.1, 0.4))   # bras compris : on ne le traverse plus
	# Boîte aux lettres au bord de la route
	var mb := ROADSIDE
	Models.cyl(deco, 0.04, 1.0, Models.WOOD, mb + Vector3(0, 0.5, 0), Vector3.ZERO, -1.0, 6)
	Models.box(deco, Vector3(0.28, 0.24, 0.45), Color("3a7a4a"), mb + Vector3(0, 1.1, 0))
	Models.box(deco, Vector3(0.03, 0.18, 0.05), Color("e0443a"), mb + Vector3(0.16, 1.2, 0.1))
	obstacles.append(Rect2(mb.x - 0.2, mb.z - 0.25, 0.4, 0.5))


static func _beach(deco: Node3D, obstacles: Array[Rect2]) -> void:
	# Deux transats avec serviettes
	for k in 2:
		var q := CORNER + Vector3(k * 1.5, 0, 0)
		Models.box(deco, Vector3(0.6, 0.05, 1.4), Color("f4f1ea"), q + Vector3(0, 0.3, 0.1), Vector3(0, 0, 0))
		Models.box(deco, Vector3(0.6, 0.05, 0.7), Color("f4f1ea"), q + Vector3(0, 0.52, -0.75), Vector3(40, 0, 0))
		var towel: Color = [Beach.TURQ, Beach.PINK][k]
		Models.box(deco, Vector3(0.5, 0.02, 1.3), towel, q + Vector3(0, 0.34, 0.05))
		for dz in [-0.45, 0.6]:
			Models.box(deco, Vector3(0.55, 0.28, 0.05), Color("c9a06a"), q + Vector3(0, 0.14, dz))
	obstacles.append(Rect2(CORNER.x - 0.4, CORNER.z - 1.1, 2.3, 1.9))
	# Bouée accrochée à un poteau, près du lagon
	var lb := Vector3(17.0, 0, -4.6)
	Models.cyl(deco, 0.06, 1.3, Beach.PALM_TRUNK, lb + Vector3(0, 0.65, 0), Vector3.ZERO, -1.0, 6)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.18
	tm.outer_radius = 0.32
	tm.rings = 20
	tm.ring_segments = 10
	ring.mesh = tm
	ring.material_override = Models.mat(Color("ff5a4a"))
	ring.position = lb + Vector3(0, 0.95, 0.09)
	ring.rotation_degrees = Vector3(90, 0, 0)
	deco.add_child(ring)
	for a in 4:
		Models.box(deco, Vector3(0.1, 0.07, 0.15), Color.WHITE, lb + Vector3(cos(a * PI / 2.0) * 0.25, 0.95 + sin(a * PI / 2.0) * 0.25, 0.1))
	obstacles.append(Rect2(lb.x - 0.15, lb.z - 0.15, 0.3, 0.3))
	# Château de sable
	var cs := SOUTH
	Models.box(deco, Vector3(1.2, 0.3, 1.0), Beach.SAND_DARK, cs + Vector3(0, 0.15, 0))
	for q in [Vector3(-0.5, 0, -0.4), Vector3(0.5, 0, -0.4), Vector3(-0.5, 0, 0.4), Vector3(0.5, 0, 0.4)]:
		Models.cyl(deco, 0.18, 0.55, Beach.SAND_DARK, cs + q + Vector3(0, 0.28, 0), Vector3.ZERO, -1.0, 8)
		Models.cyl(deco, 0.2, 0.18, Beach.SAND_DARK, cs + q + Vector3(0, 0.64, 0), Vector3.ZERO, 0.0, 8)
	Models.cyl(deco, 0.25, 0.7, Beach.SAND_DARK, cs + Vector3(0, 0.55, 0), Vector3.ZERO, -1.0, 8)
	Models.cyl(deco, 0.02, 0.5, Models.WOOD, cs + Vector3(0, 1.15, 0))
	Models.prism(deco, Vector3(0.02, 0.18, 0.25), Color("ff5a4a"), cs + Vector3(0, 1.3, 0.12), Vector3(90, 0, 0))
	Models.cyl(deco, 0.16, 0.22, Color("ffd23f"), cs + Vector3(1.0, 0.11, 0.5), Vector3.ZERO, 0.12, 10)   # seau
	obstacles.append(Rect2(cs.x - 0.7, cs.z - 0.6, 1.4, 1.2))


static func _desert(deco: Node3D, obstacles: Array[Rect2]) -> void:
	# Tonneaux et roue de chariot
	for k in 2:
		var q := CORNER + Vector3(k * 0.7, 0, k * 0.25)
		Models.cyl(deco, 0.3, 0.7, Color("8b5a2b"), q + Vector3(0, 0.35, 0), Vector3.ZERO, 0.27, 12)
		for y in [0.12, 0.58]:
			Models.cyl(deco, 0.31, 0.04, Color("4a4a4a"), q + Vector3(0, y, 0), Vector3.ZERO, -1.0, 12)
	var wh := CORNER + Vector3(1.7, 0, -0.2)
	var wheel := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.42
	tm.outer_radius = 0.5
	wheel.mesh = tm
	wheel.material_override = Models.mat(Color("6a4a2a"))
	wheel.position = wh + Vector3(0, 0.48, 0)
	wheel.rotation_degrees = Vector3(80, 0, 0)
	deco.add_child(wheel)
	for a in 4:
		Models.box(deco, Vector3(0.9, 0.05, 0.05), Color("6a4a2a"), wh + Vector3(0, 0.48, 0.02), Vector3(0, 0, a * 45))
	obstacles.append(Rect2(CORNER.x - 0.4, CORNER.z - 0.4, 2.6, 1.0))
	# Crâne de vache sur un rocher
	var sk := SOUTH
	Models.ball(deco, 0.5, Desert.ROCK, sk + Vector3(0, 0.2, 0), Vector3(1.4, 0.6, 1.1))
	Models.ball(deco, 0.2, Color("f4ecdc"), sk + Vector3(0, 0.55, 0.1), Vector3(1, 0.8, 1.3))
	for s in [-1.0, 1.0]:
		Models.cyl(deco, 0.04, 0.4, Color("f4ecdc"), sk + Vector3(s * 0.28, 0.65, 0.05), Vector3(0, 0, -s * 70), 0.01, 6)
		Models.ball(deco, 0.04, Color("3a2a1a"), sk + Vector3(s * 0.08, 0.58, 0.32))
	obstacles.append(Rect2(sk.x - 0.7, sk.z - 0.55, 1.4, 1.1))
	# Tonneau d'eau au bord de la route
	Models.cyl(deco, 0.28, 0.65, Color("8b5a2b"), ROADSIDE + Vector3(0, 0.33, 0), Vector3.ZERO, 0.25, 12)
	Models.cyl(deco, 0.24, 0.02, Color("6fb3e0"), ROADSIDE + Vector3(0, 0.66, 0), Vector3.ZERO, -1.0, 12)
	obstacles.append(Rect2(ROADSIDE.x - 0.3, ROADSIDE.z - 0.3, 0.6, 0.6))


static func _arctic(deco: Node3D, obstacles: Array[Rect2]) -> void:
	# Traîneau
	var sl := CORNER
	for s in [-0.3, 0.3]:
		Models.box(deco, Vector3(0.05, 0.05, 1.6), Color("c0503a"), sl + Vector3(s, 0.05, 0))
		Models.box(deco, Vector3(0.05, 0.25, 0.05), Color("c0503a"), sl + Vector3(s, 0.17, -0.5))
		Models.box(deco, Vector3(0.05, 0.25, 0.05), Color("c0503a"), sl + Vector3(s, 0.17, 0.5))
	Models.box(deco, Vector3(0.7, 0.06, 1.3), Color("9a6a45"), sl + Vector3(0, 0.3, 0))
	Models.box(deco, Vector3(0.6, 0.25, 0.5), Color("e0406a"), sl + Vector3(0, 0.45, 0.2))   # couverture
	obstacles.append(Rect2(sl.x - 0.4, sl.z - 0.85, 0.8, 1.7))
	# Bonhomme de neige
	var sm := Arctic.snowman()
	sm.position = SOUTH
	deco.add_child(sm)
	obstacles.append(Rect2(SOUTH.x - 0.45, SOUTH.z - 0.45, 0.9, 0.9))
	# Panneau de bois enneigé au bord de la route
	Models.cyl(deco, 0.05, 1.1, Color("6a4a2a"), ROADSIDE + Vector3(0, 0.55, 0), Vector3.ZERO, -1.0, 6)
	Models.box(deco, Vector3(0.7, 0.3, 0.05), Color("9a6a45"), ROADSIDE + Vector3(0, 1.05, 0))
	Models.box(deco, Vector3(0.72, 0.06, 0.1), Arctic.SNOW, ROADSIDE + Vector3(0, 1.22, 0))
	obstacles.append(Rect2(ROADSIDE.x - 0.15, ROADSIDE.z - 0.15, 0.3, 0.3))


static func _japan(deco: Node3D, obstacles: Array[Rect2]) -> void:
	# Mare aux carpes et petit pont rouge
	var pd := SOUTH
	var pond := Models.cyl(deco, 1.0, 0.04, Japan.STONE, pd + Vector3(0, 0.02, 0), Vector3.ZERO, -1.0, 16)
	pond.scale = Vector3(1.9, 1, 1.2)
	var water := Models.cyl(deco, 0.9, 0.05, Japan.POND, pd + Vector3(0, 0.03, 0), Vector3.ZERO, -1.0, 16)
	water.scale = Vector3(1.9, 1, 1.15)
	for k in 7:
		var x := -0.9 + k * 0.3
		var h := 0.28 + sin(k / 6.0 * PI) * 0.3
		Models.box(deco, Vector3(0.28, 0.05, 0.7), Japan.LACQUER, pd + Vector3(x, h, 0), Vector3(0, 0, -cos(k / 6.0 * PI) * 25))
	for x in [-0.95, 0.95]:
		for z in [-0.35, 0.35]:
			Models.cyl(deco, 0.03, 0.55, Japan.LACQUER, pd + Vector3(x, 0.55, z), Vector3.ZERO, -1.0, 6)
	Japan.zen_rock(deco, pd + Vector3(1.9, 0, 0.6), 0.35)
	obstacles.append(Rect2(pd.x - 1.9, pd.z - 1.2, 3.8, 2.4))
	# Bambou qui fait « toc » (shishi-odoshi) au coin
	var so := CORNER
	Models.cyl(deco, 0.05, 0.7, Color("a8b86a"), so + Vector3(0, 0.35, 0), Vector3.ZERO, -1.0, 6)
	Models.cyl(deco, 0.06, 0.8, Color("c8d08a"), so + Vector3(0.3, 0.55, 0), Vector3(0, 0, 70), -1.0, 6)
	Models.ball(deco, 0.35, Japan.STONE, so + Vector3(0.8, 0.12, 0), Vector3(1.3, 0.5, 1.1))
	obstacles.append(Rect2(so.x - 0.2, so.z - 0.4, 1.4, 0.8))
	Japan.lantern(deco, CORNER + Vector3(2.0, 0, 0.6), 0.9)


static func _city(deco: Node3D, obstacles: Array[Rect2]) -> void:
	# Bouche d'incendie
	var hy := ROADSIDE
	Models.cyl(deco, 0.14, 0.5, Color("e0302a"), hy + Vector3(0, 0.25, 0), Vector3.ZERO, -1.0, 10)
	Models.ball(deco, 0.14, Color("e0302a"), hy + Vector3(0, 0.52, 0), Vector3(1, 0.7, 1))
	Models.cyl(deco, 0.05, 0.36, Color("c8c8c8"), hy + Vector3(0, 0.32, 0), Vector3(90, 0, 0), -1.0, 6)
	obstacles.append(Rect2(hy.x - 0.2, hy.z - 0.2, 0.4, 0.4))
	# Vélos garés
	for k in 2:
		var b := CORNER + Vector3(k * 0.7, 0, 0)
		var col: Color = [Color("3a7bd5"), Color("e8b45a")][k]
		for dz in [-0.45, 0.45]:
			var w := MeshInstance3D.new()
			var tm := TorusMesh.new()
			tm.inner_radius = 0.26
			tm.outer_radius = 0.3
			w.mesh = tm
			w.material_override = Models.mat(Color("2b2b2b"))
			w.position = b + Vector3(0, 0.3, dz)
			w.rotation_degrees = Vector3(0, 0, 90)
			deco.add_child(w)
		Models.box(deco, Vector3(0.04, 0.04, 0.8), col, b + Vector3(0, 0.55, 0))
		Models.box(deco, Vector3(0.04, 0.4, 0.04), col, b + Vector3(0, 0.45, -0.2), Vector3(20, 0, 0))
		Models.box(deco, Vector3(0.36, 0.04, 0.04), Color("2b2b2b"), b + Vector3(0, 0.8, 0.4))
		Models.box(deco, Vector3(0.1, 0.05, 0.2), Color("2b2b2b"), b + Vector3(0, 0.75, -0.25))
	Models.box(deco, Vector3(1.4, 0.05, 0.05), Color("7a7a7a"), CORNER + Vector3(0.35, 0.45, 0.6))
	obstacles.append(Rect2(CORNER.x - 0.3, CORNER.z - 0.6, 1.3, 1.3))
	# Kiosque à journaux (petit) dans le coin sud
	var kq := SOUTH
	Models.box(deco, Vector3(1.0, 1.3, 0.8), City.GREEN, kq + Vector3(0, 0.65, 0))
	Models.box(deco, Vector3(1.2, 0.1, 1.0), Color("1f6a3a"), kq + Vector3(0, 1.35, 0))
	Models.box(deco, Vector3(0.8, 0.5, 0.02), Color("f4f1ea"), kq + Vector3(0, 0.9, 0.41))
	obstacles.append(Rect2(kq.x - 0.6, kq.z - 0.5, 1.2, 1.0))
