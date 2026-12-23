class_name Player
extends Carrier
## Le chef, contrôlé au joystick.


func _ready() -> void:
	var chef := KayModel.new("Barbarian")
	chef.recolor("_Body", Color("fbfbf7"))
	chef.recolor("_LegLeft", Color("3b3b44"))
	chef.recolor("_LegRight", Color("3b3b44"))
	chef.add_hat(Game.hat)
	chef.add_neckerchief(Color("e0443a"))
	chef.add_jacket_buttons()
	chef.add_spatula()
	init_carrier(chef)
	speed = 5.5
	# Ombre douce sous le perso pour bien le repérer
	var shadow := Models.cyl(self, 0.45, 0.01, Color(0, 0, 0), Vector3(0, 0.02, 0), Vector3.ZERO, -1.0, 16)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0, 0, 0, 0.25)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.material_override = m


func set_hat(id: String) -> void:
	(model as KayModel).add_hat(id)
	Models.puff(get_parent(), global_position + Vector3(0, 2.2, 0))


func capacity() -> int:
	return Game.capacity()


func move(input: Vector2, delta: float) -> void:
	var dir := Vector3(input.x, 0, input.y)
	if dir.length() > 1.0:
		dir = dir.normalized()
	walk(dir, delta)
