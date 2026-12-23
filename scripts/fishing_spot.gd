class_name FishingSpot
extends Station
## Bout du ponton : tape pour lancer, attends que ça morde, tape au bon moment pour attraper un poisson.
## « Canne pro » : ça mord plus vite et on a plus de temps. « Filet de pêche » : poissons envoyés à la friteuse.

enum { IDLE, WAIT, BITE }
## Filet : un poisson toutes les 18 s au niveau 1, 10 s au niveau 20.
static func auto_every() -> float:
	return Levels.pace(18.0, 10.0)

var state: int = IDLE
var t: float = 0.0
var bobber: Node3D
var line: MeshInstance3D
var auto_t: float = 0.0
var caught: int = 0


func _ready() -> void:
	tap_radius = 2.6
	bobber = Props.bobber()
	bobber.position = Vector3(1.8, 0.0, 0)
	bobber.visible = false
	add_child(bobber)
	Models.ground_label(self, "PÊCHE", Vector3(-0.7, 0.16, 0), 40, Color("fff1b8"))
	label = Models.label(self, "TAPE POUR\nPÊCHER", Vector3(0.6, 2.2, 0), 42)


func can_tap() -> bool:
	return true


func on_tap() -> void:
	match state:
		IDLE:
			if main.count_pickups_type("fish") >= OUT_MAX:
				main.ui.toast("Ramasse d'abord tes poissons !")
				return
			state = WAIT
			var pro := Game.has("pro_rod")
			t = randf_range(1.0, 2.0) if pro else randf_range(2.0, 3.5)
			bobber.visible = true
			bobber.scale = Vector3.ZERO
			Sfx.play("cast", -4.0, 0.08, global_position)
			var tw := bobber.create_tween()
			tw.tween_property(bobber, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)
			tw.tween_callback(func() -> void:
				if state == WAIT:
					Sfx.play("plouf", -5.0, 0.1, bobber.global_position))
		WAIT:
			main.float_text("Trop tôt !", global_position + Vector3(1.8, 1.5, 0), Color("ffb0a0"))
			_reset()
		BITE:
			caught += 1
			Game.add_stat("caught_fish")
			Sfx.play("reel", -4.0, 0.06, global_position)
			Sfx.play("splash", -4.0, 0.08, global_position)
			main.spawn_pickup("fish", bobber.global_position + Vector3(0, 0.3, 0), out_spot + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3)))
			main.float_text("Un poisson !", global_position + Vector3(1.0, 2.0, 0), Color("9fffa0"))
			main.on_event("fish")
			_reset()


func _reset() -> void:
	state = IDLE
	bobber.visible = false


func _process(delta: float) -> void:
	pulse_t += delta
	match state:
		IDLE:
			label.text = WorldSkin.t("TAPE POUR\nPÊCHER")
			label.modulate = Color.WHITE
			label.scale = Vector3.ONE
		WAIT:
			t -= delta
			bobber.position.y = sin(pulse_t * 3.0) * 0.03
			label.text = WorldSkin.t("Ça va mordre...")
			if t <= 0.0:
				state = BITE
				Sfx.play("plouf", -9.0, 0.2, bobber.global_position)
				t = 1.9 if Game.has("pro_rod") else 1.2
		BITE:
			t -= delta
			bobber.position.y = -0.08 + sin(pulse_t * 30.0) * 0.06
			label.text = WorldSkin.t("TAPE !!!")
			label.modulate = Color("ff6b5a")
			label.scale = Vector3.ONE * (1.0 + abs(sin(pulse_t * 10.0)) * 0.2)
			if t <= 0.0:
				main.float_text("Raté !", global_position + Vector3(1.8, 1.5, 0), Color("ffb0a0"))
				_reset()
	if Game.has("auto_fish") and main.crate_fish != null:
		auto_t += delta
		if auto_t >= auto_every() and main.crate_fish.accepts_auto("fish"):
			auto_t = 0.0
			var from := global_position + Vector3(3.0, 0.4, 0)
			if main.fish_boat != null:
				main.fish_boat.catch()
				from = main.fish_boat.global_position + Vector3(0, 0.6, 0)
			main.send_crate(main.crate_fish, "fish", from)
