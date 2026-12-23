class_name GardenPlot
extends Station
## Parcelle du potager : tape pour planter, tape pour arroser, ça pousse, on marche dessus pour cueillir.
## « Arrosage auto » : replante et arrose toute seule. « Récolte auto » : range la récolte dans la cagette du potager.

enum { EMPTY, THIRSTY, GROWING, RIPE }
## Pousse : 45 s au niveau 1, 30 s au niveau 20 (jamais moins).
static func grow_time() -> float:
	return Levels.pace(45.0, 30.0)

var crop: String = "lettuce"
var state: int = EMPTY
var t: float = 0.0
var plant: Node3D
var drop: Node3D
var auto_t: float = 0.0


func _ready() -> void:
	tap_radius = 0.95
	add_child(Props.plot())
	drop = Props.water_drop()
	drop.position = Vector3(0, 1.3, 0)
	add_child(drop)
	label = Models.label(self, "", Vector3(0, 1.0, 0.4), 34, Color("fff1b8"))
	# Modèles préparés dès l'ouverture du potager : pas de saccade à la première récolte mûre
	_crop_model(false).free()
	_crop_model(true).free()
	_set_state(EMPTY)


func _crop_model(grown: bool) -> Node3D:
	return Models.baked("%s:crop:%s:%d" % [Game.world, crop, int(grown)], func() -> Node3D: return Props.crop_plant(crop, grown))


func _set_state(s: int) -> void:
	state = s
	t = 0.0
	if plant != null:
		plant.queue_free()
		plant = null
	match s:
		EMPTY:
			label.text = WorldSkin.t("PLANTER")
		THIRSTY:
			plant = Props.sprout()
			label.text = WorldSkin.t("ARROSER")
		GROWING:
			plant = _crop_model(false)
			plant.scale = Vector3.ONE * 0.3
			label.text = WorldSkin.t("")
		RIPE:
			plant = _crop_model(true)
			label.text = WorldSkin.t("")
			plant.scale = Vector3.ONE * 0.7
			plant.create_tween().tween_property(plant, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if plant != null:
		add_child(plant)
	drop.visible = s == THIRSTY
	label.visible = s == EMPTY or s == THIRSTY


func can_tap() -> bool:
	return state == EMPTY or state == THIRSTY


func on_tap() -> void:
	if state == EMPTY:
		_set_state(THIRSTY)
		Sfx.play("pop", -3.0, 0.2, global_position)
		main.on_event("plant")
	elif state == THIRSTY:
		var splash := Models.ball(self, 0.5, Color("4fb3ff"), Vector3(0, 0.3, 0), Vector3(1, 0.2, 1))
		splash.material_override = Models.glow_mat(Color("4fb3ff"), 0.4)
		var tw := splash.create_tween()
		tw.tween_property(splash, "scale", Vector3(2.0, 0.05, 2.0), 0.35)
		tw.tween_callback(splash.queue_free)
		_set_state(GROWING)
		Sfx.play("splash", -6.0, 0.15, global_position)
		main.on_event("water")


func is_ripe() -> bool:
	return state == RIPE


func harvest() -> String:
	if state != RIPE:
		return ""
	_set_state(EMPTY)
	return crop


func _process(delta: float) -> void:
	pulse_t += delta
	if state == THIRSTY:
		drop.position.y = 1.3 + abs(sin(pulse_t * 4.0)) * 0.2
	if Game.has("auto_water") and (state == EMPTY or state == THIRSTY):
		auto_t += delta
		if auto_t > 1.2:
			auto_t = 0.0
			_set_state(GROWING)
	if state == GROWING:
		t += delta
		plant.scale = Vector3.ONE * lerp(0.3, 0.95, clamp(t / grow_time(), 0.0, 1.0))
		if t >= grow_time():
			_set_state(RIPE)
	elif state == RIPE and Game.has("auto_harvest"):
		auto_t += delta
		var dest: Crate = main.crate_garden
		if auto_t > 0.8 and dest != null and dest.accepts_auto(crop):
			auto_t = 0.0
			var c := crop
			_set_state(EMPTY)
			main.send_crate(dest, c, position + Vector3(0, 0.8, 0))
