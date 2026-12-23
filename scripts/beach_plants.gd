class_name BeachPlants
extends RefCounted
## Plantes de la Plage sculptées point par point : bananier, fraisier, ananas, cacaoyer.
## Facettes nettes et couleurs vives, comme le reste du jeu. Chaque forme n'est calculée qu'une fois.

const LEAF_A := Color("3f9a30")
const LEAF_B := Color("5bb03a")
const LEAF_DARK := Color("2c7a2a")
const RIB := Color("a9cf58")
const YELLOW := Color("ffd21f")
const PINE := Color("f5a81c")
const BERRY := Color("ee2f3c")
const SEED := Color("ffdf7a")
const TIP := Color("5a351c")
const POD_RED := Color("a03a34")
const POD_ORANGE := Color("ea8630")

static var _meshes := {}


# --------------------------------------------------------------- outils

static func _tri(v: PackedVector3Array, n: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, out: Vector3) -> void:
	var nn := (b - a).cross(c - a)
	if nn.length_squared() < 1e-12:
		return
	nn = nn.normalized()
	if nn.dot(out) < 0.0:
		nn = -nn
		var s := b
		b = c
		c = s
	for p: Vector3 in [a, c, b]:
		v.append(p)
		n.append(nn)


static func _commit(v: PackedVector3Array, n: PackedVector3Array) -> ArrayMesh:
	var idx := PackedInt32Array()
	for i in v.size():
		idx.append(i)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Tube à facettes : une suite de [centre, rayon, axe], fermé aux deux bouts. ribs : un point sur deux rentre un peu.
static func _tube(rings: Array, seg: int, ribs: float = 0.0) -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var pts := []
	for r: Array in rings:
		var axis: Vector3 = (r[2] as Vector3).normalized()
		var side := axis.cross(Vector3.BACK).normalized()
		var front := side.cross(axis).normalized()
		var row := []
		for q in seg:
			var a := q * TAU / seg
			row.append((r[0] as Vector3) + (side * cos(a) + front * sin(a)) * float(r[1]) * (1.0 - (ribs if q % 2 == 1 else 0.0)))
		pts.append(row)
	for i in rings.size() - 1:
		var mid: Vector3 = ((rings[i][0] as Vector3) + (rings[i + 1][0] as Vector3)) * 0.5
		for q in seg:
			var a: Vector3 = pts[i][q]
			var b: Vector3 = pts[i][(q + 1) % seg]
			var c: Vector3 = pts[i + 1][(q + 1) % seg]
			var d: Vector3 = pts[i + 1][q]
			var out := (a + b + c + d) * 0.25 - mid
			_tri(v, n, a, b, c, out)
			_tri(v, n, a, c, d, out)
	for e: int in [0, rings.size() - 1]:
		var o: Vector3 = (rings[e][2] as Vector3) * (-1.0 if e == 0 else 1.0)
		for q in seg:
			_tri(v, n, rings[e][0], pts[e][q], pts[e][(q + 1) % seg], o)
	return _commit(v, n)


