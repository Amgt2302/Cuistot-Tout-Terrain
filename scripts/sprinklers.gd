class_name Sprinklers
extends Node3D
## Arrosage automatique du potager : un robinet, des tuyaux le long des rangées,
## et au-dessus de chaque parcelle un arroseur d'où tombent des gouttes.

const PIPE := Color("5f8fb0")
const DROP := Color("6cc4ff")

var rows: Array = []          # z de chaque rangée
var xs: Array = [-3.4, -1.6, 1.6, 3.4]
var drops: MultiMeshInstance3D  # toutes les gouttes en un seul appel de dessin
var drop_t: Array[float] = []
var drop_from: Array[Vector3] = []
var drop_dir: Array[Vector3] = []


func _ready() -> void:
	var feed_x := -4.7
	var z0: float = rows[0] - 0.85
	var z1: float = rows[rows.size() - 1] - 0.85
	# Robinet et tuyau d'arrivée
	Models.box(self, Vector3(0.3, 0.7, 0.3), Color("8a8f96"), Vector3(feed_x, 0.35, z0 - 0.6))
	Models.cyl(self, 0.09, 0.12, Color("e0443a"), Vector3(feed_x, 0.78, z0 - 0.6))
	Models.cyl(self, 0.06, z1 - z0 + 0.6, PIPE, Vector3(feed_x, 0.12, (z0 + z1) / 2.0 - 0.3), Vector3(90, 0, 0))
	for z in rows:
		var pz: float = z - 0.85
		Models.cyl(self, 0.06, 9.4, PIPE, Vector3(0, 0.12, pz), Vector3(0, 0, 90))
		for x in xs:
			# Montant + arroseur au-dessus de la parcelle
			Models.cyl(self, 0.04, 0.85, PIPE, Vector3(x, 0.5, pz))
			Models.cyl(self, 0.04, 0.5, PIPE, Vector3(x, 0.92, pz + 0.25), Vector3(90, 0, 0))
			Models.cyl(self, 0.08, 0.1, Color("f2c94c"), Vector3(x, 0.88, pz + 0.5))
			for k in 4:
				drop_t.append(randf())
				drop_from.append(Vector3(x, 0.85, pz + 0.5))
				var a := k * TAU / 4.0 + randf() * 0.6
				drop_dir.append(Vector3(cos(a) * 0.45, 0, sin(a) * 0.35 + 0.3))
	Models.gloss(self)
	Models.bake_static(self, [], 1000.0)
	var sm := SphereMesh.new()
	sm.radius = 0.04
	sm.height = 0.08
	sm.radial_segments = 8
	sm.rings = 4
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = sm
	mm.instance_count = drop_t.size()
	drops = MultiMeshInstance3D.new()
	drops.multimesh = mm
	drops.material_override = Models.glow_mat(DROP, 0.5)
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drops)


func _process(delta: float) -> void:
	var mm := drops.multimesh
	for i in drop_t.size():
		drop_t[i] += delta * 1.4
		if drop_t[i] > 1.0:
			drop_t[i] -= 1.0
		var k: float = drop_t[i]
		# Petite parabole : la goutte jaillit puis retombe sur la terre
		var pos: Vector3 = drop_from[i] + drop_dir[i] * k + Vector3(0, 0.25 * sin(k * PI) - 0.65 * k * k, 0)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(1, 1.5, 1) * (1.0 - k * 0.4)), pos))
