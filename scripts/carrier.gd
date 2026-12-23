class_name Carrier
extends Node3D
## Base commune au chef et aux employés : déplacement, animation et pile d'objets portés.

const STACK_STEP := 0.17

var stack: Array[String] = []
var stack_nodes: Array[Node3D] = []
var stack_root: Node3D
var model: Node3D
var speed: float = 5.0
var deposit_cd: float = 0.0
var anim_t: float = 0.0
var moving: bool = false
var main: Node


func init_carrier(m: Node3D) -> void:
	model = m
	add_child(model)
	stack_root = Node3D.new()
	stack_root.position = Vector3(0, 1.15, 0.6)
	model.add_child(stack_root)


func capacity() -> int:
	return 4


func collects(_t: String) -> bool:
	return true


func is_full() -> bool:
	return stack.size() >= capacity()


func count(t: String) -> int:
	return stack.count(t)


func add_item(t: String) -> void:
	stack.append(t)
	var n := Models.item(t)
	stack_root.add_child(n)
	n.position = Vector3(0, (stack_nodes.size()) * STACK_STEP, 0)
	stack_nodes.append(n)
	n.scale = Vector3.ONE * 0.2
	n.create_tween().tween_property(n, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func take_item(t: String) -> bool:
	var i := stack.rfind(t)
	if i < 0:
		return false
	stack.remove_at(i)
	var n := stack_nodes[i]
	stack_nodes.remove_at(i)
	n.queue_free()
	for j in stack_nodes.size():
		stack_nodes[j].position.y = j * STACK_STEP
	return true


func top_position() -> Vector3:
	return stack_root.global_position + Vector3(0, stack_nodes.size() * STACK_STEP, 0)


## Avance dans la direction donnée (longueur 0..1) en évitant les obstacles.
func walk(dir: Vector3, delta: float) -> void:
	moving = dir.length() > 0.1
	if moving:
		position += dir * speed * delta
		position = main.resolve_collision(position, 0.4)
		var target_angle := atan2(dir.x, dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_angle, 1.0 - exp(-14.0 * delta))
	anim_t += delta
	if model is KayModel:
		(model as KayModel).set_state(moving, speed > 4.0)
	else:
		Models.animate_character(model, anim_t, moving, stack.size() > 0)