## Feuille en lame le long de X : elle part à l'angle a0 (degrés) et retombe jusqu'à a1.
## fold : pli en V ; cut : bords découpés ; pointy : plus large à la base (ananas) ; rib : seulement la nervure.
static func _blade(length: float, width: float, a0: float, a1: float, fold: float, cut: float, pointy: bool, rib: bool, nu: int) -> ArrayMesh:
	var key := "b%s" % [[length, width, a0, a1, fold, cut, pointy, rib, nu]]
	if _meshes.has(key):
		return _meshes[key]
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var rows := []
	var p := Vector3.ZERO
	for i in nu + 1:
		var u := float(i) / nu
		var ang := deg_to_rad(lerpf(a0, a1, u))
		if i > 0:
			p += Vector3(cos(ang), sin(ang), 0) * length / nu
		var up := Vector3(-sin(ang), cos(ang), 0)
		var w := width * (pow(1.0 - u, 0.75) if pointy else pow(sin(PI * clampf(u * 0.93 + 0.05, 0.0, 1.0)), 0.6))
		if cut > 0.0 and i % 2 == 0 and i > 0 and i < nu:
			w *= 1.0 - cut
		if rib:
			var h := width * 0.09 * (1.0 - u * 0.7)
			rows.append([p + up * 0.008 + Vector3(0, 0, -h), p + up * 0.012, p + up * 0.008 + Vector3(0, 0, h)])
		else:
			rows.append([p + up * w * fold + Vector3(0, 0, -w), p, p + up * w * fold + Vector3(0, 0, w)])
	for i in nu:
		for j in 2:
			var a: Vector3 = rows[i][j]
			var b: Vector3 = rows[i + 1][j]
			var c: Vector3 = rows[i + 1][j + 1]
			var d: Vector3 = rows[i][j + 1]
			var ang := deg_to_rad(lerpf(a0, a1, (i + 0.5) / nu))
			var out := Vector3(-sin(ang), cos(ang), 0)
			_tri(v, n, a, b, c, out)
			_tri(v, n, a, c, d, out)
			if not rib:
				_tri(v, n, a, b, c, -out)
				_tri(v, n, a, c, d, -out)
	_meshes[key] = _commit(v, n)
	return _meshes[key]


static func _put_blade(p: Node3D, at: Vector3, yaw: float, c: Color, args: Array, rib_c: Variant = null) -> void:
	var rot := Vector3(0, -rad_to_deg(yaw), 0)
	Models.add(p, _blade.callv(args.slice(0, 7) + [false, args[7]]), c, at, rot)
	if rib_c != null:
		Models.add(p, _blade.callv(args.slice(0, 7) + [true, args[7]]), rib_c, at, rot)


## Tout petit grain (peu de triangles : il y en a beaucoup).
static func _dot(p: Node3D, r: float, c: Color, at: Vector3) -> void:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 5
	m.rings = 2
	Models.add(p, m, c, at)


# --------------------------------------------------------------- fruits

## Banane à facettes, courbée, bouts bruns. Elle part de l'origine vers +X et remonte.
static func banana(p: Node3D, at: Vector3, rot: Vector3, s: float, c: Color = YELLOW) -> void:
	var holder := Node3D.new()
	holder.position = at
	holder.rotation_degrees = rot
	holder.scale = Vector3.ONE * s
	p.add_child(holder)
	if not _meshes.has("banana"):
		var radii := [0.018, 0.024, 0.05, 0.06, 0.06, 0.052, 0.034, 0.018]
		var rings := []
		var q := Vector3.ZERO
		for i in radii.size():
			var ang := deg_to_rad(lerpf(-50.0, 62.0, i / 7.0))
			var dir := Vector3(cos(ang), sin(ang), 0)
			if i > 0:
				q += dir * 0.062
			rings.append([q, radii[i], dir])
		_meshes["banana"] = _tube(rings, 6)
		_meshes["banana_a"] = _tube([[Vector3(-0.022, 0.026, 0), 0.022, rings[0][2]], [rings[0][0], 0.02, rings[0][2]]], 6)
		_meshes["banana_b"] = _tube([[q, 0.02, rings[7][2]], [q + (rings[7][2] as Vector3) * 0.022, 0.014, rings[7][2]]], 6)
	Models.add(holder, _meshes["banana"], c)
	Models.add(holder, _meshes["banana_a"], TIP)
	Models.add(holder, _meshes["banana_b"], TIP)


## Cabosse de cacao : ovale pointue, bien côtelée, accrochée par le haut (elle pend vers le bas).
static func pod(p: Node3D, at: Vector3, rot: Vector3, s: float, c: Color) -> void:
	if not _meshes.has("pod"):
		var prof := [[0.0, 0.028], [-0.03, 0.062], [-0.09, 0.098], [-0.17, 0.112], [-0.25, 0.098], [-0.32, 0.062], [-0.365, 0.024], [-0.39, 0.004]]
		var rings := []
		for k: Array in prof:
			rings.append([Vector3(0, k[0], 0), k[1], Vector3.DOWN])
		_meshes["pod"] = _tube(rings, 16, 0.17)
	var m := Models.add(p, _meshes["pod"], c, at, rot)
	m.scale = Vector3.ONE * s
	var up := Basis.from_euler(rot * PI / 180.0) * Vector3(0, 0.035 * s, 0)
	Models.cyl(p, 0.018 * s, 0.09 * s, TIP, at + up, rot, -1.0, 6)


