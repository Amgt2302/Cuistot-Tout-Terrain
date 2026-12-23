class_name PortalGate
extends Node3D
## Arche magique de fin de monde : on passe dedans pour choisir son monde.
## Piliers de pierre, arc doré, tourbillon lumineux qui tourne, étincelles qui montent.

var swirl: Node3D
var rings: Array[MeshInstance3D] = []
var sparks: CPUParticles3D
var label: Label3D
var t: float = 0.0


func _ready() -> void:
	var stone := Color("e9e1d3")
	var gold := Color("f2c230")
	# Socle à marches
	Models.cyl(self, 1.9, 0.12, stone.darkened(0.12), Vector3(0, 0.06, 0), Vector3.ZERO, -1.0, 32)
	Models.cyl(self, 1.6, 0.1, stone, Vector3(0, 0.17, 0), Vector3.ZERO, -1.0, 32)
	# Piliers
	for x in [-1.25, 1.25]:
		Models.box(self, Vector3(0.5, 0.25, 0.5), stone.darkened(0.08), Vector3(x, 0.34, 0))
		Models.cyl(self, 0.19, 2.0, stone, Vector3(x, 1.45, 0), Vector3.ZERO, -1.0, 12)
		for k in 3:
			Models.cyl(self, 0.21, 0.06, gold, Vector3(x, 0.7 + k * 0.7, 0))
		Models.box(self, Vector3(0.48, 0.18, 0.48), gold, Vector3(x, 2.5, 0))
	# Arc doré (demi-cercle de blocs)
	var n_seg := 11
	for i in n_seg:
		var a := PI * float(i) / float(n_seg - 1)
		var p := Vector3(cos(a) * 1.25, 2.6 + sin(a) * 1.0, 0)
		Models.box(self, Vector3(0.42, 0.3, 0.42), gold if i % 2 == 0 else stone, p, Vector3(0, 0, rad_to_deg(a) - 90))
	Models.ball(self, 0.22, Color("7a5cff"), Vector3(0, 3.75, 0.05))
	Models.gloss(self)
	# Tourbillon : anneaux lumineux translucides
	swirl = Node3D.new()
	swirl.position = Vector3(0, 1.75, 0)
	add_child(swirl)
	var cols := [Color(0.55, 0.35, 1.0, 0.55), Color(0.3, 0.85, 1.0, 0.5), Color(1.0, 0.5, 0.9, 0.45), Color(1.0, 1.0, 1.0, 0.6)]
	for i in 4:
		var m := TorusMesh.new()
		m.inner_radius = 0.25 + i * 0.22
		m.outer_radius = m.inner_radius + 0.16
		m.rings = 24
		m.ring_segments = 8
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.rotation_degrees = Vector3(90, 0, 0)
		mi.scale = Vector3(1, 0.3, 1.35)
		mi.material_override = _glow(cols[i])
		swirl.add_child(mi)
		rings.append(mi)
	var disc := CylinderMesh.new()
	disc.top_radius = 1.02
	disc.bottom_radius = 1.02
	disc.height = 0.02
	var dmi := MeshInstance3D.new()
	dmi.mesh = disc
	dmi.rotation_degrees = Vector3(90, 0, 0)
	dmi.scale = Vector3(1, 1, 1.35)
	dmi.material_override = _glow(Color(0.45, 0.3, 0.95, 0.35))
	swirl.add_child(dmi)
	# Étincelles
	sparks = CPUParticles3D.new()
	sparks.amount = 28
	sparks.lifetime = 1.6
	sparks.position = Vector3(0, 0.4, 0)
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	sparks.emission_box_extents = Vector3(1.1, 0.2, 0.3)
	sparks.direction = Vector3.UP
	sparks.spread = 15.0
	sparks.gravity = Vector3(0, 0.6, 0)
	sparks.initial_velocity_min = 0.6
	sparks.initial_velocity_max = 1.3
	sparks.scale_amount_min = 0.5
	sparks.scale_amount_max = 1.0
	var sm := SphereMesh.new()
	sm.radius = 0.05
	sm.height = 0.1
	sm.radial_segments = 6
	sm.rings = 3
	sm.material = _glow(Color(1.0, 0.95, 0.6, 0.9))
	sparks.mesh = sm
	add_child(sparks)
	label = Models.label(self, "", Vector3(0, 4.4, 0), 44, Color("fff1b8"))
	refresh()


func refresh() -> void:
	label.text = "PORTAIL MAGIQUE\nENTRE !"


func _glow(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Apparition : l'arche sort du sol en tournant.
func appear() -> void:
	scale = Vector3(1, 0.01, 1)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3.ONE, 1.2).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	t += delta
	for i in rings.size():
		rings[i].rotation.y += delta * (1.6 - i * 0.35) * (1 if i % 2 == 0 else -1)
	var s := 1.0 + sin(t * 3.0) * 0.04
	swirl.scale = Vector3(s, s, 1)
	label.position.y = 4.4 + sin(t * 2.5) * 0.08
