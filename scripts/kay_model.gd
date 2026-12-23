class_name KayModel
extends Node3D
## Personnage animé KayKit (CC0, Kay Lousberg) : on garde le corps, on cache armes et capes,
## et on peut lui ajouter des accessoires (bandana, casquette, tablier, spatule).

const KEEP := ["_ArmLeft", "_ArmRight", "_Body", "_Head", "_LegLeft", "_LegRight"]
const LOOPS := ["Idle", "Walking_A", "Walking_B", "Running_A", "Lie_Idle", "Sit_Floor_Idle", "Interact"]
const TARGET_HEIGHT := 2.15
const KINDS := ["Knight", "Barbarian", "Mage", "Rogue", "Rogue_Hooded"]

## Modèles gardés en mémoire : sans ça, ils sont relus sur le disque à l'arrivée d'un client (saccade).
static var _scenes := {}

var scene_root: Node3D
var anim: AnimationPlayer
var skel: Skeleton3D
var current: String = ""
var height: float = 2.0


static func _scene(kind: String) -> PackedScene:
	if not _scenes.has(kind):
		_scenes[kind] = load("res://assets/kaykit/%s.glb" % kind)
	return _scenes[kind]


## Charge tous les personnages pendant l'écran de chargement.
static func warm_up() -> void:
	for k in KINDS:
		_scene(k)


func _init(kind: String, keep_extra: Array = []) -> void:
	scene_root = _scene(kind).instantiate() as Node3D
	add_child(scene_root)
	for node in scene_root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var n := String(mi.name)
		var keep := n in keep_extra
		for k in KEEP:
			if k in n:
				keep = true
		if not keep:
			mi.get_parent().remove_child(mi)
			mi.queue_free()
	anim = scene_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	skel = scene_root.find_child("Skeleton3D", true, false) as Skeleton3D
	for a in LOOPS:
		if anim.has_animation(a):
			anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	# Mise à l'échelle pour correspondre au monde du jeu
	var box := _visible_aabb()
	height = box.size.y
	if height > 0.01:
		scene_root.scale = Vector3.ONE * (TARGET_HEIGHT / height)
	play("Idle")


func _visible_aabb() -> AABB:
	var total := AABB()
	var first := true
	for node in scene_root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.is_queued_for_deletion():
			continue
		var a: AABB = mi.transform * mi.get_aabb()
		if first:
			total = a
			first = false
		else:
			total = total.merge(a)
	return total


func _mesh(suffix: String) -> MeshInstance3D:
	for node in scene_root.find_children("*", "MeshInstance3D", true, false):
		if String(node.name).contains(suffix) and not node.is_queued_for_deletion():
			return node as MeshInstance3D
	return null


## Boîte englobante d'une partie du corps, exprimée dans l'espace d'un os.
func part_box(suffix: String, bone: String) -> AABB:
	var mi := _mesh(suffix)
	var bi := skel.find_bone(bone)
	if mi == null or bi < 0:
		return AABB(Vector3(-0.3, 0, -0.3), Vector3(0.6, 0.6, 0.6))
	var a: AABB = mi.transform * mi.get_aabb()
	return skel.get_bone_global_rest(bi).affine_inverse() * a


func attach(bone: String) -> Node3D:
	var ba := BoneAttachment3D.new()
	ba.bone_name = bone
	skel.add_child(ba)
	var holder := Node3D.new()
	ba.add_child(holder)
	return holder


func play(anim_name: String, speed: float = 1.0) -> void:
	anim.speed_scale = speed
	if current == anim_name:
		return
	current = anim_name
	anim.play(anim_name, 0.18)


## État d'animation standard (déplacement, repos, sommeil).
func set_state(moving: bool, fast: bool, sleeping: bool = false) -> void:
	if sleeping:
		play("Lie_Idle")
	elif moving:
		play("Running_A" if fast else "Walking_A", 1.0 if fast else 1.3)
	else:
		play("Idle")


# ---------------------------------------------------------------- accessoires

