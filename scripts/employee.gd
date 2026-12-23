class_name Employee
extends Carrier
## Commis boulanger : récolte le blé, le moud, cuit le pain et l'apporte au comptoir.
## Il travaille 1 h par salaire (voir Staff), puis part dormir au coin repos jusqu'à ce qu'on le paye.

var staff_id := "employee"
var asleep: bool = false
var zzz: Label3D
var tap_t: float = 0.0
var target: Vector3
var idle_spot: Vector3


func _make_model() -> Node3D:
	var m := KayModel.new("Rogue")
	m.add_cap(Color("e0443a"))
	m.add_apron(Color("f4f1ea"))
	return m


func is_baker() -> bool:
	return true


func _ready() -> void:
	init_carrier(_make_model())
	speed = 4.6 if self is Runner else 3.9
	zzz = Models.label(self, "Zzz", Vector3(0.3, 2.8, 0), 48, Color("cfe3ff"))
	zzz.visible = false
	idle_spot = position


func capacity() -> int:
	return 3


func collects(t: String) -> bool:
	return t == "wheat" or t == "flour" or t == "bread"


## Fin de l'heure payée : il file au coin repos (petit nuage, on ne le fait pas traverser toute la carte).
func go_rest(spot: Vector3) -> void:
	Models.puff(main, position + Vector3(0, 1, 0))
	asleep = true
	zzz.visible = true
	position = spot
	rotation.y = RestArea.LIE_YAW
	model.rotation.y = 0.0
	Models.puff(main, spot + Vector3(0, 1, 0))


func back_to_work() -> void:
	asleep = false
	zzz.visible = false
	position = idle_spot
	rotation.y = 0.0
	Models.puff(main, position + Vector3(0, 1, 0))
	main.float_text("Au boulot !", position + Vector3(0, 2.6, 0), Color("9fffa0"))


func _process(delta: float) -> void:
	if asleep:
		anim_t += delta
		zzz.position.y = 2.8 + sin(anim_t * 2.0) * 0.15
		zzz.modulate.a = 0.6 + sin(anim_t * 3.0) * 0.4
		_waiting("", delta)
		(model as KayModel).set_state(false, false, true)
		return
	target = _decide()
	var to := _waypoint(target) - position
	to.y = 0
	var go := to.length() > 0.3
	walk(to.normalized() if go else Vector3.ZERO, delta)
	_unstick(go, delta)
	_check_hold(delta)
	_waiting(_wait_reason(), delta)
	# Au moulin, il tape la meule lui-même (sauf si le moulin est automatique)
	var mill: Mill = main.mill
	if is_baker() and not mill.auto and mill.wheat > 0 and main.flat_dist(position, mill.zone) < 1.3:
		tap_t += delta
		if tap_t > 0.55:
			tap_t = 0.0
			mill.grind()


## Prochain point à rejoindre : le chemin calculé contourne machines, barrières et décors.
var path: Array[Vector3] = []
var path_goal := Vector3.INF
var path_t := 0.0
var stuck_at := Vector3.INF
var stuck_for := 0.0


func _waypoint(goal_pos: Vector3) -> Vector3:
	path_t -= get_process_delta_time()
	if path_goal.distance_to(goal_pos) > 0.3 or path_t <= 0.0:
		path_goal = goal_pos
		path_t = 3.0
		path = main.find_path(position, goal_pos)
	# On saute les points inutiles : il marche droit dès que la voie est libre
	while path.size() > 1 and (main.flat_dist(position, path[0]) < 0.35 or main.path_clear(position, path[1])):
		path.remove_at(0)
	if path.size() == 1 and (main.flat_dist(position, path[0]) < 0.35 or main.path_clear(position, goal_pos)):
		path.clear()
	return goal_pos if path.is_empty() else path[0]


## Sécurité : s'il veut avancer mais n'avance plus depuis 2 s, on le remet sur une case libre.
func _unstick(wants: bool, delta: float) -> void:
	if not wants or main.flat_dist(position, stuck_at) > 0.4:
		stuck_at = position
		stuck_for = 0.0
		return
	stuck_for += delta
	if stuck_for > 2.0:
		stuck_for = 0.0
		path_t = 0.0
		var p: Array[Vector3] = main.find_path(position, position)
		if not p.is_empty():
			position = Vector3(p[0].x, position.y, p[0].z)


## Petit mot au-dessus de la tête quand il attend, pour qu'on sache pourquoi.
var note: Label3D
var note_t := 0.0


func _waiting(why: String, delta: float) -> void:
	note_t = note_t + delta if why != "" else 0.0
	if note_t > 2.0:
		if note == null:
			note = Models.label(self, why, Vector3(0, 2.7, 0), 34, Color("ffe08a"))
		note.text = why
	if note != null:
		note.visible = note_t > 2.0


## Pourquoi il ne peut pas poser ce qu'il porte ("" = tout va bien).
func _wait_reason() -> String:
	return "Barnum plein" if refused_t > 0.0 else ""


## Porte sa pile au barnum. Si le barnum est plein, il attend à côté « patience » secondes,
## puis il jette à la poubelle ce qui est en trop, comme le chef. Rien ne reste par terre.
var refused_t := 0.0
var to_bin := false

func _to_counter(patience: float) -> Vector3:
	for t in stack:
		if main.counter.accepts(t):
			to_bin = false
			refused_t = 0.0
			return main.counter.zone
	if to_bin:
		if main.flat_dist(position, main.trash.zone) < 1.0:
			while not stack.is_empty():
				var t: String = stack.back()
				var from := top_position()
				take_item(t)
				main.trash.deposit(t)
				main._fly_item(t, from, main.trash.drop_point())
			to_bin = false
			refused_t = 0.0
		return main.trash.zone
	var side: Vector3 = main.counter.zone + Vector3(2.0, 0, 0.9)
	if main.flat_dist(position, side) < 1.2:
		refused_t += get_process_delta_time()
		to_bin = refused_t > patience
	return side


## Dernière sécurité : s'il porte exactement la même chose depuis 1 minute, sa pile disparaît.
const HOLD_MAX := 60.0
var hold_t := 0.0
var hold_stack: Array[String] = []

func _check_hold(delta: float) -> void:
	if stack.is_empty() or stack != hold_stack:
		hold_stack = stack.duplicate()
		hold_t = 0.0
		return
	hold_t += delta
	if hold_t >= HOLD_MAX:
		Models.puff(main, top_position())
		while not stack.is_empty():
			take_item(stack.back())


func _decide() -> Vector3:
	var mill: Mill = main.mill
	var oven: Oven = main.oven
	if count("bread") > 0:
		return _to_counter(30.0)
	refused_t = 0.0
	# La moitié du barnum est remplie : il fait une pause au lieu d'en fabriquer en trop
	if stack.is_empty() and main.staff_room("bread") <= 0:
		return idle_spot
	if count("flour") > 0 and (mill.wheat == 0 or is_full()):
		return oven.zone
	var ripe: WheatPlant = main.nearest_ripe_wheat(position)
	if count("wheat") > 0 and (is_full() or ripe == null or count("wheat") >= main.staff_room("bread")):
		return mill.zone
	# Aller chercher le produit à la sortie (sinon il peut rester planté à côté)
	if main.has_pickup_near("flour", mill.out_spot, 1.2) and not is_full():
		return mill.out_spot
	if mill.wheat > 0:
		return mill.zone
	if main.has_pickup_near("bread", oven.out_spot, 1.2) and not is_full():
		return oven.out_spot
	if oven.busy():
		return oven.zone
	if ripe != null:
		return ripe.position
	return idle_spot
