class_name Models
extends RefCounted
## Modèles 3D low-poly cartoon construits à partir de formes simples.
## Ils servent de modèles provisoires : on pourra les remplacer par des modèles téléchargés.

const PAD_R := 0.74     # rayon visible d'un rond de poste
const SKIN := Color("f2c08a")
const BEARD := Color("4a2c1a")
const APRON := Color("e6b86e")
const JEANS := Color("2f4a7a")
const DARK := Color("2b2b2b")
const WOOD := Color("8b5a2b")
const WHITE := Color("f4f1ea")
const RED := Color("e0443a")
const GOLD := Color("e8c547")

static var _mats: Dictionary = {}
static var _plain: Dictionary = {}


static func mat(c: Color, rough: float = 0.85) -> StandardMaterial3D:
	var key := c.to_html() + str(rough)
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	_mats[key] = m
	if c.a >= 1.0:
		_plain[m.get_instance_id()] = true
	return m


## Matériau partagé « couleurs de sommets » : les pièces de couleur unie fusionnent en un seul appel de dessin.
static func _vc_mat(rough: float) -> StandardMaterial3D:
	var key := "vc" + str(rough)
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = rough
		_mats[key] = m
	return _mats[key]


static func glow_mat(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m


static func add(parent: Node3D, mesh: Mesh, c: Color, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(c)
	mi.position = pos
	mi.rotation_degrees = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi


static func box(parent: Node3D, size: Vector3, c: Color, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return add(parent, m, c, pos, rot)


static func ball(parent: Node3D, r: float, c: Color, pos: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 14
	m.rings = 7
	return add(parent, m, c, pos, Vector3.ZERO, scl)



## Petite boule légère (5 à 7 fois moins de triangles) : feuilles, bonbons... tout ce qui est petit et nombreux.
static func ball_low(parent: Node3D, r: float, c: Color, pos: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, seg: int = 8, rings: int = 3) -> MeshInstance3D:
	var mi := ball(parent, r, c, pos, scl)
	(mi.mesh as SphereMesh).radial_segments = seg
	(mi.mesh as SphereMesh).rings = rings
	return mi

static func cyl(parent: Node3D, r: float, h: float, c: Color, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, top: float = -1.0, seg: int = 14) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.bottom_radius = r
	m.top_radius = r if top < 0.0 else top
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	return add(parent, m, c, pos, rot)


static func capsule(parent: Node3D, r: float, h: float, c: Color, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = max(h, r * 2.0)
	m.radial_segments = 14
	m.rings = 4
	return add(parent, m, c, pos, rot)


static func prism(parent: Node3D, size: Vector3, c: Color, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := PrismMesh.new()
	m.size = size
	return add(parent, m, c, pos, rot)


static func label(parent: Node3D, text: String, pos: Vector3, size: int = 40, color: Color = Color.WHITE) -> Label3D:
	var l := Label3D.new()
	l.text = WorldSkin.t(text)
	l.font_size = Game.fs(size)
	l.pixel_size = 0.01
	l.outline_size = 14
	l.outline_modulate = Color(0.18, 0.09, 0.04)
	l.modulate = color
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 5
	l.outline_render_priority = 4
	l.position = pos
	parent.add_child(l)
	return l


static func ground_label(parent: Node3D, text: String, pos: Vector3, size: int = 48, color: Color = Color("5a3d1e")) -> Label3D:
	var l := Label3D.new()
	l.text = WorldSkin.t(text)
	l.font_size = Game.fs(size)
	l.pixel_size = 0.01
	l.outline_size = 0
	l.modulate = color
	l.rotation_degrees = Vector3(-90, 0, 0)
	l.position = pos
	parent.add_child(l)
	return l


static func pivot(parent: Node3D, node_name: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	n.position = pos
	parent.add_child(n)
	return n


# ---------------------------------------------------------------- personnages

## hat : "bandana", "cap" ou "hair"
static func character(shirt: Color, pants: Color, skin: Color, hat: String, beard: bool, apron: bool, hat_color: Color = DARK) -> Node3D:
	var root := Node3D.new()
	var body := pivot(root, "Body", Vector3.ZERO)
	for side in [-1, 1]:
		var leg := pivot(body, "LegL" if side < 0 else "LegR", Vector3(0.15 * side, 0.72, 0))
		capsule(leg, 0.13, 0.7, pants, Vector3(0, -0.32, 0))
		box(leg, Vector3(0.24, 0.14, 0.34), DARK, Vector3(0, -0.66, 0.05))
	capsule(body, 0.34, 0.95, shirt, Vector3(0, 1.12, 0))
	if apron:
		box(body, Vector3(0.52, 0.66, 0.06), APRON, Vector3(0, 0.98, 0.31))
		box(body, Vector3(0.24, 0.16, 0.03), APRON.darkened(0.15), Vector3(0, 0.9, 0.35))
		for side in [-1, 1]:
			box(body, Vector3(0.06, 0.45, 0.05), Color("7a4b26"), Vector3(0.17 * side, 1.45, 0.29))
	for side in [-1, 1]:
		var arm := pivot(body, "ArmL" if side < 0 else "ArmR", Vector3(0.4 * side, 1.42, 0))
		capsule(arm, 0.1, 0.6, skin, Vector3(0, -0.25, 0))
		ball(arm, 0.11, skin, Vector3(0, -0.55, 0))
		if apron:
			cyl(arm, 0.11, 0.08, DARK, Vector3(0, -0.45, 0))
	var head := pivot(body, "Head", Vector3(0, 1.88, 0))
	ball(head, 0.36, skin)
	for side in [-1, 1]:
		ball(head, 0.065, Color("222222"), Vector3(0.12 * side, 0.05, 0.31))
		ball(head, 0.022, Color.WHITE, Vector3(0.12 * side + 0.02, 0.08, 0.37))
		ball(head, 0.07, skin, Vector3(0.36 * side, 0.0, 0.0))
	ball(head, 0.07, skin.darkened(0.08), Vector3(0, -0.04, 0.36))
	if beard:
		ball(head, 0.31, BEARD, Vector3(0, -0.17, 0.09), Vector3(1.08, 0.82, 0.92))
		ball(head, 0.1, BEARD, Vector3(0, -0.02, 0.33), Vector3(1.6, 0.5, 0.6))
	box(head, Vector3(0.16, 0.05, 0.04), Color("fff6ea") if beard else Color("a8443a"), Vector3(0, -0.14, 0.37 if beard else 0.33))
	match hat:
		"bandana":
			cyl(head, 0.37, 0.2, hat_color, Vector3(0, 0.2, 0), Vector3.ZERO, 0.3)
			ball(head, 0.3, hat_color, Vector3(0, 0.27, 0), Vector3(1, 0.55, 1))
			ball(head, 0.08, hat_color, Vector3(0, 0.16, -0.36))
			box(head, Vector3(0.08, 0.22, 0.05), hat_color, Vector3(0.06, 0.03, -0.38), Vector3(0, 0, -20))
		"cap":
			cyl(head, 0.37, 0.18, hat_color, Vector3(0, 0.22, 0), Vector3.ZERO, 0.32)
			ball(head, 0.32, hat_color, Vector3(0, 0.29, 0), Vector3(1, 0.5, 1))
			box(head, Vector3(0.42, 0.04, 0.3), hat_color.darkened(0.15), Vector3(0, 0.16, 0.38))
		_:
			ball(head, 0.37, hat_color, Vector3(0, 0.1, -0.05), Vector3(1.02, 0.85, 1.0))
	return root


static func animate_character(model: Node3D, t: float, moving: bool, carrying: bool) -> void:
	var body := model.get_node("Body") as Node3D
	var sw := sin(t * 11.0) * 0.6 if moving else 0.0
	(body.get_node("LegL") as Node3D).rotation.x = sw
	(body.get_node("LegR") as Node3D).rotation.x = -sw
	var arm_base := -1.25 if carrying else 0.0
	var arm_sw := 0.0 if carrying else sw * 0.7
	(body.get_node("ArmL") as Node3D).rotation.x = arm_base - arm_sw
	(body.get_node("ArmR") as Node3D).rotation.x = arm_base + arm_sw
	body.position.y = abs(sin(t * 11.0)) * 0.06 if moving else sin(t * 2.0) * 0.015


static func chef() -> Node3D:
	var m := character(Color("333333"), JEANS, SKIN, "bandana", true, true)
	var arm := m.get_node("Body/ArmR") as Node3D
	cyl(arm, 0.03, 0.35, WOOD, Vector3(0, -0.6, 0.12), Vector3(90, 0, 0))
	box(arm, Vector3(0.16, 0.02, 0.2), Color("c9ced6"), Vector3(0, -0.6, 0.38))
	return m


static func cow() -> Node3D:
	# Vache toute ronde façon jouet : gros corps, grosses taches, grand museau rose
	var root := Node3D.new()
	var body := pivot(root, "Body", Vector3.ZERO)
	var cream := Color("f6f0e6")
	var black := Color("26262a")
	var pink := Color("f6a29c")
	ball(body, 0.62, cream, Vector3(0, 0.88, -0.05), Vector3(0.95, 0.85, 1.15))
	ball(body, 0.3, black, Vector3(0.5, 1.0, 0.12), Vector3(0.35, 0.85, 0.95))
	ball(body, 0.28, black, Vector3(-0.5, 0.82, -0.32), Vector3(0.35, 0.8, 0.9))
	ball(body, 0.26, black, Vector3(0.12, 1.33, -0.38), Vector3(1.0, 0.3, 1.0))
	ball(body, 0.2, black, Vector3(-0.42, 1.12, 0.38), Vector3(0.45, 0.8, 0.8))
	ball(body, 0.42, cream, Vector3(0, 1.22, 0.7), Vector3(1.05, 0.95, 0.9))
	ball(body, 0.3, pink, Vector3(0, 1.05, 1.0), Vector3(1.2, 0.85, 0.75))
	for side in [-1, 1]:
		ball(body, 0.05, Color("d0706b"), Vector3(0.1 * side, 1.08, 1.21), Vector3(1, 1.3, 0.6))
		ball(body, 0.075, Color("111111"), Vector3(0.2 * side, 1.34, 1.0))
		ball(body, 0.025, Color.WHITE, Vector3(0.2 * side + 0.03, 1.37, 1.06))
		ball(body, 0.16, black, Vector3(0.44 * side, 1.4, 0.62), Vector3(1.2, 0.55, 0.7))
		cyl(body, 0.06, 0.18, Color("b5733f"), Vector3(0.2 * side, 1.64, 0.66), Vector3(0, 0, -15 * side), 0.03)
	for x in [-0.3, 0.3]:
		for z in [-0.42, 0.38]:
			cyl(body, 0.16, 0.34, cream, Vector3(x, 0.26, z))
			cyl(body, 0.17, 0.13, black, Vector3(x, 0.065, z))
	ball(body, 0.16, pink, Vector3(0, 0.44, -0.2))
	for x in [-0.07, 0.07]:
		cyl(body, 0.03, 0.08, pink, Vector3(x, 0.3, -0.2))
	cyl(body, 0.03, 0.4, cream, Vector3(0, 0.98, -0.82), Vector3(-35, 0, 0))
	ball(body, 0.08, black, Vector3(0, 0.82, -0.95), Vector3(1, 1.4, 1))
	gloss(root)
	return root

# --------------------------------------------------------------- objets

static func item(t: String) -> Node3D:
	return baked(Game.world + ":item:" + t, func() -> Node3D: return _item_raw(t))


static func _item_raw(t: String) -> Node3D:
	var n := Node3D.new()
	if WorldSkin.beach() and Beach.item(t, n):
		return n
	if WorldSkin.desert() and Desert.item(t, n):
		return n
	if WorldSkin.arctic() and Arctic.item(t, n):
		return n
	if WorldSkin.japan() and Japan.item(t, n):
		return n
	if WorldSkin.city() and City.item(t, n):
		return n
	match t:
		"raw_steak":
			_steak(n, false)
		"steak":
			_steak(n, true)
		"lettuce":
			lettuce(n)
		"wheat":
			for i in 3:
				wheat_ear(n, Vector3(-0.45, 0.07 + (i % 2) * 0.05, -0.07 + i * 0.07), Vector3(0, 0, -90), Color("f0b43a"), Color("8fb56a"), false)
			cyl(n, 0.08, 0.06, WOOD, Vector3(-0.2, 0.09, 0), Vector3(0, 0, 90))
			gloss(n)
		"flour":
			box(n, Vector3(0.36, 0.3, 0.28), Color("f2ede1"), Vector3(0, 0.15, 0))
			ball(n, 0.13, Color("f2ede1"), Vector3(0, 0.32, 0), Vector3(1.3, 0.6, 1))
			box(n, Vector3(0.37, 0.07, 0.29), Color("5c8fd6"), Vector3(0, 0.14, 0))
		"bread":
			cyl(n, 0.21, 0.06, Color("e9b46a"), Vector3(0, 0.04, 0))
			ball(n, 0.22, Color("d8913a"), Vector3(0, 0.07, 0), Vector3(1, 0.55, 1))
			for i in 5:
				var a := i * TAU / 5.0
				ball(n, 0.025, Color("fff3d6"), Vector3(cos(a) * 0.1, 0.18, sin(a) * 0.1), Vector3(1.4, 0.6, 1))
		"burger":
			cyl(n, 0.21, 0.07, Color("e9b46a"), Vector3(0, 0.04, 0))
			ball(n, 0.13, Color("3cbf1e"), Vector3(0, 0.085, 0), Vector3(1.85, 0.2, 1.85))
			cyl(n, 0.23, 0.07, Color("7a4325"), Vector3(0, 0.11, 0))
			ball(n, 0.22, Color("d8913a"), Vector3(0, 0.15, 0), Vector3(1, 0.55, 1))
			for i in 4:
				var a := i * TAU / 4.0 + 0.4
				ball(n, 0.025, Color("fff3d6"), Vector3(cos(a) * 0.1, 0.26, sin(a) * 0.1), Vector3(1.4, 0.6, 1))
		_:
			Props.item(t, n)
	return n


## Côte de bœuf : viande épaisse, gras sur le bord et un os qui dépasse.
## Steak façon T-bone cartoon : forme en goutte, bord de gras, os rond au milieu.
static func _steak(n: Node3D, cooked: bool) -> void:
	var fat := Color("d9935e") if cooked else Color("f8d9de")
	var meat := Color("8a4528") if cooked else Color("e23d4f")
	_steak_shape(n, fat, 0.05, 0.1, 0.04)
	_steak_shape(n, meat, 0.065, 0.1, 0.0)
	var bone := Color("ebc9a2") if cooked else Color("fff6f0")
	cyl(n, 0.075, 0.13, bone, Vector3(-0.09, 0.07, -0.02), Vector3.ZERO, -1.0, 14)
	cyl(n, 0.036, 0.135, Color("c27b56") if cooked else Color("f2a0aa"), Vector3(-0.09, 0.072, -0.02), Vector3.ZERO, -1.0, 12)
	if cooked:
		for i in 4:
			box(n, Vector3(0.26, 0.012, 0.028), Color("5a2a14"), Vector3(0.08 + i * 0.03, 0.121, -0.13 + i * 0.085), Vector3(0, -38, 0))
	else:
		ball(n, 0.05, Color("ff9aa6"), Vector3(0.2, 0.118, 0.06), Vector3(1.4, 0.15, 0.8))
	gloss(n)


static func _steak_shape(n: Node3D, c: Color, y: float, h: float, grow: float) -> void:
	var a := cyl(n, 0.25 + grow, h, c, Vector3(-0.05, y, 0), Vector3.ZERO, -1.0, 20)
	a.scale = Vector3(1.0, 1, 0.95)
	var b := cyl(n, 0.17 + grow, h, c, Vector3(0.17, y, 0.03), Vector3.ZERO, -1.0, 18)
	b.scale = Vector3(1.15, 1, 1.0)


## Épi de blé : tige verte, grains dorés en deux rangées, barbes fines, une feuille.
static func wheat_ear(parent: Node3D, pos: Vector3, rot: Vector3, grain: Color, stem: Color, leaf: bool) -> Node3D:
	var e := Node3D.new()
	e.position = pos
	e.rotation_degrees = rot
	parent.add_child(e)
	cyl(e, 0.018, 0.55, stem, Vector3(0, 0.275, 0), Vector3.ZERO, -1.0, 6)
	for i in 5:
		for side in [-1, 1]:
			var y := 0.58 + i * 0.075 + (0.035 if side > 0 else 0.0)
			ball_low(e, 0.045, grain, Vector3(side * 0.04, y, 0), Vector3(0.85, 1.35, 0.8))
			cyl(e, 0.005, 0.13, grain.lightened(0.15), Vector3(side * 0.1, y + 0.04, 0), Vector3(0, 0, -side * 40), -1.0, 3)
	ball_low(e, 0.04, grain, Vector3(0, 0.98, 0), Vector3(0.85, 1.4, 0.8))
	if leaf:
		add(e, _sphere(0.05), stem.darkened(0.05), Vector3(-0.07, 0.3, 0), Vector3(0, 0, 25), Vector3(0.5, 3.2, 0.35))
	return e


static func _sphere(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 12
	m.rings = 6
	return m


static var _leaf_cache := {}

## Vraie feuille de salade : limbe ondulé sur les bords, creusé en gouttière, visible des deux côtés.
## rib = true : nervure centrale (bande étroite posée juste au-dessus).
static func leaf_mesh(rib: bool = false) -> ArrayMesh:
	if _leaf_cache.has(rib):
		return _leaf_cache[rib]
	const L := 0.44
	const W := 0.17
	var nu := 26
	var nv := 2 if rib else 14
	var vs := 0.06 if rib else 1.0
	var pts := []
	for i in nu + 1:
		var u := float(i) / nu
		var row := []
		var w := W * pow(sin(PI * clamp(u * 0.92 + 0.04, 0.0, 1.0)), 0.65) * (1.0 - 0.2 * u)
		if not rib:
			w *= 1.0 + 0.05 * sin(u * 24.0)
		for j in nv + 1:
			var v := (float(j) / nv * 2.0 - 1.0) * vs
			var y := 0.05 * v * v + 0.035 * sin(PI * u) + 0.014 * pow(abs(v), 3.0) * sin(u * 17.0 + v * 3.0)
			if rib:
				y += 0.006
			row.append(Vector3(-L * 0.5 + u * L * (1.0 if not rib else 0.9), y, v * w))
		pts.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in nu:
		for j in nv:
			var a: Vector3 = pts[i][j]
			var b: Vector3 = pts[i + 1][j]
			var c: Vector3 = pts[i + 1][j + 1]
			var d: Vector3 = pts[i][j + 1]
			for p in [a, b, c, a, c, d]:
				st.add_vertex(p)
	st.generate_normals()
	var front := st.commit_to_arrays()
	# Face arrière : mêmes points, normales inversées, triangles retournés
	var verts: PackedVector3Array = front[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = front[Mesh.ARRAY_NORMAL]
	var count := verts.size()
	for k in range(0, count, 3):
		for q in [0, 2, 1]:
			verts.append(verts[k + q])
			norms.append(-norms[k + q])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	var idx := PackedInt32Array()
	for k in verts.size():
		idx.append(k)
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_leaf_cache[rib] = m
	return m


## Une feuille de salade posée (couleur du limbe + nervure claire).
static func leaf(n: Node3D, c: Color, pos: Vector3, yaw: float, scl: float = 1.0, tilt: float = 0.0) -> void:
	var piv := Node3D.new()
	piv.position = pos
	piv.rotation_degrees = Vector3(tilt, yaw, 0)
	piv.scale = Vector3.ONE * scl
	n.add_child(piv)
	add(piv, leaf_mesh(false), c)
	add(piv, leaf_mesh(true), c.lightened(0.55))


## Salade (pour la suite) : feuilles extérieures ouvertes, cœur plus clair.
## Salade ouverte : grandes feuilles étalées dehors, feuilles qui se relèvent, cœur clair et serré.
static func lettuce(n: Node3D) -> void:
	_leaf_ring(n, 8, 0.15, 0.04, 22.0, Vector3(1.9, 0.16, 1.25), 0.13, Color("2f9e1c"), Color("39b021"), 0.0)
	_leaf_ring(n, 6, 0.09, 0.09, 52.0, Vector3(1.5, 0.16, 1.1), 0.11, Color("4cc22a"), Color("5ccf35"), 0.5)
	_leaf_ring(n, 4, 0.04, 0.14, 72.0, Vector3(1.2, 0.18, 1.0), 0.09, Color("8ede55"), Color("9be662"), 1.1)
	ball(n, 0.085, Color("c6f28e"), Vector3(0, 0.17, 0), Vector3(1, 0.9, 1))
	gloss(n)


static func _leaf_ring(n: Node3D, count: int, r: float, h: float, tilt: float, scl: Vector3, size: float, c1: Color, c2: Color, offset: float) -> void:
	for i in count:
		var a := i * TAU / count + offset
		var piv := Node3D.new()
		piv.rotation = Vector3(0, -a, 0)
		n.add_child(piv)
		var leaf := add(piv, _sphere(size), c1 if i % 2 == 0 else c2, Vector3(r, h, 0), Vector3(0, 0, tilt), scl)
		# Nervure plus claire au milieu de la feuille
		add(leaf, _sphere(size * 0.9), Color("b8ec86"), Vector3(0, 0.25, 0), Vector3.ZERO, Vector3(0.9, 0.35, 0.12))


## Finition « jouet » : matières un peu brillantes.
static func gloss(n: Node3D) -> void:
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var m := mi.material_override as StandardMaterial3D
		if m != null and not m.emission_enabled:
			mi.material_override = mat(m.albedo_color, 0.45)

static func arrow() -> Node3D:
	var n := Node3D.new()
	var c := Color("ffd23f")
	var tip := cyl(n, 0.32, 0.5, c, Vector3(0, 0.25, 0), Vector3(180, 0, 0), 0.0, 4)
	tip.material_override = glow_mat(c, 0.6)
	var shaft := box(n, Vector3(0.18, 0.45, 0.18), c, Vector3(0, 0.7, 0))
	shaft.material_override = tip.material_override
	return n


static func puff(parent: Node3D, pos: Vector3) -> void:
	for i in 7:
		var b := ball(parent, 0.18, Color("fffaf0"), pos)
		var a := i * TAU / 7.0
		var to := pos + Vector3(cos(a) * 0.8, randf_range(0.2, 0.8), sin(a) * 0.8)
		var tw := b.create_tween().set_parallel(true)
		tw.tween_property(b, "position", to, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(b, "scale", Vector3.ONE * 0.05, 0.45).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(b.queue_free)


# --------------------------------------------------------------- stations

static func zone_pad(parent: Node3D, pos: Vector3, text: String, scl: float = 1.0) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.scale = Vector3.ONE * scl * (PAD_R / 0.95)   # visuel réduit : la zone de jeu (deposit_r) reste plus large
	parent.add_child(n)
	cyl(n, 0.95, 0.03, Color("fff2d6"), Vector3(0, 0.015, 0), Vector3.ZERO, -1.0, 24)
	cyl(n, 0.8, 0.035, Color("f6d9a6"), Vector3(0, 0.02, 0), Vector3.ZERO, -1.0, 24)
	ground_label(n, text, Vector3(0, 0.045, 0.05), 46)
	return n


static func grill() -> Node3D:
	var n := Node3D.new()
	for x in [-0.7, 0.7]:
		for z in [-0.3, 0.3]:
			cyl(n, 0.05, 0.85, DARK, Vector3(x, 0.42, z))
	box(n, Vector3(1.7, 0.28, 0.85), Color("3a3a3a"), Vector3(0, 0.86, 0))
	var coals := box(n, Vector3(1.5, 0.04, 0.7), Color("ff6a2a"), Vector3(0, 0.98, 0))
	coals.material_override = glow_mat(Color("ff6a2a"), 1.6)
	for i in 8:
		box(n, Vector3(0.03, 0.03, 0.8), Color("9a9a9a"), Vector3(-0.7 + i * 0.2, 1.01, 0))
	box(n, Vector3(0.5, 0.06, 0.6), WOOD, Vector3(1.1, 0.86, 0))
	return n


static func mill() -> Node3D:
	var n := Node3D.new()
	cyl(n, 0.85, 0.45, Color("8f8a82"), Vector3(0, 0.22, 0), Vector3.ZERO, -1.0, 10)
	var stone := pivot(n, "Stone", Vector3(0, 0.6, 0))
	cyl(stone, 0.75, 0.3, Color("b9b3aa"), Vector3.ZERO, Vector3.ZERO, -1.0, 10)
	cyl(stone, 0.12, 0.32, Color("6f6a63"), Vector3.ZERO)
	cyl(stone, 0.06, 0.6, WOOD, Vector3(0.55, 0.4, 0))
	box(n, Vector3(0.5, 0.2, 0.4), WOOD, Vector3(0, 0.12, 0.85))
	return n


static func windmill() -> Node3D:
	var n := Node3D.new()
	cyl(n, 0.85, 4.0, Color("efe3c8"), Vector3(0, 2.0, 0), Vector3.ZERO, 0.6, 10)
	cyl(n, 0.75, 1.0, Color("c0503a"), Vector3(0, 4.5, 0), Vector3.ZERO, 0.0, 10)
	box(n, Vector3(0.4, 0.7, 0.05), WOOD, Vector3(0, 0.35, 0.84))
	var blades := pivot(n, "Blades", Vector3(0, 3.6, 0.8))
	ball(blades, 0.18, WOOD)
	for i in 4:
		var arm := pivot(blades, "Arm%d" % i, Vector3.ZERO)
		arm.rotation.z = i * PI / 2.0
		box(arm, Vector3(0.08, 1.9, 0.05), WOOD, Vector3(0, 1.0, 0))
		box(arm, Vector3(0.42, 1.5, 0.03), Color("f7f1e3"), Vector3(0.22, 1.2, 0.02))
	return n


static func oven() -> Node3D:
	var n := Node3D.new()
	box(n, Vector3(1.7, 0.6, 1.5), Color("a39c92"), Vector3(0, 0.3, 0))
	ball(n, 0.8, Color("c4683f"), Vector3(0, 0.62, -0.05), Vector3(1, 0.9, 1))
	box(n, Vector3(0.65, 0.5, 0.2), Color("2a1a12"), Vector3(0, 0.88, 0.7))
	var fire := box(n, Vector3(0.5, 0.15, 0.1), Color("ff8a2a"), Vector3(0, 0.7, 0.72))
	fire.material_override = glow_mat(Color("ff8a2a"), 2.0)
	cyl(n, 0.15, 0.7, Color("8a4a30"), Vector3(0.35, 1.5, -0.35))
	return n


static func truck() -> Node3D:
	var n := Node3D.new()
	box(n, Vector3(5.6, 0.4, 2.2), Color("3a3a3a"), Vector3(-0.2, 0.55, 0))
	for x in [-2.0, 1.6]:
		for z in [-1.05, 1.05]:
			cyl(n, 0.45, 0.32, Color("222222"), Vector3(x, 0.45, z), Vector3(90, 0, 0))
			cyl(n, 0.2, 0.34, Color("bdbdbd"), Vector3(x, 0.45, z), Vector3(90, 0, 0))
	# Caisse du camion : ouverte (fenêtre de service devant, porte à droite, toit amovible)
	box(n, Vector3(3.9, 0.1, 2.4), Color("9a9a9a"), Vector3(0.7, 0.8, 0))
	box(n, Vector3(3.9, 2.6, 0.1), Color("fff4dc"), Vector3(0.7, 2.05, -1.15))
	box(n, Vector3(3.9, 1.0, 0.1), WHITE, Vector3(0.7, 1.25, 1.15))
	box(n, Vector3(3.9, 0.45, 0.1), WHITE, Vector3(0.7, 3.12, 1.15))
	box(n, Vector3(1.0, 1.15, 0.1), WHITE, Vector3(-0.75, 2.32, 1.15))
	box(n, Vector3(0.6, 1.15, 0.1), WHITE, Vector3(2.35, 2.32, 1.15))
	box(n, Vector3(0.1, 2.6, 2.4), WHITE, Vector3(-1.2, 2.05, 0))
	box(n, Vector3(0.1, 2.6, 0.5), WHITE, Vector3(2.6, 2.05, -0.95))
	box(n, Vector3(0.1, 2.6, 0.5), WHITE, Vector3(2.6, 2.05, 0.95))
	box(n, Vector3(0.1, 0.5, 1.4), WHITE, Vector3(2.6, 3.1, 0))
	box(n, Vector3(0.6, 0.35, 1.3), Color("8f8f8f"), Vector3(2.95, 0.42, 0))
	# Intérieur : plan de travail, plaque, caisse enregistreuse
	box(n, Vector3(2.6, 0.9, 0.55), Color("c9ced6"), Vector3(0.3, 1.3, -0.82))
	box(n, Vector3(0.9, 0.06, 0.45), Color("3a3a3a"), Vector3(-0.2, 1.78, -0.82))
	box(n, Vector3(0.35, 0.25, 0.3), Color("4a4a4a"), Vector3(1.9, 1.92, 1.42))
	box(n, Vector3(0.3, 0.12, 0.05), Color("8fd18f"), Vector3(1.9, 2.0, 1.58))
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("ffc070")
	lamp.light_energy = 1.2
	lamp.omni_range = 3.5
	lamp.position = Vector3(0.7, 2.9, 0)
	n.add_child(lamp)
	var roof := pivot(n, "Roof", Vector3.ZERO)
	box(roof, Vector3(4.0, 0.14, 2.5), WHITE, Vector3(0.7, 3.42, 0))
	box(n, Vector3(1.7, 1.9, 2.3), WHITE, Vector3(-2.0, 1.7, 0))
	box(n, Vector3(0.06, 0.85, 2.0), Color("3a4f8a"), Vector3(-2.86, 2.1, 0), Vector3(0, 0, -8))
	for z in [-1.16, 1.16]:
		box(n, Vector3(0.9, 0.7, 0.04), Color("3a4f8a"), Vector3(-1.95, 2.15, z))
	box(n, Vector3(0.08, 0.5, 1.6), Color("2b2b2b"), Vector3(-2.86, 1.1, 0))
	for z in [-0.8, 0.8]:
		var hl := ball(n, 0.16, Color("ffd36b"), Vector3(-2.86, 1.15, z))
		hl.material_override = glow_mat(Color("ffd36b"), 2.5)
		DayCycle.glow(hl.material_override)
	box(n, Vector3(2.6, 0.08, 0.5), WOOD, Vector3(0.9, 1.75, 1.42))
	for i in 9:
		var c := RED if i % 2 == 0 else Color.WHITE
		box(roof, Vector3(0.29, 0.05, 0.95), c, Vector3(0.9 - 1.16 + i * 0.29, 3.05, 1.6), Vector3(20, 0, 0))
		ball(roof, 0.145, c, Vector3(0.9 - 1.16 + i * 0.29, 2.88, 2.06), Vector3(1, 0.7, 0.4))
	cyl(n, 0.07, 0.3, RED, Vector3(0.0, 1.94, 1.45))
	cyl(n, 0.07, 0.3, Color("f2c230"), Vector3(0.2, 1.94, 1.45))
	for i in 6:
		var l := ball(roof, 0.06, Color("ffb347"), Vector3(-1.0 + i * 0.7, 3.5, 1.18))
		l.material_override = glow_mat(Color("ffb347"), 2.0)
		DayCycle.glow(l.material_override)
	return n


static func menu_board() -> Node3D:
	var n := Node3D.new()
	box(n, Vector3(0.8, 1.2, 0.06), WOOD, Vector3(0, 0.6, 0.18), Vector3(-15, 0, 0))
	box(n, Vector3(0.65, 1.0, 0.07), Color("2b2b2b"), Vector3(0, 0.62, 0.2), Vector3(-15, 0, 0))
	box(n, Vector3(0.8, 1.2, 0.06), WOOD, Vector3(0, 0.6, -0.18), Vector3(15, 0, 0))
	for i in 4:
		box(n, Vector3(0.4, 0.03, 0.02), Color("f4f1ea"), Vector3(0.02, 0.95 - i * 0.18, 0.28 - i * 0.045), Vector3(-15, 0, 0))
	return n


# --------------------------------------------------------------- décor

static func tree(scale_f: float = 1.0) -> Node3D:
	var n := Node3D.new()
	cyl(n, 0.18, 1.3, Color("7a4e2d"), Vector3(0, 0.65, 0), Vector3.ZERO, 0.13, 8)
	var g := Color("4f9a3a") if randf() < 0.5 else Color("5fae45")
	ball(n, 0.9, g, Vector3(0, 1.9, 0))
	ball(n, 0.65, g.lightened(0.1), Vector3(0.45, 2.3, 0.2))
	ball(n, 0.6, g.darkened(0.1), Vector3(-0.4, 2.2, -0.2))
	n.scale = Vector3.ONE * scale_f
	return n


static func cypress(scale_f: float = 1.0) -> Node3D:
	var n := Node3D.new()
	cyl(n, 0.12, 0.5, Color("6b4428"), Vector3(0, 0.25, 0))
	cyl(n, 0.5, 3.2, Color("3c6e35"), Vector3(0, 2.0, 0), Vector3.ZERO, 0.05, 8)
	n.scale = Vector3.ONE * scale_f
	return n


static func house(w: float, d: float, h: float) -> Node3D:
	var n := Node3D.new()
	box(n, Vector3(w, h, d), Color("efd9b5"), Vector3(0, h / 2.0, 0))
	prism(n, Vector3(w + 0.3, 1.2, d + 0.3), Color("c4613a"), Vector3(0, h + 0.6, 0))
	for i in 2:
		box(n, Vector3(0.45, 0.55, 0.05), Color("6b8fb5"), Vector3(-w / 4.0 + i * w / 2.0, h * 0.6, d / 2.0 + 0.01))
	box(n, Vector3(0.5, 0.9, 0.05), Color("7a4e2d"), Vector3(0, 0.45, d / 2.0 + 0.01))
	return n


static func church() -> Node3D:
	var n := house(3.0, 5.0, 3.0)
	box(n, Vector3(1.4, 6.0, 1.4), Color("efd9b5"), Vector3(0, 3.0, -2.8))
	cyl(n, 1.05, 2.2, Color("c4613a"), Vector3(0, 7.1, -2.8), Vector3(0, 45, 0), 0.0, 4)
	return n


static func fence(length: float, horizontal: bool) -> Node3D:
	var n := Node3D.new()
	var posts := int(ceil(length)) + 1
	for i in posts:
		var o := -length / 2.0 + i * (length / float(posts - 1))
		var p := Vector3(o, 0.45, 0) if horizontal else Vector3(0, 0.45, o)
		box(n, Vector3(0.14, 0.9, 0.14), Color("a0703f"), p)
	for y in [0.4, 0.72]:
		var s := Vector3(length, 0.1, 0.06) if horizontal else Vector3(0.06, 0.1, length)
		box(n, s, Color("b8834c"), Vector3(0, y, 0))
	return n


static func wheat_plant(c: Color) -> Node3D:
	var n := Node3D.new()
	var stem := Color("8fb56a") if c == GOLD else Color("7fbf4f")
	var grain := Color("f0b43a") if c == GOLD else Color("a6dc6a")
	for i in 5:
		var a := i * TAU / 5.0 + randf() * 0.4
		var p := Vector3(cos(a) * 0.16, 0, sin(a) * 0.16)
		wheat_ear(n, p, Vector3(randf_range(-8, 8), randf() * 180.0, randf_range(-8, 8)), grain, stem, i % 2 == 0)
	gloss(n)
	return n



## Optimisation : fusionne tous les petits morceaux de décor immobiles en quelques gros maillages
## (un par matériau et par carré de 16 m). Des milliers d'appels de dessin deviennent quelques centaines.
## Les sous-arbres nommés dans `skip` (camion, barnum...) et les nœuds avec un script restent intacts.
static func bake_static(root: Node3D, skip: Array = ["Truck", "Barnum"], chunk: float = 16.0) -> int:
	var groups := {}
	var mats := {}
	var victims: Array[MeshInstance3D] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for c in node.get_children():
			if c.name in skip or c.get_script() != null:
				continue
			if c is Node3D and not (c as Node3D).visible:
				continue
			stack.append(c)
			var mi := c as MeshInstance3D
			if mi == null or mi.mesh == null or mi.mesh.get_surface_count() != 1:
				continue
			var mat: Material = mi.material_override
			if mat == null:
				mat = mi.mesh.surface_get_material(0)
			var xf := _rel_xf(mi, root)
			var plain := mat != null and _plain.has(mat.get_instance_id())
			var col: Variant = null
			if plain:
				var sm := mat as StandardMaterial3D
				col = sm.albedo_color
				mat = _vc_mat(sm.roughness)
			var key := "%d_%d_%d_%d" % [mat.get_instance_id() if mat else 0, int(floor(xf.origin.x / chunk)), int(floor(xf.origin.z / chunk)), int(mi.cast_shadow)]
			if not groups.has(key):
				groups[key] = []
				mats[key] = [mat, mi.cast_shadow]
			groups[key].append([mi.mesh, xf, col])
			victims.append(mi)
	for key in groups:
		var out := MeshInstance3D.new()
		out.mesh = _merge(groups[key])
		out.material_override = mats[key][0]
		out.cast_shadow = mats[key][1]
		root.add_child(out)
	for mi in victims:
		mi.get_parent().remove_child(mi)
		mi.queue_free()
	return victims.size()



## Fusionne les petits morceaux anonymes de chaque pivot (corps, tête...) sans casser les animations :
## chaque pivot garde ses enfants nommés, seuls ses morceaux de décor sont regroupés.
static func merge_parts(root: Node3D) -> void:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		var groups := {}
		var info := {}
		var victims: Array[MeshInstance3D] = []
		for c in node.get_children():
			if c.get_script() != null and c != root:
				continue
			var mi := c as MeshInstance3D
			if mi == null or not String(mi.name).begins_with("@") or mi.get_child_count() > 0 or not mi.visible \
					or mi.mesh == null or mi.mesh.get_surface_count() != 1:
				if c is Node3D:
					stack.append(c)
				continue
			var mat: Material = mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
			var col: Variant = null
			if mat != null and _plain.has(mat.get_instance_id()):
				col = (mat as StandardMaterial3D).albedo_color
				mat = _vc_mat((mat as StandardMaterial3D).roughness)
			var key := "%d_%d" % [mat.get_instance_id() if mat else 0, int(mi.cast_shadow)]
			if not groups.has(key):
				groups[key] = []
				info[key] = [mat, mi.cast_shadow]
			groups[key].append([mi.mesh, mi.transform, col])
			victims.append(mi)
		if victims.size() < 2:
			continue
		for key in groups:
			var out := MeshInstance3D.new()
			out.mesh = _merge(groups[key])
			out.material_override = info[key][0]
			out.cast_shadow = info[key][1]
			node.add_child(out)
		for mi in victims:
			node.remove_child(mi)
			mi.queue_free()


## Fusionne des morceaux [mesh, transform, couleur|null] en un seul mesh (couleurs de sommets si fournies).
static func _merge(entries: Array) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var with_col := entries[0][2] != null
	for e in entries:
		var mesh: Mesh = e[0]
		var xf: Transform3D = e[1]
		var a := mesh.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n = a[Mesh.ARRAY_NORMAL]
		var uv = a[Mesh.ARRAY_TEX_UV]
		var ii = a[Mesh.ARRAY_INDEX]
		var base := verts.size()
		var nb := xf.basis.inverse().transposed()
		for k in v.size():
			verts.append(xf * v[k])
			norms.append((nb * (n[k] as Vector3)).normalized() if n != null and k < n.size() else Vector3.UP)
			uvs.append(uv[k] if uv != null and k < uv.size() else Vector2.ZERO)
		if with_col:
			var c: Color = e[2]
			for k in v.size():
				cols.append(c)
		if ii != null and (ii as PackedInt32Array).size() > 0:
			var flip := xf.basis.determinant() < 0.0
			var pi: PackedInt32Array = ii
			for k in range(0, pi.size(), 3):
				if flip:
					idx.append(base + pi[k]); idx.append(base + pi[k + 2]); idx.append(base + pi[k + 1])
				else:
					idx.append(base + pi[k]); idx.append(base + pi[k + 1]); idx.append(base + pi[k + 2])
		else:
			for k in v.size():
				idx.append(base + k)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	if with_col:
		arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am


static func _rel_xf(node: Node3D, root: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != root and n != null:
		xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf


static var _baked := {}


## Modèle fusionné et mis en cache : construit une fois (builder), puis chaque copie partage les maillages.
static func baked(key: String, builder: Callable) -> Node3D:
	if not _baked.has(key):
		var src: Node3D = builder.call()
		bake_static(src, [], 1000.0)
		var parts: Array = []
		for c in src.get_children():
			var mi := c as MeshInstance3D
			if mi != null and not mi.is_queued_for_deletion():
				parts.append([mi.mesh, mi.material_override, mi.transform])
		_baked[key] = parts
		src.queue_free()
	var n := Node3D.new()
	for p in _baked[key]:
		var mi := MeshInstance3D.new()
		mi.mesh = p[0]
		mi.material_override = p[1]
		mi.transform = p[2]
		# Petites plantes : pas d'ombre (gros gain sur téléphone)
		if not ":item:" in key:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	return n
