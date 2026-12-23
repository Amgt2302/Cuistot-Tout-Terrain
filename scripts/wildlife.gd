class_name Wildlife
extends Node3D
## Petits animaux de décor (rien à faire avec eux, ils rendent la carte vivante) :
## oiseaux qui picorent et s'envolent quand le chef passe, canards sur le lac, un lapin qui sort
## de la forêt de temps en temps (un crabe à la plage), mouettes ou vautour qui tournent dans le ciel,
## pingouin qui glisse sur le ventre, carpes dans la mare, petite fumée au-dessus du camion.
## Mode économie (vieux téléphones) : tout disparaît et ne coûte plus rien.

const FLEE_DIST := 3.4

var main: Node
var birds: Array = []      # {node, wings, home, state, t, vel}
var ducks: Array = []      # [node, phase, speed, rx, rz]
var circlers: Array = []   # [node, wings, center, radius, height, phase, speed]
var hopper: Node3D         # lapin (ou crabe)
var hop_t := 12.0
var hop_from := Vector3.ZERO
var hop_to := Vector3.ZERO
var hop_state := 0         # 0 caché, 1 sort, 2 assis, 3 rentre
var hop_k := 0.0
var slider: Node3D         # pingouin qui glisse
var slide_t := 0.0
var kois: Array = []
var puffs: Array = []      # [node, mat, age]
var puff_t := 0.0
var check_t := 0.0


func _ready() -> void:
	_make_birds()
	if not WorldSkin.arctic():
		for i in 3:
			var d := _duck()
			add_child(d)
			ducks.append([d, i * TAU / 3.0 + randf() * 0.5, randf_range(0.08, 0.13) * (1.0 if i % 2 == 0 else -1.0), randf_range(0.45, 0.62), randf_range(0.45, 0.62)])
	if WorldSkin.desert():
		var v := _bird(Color("3a2a2a"), Color("2a1a1a"), 2.4)
		Models.ball(v, 0.09, Color("e8a8a0"), Vector3(0, 0.06, 0.22))
		add_child(v)
		circlers.append([v, v.get_meta("wings"), Vector3(0, 0, -2), 9.0, 10.0, 0.0, 0.18])
	hopper = Beach.crab() if WorldSkin.beach() else _rabbit()
	hopper.visible = false
	add_child(hopper)
	if WorldSkin.arctic():
		slider = Arctic.penguin()
		slider.rotation.x = -1.2
		add_child(slider)
	if WorldSkin.japan():
		for i in 3:
			var k := Node3D.new()
			var c: Color = [Color("ff7a2a"), Color("f4f1ea"), Color("ffb03a")][i]
			Models.ball(k, 0.12, c, Vector3.ZERO, Vector3(0.6, 0.35, 1.4))
			Models.prism(k, Vector3(0.18, 0.02, 0.12), c, Vector3(0, 0, -0.2), Vector3(90, 0, 0))
			if i == 1:
				Models.ball(k, 0.05, Color("e0302a"), Vector3(0, 0.03, 0.05), Vector3(1, 0.5, 1))
			add_child(k)
			kois.append([k, i * TAU / 3.0])
	for i in 5:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.92, 0.92, 0.92, 0.0)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var b := Models.ball(self, 0.22, Color.WHITE)
		b.material_override = m
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.visible = false
		puffs.append([b, m, -1.0])
	_apply()


func _apply() -> void:
	var on := not Game.low_quality()
	visible = on
	DecorPlus.set_sway(on)


# ---------------------------------------------------------------- modèles

