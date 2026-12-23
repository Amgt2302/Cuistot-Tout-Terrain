class_name FishBoat
extends Node3D
## Petit bateau de pêche qui tourne sur le lac quand le FILET DE PÊCHE est acheté :
## on voit que la pêche est automatique. Un bateau différent par monde.

const CENTER := Vector3(24.6, 0, 3.4)
const RX := 1.4
const RZ := 2.5

var t := randf() * TAU
var hull: Node3D
var net: Node3D
var dip := 0.0


func _ready() -> void:
	hull = Node3D.new()
	add_child(hull)
	if WorldSkin.beach():
		_outrigger()
	elif WorldSkin.desert():
		_boat(Color("e8a04a"), Color("c8463a"), "cap", Color("e8c24a"))
	elif WorldSkin.arctic():
		_kayak()
	elif WorldSkin.japan():
		_sampan()
	elif WorldSkin.city():
		_gondola()
	else:
		_boat(Color("c8463a"), Color("f4f1ea"), "cap", Color("3a6ab0"))
	# Filet qui pend sur le côté
	net = Node3D.new()
	net.position = Vector3(0.62, 0.35, 0)
	hull.add_child(net)
	Models.cyl(net, 0.025, 0.6, Color("6b4a2a"), Vector3(0.15, 0.1, 0), Vector3(0, 0, -55))
	var mesh := Models.ball(net, 0.2, Color("8a7a5a"), Vector3(0.4, -0.12, 0), Vector3(1, 0.45, 1))
	mesh.transparency = 0.35
	Models.gloss(hull)


func _person(shirt: Color, hat: String, hat_c: Color, pos: Vector3) -> void:
	var p := Models.character(shirt, Color("3a4a6a"), Color("f2c9a0"), hat, false, false, hat_c)
	p.scale = Vector3.ONE * 0.32
	p.position = pos
	p.rotation.y = PI / 2
	hull.add_child(p)


func _boat(c: Color, rim: Color, hat: String, hat_c: Color) -> void:
	Models.box(hull, Vector3(0.7, 0.22, 1.5), c, Vector3(0, 0.12, 0))
	Models.box(hull, Vector3(0.42, 0.22, 0.35), c, Vector3(0, 0.12, 0.88))
	Models.box(hull, Vector3(0.2, 0.22, 0.25), c, Vector3(0, 0.12, 1.1))
	# Bord de la coque (cadre fin), intérieur en bois
	Models.box(hull, Vector3(0.6, 0.02, 1.4), Color("a8763f"), Vector3(0, 0.235, 0))
	for x in [-0.36, 0.36]:
		Models.box(hull, Vector3(0.06, 0.06, 1.54), rim, Vector3(x, 0.25, 0))
	Models.box(hull, Vector3(0.74, 0.06, 0.06), rim, Vector3(0, 0.25, -0.75))
	Models.box(hull, Vector3(0.66, 0.04, 0.2), Color("a8763f"), Vector3(0, 0.22, -0.2))
	_person(Color("ffd23f"), hat, hat_c, Vector3(0, 0.15, -0.2))


func _outrigger() -> void:
	Models.capsule(hull, 0.22, 1.7, Color("a8763f"), Vector3(0, 0.12, 0), Vector3(90, 0, 0))
	Models.capsule(hull, 0.07, 1.1, Color("e8d8a8"), Vector3(-0.75, 0.05, 0), Vector3(90, 0, 0))
	for z in [-0.35, 0.35]:
		Models.cyl(hull, 0.025, 0.8, Color("6b4a2a"), Vector3(-0.38, 0.22, z), Vector3(0, 0, 90))
	_person(Color("ff7b9c"), "bandana", Color("ff5a3a"), Vector3(0, 0.15, -0.1))


func _kayak() -> void:
	Models.capsule(hull, 0.2, 1.7, Color("ff5a3a"), Vector3(0, 0.12, 0), Vector3(90, 0, 0))
	Models.cyl(hull, 0.16, 0.05, Color("2a2a30"), Vector3(0, 0.3, -0.1))
	Models.cyl(hull, 0.025, 1.3, Color("f4f1ea"), Vector3(0, 0.55, -0.1), Vector3(0, 0, 80))
	_person(Color("3a8ad8"), "", Color("f4f1ea"), Vector3(0, 0.12, -0.1))


func _sampan() -> void:
	Models.box(hull, Vector3(0.7, 0.2, 1.6), Japan.WOOD_DARK, Vector3(0, 0.12, 0))
	Models.box(hull, Vector3(0.4, 0.2, 0.4), Japan.WOOD_DARK, Vector3(0, 0.16, 0.95))
	# Petit toit en natte + lanterne rouge
	for x in [-0.3, 0.3]:
		Models.cyl(hull, 0.02, 0.6, Japan.WOOD_DARK, Vector3(x, 0.5, 0.45))
	Models.prism(hull, Vector3(0.8, 0.22, 0.5), Color("d8b878"), Vector3(0, 0.88, 0.45))
	Models.ball(hull, 0.1, Japan.LACQUER, Vector3(0, 0.66, 0.75), Vector3(1, 1.3, 1))
	_person(Color("3a5a8a"), "", Color("e8d098"), Vector3(0, 0.15, -0.35))


func _gondola() -> void:
	Models.capsule(hull, 0.24, 2.0, Color("1f1f24"), Vector3(0, 0.1, 0), Vector3(90, 0, 0))
	Models.box(hull, Vector3(0.5, 0.05, 1.2), Color("c8463a"), Vector3(0, 0.24, 0))
	Models.box(hull, Vector3(0.05, 0.4, 0.2), Color("e8c24a"), Vector3(0, 0.4, 1.0))
	_person(Color("f4f1ea"), "", Color("e8d098"), Vector3(0, 0.15, -0.6))
	for i in 3:
		Models.box(hull, Vector3(0.28, 0.05, 0.04), Color("1f2a5a"), Vector3(0, 0.15 + 1.88 * 0.32 * (0.55 + i * 0.1), -0.6 + 0.12))


func _process(delta: float) -> void:
	t += delta * 0.18
	var p := CENTER + Vector3(cos(t) * RX, 0, sin(t) * RZ)
	var ahead := CENTER + Vector3(cos(t + 0.05) * RX, 0, sin(t + 0.05) * RZ)
	position = p
	look_at(ahead + Vector3(0, 0, 0.0001), Vector3.UP)
	rotate_y(PI)
	hull.position.y = sin(t * 18.0) * 0.03
	hull.rotation.z = sin(t * 13.0) * 0.05
	dip = max(dip - delta, 0.0)
	net.rotation.z = -0.5 * sin(clamp(dip, 0.0, 1.0) * PI)


## Le filet remonte un poisson (appelé à chaque prise automatique).
func catch() -> void:
	dip = 1.0
	Sfx.play("splash", -8.0, 0.1, global_position)
