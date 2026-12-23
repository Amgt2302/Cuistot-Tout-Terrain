class_name Customer
extends Node3D
## Client : arrive par le chemin, fait la queue, commande une recette, paie et repart.

var target: Vector3
var leaving: bool = false
var model: Node3D
var bubble: Node3D
var held: Node3D
var anim_t: float = 0.0
var speed: float = 2.6
var order: Dictionary = {}
var wait_front: float = 0.0
var vip: bool = false
var vip_t: float = 50.0
var vip_label: Label3D
## Après l'achat, certains clients vont manger à la terrasse : suite de points (Vector3) et de pauses (float, en s).
var route: Array = []
var pause_t: float = 0.0
var eating: bool = false
var face_to: Variant = null


func _ready() -> void:
	var kind: String = KayModel.KINDS.pick_random()
	var extra: Array = []
	if randf() < 0.5:
		extra = ["Barbarian_Hat", "Knight_Helmet"]
	if vip:
		extra = []
	model = KayModel.new(kind, extra)
	add_child(model)
	if vip:
		speed = 3.4
		var cr := Props.crown()
		cr.position = Vector3(0, 2.02, 0)
		cr.scale = Vector3.ONE * 1.2
		add_child(cr)
		vip_label = Models.label(self, "", Vector3(0, 3.75, 0), 40, Color("ffd23f"))
	bubble = Node3D.new()
	bubble.position = Vector3(0, 2.75, 0)
	add_child(bubble)
	_build_bubble()
	bubble.visible = false
	anim_t = randf() * 5.0


## Bulle de commande : le burger, et en dessous les ingrédients demandés.
func _build_bubble() -> void:
	for c in bubble.get_children():
		c.queue_free()
	if order.is_empty():
		order = Recipes.classic()
	var extras: Array = []
	for i in order["items"]:
		if i != "bread":
			extras.append(i)
	var w: float = max(1.1, extras.size() * 0.36 + 0.3)
	var plate := Models.ball(bubble, 0.34, Color.WHITE, Vector3(0, -0.05, -0.05), Vector3(w, 1.3, 0.3))
	plate.material_override = Models.glow_mat(Color.WHITE, 0.15)
	var b := Models.item("burger")
	b.scale = Vector3.ONE * 0.95
	b.position = Vector3(0, 0.05, 0)
	b.rotation_degrees = Vector3(30, 0, 0)
	bubble.add_child(b)
	for k in extras.size():
		var it := Models.item(extras[k])
		it.scale = Vector3.ONE * 0.55
		it.position = Vector3((k - (extras.size() - 1) / 2.0) * 0.34, -0.3, 0.05)
		it.rotation_degrees = Vector3(35, 0, 0)
		bubble.add_child(it)
		if order.get("extra", false) and k == extras.size() - 1:     # morceaux de fruit en plus
			Models.label(bubble, "+", it.position + Vector3(-0.17, 0.05, 0.1), 34, Color("7ee06a"))
	Models.label(bubble, "%d $" % order["price"], Vector3(0, 0.42, 0), 34, Color("ffd23f"))


func set_order(r: Dictionary) -> void:
	order = r
	_build_bubble()


func arrived() -> bool:
	return Vector2(target.x - position.x, target.z - position.z).length() < 0.15


func _process(delta: float) -> void:
	anim_t += delta
	var to := target - position
	to.y = 0
	if pause_t > 0.0:
		pause_t -= delta
		to = Vector3.ZERO
		if held != null and eating:
			# petites bouchées
			held.position = Vector3(0, 1.15 + abs(sin(anim_t * 2.2)) * 0.25, 0.45)
			held.scale = Vector3.ONE * clamp(0.35 + pause_t / 14.0, 0.35, 1.0)
	elif route.size() > 0 and to.length() <= 0.08:
		var nxt: Variant = route.pop_front()
		if nxt is float:
			pause_t = nxt
			eating = held != null
		else:
			if eating and held != null:
				held.queue_free()   # burger fini !
				held = null
			eating = false
			target = nxt
			to = target - position
			to.y = 0
	var moving := to.length() > 0.08
	if moving:
		var step := to.normalized() * speed * delta
		if step.length() > to.length():
			step = to
		position += step
		model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), 1.0 - exp(-10.0 * delta))
	else:
		if leaving and route.is_empty() and pause_t <= 0.0:
			queue_free()
			return
		var face := PI
		if face_to is Vector3 and eating:
			face = atan2((face_to as Vector3).x - position.x, (face_to as Vector3).z - position.z)
		model.rotation.y = lerp_angle(model.rotation.y, face, 1.0 - exp(-6.0 * delta))
	if vip and not leaving:
		vip_t -= delta
		vip_label.text = WorldSkin.t("VIP  %d s" % int(ceil(max(vip_t, 0.0))))
		vip_label.modulate = Color("ff7a6a") if vip_t < 10.0 else Color.WHITE
	elif vip_label != null:
		vip_label.text = WorldSkin.t("")
	bubble.visible = not leaving and (not moving or vip)
	bubble.position.y = 2.75 + sin(anim_t * 3.0) * 0.06
	(model as KayModel).set_state(moving, false)


## Le VIP n'a pas été servi à temps : il repart, vexé.
func leave_sad(leave_to: Vector3) -> void:
	leaving = true
	target = leave_to
	speed = 3.6


func give_burger(leave_to: Vector3) -> void:
	held = Models.item("burger")
	model.add_child(held)
	held.position = Vector3(0, 1.15, 0.55)
	leaving = true
	target = leave_to
	speed = 3.2


## Le client emporte son burger à une table de la terrasse, le mange, puis s'en va.
func go_dine(spot: Vector3, table: Vector3, gate: Vector3, leave_to: Vector3) -> void:
	give_burger(leave_to)
	speed = 3.0
	face_to = table
	target = Festival.DINE_WAY
	route = Festival.PATH_IN + [gate, spot, randf_range(9.0, 14.0), gate] + Festival.PATH_OUT + [leave_to]