func _bird(body: Color, wing: Color, s: float = 1.0) -> Node3D:
	var n := Node3D.new()
	Models.ball(n, 0.1 * s, body, Vector3.ZERO, Vector3(0.8, 0.75, 1.3))
	Models.ball(n, 0.065 * s, body, Vector3(0, 0.07 * s, 0.11 * s))
	Models.prism(n, Vector3(0.04, 0.07, 0.04) * s, Color("ffb03a"), Vector3(0, 0.07 * s, 0.18 * s), Vector3(90, 0, 0))
	Models.box(n, Vector3(0.08, 0.02, 0.1) * s, wing, Vector3(0, 0.02 * s, -0.15 * s))
	var wings: Array = []
	for side in [-1.0, 1.0]:
		var piv := Node3D.new()
		piv.position = Vector3(side * 0.06 * s, 0.03 * s, 0)
		n.add_child(piv)
		Models.box(piv, Vector3(0.2, 0.02, 0.12) * s, wing, Vector3(side * 0.1 * s, 0, 0))
		wings.append(piv)
	n.set_meta("wings", wings)
	for c in n.find_children("*", "MeshInstance3D", true, false):
		(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


func _duck() -> Node3D:
	var n := Node3D.new()
	var body := Color("f4f1ea") if WorldSkin.city() or WorldSkin.japan() else Color("8a6a4a")
	Models.ball(n, 0.16, body, Vector3(0, 0.06, 0), Vector3(0.8, 0.6, 1.2))
	Models.ball(n, 0.09, Color("2f7a4a") if body != Color("f4f1ea") else body, Vector3(0, 0.2, 0.14))
	Models.prism(n, Vector3(0.06, 0.08, 0.04), Color("ffb03a"), Vector3(0, 0.19, 0.25), Vector3(90, 0, 0))
	return n


func _rabbit() -> Node3D:
	var c := Color("9a8070")
	if WorldSkin.arctic() or WorldSkin.japan():
		c = Color("f4f1ea")
	elif WorldSkin.desert():
		c = Color("c9a070")
	elif WorldSkin.city():
		c = Color("8a8a8a")
	var n := Node3D.new()
	Models.ball(n, 0.16, c, Vector3(0, 0.16, 0), Vector3(0.9, 0.85, 1.2))
	Models.ball(n, 0.1, c, Vector3(0, 0.3, 0.14))
	for s in [-1.0, 1.0]:
		Models.capsule(n, 0.03, 0.22, c, Vector3(s * 0.04, 0.46, 0.12), Vector3(-10, 0, s * 10))
	Models.ball(n, 0.06, Color.WHITE, Vector3(0, 0.18, -0.18))
	Models.ball(n, 0.02, Color("2b2b2b"), Vector3(0.06, 0.33, 0.22))
	Models.ball(n, 0.02, Color("2b2b2b"), Vector3(-0.06, 0.33, 0.22))
	return n


func _make_birds() -> void:
	var spots := [Vector3(-11.5, 0, 5.8), Vector3(20.5, 0, -12.5), Vector3(4.5, 0, 17.6)]
	if WorldSkin.city():
		spots = [Vector3(-15.0, 0, -5.0), Vector3(-10.6, 0, -8.6), Vector3(20.5, 0, -12.5)]
	for home in spots:
		for k in 3:
			var n: Node3D
			if WorldSkin.city():
				n = City.pigeon()
				n.set_meta("wings", [])
			elif WorldSkin.beach():
				n = _bird(Color.WHITE, Color("b8c0c8"), 1.2)
			elif WorldSkin.arctic():
				n = _bird(Color.WHITE, Color("2b2b2b"))
			elif WorldSkin.japan():
				n = _bird(Color("8a8a8a"), Color("5a5a5a"))
			else:
				n = _bird(Color("9a6a45"), Color("6a4a2a"))
			add_child(n)
			var b := {"node": n, "wings": n.get_meta("wings"), "home": home + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.6, 0.6)), "state": 0, "t": randf() * 3.0, "vel": Vector3.ZERO}
			n.position = b["home"]
			n.rotation.y = randf() * TAU
			birds.append(b)


# ---------------------------------------------------------------- animation

func _process(delta: float) -> void:
	check_t -= delta
	if check_t <= 0.0:
		check_t = 2.0
		_apply()
	if not visible:
		return
	var chef := Vector3(999, 0, 999)
	if main != null and main.player != null:
		chef = main.player.position
	_update_birds(delta, chef)
	for d in ducks:
		d[1] += delta * d[2]
		var n: Node3D = d[0]
		var c := World.LAKE_CENTER
		var prev := n.position
		n.position = c + Vector3(cos(d[1]) * 4.5 * d[3], 0.02 + sin(d[1] * 9.0) * 0.015, sin(d[1]) * 6.5 * d[4])
		var v := n.position - prev
		if v.length() > 0.0001:
			n.rotation.y = atan2(v.x, v.z)
	for c in circlers:
		c[5] += delta * c[6]
		var n: Node3D = c[0]
		var prev := n.position
		n.position = c[2] + Vector3(cos(c[5]) * c[3], c[4] + sin(c[5] * 3.0) * 0.4, sin(c[5]) * c[3])
		var v := n.position - prev
		if v.length() > 0.0001:
			n.rotation.y = atan2(v.x, v.z)
			n.rotation.z = -0.35
		var glide := sin(c[5] * 6.0) * 0.25
		for w in c[1]:
			(w as Node3D).rotation.z = glide * (1.0 if (w as Node3D).position.x > 0 else -1.0)
	_update_hopper(delta)
	if slider != null:
		slide_t += delta * 0.35
		var u := fposmod(slide_t, 2.0)
		var going := u < 1.0
		var k := u if going else 2.0 - u
		slider.position = Vector3(lerp(-16.0, -8.5, smoothstep(0.0, 1.0, k)), 0.15, -18.6)
		slider.rotation.y = PI / 2.0 if going else -PI / 2.0
	for k in kois:
		k[1] += delta * 0.6
		var n: Node3D = k[0]
		var c := DecorPlus.SOUTH
		var prev := n.position
		n.position = c + Vector3(cos(k[1]) * 1.2, 0.07, sin(k[1] * 1.3) * 0.6)
		var v := n.position - prev
		if v.length() > 0.0001:
			n.rotation.y = atan2(v.x, v.z)
	_update_smoke(delta)


