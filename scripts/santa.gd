class_name Santa
extends RefCounted
## Père Noël du jeu (création maison) : petit, rond et souriant, avec sa grosse barbe, son sac et son bâton.
## Regarde vers +z, environ 1,95 m de haut avant mise à l'échelle.

const RED := Color("d42a2e")
const RED_DARK := Color("b51f26")
const FUR := Color("fff6e6")
const SKIN := Color("f6b98c")
const BOOT := Color("6b3f26")
const WOOD := Color("9a5a2c")


static func _b(p: Node3D, r: float, c: Color, at: Vector3, scl: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 20 if r > 0.12 else 10
	s.rings = 12 if r > 0.12 else 6
	m.mesh = s
	m.material_override = Models.mat(c)
	m.position = at
	m.scale = scl
	m.rotation_degrees = rot
	p.add_child(m)
	return m


static func _ring(p: Node3D, r: float, thick: float, c: Color, at: Vector3, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> void:
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = r - thick
	t.outer_radius = r + thick
	t.rings = 24
	t.ring_segments = 10
	m.mesh = t
	m.material_override = Models.mat(c)
	m.position = at
	m.rotation_degrees = rot
	m.scale = scl
	p.add_child(m)


## Tube souple le long d'une courbe (4 points), qui passe du rayon r0 au rayon r1.
static func _tube(p: Node3D, pts: Array, r0: float, r1: float, c: Color, n: int = 7) -> void:
	var prev: Vector3 = pts[0]
	for i in n + 1:
		var k := float(i) / n
		var at: Vector3 = (pts[0] as Vector3).bezier_interpolate(pts[1], pts[2], pts[3], k)
		var r := lerpf(r0, r1, k)
		_b(p, r, c, at)
		if i > 0:
			var d := at - prev
			var m := Models.cyl(p, lerpf(r0, r1, (i - 1.0) / n), d.length(), c, (at + prev) * 0.5, Vector3.ZERO, r, 18)
			m.quaternion = Quaternion(Vector3.UP, d.normalized())
		prev = at


## Le bonnet, le même pour lui et pour le chef : tissu lisse d'une seule pièce, pointe qui retombe
## sur le côté jusqu'au bord, gros bord blanc et pompon. c = centre du bord, r = rayon de la tête.
static func hat(p: Node3D, c: Vector3, r: float) -> void:
	var red := Color("ea3a44")
	var white := Color("ffffff")
	var pts := [Vector3.ZERO, Vector3(0.12, 1.75, 0), Vector3(-1.15, 1.95, 0.05), Vector3(-1.22, 0.12, 0.3)]
	var radii := [0.98, 0.95, 0.88, 0.78, 0.66, 0.54, 0.44, 0.37, 0.31, 0.26, 0.21]
	var rings := 30
	var seg := 28
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for i in rings + 1:
		var k := float(i) / rings
		var at: Vector3 = (pts[0] as Vector3).bezier_interpolate(pts[1], pts[2], pts[3], k)
		var tan: Vector3 = (pts[0] as Vector3).bezier_derivative(pts[1], pts[2], pts[3], k).normalized()
		if i == 0:
			tan = Vector3.UP
		var side := tan.cross(Vector3.BACK).normalized()     # vers l'extérieur du pli
		var front := side.cross(tan).normalized()
		var f := k * (radii.size() - 1)
		var lo := mini(int(f), radii.size() - 2)
		var rad: float = lerpf(radii[lo], radii[lo + 1], f - lo)
		for q in seg:
			var a := q * TAU / seg
			# quelques plis doux sur le devant, là où le tissu se courbe
			var fold := 1.0 - 0.035 * sin(k * 48.0 + a * 1.5) * maxf(0.0, sin(a)) * smoothstep(0.12, 0.3, k) * (1.0 - smoothstep(0.45, 0.65, k))
			st.add_vertex((at + (side * cos(a) + front * sin(a)) * rad * fold) * r)
	for i in rings:
		for q in seg:
			var a0 := i * seg + q
			var a1 := i * seg + (q + 1) % seg
			for v: int in [a0, a1, a0 + seg, a1, a1 + seg, a0 + seg]:
				st.add_index(v)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = Models.mat(red)
	m.position = c
	p.add_child(m)
	_b(p, r * 0.36, white, c + Vector3(-1.24, -0.08, 0.34) * r)
	_ring(p, r * 0.99, r * 0.18, white, c, Vector3.ZERO, Vector3(1, 1.7, 1))


static func build() -> Node3D:
	var n := Node3D.new()
	# Bottes et jambes
	for s: float in [-1.0, 1.0]:
		_b(n, 0.17, BOOT, Vector3(s * 0.2, 0.11, 0.06), Vector3(1.0, 0.72, 1.35))
		Models.cyl(n, 0.145, 0.16, BOOT, Vector3(s * 0.2, 0.2, 0), Vector3.ZERO, -1.0, 16)
		_ring(n, 0.135, 0.035, BOOT.darkened(0.15), Vector3(s * 0.2, 0.28, 0))
		Models.cyl(n, 0.17, 0.2, RED_DARK, Vector3(s * 0.19, 0.38, 0), Vector3.ZERO, 0.19, 16)
	# Manteau
	_b(n, 0.45, RED, Vector3(0, 0.72, 0), Vector3(1.0, 0.92, 0.9))
	Models.cyl(n, 0.47, 0.2, RED, Vector3(0, 0.54, 0), Vector3.ZERO, 0.45, 24)
	_ring(n, 0.43, 0.06, FUR, Vector3(0, 0.45, 0), Vector3.ZERO, Vector3(1.03, 1, 0.98))
	for i in 5:
		_b(n, 0.075, FUR, Vector3(0, 0.5 + i * 0.09, 0.45 - absf(i - 1.6) * 0.014), Vector3(1, 1, 0.6))
	# Bras : un sac dans une main, un bâton dans l'autre
	for s: float in [-1.0, 1.0]:
		var hand := Vector3(s * 0.66, 0.66, 0.2)
		_tube(n, [Vector3(s * 0.32, 0.92, 0), Vector3(s * 0.5, 0.92, 0.02), Vector3(s * 0.6, 0.82, 0.08), Vector3(s * 0.63, 0.74, 0.15)], 0.15, 0.13, RED, 4)
		_b(n, 0.145, FUR, hand + Vector3(-s * 0.02, 0.05, -0.02), Vector3(1.05, 0.55, 1.05), Vector3(20, 0, s * 18))
		_b(n, 0.125, RED_DARK, hand + Vector3(0, -0.06, 0.03))
		_b(n, 0.05, RED_DARK, hand + Vector3(-s * 0.1, -0.03, 0.09))
	_b(n, 0.25, RED, Vector3(-0.72, 0.27, 0.24), Vector3(1, 0.98, 0.95))
	Models.cyl(n, 0.15, 0.16, RED, Vector3(-0.7, 0.49, 0.23), Vector3.ZERO, 0.06, 14)
	_ring(n, 0.065, 0.022, Color("f2c14a"), Vector3(-0.69, 0.55, 0.23))
	for k in 5:
		var a := k * TAU / 5.0
		_b(n, 0.06, RED, Vector3(-0.68 + cos(a) * 0.05, 0.68, 0.24 + sin(a) * 0.05), Vector3(1, 1.3, 1))
	var st := Vector3(0.7, 0, 0.27)
	Models.cyl(n, 0.035, 1.45, WOOD, st + Vector3(0, 0.725, 0), Vector3.ZERO, -1.0, 10)
	_tube(n, [st + Vector3(0, 1.45, 0), st + Vector3(0, 1.75, 0), st + Vector3(0.27, 1.75, 0), st + Vector3(0.25, 1.5, 0)], 0.035, 0.035, WOOD, 8)
	# Tête
	var h := Vector3(0, 1.36, 0)
	_b(n, 0.42, SKIN, h, Vector3(1.05, 0.94, 0.97))
	for s: float in [-1.0, 1.0]:
		_b(n, 0.09, SKIN.darkened(0.04), h + Vector3(s * 0.45, 0.0, 0.0), Vector3(0.7, 1.1, 0.9))
		_b(n, 0.075, Color("f29a80"), h + Vector3(s * 0.25, -0.05, 0.325), Vector3(1, 0.75, 0.35), Vector3(0, s * 38, 0))
		# Yeux fermés qui rient (petits arcs) et sourcils
		for k in 15:
			var u := k / 14.0 * PI
			var ex := s * 0.165 + cos(u) * 0.065
			var ey := 0.055 + sin(u) * 0.05
			_b(n, 0.0165, Color("4a2a1c"), h + Vector3(ex, ey, sqrt(maxf(0.0, 0.1665 - ex * ex - ey * ey)) * 0.99))
		_b(n, 0.075, FUR, h + Vector3(s * 0.18, 0.185, 0.35), Vector3(1.35, 0.5, 0.6), Vector3(0, s * 20, -s * 16))
	# Barbe en boules, bouche, moustache, nez
	for q in [[0.0, -0.36, 0.2, 0.27], [0.17, -0.31, 0.2, 0.2], [0.3, -0.19, 0.16, 0.17], [0.39, -0.05, 0.08, 0.12], [0.11, -0.49, 0.24, 0.15], [0.0, -0.55, 0.26, 0.13], [0.24, -0.42, 0.16, 0.15]]:
		for s: float in ([-1.0, 1.0] if q[0] > 0.0 else [1.0]):
			_b(n, q[3], FUR, h + Vector3(s * q[0], q[1], q[2]))
	_b(n, 0.08, Color("8a2a26"), h + Vector3(0, -0.185, 0.435), Vector3(1.15, 0.85, 0.5))
	_b(n, 0.045, Color("ef7f78"), h + Vector3(0, -0.215, 0.462), Vector3(1.1, 0.6, 0.5))
	for s: float in [-1.0, 1.0]:
		_b(n, 0.105, FUR, h + Vector3(s * 0.105, -0.105, 0.42), Vector3(1.3, 0.62, 0.7), Vector3(0, s * 14, -s * 14))
	_b(n, 0.075, Color("ee9a72"), h + Vector3(0, -0.025, 0.45))
	hat(n, h + Vector3(0, 0.22, 0), 0.41)
	Models.gloss(n)
	return n