func add_cap(c: Color) -> void:
	var h := part_box("_Head", "head")
	var holder := attach("head")
	var r: float = max(h.size.x, h.size.z) * 0.5 * 1.04
	var top := h.end.y
	var cx := h.get_center().x
	var cz := h.get_center().z
	Models.cyl(holder, r, h.size.y * 0.25, c, Vector3(cx, top - h.size.y * 0.15, cz), Vector3.ZERO, r * 0.9, 16)
	Models.ball(holder, r * 0.92, c, Vector3(cx, top - h.size.y * 0.05, cz), Vector3(1, 0.45, 1))
	Models.box(holder, Vector3(r * 1.2, h.size.y * 0.05, r * 0.8), c.darkened(0.15), Vector3(cx, top - h.size.y * 0.25, h.end.z + r * 0.25))


func add_apron(c: Color) -> void:
	var b := part_box("_Body", "chest")
	var holder := attach("chest")
	var w := b.size.x * 0.72
	var hgt := b.size.y * 0.85
	var front := b.end.z + 0.02
	Models.box(holder, Vector3(w, hgt, 0.05), c, Vector3(b.get_center().x, b.get_center().y - b.size.y * 0.05, front))
	Models.box(holder, Vector3(w * 0.45, hgt * 0.22, 0.03), c.darkened(0.15), Vector3(b.get_center().x, b.get_center().y - b.size.y * 0.15, front + 0.03))


func add_spatula() -> void:
	var holder := attach("handslot.r")
	Models.cyl(holder, 0.035, 0.45, Models.WOOD, Vector3(0, 0.15, 0))
	Models.box(holder, Vector3(0.24, 0.3, 0.03), Color("c9ced6"), Vector3(0, 0.5, 0))


## Repeint une partie du corps d'une couleur unie (ex. veste de cuisinier blanche).
func recolor(suffix: String, c: Color) -> void:
	var mi := _mesh(suffix)
	if mi != null:
		mi.material_override = Models.mat(c)


var hat_node: Node3D
var hat_holder: Node3D