## Fraise : cœur arrondi, graines dorées, collerette de petites feuilles.
static func strawberry(p: Node3D, at: Vector3, rot: Vector3, s: float) -> void:
	var h := Node3D.new()
	h.position = at
	h.rotation_degrees = rot
	h.scale = Vector3.ONE * s
	p.add_child(h)
	var prof := [[0.105, 0.05], [0.085, 0.1], [0.04, 0.125], [-0.02, 0.112], [-0.08, 0.078], [-0.125, 0.036], [-0.14, 0.006]]
	if not _meshes.has("berry"):
		var rings := []
		for k: Array in prof:
			rings.append([Vector3(0, k[0], 0), k[1], Vector3.DOWN])
		_meshes["berry"] = _tube(rings, 12)
	Models.add(h, _meshes["berry"], BERRY)
	for row: Array in [[0.055, 0.118, 6, 0.0], [0.0, 0.116, 6, 0.5], [-0.055, 0.092, 5, 0.0]]:
		for i in int(row[2]):
			var a: float = (i + float(row[3])) * TAU / float(row[2])
			_dot(h, 0.011, SEED, Vector3(cos(a) * row[1], row[0], sin(a) * row[1]))
	for i in 6:
		_put_blade(h, Vector3(0, 0.105, 0), i * TAU / 6.0, LEAF_B if i % 2 == 0 else LEAF_A, [0.13, 0.034, 15.0, -45.0, 0.2, 0.0, false, 3])
	Models.cyl(h, 0.012, 0.06, LEAF_B, Vector3(0, 0.135, 0), Vector3.ZERO, -1.0, 5)


## Ananas : écailles en losange qui ressortent, et couronne de feuilles pointues.
static func pineapple(p: Node3D, at: Vector3, s: float) -> void:
	var h := Node3D.new()
	h.position = at
	h.scale = Vector3.ONE * s
	p.add_child(h)
	if not _meshes.has("pine"):
		const COLS := 10
		const ROWS := 9
		var grid := []
		for i in ROWS + 1:
			var k := float(i) / ROWS
			var r := 0.165 * pow(maxf(sin(PI * lerpf(0.13, 0.86, k)), 0.0), 0.5)
			var row := []
			for q in COLS:
				var a := (q + 0.5 * (i % 2)) * TAU / COLS
				row.append(Vector3(cos(a) * r, k * 0.42, sin(a) * r))
			grid.append(row)
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		for i in range(0, ROWS + 1):
			for q in COLS:
				var l: Vector3 = grid[i][q]
				var rr: Vector3 = grid[i][(q + 1) % COLS]
				var o := q if i % 2 == 0 else (q + 1) % COLS
				var mid := (l + rr) * 0.5
				var out := Vector3(mid.x, 0, mid.z).normalized()
				var top: Vector3 = grid[i + 1][o] if i < ROWS else Vector3(0, 0.43, 0)
				var bot: Vector3 = grid[i - 1][o] if i > 0 else Vector3(0, -0.01, 0)
				var c := (top + bot) * 0.5 + out * 0.022 if i > 0 and i < ROWS else mid
				var o2 := out + Vector3(0, 0.6 if i == ROWS else (-0.6 if i == 0 else 0.0), 0)
				for t: Array in [[l, top], [top, rr], [rr, bot], [bot, l]]:
					_tri(v, n, c, t[0], t[1], o2)
		_meshes["pine"] = _commit(v, n)
	Models.add(h, _meshes["pine"], PINE)
	for ring: Array in [[7, 0.2, 38.0, 5.0, 0.0], [6, 0.25, 62.0, 30.0, 0.4], [4, 0.27, 84.0, 66.0, 0.1]]:
		for i in int(ring[0]):
			var a: float = i * TAU / float(ring[0]) + float(ring[4])
			_put_blade(h, Vector3(cos(a) * 0.025, 0.41, sin(a) * 0.025), a, LEAF_A if i % 2 == 0 else LEAF_DARK, [ring[1], 0.036, ring[2], ring[3], 0.35, 0.0, true, 4])


