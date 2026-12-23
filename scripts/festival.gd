class_name Festival
extends RefCounted
## Fin de campagne (chapitre 7) : terrasse où les clients mangent debout, guirlandes lumineuses
## (pourboires). Même style jouet que le reste du décor.

## La terrasse est en bas à droite de la carte, sous le lac (même place dans tous les mondes).
## Le décor est dessiné autour de (-2.7, 3.1) puis décalé de OFFSET.
const OFFSET := Vector3(27.2, 0, 11.5)
const CENTER := Vector3(24.5, 0, 14.6)
## Tables hautes de la terrasse.
const TABLES := [Vector3(23.1, 0, 12.8), Vector3(25.9, 0, 13.1), Vector3(23.3, 0, 16.2), Vector3(26.0, 0, 16.3)]
## Une couleur de parasol par table (la première suit la couleur du monde).
const PARASOLS := [Color("ffd23f"), Color("3a9ad9"), Color("5cb85c"), Color("ff7b9c")]
## Trajet des clients qui vont manger : devant le camion, la route, puis le long du lac (côté ouest).
const DINE_WAY := Vector3(-5.5, 0, -7.6)
const DINE_GATE := Vector3(20.9, 0, 14.6)
const PATH_IN := [Vector3(4.0, 0, -8.6), Vector3(12.5, 0, -8.4), Vector3(13.6, 0, -4.0), Vector3(13.6, 0, 8.0), Vector3(19.0, 0, 11.2)]
const PATH_OUT := [Vector3(19.0, 0, 11.2), Vector3(13.6, 0, 8.0), Vector3(13.6, 0, -4.0), Vector3(16.0, 0, -8.4)]
const BONUS_TERRACE := 1.2      # prix des ventes


static func accent() -> Color:
	match Game.world:
		"beach":
			return Color("2fc4c0")
		"desert":
			return Color("ff8a2a")
		"arctic":
			return Color("5ab0e8")
		"japan":
			return Color("e0405a")
		"city":
			return Color("2f9a5a")
	return Models.RED


## Places où un client mange (2 par table).
static func dine_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for t in TABLES:
		out.append(t + Vector3(-0.55, 0, 0.15))
		out.append(t + Vector3(0.55, 0, -0.1))
	return out


static func build_terrace(root: Node3D, obstacles: Array[Rect2]) -> Node3D:
	var n := Node3D.new()
	n.name = "Terrace"
	n.position = OFFSET
	root.add_child(n)
	# Plancher en bois
	Models.box(n, Vector3(6.0, 0.06, 6.4), Color("c89a64"), Vector3(-2.7, 0.03, 3.1))
	for i in 10:
		Models.box(n, Vector3(6.0, 0.065, 0.03), Color("a87a48"), Vector3(-2.7, 0.035, 0.2 + i * 0.6))
	var acc := accent()
	var ti := 0
	for t in TABLES:
		var pc: Color = acc if ti == 0 else PARASOLS[ti % PARASOLS.size()]
		if ti > 0 and pc.is_equal_approx(acc):
			pc = PARASOLS[0]
		ti += 1
		var tb := Node3D.new()
		tb.position = t - OFFSET
		n.add_child(tb)
		Models.cyl(tb, 0.05, 1.05, Color("5a4a3a"), Vector3(0, 0.52, 0))
		Models.cyl(tb, 0.28, 0.04, Color("5a4a3a"), Vector3(0, 0.02, 0))
		Models.cyl(tb, 0.48, 0.06, Color("f4ecdc"), Vector3(0, 1.07, 0), Vector3.ZERO, -1.0, 18)
		# Parasol
		Models.cyl(tb, 0.035, 1.5, Color("eeeeee"), Vector3(0, 1.8, 0))
		Models.cyl(tb, 0.95, 0.42, pc, Vector3(0, 2.5, 0), Vector3.ZERO, 0.06, 12)
		Models.cyl(tb, 0.97, 0.06, Color.WHITE, Vector3(0, 2.3, 0), Vector3.ZERO, -1.0, 12)
		Models.ball(tb, 0.07, Color.WHITE, Vector3(0, 2.74, 0))
		# Petit pot de fleurs sur la table
		Models.cyl(tb, 0.06, 0.1, Color("d07a4a"), Vector3(0.15, 1.15, 0.1))
		Models.ball(tb, 0.07, Color("ff7b9c"), Vector3(0.15, 1.24, 0.1))
		obstacles.append(Rect2(t.x - 0.3, t.z - 0.3, 0.6, 0.6))
	# Bacs de fleurs aux coins
	for p in [Vector3(-5.3, 0, 0.15), Vector3(-0.1, 0, 0.15), Vector3(-0.1, 0, 6.05), Vector3(-5.3, 0, 6.05)]:
		Models.box(n, Vector3(0.7, 0.4, 0.4), Models.WOOD, p + Vector3(0, 0.2, 0))
		for k in 3:
			Models.ball(n, 0.13, [Color("ffd23f"), Color("ff7b9c"), Color("b38cff")][k], p + Vector3(-0.2 + k * 0.2, 0.48, 0))
	Models.gloss(n)
	return n


## Guirlandes : poteaux autour de la clairière, ampoules colorées (une seule MultiMesh, léger pour le téléphone).
static func build_lights(root: Node3D) -> Node3D:
	var n := Node3D.new()
	n.name = "Lights"
	root.add_child(n)
	var poles := [Vector3(-8.0, 0, -9.6), Vector3(-7.8, 0, -3.4), Vector3(-0.8, 0, -2.6), Vector3(4.0, 0, -2.6), Vector3(9.2, 0, -3.8), Vector3(8.6, 0, -9.9)]
	var h := 3.1
	for p in poles:
		Models.cyl(n, 0.07, h, Color("6a5a4a"), p + Vector3(0, h / 2.0, 0))
		Models.ball(n, 0.1, Color("6a5a4a"), p + Vector3(0, h, 0))
	var bulbs: Array[Transform3D] = []
	var cols: Array[Color] = []
	var palette := [Color("ffd23f"), Color("ff6a5a"), Color("6ad0ff"), Color("8fff7a"), Color("ff9ae0")]
	for i in poles.size() - 1:
		var a: Vector3 = poles[i] + Vector3(0, h, 0)
		var b: Vector3 = poles[i + 1] + Vector3(0, h, 0)
		var steps := int(a.distance_to(b) / 0.45)
		var prev := a
		for k in range(1, steps + 1):
			var t := float(k) / steps
			var p := a.lerp(b, t) - Vector3(0, sin(t * PI) * 0.55, 0)
			# fil
			var mid := (prev + p) / 2.0
			var seg := Models.cyl(n, 0.012, prev.distance_to(p), Color("2a2a2a"), mid)
			seg.look_at_from_position(mid, p, Vector3.UP if abs((p - prev).normalized().y) < 0.99 else Vector3.RIGHT)
			seg.rotate_object_local(Vector3.RIGHT, PI / 2.0)
			prev = p
			if k < steps:
				bulbs.append(Transform3D(Basis(), p - Vector3(0, 0.1, 0)))
				cols.append(palette[(i * 7 + k) % palette.size()])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var sm := SphereMesh.new()
	sm.radius = 0.08
	sm.height = 0.18
	sm.radial_segments = 8
	sm.rings = 4
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	sm.material = m
	mm.mesh = sm
	mm.instance_count = bulbs.size()
	for i in bulbs.size():
		mm.set_instance_transform(i, bulbs[i])
		mm.set_instance_color(i, cols[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mmi)
	return n