## Met un chapeau (remplace le précédent) : toque, paille, bouée, sombrero.
func add_hat(id: String) -> void:
	if hat_holder == null:
		hat_holder = attach("head")
	if hat_node != null:
		hat_node.queue_free()
	hat_node = Node3D.new()
	hat_holder.add_child(hat_node)
	var h := part_box("_Head", "head")
	var r: float = max(h.size.x, h.size.z) * 0.5
	var top := h.end.y
	var c := Vector3(h.get_center().x, 0, h.get_center().z)
	var hy := h.size.y
	match id:
		"straw":
			var straw := Color("f0cf6a")
			Models.cyl(hat_node, r * 1.75, hy * 0.05, straw, c + Vector3(0, top - hy * 0.1, 0), Vector3.ZERO, -1.0, 20)
			Models.cyl(hat_node, r * 0.85, hy * 0.32, straw, c + Vector3(0, top + hy * 0.06, 0), Vector3.ZERO, r * 0.75, 16)
			Models.cyl(hat_node, r * 0.87, hy * 0.09, Color("e0443a"), c + Vector3(0, top - hy * 0.03, 0), Vector3.ZERO, -1.0, 16)
		"pirate":
			# Bouée de plage rouge et blanche, enfilée sur la tête (l'identifiant reste « pirate » pour les parties déjà commencées)
			var ring := Node3D.new()
			ring.position = c + Vector3(0, top - hy * 0.08, 0)
			ring.rotation_degrees = Vector3(7, 0, -6)
			hat_node.add_child(ring)
			for k in 2:
				var mi := MeshInstance3D.new()
				mi.mesh = _ring_half(r * 1.08, r * 0.32, k)
				mi.material_override = Models.mat(Color("f0404a") if k == 0 else Color("fffaf2"))
				ring.add_child(mi)
			# Petite valve pour la gonfler
			Models.cyl(ring, r * 0.07, r * 0.16, Color("ffd23f"), Vector3(r * 0.76, r * 0.36, r * 0.76), Vector3.ZERO, -1.0, 8)
		"sombrero":
			var s1 := Color("e8b44a")
			Models.cyl(hat_node, r * 2.3, hy * 0.06, s1, c + Vector3(0, top - hy * 0.08, 0), Vector3.ZERO, -1.0, 24)
			Models.cyl(hat_node, r * 2.35, hy * 0.08, Color("e0443a"), c + Vector3(0, top - hy * 0.1, 0), Vector3.ZERO, r * 2.25, 24)
			Models.cyl(hat_node, r * 0.85, hy * 0.6, s1, c + Vector3(0, top + hy * 0.2, 0), Vector3.ZERO, r * 0.45, 16)
			Models.cyl(hat_node, r * 0.8, hy * 0.12, Color("2fb8a8"), c + Vector3(0, top + hy * 0.0, 0), Vector3.ZERO, -1.0, 16)
			for i in 8:
				var a := i * TAU / 8.0
				Models.ball(hat_node, r * 0.12, [Color("e0443a"), Color("2fb8a8"), Color("ffd23f")][i % 3], c + Vector3(cos(a) * r * 2.25, top - hy * 0.16, sin(a) * r * 2.25))
		"beanie":
			var red := Color("e0406a")
			Models.ball(hat_node, r * 1.02, red, c + Vector3(0, top - hy * 0.02, 0), Vector3(1.0, 0.75, 1.0))
			Models.cyl(hat_node, r * 1.04, hy * 0.16, Color("f4fbff"), c + Vector3(0, top - hy * 0.12, 0), Vector3.ZERO, -1.0, 16)
			for i in 6:
				var a := i * TAU / 6.0
				Models.box(hat_node, Vector3(r * 0.1, hy * 0.3, r * 0.1), Color("f4fbff"), c + Vector3(cos(a) * r * 0.8, top + hy * 0.12, sin(a) * r * 0.8))
			Models.ball(hat_node, r * 0.35, Color("f4fbff"), c + Vector3(0, top + hy * 0.42, 0))
		"hachimaki":
			Models.cyl(hat_node, r * 1.04, hy * 0.16, Color.WHITE, c + Vector3(0, top - hy * 0.25, 0), Vector3.ZERO, -1.0, 16)
			Models.cyl(hat_node, r * 0.22, hy * 0.02, Color("d83a3a"), c + Vector3(0, top - hy * 0.25, r * 1.02), Vector3(90, 0, 0), -1.0, 12)
			Models.box(hat_node, Vector3(r * 0.2, hy * 0.35, r * 0.06), Color.WHITE, c + Vector3(r * 0.25, top - hy * 0.45, -r * 1.0), Vector3(0, 0, 20))
			Models.box(hat_node, Vector3(r * 0.2, hy * 0.35, r * 0.06), Color.WHITE, c + Vector3(-r * 0.25, top - hy * 0.45, -r * 1.0), Vector3(0, 0, -20))
		"boater":
			var straw := Color("f4d98a")
			Models.cyl(hat_node, r * 1.7, hy * 0.05, straw, c + Vector3(0, top - hy * 0.08, 0), Vector3.ZERO, -1.0, 20)
			Models.cyl(hat_node, r * 0.95, hy * 0.3, straw, c + Vector3(0, top + hy * 0.08, 0), Vector3.ZERO, -1.0, 18)
			Models.cyl(hat_node, r * 0.97, hy * 0.1, Color("2a3a6a"), c + Vector3(0, top - hy * 0.0, 0), Vector3.ZERO, -1.0, 18)
		"santa":
			# Exactement le même bonnet que le Père Noël
			Santa.hat(hat_node, c + Vector3(0, top - hy * 0.1, 0), r)
		"witch":
			# Chapeau de sorcière : large bord, pointe qui se plie, ruban violet et boucle dorée
			var dark := Color("3a3442")
			Models.cyl(hat_node, r * 1.85, hy * 0.05, dark, c + Vector3(0, top - hy * 0.08, 0), Vector3.ZERO, -1.0, 22)
			Models.cyl(hat_node, r * 0.88, hy * 0.42, dark, c + Vector3(0, top + hy * 0.15, 0), Vector3.ZERO, r * 0.6, 16)
			Models.cyl(hat_node, r * 0.6, hy * 0.36, dark, c + Vector3(-r * 0.08, top + hy * 0.52, 0), Vector3(0, 0, 10), r * 0.3, 14)
			Models.cyl(hat_node, r * 0.3, hy * 0.3, dark, c + Vector3(-r * 0.32, top + hy * 0.78, 0), Vector3(0, 0, 45), r * 0.05, 12)
			Models.cyl(hat_node, r * 0.9, hy * 0.12, Color("8a3ad0"), c + Vector3(0, top - hy * 0.0, 0), Vector3.ZERO, r * 0.86, 16)
			Models.box(hat_node, Vector3(r * 0.36, hy * 0.15, r * 0.06), Color("f2b830"), c + Vector3(0, top - hy * 0.0, r * 0.9))
			Models.box(hat_node, Vector3(r * 0.2, hy * 0.08, r * 0.08), Color("8a3ad0"), c + Vector3(0, top - hy * 0.0, r * 0.92))
		_:
			_toque(hat_node, h)
	Models.gloss(hat_node)