# --------------------------------------------------------------- plantes

## Bananier : tronc brun écaillé, grandes feuilles découpées à nervure claire, régime de bananes devant.
static func banana_tree(n: Node3D, ripe: bool) -> void:
	var cols := [Color("8a5a34"), Color("a2703c"), Color("b9924a"), Color("a9b04e"), Color("8fbf4c")]
	for i in 5:
		Models.cyl(n, 0.115 - i * 0.013, 0.15, cols[i], Vector3(0, 0.12 + i * 0.12, 0), Vector3.ZERO, 0.125 - i * 0.013, 8)
	for i in 6:
		_put_blade(n, Vector3(0, 0.68, 0), i * TAU / 6.0, LEAF_A if i % 2 == 0 else LEAF_DARK, [0.66, 0.125, 38.0, -50.0, 0.28, 0.2, false, 10], RIB)
	for i in 5:
		_put_blade(n, Vector3(0, 0.72, 0), i * TAU / 5.0 + 0.9, LEAF_B, [0.5, 0.1, 68.0, -12.0, 0.3, 0.18, false, 8], RIB)
	# Le régime pend devant, bien visible depuis la caméra
	var stem := Vector3(0.0, 0.56, 0.3)
	Models.cyl(n, 0.02, 0.34, Color("8fae3c"), Vector3(0, 0.66, 0.16), Vector3(68, 0, 0), -1.0, 6)
	Models.cyl(n, 0.022, 0.34, Color("8fae3c"), stem + Vector3(0, -0.12, 0), Vector3.ZERO, -1.0, 6)
	if ripe:
		for tier in 2:
			for i in 6:
				var a := i * 60.0 + tier * 30.0
				banana(n, stem + Vector3(0, -0.02 - tier * 0.13, 0), Vector3(0, a, 0), 0.62 - tier * 0.06, YELLOW if (i + tier) % 2 == 0 else Color("ffc814"))
	Models.ball(n, 0.05, Color("9a4a86"), stem + Vector3(0, -0.33, 0), Vector3(0.9, 1.5, 0.9))


## Fraisier : touffe basse de petites feuilles par trois, fleurs blanches, fraises qui débordent autour.
static func strawberry_plant(n: Node3D, ripe: bool) -> void:
	for i in 11:
		var a := i * 2.4
		var r := 0.07 + 0.2 * sqrt(i / 11.0)
		var y := 0.36 - r * 0.55
		var c := Vector3(cos(a) * r, y, sin(a) * r)
		Models.cyl(n, 0.009, y, Color("7fbf4a"), c * Vector3(0.6, 0.5, 0.6), Vector3.ZERO, -1.0, 4)
		for k in 3:
			_put_blade(n, c, a + (k - 1) * 1.25, [LEAF_A, LEAF_B, LEAF_DARK][(i + k) % 3], [0.15, 0.06, 26.0, -30.0, 0.25, 0.14, false, 6], RIB if k == 1 else null)
	for i in 4:     # cœur de la touffe
		_put_blade(n, Vector3(0, 0.35, 0), i * TAU / 4.0 + 0.5, LEAF_B if i % 2 == 0 else LEAF_A, [0.17, 0.07, 30.0, -20.0, 0.25, 0.14, false, 6], RIB)
	for i in 3:
		var a := i * TAU / 3.0 + 0.2
		var f := Vector3(cos(a) * 0.15, 0.4, sin(a) * 0.15)
		for q in 5:
			var b := q * TAU / 5.0
			_dot(n, 0.024, Color.WHITE, f + Vector3(cos(b) * 0.032, 0, sin(b) * 0.032))
		_dot(n, 0.02, Color("ffd23f"), f + Vector3(0, 0.014, 0))
	for i in 5:
		var a := i * TAU / 5.0 + 0.3
		var at := Vector3(cos(a) * 0.36, 0.25, sin(a) * 0.36)
		if ripe:
			strawberry(n, at, Vector3(sin(a) * -28.0, 0, cos(a) * 28.0), 0.7)
		else:
			_dot(n, 0.045, Color("cfe58a"), at + Vector3(0, 0.02, 0))


