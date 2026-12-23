class_name LakeLife
extends Node3D
## Le lac est vivant : ronds dans l'eau, poissons qui sautent, reflets qui scintillent.

var center: Vector3
var rx: float
var rz: float
var rings: Array = []     # [mesh, age]
var next_ring := 0.5
var fish: Node3D
var fish_t := -1.0
var next_jump := 4.0
var fish_from: Vector3


func setup(c: Vector3, rx_: float, rz_: float) -> LakeLife:
	center = c
	rx = rx_
	rz = rz_
	return self


func _ready() -> void:
	for i in 4:
		var m := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.9
		tm.outer_radius = 1.0
		tm.rings = 24
		tm.ring_segments = 4
		m.mesh = tm
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(1, 1, 1, 0.0)
		m.material_override = mat
		m.visible = false
		add_child(m)
		rings.append([m, 99.0])
	fish = Node3D.new()
	var fc := Color("ffa04a") if WorldSkin.japan() else (Color("c8d8e8") if WorldSkin.arctic() else Color("8ab0c8"))
	Models.ball(fish, 0.12, fc, Vector3.ZERO, Vector3(0.6, 0.7, 1.6))
	Models.prism(fish, Vector3(0.02, 0.16, 0.14), fc, Vector3(0, 0, -0.2), Vector3(90, 0, 0))
	fish.visible = false
	add_child(fish)
	# Pierres plates autour de la berge
	for i in 9:
		var a := i * TAU / 9.0 + randf_range(-0.2, 0.2)
		var p := center + Vector3(cos(a) * (rx + 0.55), 0.04, sin(a) * (rz + 0.55))
		if abs(p.z - World.PIER_Z) < 1.0 and p.x < center.x:
			continue
		Models.ball(self, randf_range(0.14, 0.24), Color("b8b0a0").darkened(randf() * 0.2), p, Vector3(1.3, 0.5, 1.0))


func _rand_in_lake(k: float) -> Vector3:
	var a := randf() * TAU
	var r := sqrt(randf()) * k
	return center + Vector3(cos(a) * rx * r, 0.06, sin(a) * rz * r)


func _ring_at(p: Vector3) -> void:
	for r in rings:
		if r[1] >= 2.0:
			r[1] = 0.0
			(r[0] as MeshInstance3D).position = p
			(r[0] as MeshInstance3D).visible = true
			return


func _process(delta: float) -> void:
	next_ring -= delta
	if next_ring <= 0.0:
		next_ring = randf_range(0.8, 1.8)
		_ring_at(_rand_in_lake(0.8))
	for r in rings:
		if r[1] < 2.0:
			r[1] += delta
			var m: MeshInstance3D = r[0]
			var k: float = r[1] / 2.0
			m.scale = Vector3.ONE * (0.1 + k * 0.6)
			(m.material_override as StandardMaterial3D).albedo_color.a = 0.55 * (1.0 - k)
			if r[1] >= 2.0:
				m.visible = false
	# Un poisson saute de temps en temps
	if fish_t < 0.0:
		next_jump -= delta
		if next_jump <= 0.0:
			fish_t = 0.0
			fish_from = _rand_in_lake(0.6)
			fish.rotation.y = randf() * TAU
			fish.visible = true
			_ring_at(fish_from)
	else:
		fish_t += delta / 0.8
		var dir := Vector3(sin(fish.rotation.y), 0, cos(fish.rotation.y))
		fish.position = fish_from + dir * fish_t * 0.9 + Vector3(0, sin(fish_t * PI) * 0.7, 0)
		fish.rotation.x = lerp(-0.9, 0.9, fish_t)
		if fish_t >= 1.0:
			fish_t = -1.0
			fish.visible = false
			_ring_at(fish.position)
			next_jump = randf_range(6.0, 14.0)
