class_name Butterflies
extends Node3D
## Petits papillons qui volettent au-dessus du potager et des prés : le monde a l'air vivant.

const COLORS := [Color("ffd23f"), Color("ff8ac2"), Color("8ad0ff"), Color("ffffff"), Color("ffa04a")]

var flies: Array = []   # [node, aile g, aile d, centre, phase]
var check_t := 0.0


func _ready() -> void:
	var centers := [Vector3(0, 0, 13), Vector3(-9, 0, 1), Vector3(5, 0, 2), Vector3(-20, 0, 6), Vector3(12, 0, 13), Vector3(-2, 0, -2)]
	for i in 10:
		var n := Node3D.new()
		add_child(n)
		var c: Color = COLORS[i % COLORS.size()]
		var wings := []
		for side in [-1, 1]:
			var piv := Node3D.new()
			n.add_child(piv)
			var w := Models.ball(piv, 0.08, c, Vector3(side * 0.07, 0, 0), Vector3(1.0, 0.12, 1.2))
			w.material_override = Models.glow_mat(c, 0.2)
			wings.append(piv)
		Models.ball(n, 0.025, Color("3a2a1a"), Vector3.ZERO, Vector3(0.6, 0.6, 2.0))
		flies.append([n, wings[0], wings[1], centers[i % centers.size()], randf() * 100.0])


func _process(delta: float) -> void:
	# Mode économie (vieux téléphones) : pas de papillons
	check_t -= delta
	if check_t <= 0.0:
		check_t = 2.0
		visible = not Game.low_quality()
	if not visible:
		return
	for f in flies:
		f[4] += delta
		var t: float = f[4]
		var n: Node3D = f[0]
		var c: Vector3 = f[3]
		var prev := n.position
		n.position = c + Vector3(sin(t * 0.37) * 3.0 + sin(t * 1.3) * 0.6, 0.9 + sin(t * 2.1) * 0.35, cos(t * 0.29) * 2.4 + cos(t * 1.7) * 0.5)
		var v := n.position - prev
		if v.length() > 0.0001:
			n.rotation.y = atan2(v.x, v.z)
		var flap := sin(t * 22.0) * 0.9
		(f[1] as Node3D).rotation.z = flap
		(f[2] as Node3D).rotation.z = -flap