func _update_birds(delta: float, chef: Vector3) -> void:
	for b in birds:
		var n: Node3D = b["node"]
		b["t"] += delta
		match int(b["state"]):
			0:   # au sol : picore
				n.position.y = 0.0
				var bob := sin(b["t"] * 5.0)
				n.rotation.x = 0.4 if bob > 0.7 else 0.0
				if Vector2(chef.x - n.position.x, chef.z - n.position.z).length() < FLEE_DIST:
					var away := n.position - chef
					away.y = 0
					away = away.normalized() if away.length() > 0.01 else Vector3.FORWARD
					b["vel"] = away * randf_range(3.5, 5.0) + Vector3(0, randf_range(2.2, 3.2), 0)
					b["state"] = 1
					b["t"] = 0.0
					n.rotation.x = -0.4
					n.rotation.y = atan2(away.x, away.z)
					if b == birds[0] or randf() < 0.3:
						Sfx.play("rustle", -14.0, 0.3, n.position)
			1:   # s'envole
				n.position += b["vel"] * delta
				for w in b["wings"]:
					(w as Node3D).rotation.z = sin(b["t"] * 30.0) * 1.1 * (1.0 if (w as Node3D).position.x > 0 else -1.0)
				if b["t"] > 4.0:
					n.visible = false
					b["state"] = 2
					b["t"] = 0.0
			2:   # parti : revient plus tard en se posant
				if b["t"] > randf_range(18.0, 30.0) and Vector2(chef.x - b["home"].x, chef.z - b["home"].z).length() > FLEE_DIST * 2.0:
					n.visible = true
					n.position = b["home"] + Vector3(randf_range(-4, 4), 6.0, randf_range(-4, 4))
					b["state"] = 3
					b["t"] = 0.0
			3:   # se pose
				var to: Vector3 = b["home"] - n.position
				n.position += to * min(1.0, delta * 1.6)
				n.rotation.y = atan2(to.x, to.z)
				for w in b["wings"]:
					(w as Node3D).rotation.z = sin(b["t"] * 26.0) * 0.9 * (1.0 if (w as Node3D).position.x > 0 else -1.0)
				if to.length() < 0.05:
					n.position = b["home"]
					n.rotation.x = 0.0
					for w in b["wings"]:
						(w as Node3D).rotation.z = 0.0
					b["state"] = 0


## Lapin (ou crabe) : sort de la forêt, s'assoit un peu, puis rentre.
func _update_hopper(delta: float) -> void:
	match hop_state:
		0:
			hop_t -= delta
			if hop_t <= 0.0:
				if WorldSkin.beach():
					hop_from = Vector3(-6.4, 0, randf_range(6.0, 12.0))
					hop_to = hop_from + Vector3(randf_range(-3.0, -1.5), 0, randf_range(-1, 1))
				else:
					hop_from = Vector3(-17.3, 0, randf_range(5.5, 12.5))
					hop_to = hop_from + Vector3(randf_range(2.0, 3.2), 0, randf_range(-1.0, 1.0))
				hopper.position = hop_from
				hopper.visible = true
				hop_state = 1
				hop_k = 0.0
		1, 3:
			hop_k += delta * 0.45
			var a := hop_from if hop_state == 1 else hop_to
			var b := hop_to if hop_state == 1 else hop_from
			var p := a.lerp(b, min(hop_k, 1.0))
			if not WorldSkin.beach():
				p.y = abs(sin(hop_k * PI * 5.0)) * 0.18
			hopper.position = p
			hopper.rotation.y = atan2(b.x - a.x, b.z - a.z) + (PI / 2.0 if WorldSkin.beach() else 0.0)
			if hop_k >= 1.0:
				hop_k = 0.0
				if hop_state == 1:
					hop_state = 2
				else:
					hopper.visible = false
					hop_state = 0
					hop_t = randf_range(25.0, 45.0)
		2:
			hop_k += delta
			hopper.rotation.y += sin(hop_k * 2.0) * delta * 0.8
			var chef: Vector3 = main.player.position if main != null and main.player != null else Vector3(999, 0, 999)
			if hop_k > 5.0 or hopper.position.distance_to(chef) < 2.5:
				hop_state = 3
				hop_k = 0.0


## Petite fumée blanche du grill, au-dessus du camion.
func _update_smoke(delta: float) -> void:
	puff_t -= delta
	if puff_t <= 0.0:
		puff_t = 0.9
		for p in puffs:
			if p[2] < 0.0:
				p[2] = 0.0
				(p[0] as Node3D).visible = true
				(p[0] as Node3D).position = World.TRUCK_POS + Vector3(-1.0 + randf_range(-0.1, 0.1), 3.6, -0.4)
				break
	for p in puffs:
		if p[2] < 0.0:
			continue
		p[2] += delta
		var n: Node3D = p[0]
		var age: float = p[2]
		n.position += Vector3(0.12, 0.45, 0.05) * delta
		n.scale = Vector3.ONE * (0.6 + age * 0.6)
		(p[1] as StandardMaterial3D).albedo_color.a = 0.45 * (1.0 - age / 3.5)
		if age > 3.5:
			p[2] = -1.0
			n.visible = false
