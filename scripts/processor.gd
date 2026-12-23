class_name Processor
extends Station
## Machine simple : on dépose un ingrédient, elle le transforme tout seul (fromagerie, friteuse).

var title: String = ""
var input_type: String = ""
var output_type: String = ""
var duration: float = 4.0
var max_in: int = 10
var model: Node3D
var zone_off := Vector3(0, 0, 1.6)
var out_off := Vector3(0.9, 0, 1.8)
var count_in: int = 0
var t: float = 0.0
var made: int = 0
var sound: String = ""          # bruit de la machine quand elle travaille (friture, mixeur...)
var loop: LoopSound
var knob: Node3D


func _ready() -> void:
	add_child(model)
	Models.merge_parts(model)     # beaucoup moins de morceaux à dessiner
	knob = model.get_node_or_null("Knob") as Node3D
	setup_zone(zone_off, out_off, title)
	label = Models.label(self, title, Vector3(0, 2.3, 0), 46)
	gauge = Gauge.under(label)
	loop = LoopSound.make(sound)
	if loop != null:
		add_child(loop)


func accepts(item: String) -> bool:
	return item == input_type and count_in < max_in


func deposit(_t: String) -> void:
	count_in += 1


func _process(delta: float) -> void:
	if loop != null:
		loop.active = count_in > 0 and not output_blocked()
	if output_blocked():
		label.text = WorldSkin.t(title + "\nPLEIN !")
		gauge.put(-1.0)
		return
	if count_in > 0:
		t += delta
		model.scale = Vector3.ONE * (1.0 + sin(t * 9.0) * 0.015)
		if knob != null:
			knob.rotation.z -= delta * 2.2     # distributeur de bonbons : la molette tourne
		if t >= duration:
			t = 0.0
			count_in -= 1
			made += 1
			bump(model)
			spawn_output(output_type, Vector3(0, 1.2, 0.4))
		label.text = WorldSkin.t("%s\n%d" % [title, count_in] if count_in > 0 else title)
		gauge.put(t / duration if count_in > 0 else -1.0)
	else:
		t = 0.0
		gauge.put(-1.0)
		label.text = WorldSkin.t(title)