## Une bande sur deux d'une bouée à 8 bandes (which : 0 ou 1).
static func _ring_half(big: float, small: float, which: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pt := func(i: int, j: int) -> Array:
		var a := i * TAU / 32.0
		var b := j * TAU / 12.0
		var n := Vector3(cos(a) * cos(b), sin(b), sin(a) * cos(b))
		return [Vector3(cos(a), 0, sin(a)) * big + n * small, n]
	for i in 32:
		if (i / 4) % 2 != which:
			continue
		for j in 12:
			for q: Array in [[i, j], [i + 1, j + 1], [i, j + 1], [i, j], [i + 1, j], [i + 1, j + 1]]:
				var v: Array = pt.call(q[0], q[1])
				st.set_normal(v[1])
				st.add_vertex(v[0])
	return st.commit()


func _toque(holder: Node3D, h: AABB) -> void:
	var r: float = max(h.size.x, h.size.z) * 0.5
	var top := h.end.y
	var cx := h.get_center().x
	var cz := h.get_center().z
	var white := Color("fbfbf7")
	Models.cyl(holder, r * 0.98, h.size.y * 0.22, white, Vector3(cx, top - h.size.y * 0.12, cz), Vector3.ZERO, -1.0, 16)
	Models.cyl(holder, r * 0.8, h.size.y * 0.42, white, Vector3(cx, top + h.size.y * 0.16, cz), Vector3.ZERO, r * 0.95, 16)
	Models.ball(holder, r * 1.0, white, Vector3(cx, top + h.size.y * 0.43, cz), Vector3(1.05, 0.6, 1.05))
	for i in 5:
		var a := i * TAU / 5.0
		Models.ball(holder, r * 0.42, white, Vector3(cx + cos(a) * r * 0.62, top + h.size.y * 0.48, cz + sin(a) * r * 0.62))


func add_neckerchief(c: Color) -> void:
	var b := part_box("_Body", "chest")
	var holder := attach("chest")
	var r: float = b.size.x * 0.24
	Models.cyl(holder, r, b.size.y * 0.1, c, Vector3(b.get_center().x, b.end.y - b.size.y * 0.04, b.get_center().z), Vector3.ZERO, -1.0, 12)
	Models.cyl(holder, r * 0.5, b.size.y * 0.2, c, Vector3(b.get_center().x, b.end.y - b.size.y * 0.16, b.end.z), Vector3(180, 0, 0), 0.0, 4)


func add_jacket_buttons() -> void:
	var b := part_box("_Body", "chest")
	var holder := attach("chest")
	for i in 3:
		for side in [-1, 1]:
			Models.ball(holder, b.size.x * 0.04, Color("3a3a3a"), Vector3(b.get_center().x + side * b.size.x * 0.12, b.end.y - b.size.y * (0.3 + i * 0.17), b.end.z + 0.01))
