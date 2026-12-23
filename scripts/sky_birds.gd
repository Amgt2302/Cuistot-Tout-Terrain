class_name SkyBirds
extends Node3D
## Petite volée d'oiseaux qui traverse le ciel de temps en temps (mouettes à la plage).

var flock: Array = []       # [pivot, aile g, aile d, décalage]
var t := 0.0
var wait := 4.0
var dir := Vector3.RIGHT
var flying := false


func _ready() -> void:
	var c := Color("f8f8f8") if WorldSkin.beach() else Color("3a3a44")
	for i in 5:
		var b := Node3D.new()
		add_child(b)
		var wings := []
		for side in [-1, 1]:
			var piv := Node3D.new()
			b.add_child(piv)
			Models.box(piv, Vector3(0.45, 0.03, 0.14), c, Vector3(side * 0.22, 0, 0))
			wings.append(piv)
		Models.ball(b, 0.07, c, Vector3.ZERO, Vector3(0.8, 0.7, 1.8))
		var off := Vector3(-abs(i - 2) * 0.9, randf_range(-0.2, 0.2), (i - 2) * 0.8)
		flock.append([b, wings[0], wings[1], off])
	visible = false


func _process(delta: float) -> void:
	t += delta
	if not flying:
		wait -= delta
		if wait <= 0.0:
			flying = true
			t = 0.0
			var from_left := randf() < 0.5
			dir = Vector3(1 if from_left else -1, 0, randf_range(-0.25, 0.25)).normalized()
			position = Vector3(-38 if from_left else 38, randf_range(9, 13), randf_range(-14, 6))
			rotation.y = atan2(dir.x, dir.z)
			visible = true
		return
	position += dir * 5.5 * delta
	for f in flock:
		var b: Node3D = f[0]
		var flap := sin(t * 9.0 + f[3].z) * 0.6
		(f[1] as Node3D).rotation.z = flap
		(f[2] as Node3D).rotation.z = -flap
		b.position = Vector3(f[3].z, f[3].y + sin(t * 2.0 + f[3].z) * 0.15, f[3].x)
	if abs(position.x) > 40:
		flying = false
		visible = false
		wait = randf_range(14.0, 28.0)
