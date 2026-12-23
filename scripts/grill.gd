class_name Grill
extends Station
## Grill : on pose le steak cru, il cuit, on tape UNE fois pour le retourner, il finit de cuire.

const COOK := 3.0
const SLOT_POS: Array[Vector3] = [Vector3(-0.45, 1.03, 0), Vector3(0.0, 1.03, 0), Vector3(0.45, 1.03, 0)]

class Slot:
	var index: int
	var state: int = 0   # 0 = cuit face 1, 1 = à retourner, 2 = cuit face 2
	var t: float = 0.0
	var node: Node3D

var slots: Array[Slot] = []
var used: Array[bool] = [false, false, false]
var max_slots: int = 1
var auto_flip: bool = false
var model: Node3D
var loop: LoopSound


func _ready() -> void:
	model = Beach.shaker_bar() if WorldSkin.beach() else (Arctic.churn_bar() if WorldSkin.arctic() else Models.grill())
	add_child(model)
	setup_zone(Vector3(0, 0, 1.5), Vector3(0.7, 0, 1.65), "GRILL")
	label = Models.label(self, "GRILL", Vector3(0, 2.2, 0), 46)
	gauge = Gauge.under(label)
	loop = LoopSound.make(WorldSkin.grill_loop())
	if loop != null:
		add_child(loop)


func _free_slot() -> int:
	for i in max_slots:
		if not used[i]:
			return i
	return -1


func accepts(t: String) -> bool:
	return t == "raw_steak" and _free_slot() >= 0 and not output_blocked()


func deposit(_t: String) -> void:
	var i := _free_slot()
	used[i] = true
	var s := Slot.new()
	s.index = i
	s.node = Beach.shaker() if WorldSkin.beach() else (Arctic.tub() if WorldSkin.arctic() else Models.item("raw_steak"))
	add_child(s.node)
	s.node.position = SLOT_POS[i]
	slots.append(s)


func can_tap() -> bool:
	for s in slots:
		if s.state == 1:
			return true
	return false


func on_tap() -> void:
	var flipped := false
	for s in slots:
		if s.state != 1:
			continue
		s.state = 2
		s.t = 0.0
		flipped = true
		var n := s.node
		var base := SLOT_POS[s.index]
		var cooked := Models.item("steak")
		var tw := n.create_tween()
		if WorldSkin.arctic():
			# On tourne la manivelle : la cuve tourne, la crème devient une boule de glace
			var crank := model.get_node("Crank") as Node3D
			crank.create_tween().tween_property(crank, "rotation:y", crank.rotation.y + TAU * 2.0, 0.5)
			tw.tween_property(n, "rotation:y", TAU * 3.0, 0.5)
			tw.tween_callback(func() -> void:
				n.visible = false
				add_child(cooked)
				cooked.position = base
				cooked.scale = Vector3.ONE * 0.3
				cooked.create_tween().tween_property(cooked, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK))
			tw.tween_callback(n.queue_free)
			s.node = cooked
			continue
		if WorldSkin.beach():
			# On secoue le shaker : il saute et tremble, puis on verse le coco frappé
			tw.tween_property(n, "position", base + Vector3(0, 0.5, 0), 0.1)
			for k in 6:
				tw.tween_property(n, "rotation:z", 0.45 if k % 2 == 0 else -0.45, 0.05)
			tw.tween_property(n, "rotation:z", 0.0, 0.05)
			tw.tween_property(n, "position", base, 0.08)
			tw.tween_callback(func() -> void:
				n.visible = false
				add_child(cooked)
				cooked.position = base
				cooked.scale = Vector3.ONE * 0.3
				cooked.create_tween().tween_property(cooked, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK))
			tw.tween_callback(n.queue_free)
			s.node = cooked
			continue
		tw.tween_property(n, "position", base + Vector3(0, 0.45, 0), 0.12)
		tw.parallel().tween_property(n, "rotation:x", PI, 0.24)
		tw.tween_callback(func() -> void:
			n.visible = false
			add_child(cooked)
			cooked.position = base + Vector3(0, 0.3, 0)
			cooked.create_tween().tween_property(cooked, "position", base, 0.1))
		tw.tween_callback(n.queue_free)
		s.node = cooked
	if flipped:
		Sfx.play(WorldSkin.grill_sound(), -3.0, 0.08, global_position)
		main.on_event("flip")


func _process(delta: float) -> void:
	pulse_t += delta
	var need_flip := false
	var cooking := -1.0      # du cru (0) au retournement (0,5) puis au cuit (1)
	if loop != null:
		loop.active = not slots.is_empty()
	for s in slots.duplicate():
		if s.state == 0 or s.state == 2:
			s.t += delta
			cooking = maxf(cooking, s.t / COOK * 0.5 + (0.5 if s.state == 2 else 0.0))
		if s.state == 0:
			s.node.position.y = SLOT_POS[s.index].y + abs(sin(pulse_t * 25.0)) * 0.015
			if s.t >= COOK:
				s.state = 1
		elif s.state == 1:
			if auto_flip:
				on_tap()
			else:
				need_flip = true
		elif s.state == 2 and s.t >= COOK:
			used[s.index] = false
			slots.erase(s)
			if is_instance_valid(s.node):
				s.node.queue_free()
			spawn_output("steak", SLOT_POS[s.index])
	gauge.put(-1.0 if need_flip else cooking)
	if need_flip:
		label.text = WorldSkin.t("TAPE POUR\nRETOURNER !")
		label.modulate = Color("ff6b5a")
		label.scale = Vector3.ONE * (1.0 + abs(sin(pulse_t * 6.0)) * 0.15)
	else:
		label.modulate = Color.WHITE
		label.scale = Vector3.ONE
		label.text = WorldSkin.t("GRILL\nPLEIN !" if slots.is_empty() and output_blocked() else "GRILL")