## Pied d'ananas : rosette de longues feuilles pointues, le fruit debout au milieu.
static func pineapple_plant(n: Node3D, ripe: bool) -> void:
	for i in 10:
		_put_blade(n, Vector3(0, 0.08, 0), i * TAU / 10.0, LEAF_A if i % 2 == 0 else LEAF_DARK, [0.56, 0.05, 48.0, -14.0, 0.4, 0.0, true, 7])
	for i in 8:
		_put_blade(n, Vector3(0, 0.1, 0), i * TAU / 8.0 + 0.3, LEAF_B if i % 2 == 0 else LEAF_A, [0.42, 0.045, 68.0, 24.0, 0.4, 0.0, true, 6])
	if ripe:
		Models.cyl(n, 0.045, 0.2, Color("8fae3c"), Vector3(0, 0.15, 0), Vector3.ZERO, -1.0, 7)
		pineapple(n, Vector3(0, 0.23, 0), 1.0)
	else:
		for i in 5:
			_put_blade(n, Vector3(0, 0.14, 0), i * TAU / 5.0, LEAF_B, [0.34, 0.04, 84.0, 62.0, 0.4, 0.0, true, 5])


## Petit cacaoyer : tronc court, feuilles retombantes, vraies cabosses rouges et orange qui pendent.
static func cacao_small(n: Node3D) -> void:
	Models.cyl(n, 0.055, 0.5, Color("7d5534"), Vector3(0, 0.25, 0), Vector3.ZERO, 0.04, 7)
	_cacao_leaves(n, 0.5, 1.0)
	for i in 4:
		var a := i * TAU / 4.0 + 0.4
		pod(n, Vector3(cos(a) * 0.2, 0.44, sin(a) * 0.2), Vector3(-sin(a) * 24.0, 0, cos(a) * 24.0), 0.8, POD_RED if i % 2 == 0 else POD_ORANGE)


## Grand cacaoyer (3 tapes) : les cabosses poussent sur le tronc et pendent sous les feuilles.
static func cacao_big(n: Node3D, s: float) -> void:
	Models.cyl(n, 0.13 * s, 1.15 * s, Color("7d5534"), Vector3(0, 0.57 * s, 0), Vector3.ZERO, 0.08 * s, 8)
	for i in 3:
		var a := i * TAU / 3.0 + 0.5
		Models.cyl(n, 0.045 * s, 0.5 * s, Color("8a6038"), Vector3(cos(a) * 0.16, 1.1, sin(a) * 0.16) * s, Vector3(sin(a) * 40.0, 0, -cos(a) * 40.0), -1.0, 6)
	_cacao_leaves(n, 1.2 * s, 2.0 * s)
	for i in 6:
		var a := i * TAU / 6.0 + 0.2
		var r := 0.42 if i % 2 == 0 else 0.17
		var y := 1.1 if i % 2 == 0 else 0.72
		pod(n, Vector3(cos(a) * r, y, sin(a) * r) * s, Vector3(-sin(a) * 14.0, 0, cos(a) * 14.0), 1.15 * s, POD_RED if i % 3 != 1 else POD_ORANGE)


static func _cacao_leaves(n: Node3D, y: float, s: float) -> void:
	for ring: Array in [[8, 0.36, 22.0, -48.0, 0.0], [7, 0.32, 50.0, -22.0, 0.35], [4, 0.24, 76.0, 20.0, 0.1]]:
		for i in int(ring[0]):
			var a: float = i * TAU / float(ring[0]) + float(ring[4])
			var c: Color = [LEAF_DARK, LEAF_A, LEAF_B][i % 3]
			if int(ring[0]) == 4 and i == 1:
				c = Color("c9824a")     # jeune feuille cuivrée, comme sur un vrai cacaoyer
			_put_blade(n, Vector3(0, y, 0), a, c, [ring[1] * s, 0.085 * s, ring[2], ring[3], 0.25, 0.0, false, 6], RIB.darkened(0.12))
